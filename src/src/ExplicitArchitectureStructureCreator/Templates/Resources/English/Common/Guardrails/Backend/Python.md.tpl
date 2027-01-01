# Formatting standard — Python backend

The {{ProjectName}} backend is written in **Python**. The mandatory standards are **PEP 8** (style) and **PEP 257** (docstrings),
applied by **ruff** through the `[tool.ruff]` section of `pyproject.toml` at the root.

## Tool and verification

```bash
pip install ruff
{{FormatCommand}}
```

Install once, only after the user's confirmation. To apply corrections: `ruff format . && ruff check . --fix`.

## Key rules

- 4-space indentation, lines at most 100 characters (configured in `pyproject.toml`).
- `snake_case` for functions, methods, variables and modules; `PascalCase` for classes; `UPPER_SNAKE_CASE` for constants.
- Type hints for parameters and return values of every public function.
- Ordered imports (standard library, third-party, local), no `import *`.
- Docstrings in {{CommentsLanguage}} on non-obvious public classes and functions.
- Package = folder path; one `__init__.py` per package.

## Checks for Claude Code

1. Do not disable rules in `pyproject.toml` to pass a check.
2. Run verification before delivery and fix every difference.
3. Adding `ruff` is a new development dependency: ask the user for confirmation.
