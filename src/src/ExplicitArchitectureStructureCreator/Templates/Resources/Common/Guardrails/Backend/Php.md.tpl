# Standard di formattazione — backend PHP

Il backend di {{ProjectName}} è scritto in **PHP**. Lo standard obbligatorio è **PSR-12** (con PSR-1 e PSR-4 per autoload),
applicato con **PHP-CS-Fixer** tramite `.php-cs-fixer.dist.php` nel root.

## Strumento e verifica

```bash
composer require --dev friendsofphp/php-cs-fixer
{{FormatCommand}}
```

Installa una tantum, previa conferma dell'utente. Per applicare le correzioni: `vendor/bin/php-cs-fixer fix`.

## Regole chiave

- `declare(strict_types=1);` in ogni file; indentazione a 4 spazi; niente tag di chiusura `?>`.
- Un tipo per file, namespace = percorso delle cartelle (PSR-4).
- `PascalCase` per classi, `camelCase` per metodi e proprietà, `UPPER_SNAKE_CASE` per le costanti.
- Tipi espliciti su parametri, ritorni e proprietà; niente `mixed` senza motivo.
- Parentesi graffa di apertura di classi e metodi su riga propria, per strutture di controllo sulla stessa riga (PSR-12).
- PHPDoc in {{CommentsLanguage}} solo dove i tipi nativi non bastano.

## Controlli per Claude Code

1. Non disattivare regole in `.php-cs-fixer.dist.php` per far passare un controllo.
2. Esegui il comando di verifica prima di consegnare e correggi ogni differenza.
3. Aggiungere `friendsofphp/php-cs-fixer` è una nuova dipendenza: chiedi conferma all'utente.
