# Formatting standard — PHP backend

The {{ProjectName}} backend is written in **PHP**. The mandatory standard is **PSR-12** (with PSR-1 and PSR-4 for autoloading),
applied by **PHP-CS-Fixer** through `.php-cs-fixer.dist.php` at the root.

## Tool and verification

```bash
composer require --dev friendsofphp/php-cs-fixer
{{FormatCommand}}
```

Install once, only after the user's confirmation. To apply corrections: `vendor/bin/php-cs-fixer fix`.

## Key rules

- `declare(strict_types=1);` in every file; 4-space indentation; no closing `?>` tag.
- One type per file, namespace = folder path (PSR-4).
- `PascalCase` for classes, `camelCase` for methods and properties, `UPPER_SNAKE_CASE` for constants.
- Explicit parameter, return and property types; no unjustified `mixed`.
- Opening braces for classes and methods on their own line; for control structures on the same line (PSR-12).
- PHPDoc in {{CommentsLanguage}} only where native types are insufficient.

## Checks for Claude Code

1. Do not disable rules in `.php-cs-fixer.dist.php` to pass a check.
2. Run verification before delivery and fix every difference.
3. Adding `friendsofphp/php-cs-fixer` is a new dependency: ask the user for confirmation.
