#!/usr/bin/env node
// Hook PreToolUse (Write, Edit, NotebookEdit): impedisce di modificare file del repository
// mentre il ramo corrente è {{ProductionBranch}} o {{IntegrationBranch}}. Exit 2 = blocco con messaggio su stderr.
// Fonte regole: docs/standard/WORKFLOW_AGENTI.md

const { execFileSync } = require('node:child_process');
const fs = require('node:fs');
const path = require('node:path');

const PROTECTED = ['{{ProductionBranch}}', '{{IntegrationBranch}}'];

// Risolve il percorso reale del primo antenato esistente: il file da creare può non esistere ancora.
function realPath(p) {
  const missing = [];
  let current = path.resolve(p);
  while (!fs.existsSync(current)) {
    const parent = path.dirname(current);
    if (parent === current) return path.resolve(p);
    missing.unshift(path.basename(current));
    current = parent;
  }
  return path.join(fs.realpathSync.native(current), ...missing);
}

function git(args, cwd) {
  try {
    return execFileSync('git', args, {
      cwd,
      encoding: 'utf8',
      stdio: ['ignore', 'pipe', 'ignore'],
    }).trim();
  } catch {
    return null;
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

  const input = payload?.tool_input ?? {};
  const target = input.file_path || input.notebook_path;
  if (!target) process.exit(0);

  const cwd = payload?.cwd || process.cwd();
  const root = git(['rev-parse', '--show-toplevel'], cwd);
  const branch = git(['rev-parse', '--abbrev-ref', 'HEAD'], cwd);
  if (!root || !branch || !PROTECTED.includes(branch)) process.exit(0);

  // Solo i file dentro il repository sono protetti (piani e memoria stanno fuori).
  // I percorsi vengono normalizzati (nomi brevi 8.3 di Windows, symlink) prima del confronto.
  const relative = path.relative(realPath(root), realPath(path.resolve(cwd, target)));
  const insideRepo = relative && !relative.startsWith('..') && !path.isAbsolute(relative);
  if (!insideRepo) process.exit(0);

  process.stderr.write(
    `[Workflow {{ProjectName}}] Il ramo corrente è '${branch}', intoccabile: modifica di '${relative}' bloccata.\n` +
      'Crea un ramo di lavoro (/avvia-lavoro) e riprova. Vedi docs/standard/WORKFLOW_AGENTI.md.\n'
  );
  process.exit(2);
});
