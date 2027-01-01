#!/usr/bin/env node
// Hook PreToolUse (Bash, PowerShell): protegge i rami {{ProductionBranch}} e {{IntegrationBranch}}.
// Input: JSON su stdin con tool_input.command e cwd. Exit 2 = blocco con messaggio su stderr.
// Il comando viene diviso in segmenti (&&, ||, ;, |, a capo) e analizzato un segmento alla volta,
// seguendo i cambi di ramo e di cartella (switch/checkout, cd, git -C).
// Limiti noti: fail-open se l'input non è JSON o git non risponde; non copre alias git né script esterni.
// Fonte regole: docs/standard/WORKFLOW_AGENTI.md

const { execFileSync } = require('node:child_process');
const path = require('node:path');

const PROTECTED = ['{{ProductionBranch}}', '{{IntegrationBranch}}'];
const MERGE_ONLY_BASE = '{{IntegrationBranch}}'; // base ammessa per le PR create dagli agenti
const MUTATING = new Set(['commit', 'merge', 'rebase', 'cherry-pick', 'revert', 'am', 'pull', 'push']);
const GLOBAL_OPTIONS_WITH_VALUE = new Set(['-c', '--git-dir', '--work-tree', '--namespace', '--exec-path']);
const escapeRegex = (text) => text.replace(/[.*+?^${}()|[\]\\\/]/g, '\\$&');
const PROTECTED_REF_PATTERN = new RegExp(`refs/heads/(${PROTECTED.map(escapeRegex).join('|')})$`);

function deny(message) {
  process.stderr.write(`[Workflow {{ProjectName}}] ${message}\nVedi docs/standard/WORKFLOW_AGENTI.md.\n`);
  process.exit(2);
}

function git(args, cwd) {
  try {
    return execFileSync('git', args, { cwd, encoding: 'utf8', stdio: ['ignore', 'pipe', 'ignore'] }).trim();
  } catch {
    return null;
  }
}

// True se HEAD è su un ramo protetto; con HEAD detached confronta lo sha con i rami protetti.
function onProtectedBranch(cwd) {
  const branch = git(['rev-parse', '--abbrev-ref', 'HEAD'], cwd);
  if (!branch) return false;
  if (branch !== 'HEAD') return PROTECTED.includes(branch);
  const head = git(['rev-parse', 'HEAD'], cwd);
  return PROTECTED.some((name) =>
    [name, `origin/${name}`].some((ref) => git(['rev-parse', '--verify', '-q', ref], cwd) === head)
  );
}

const baseName = (ref) => ref.replace(/^\+/, '').replace(/^refs\/heads\//, '');
const isProtectedRef = (ref) => PROTECTED.includes(baseName(ref));

function splitSegments(command) {
  return command
    .replace(/['"`]/g, '')
    .replace(/[(){}]/g, ' ')
    .split(/&&|\|\||[;|\n]/);
}

function executable(token) {
  return path.basename(token).toLowerCase().replace(/\.exe$/, '');
}

// Restituisce { gitDir, sub, args } saltando le opzioni globali di git (-C, -c, --no-pager, ...).
function parseGit(tokens, dir) {
  let gitDir = dir;
  let i = 1;
  while (i < tokens.length && tokens[i].startsWith('-')) {
    if (tokens[i] === '-C') {
      gitDir = path.resolve(gitDir, tokens[i + 1] || '');
      i += 2;
    } else if (GLOBAL_OPTIONS_WITH_VALUE.has(tokens[i])) {
      i += 2;
    } else {
      i += 1;
    }
  }
  return { gitDir, sub: tokens[i], args: tokens.slice(i + 1) };
}

function checkPush(args, onProtected) {
  const forced = args.some(
    (a) => /^--(force|mirror|all|delete|prune)/.test(a) || /^-[a-zA-Z]*[fd][a-zA-Z]*$/.test(a) || a.startsWith('+')
  );
  if (forced) deny('Force push, push --all/--mirror e cancellazioni remote vietati.');
  const refs = args.filter((a) => !a.startsWith('-')).slice(1); // il primo è il remote
  if (refs.some((ref) => ref.split(':').some(isProtectedRef))) {
    deny(
      `Push verso ${PROTECTED.join(' o ')} vietato: pubblica un ramo feature/*, fix/* o chore/* e apri una PR verso ${MERGE_ONLY_BASE}.`
    );
  }
  if (onProtected) deny('Il ramo corrente è protetto: push vietato.');
}

function checkBranchRewrite(sub, args) {
  const rewrites = args.some((a) => /^-[a-zA-Z]*[dDfmM][a-zA-Z]*$/.test(a) || /^--(delete|force|move)$/.test(a));
  if (sub === 'branch' && rewrites && args.some((a) => !a.startsWith('-') && isProtectedRef(a))) {
    deny(`Eliminare, spostare o forzare i rami ${PROTECTED.join(' e ')} è vietato.`);
  }
  if ((sub === 'update-ref' || sub === 'symbolic-ref') && args.some((a) => PROTECTED_REF_PATTERN.test(a))) {
    deny(`Modifica diretta dei riferimenti di ${PROTECTED.join(' e ')} vietata.`);
  }
}

function checkGh(tokens) {
  const [, area, action] = tokens;
  if (area === 'pr' && action === 'merge') deny("Il merge delle PR spetta solo all'utente.");
  if (area === 'api' && tokens.some((t) => /\/merge(s)?\b/.test(t))) deny("Merge via API riservato all'utente.");
  if (area === 'pr' && action === 'create') {
    const idx = tokens.findIndex((t) => t === '--base' || t === '-B' || t.startsWith('--base='));
    const base = idx === -1 ? null : tokens[idx].includes('=') ? tokens[idx].split('=')[1] : tokens[idx + 1];
    if (base !== MERGE_ONLY_BASE) deny(`Le PR degli agenti puntano esplicitamente a '${MERGE_ONLY_BASE}' (--base ${MERGE_ONLY_BASE}).`);
  }
}

let raw = '';
process.stdin.setEncoding('utf8');
process.stdin.on('data', (chunk) => (raw += chunk));
process.stdin.on('end', () => {
  let payload;
  try {
    payload = JSON.parse(raw);
  } catch {
    process.exit(0);
  }

  let dir = payload?.cwd || process.cwd();
  let onProtected = onProtectedBranch(dir);

  for (const segment of splitSegments(String(payload?.tool_input?.command ?? ''))) {
    const tokens = segment.trim().split(/\s+/).filter(Boolean);
    if (tokens[0] === '&') tokens.shift(); // operatore di chiamata PowerShell
    if (tokens.length === 0) continue;
    const exe = executable(tokens[0]);

    if (['cd', 'pushd', 'set-location', 'sl'].includes(exe)) {
      const target = tokens.slice(1).find((t) => !t.startsWith('-'));
      if (target) {
        dir = path.resolve(dir, target);
        onProtected = onProtectedBranch(dir);
      }
      continue;
    }
    if (exe === 'gh') {
      checkGh(tokens);
      continue;
    }
    if (exe !== 'git') continue;

    const { gitDir, sub, args } = parseGit(tokens, dir);
    if (!sub) continue;
    const prot = gitDir === dir ? onProtected : onProtectedBranch(gitDir);

    if (sub === 'push') checkPush(args, prot);
    checkBranchRewrite(sub, args);
    if (prot && (MUTATING.has(sub) || (sub === 'reset' && args.includes('--hard')))) {
      deny(`Il ramo corrente è protetto (${PROTECTED.join(' o ')}): '${sub}' vietato. Crea un ramo di lavoro (/avvia-lavoro).`);
    }

    if ((sub === 'switch' || sub === 'checkout') && gitDir === dir) {
      const creates = args.some((a) => /^(-c|-C|-b|-B|--create|--force-create)$/.test(a));
      const target = args.find((a) => !a.startsWith('-'));
      if (target && (creates || sub === 'switch' || isProtectedRef(target))) onProtected = isProtectedRef(target);
    }
  }

  process.exit(0);
});
