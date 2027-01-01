# {{Comment_PythonStyle}}
[tool.ruff]
line-length = 100
target-version = "py311"
src = ["src", "tests"]

[tool.ruff.lint]
select = [
    "E",   # {{Comment_PycodestyleErrors}}
    "W",   # {{Comment_PycodestyleWarnings}}
    "F",   # pyflakes
    "I",   # isort
    "N",   # pep8-naming
    "D",   # pydocstyle
    "UP",  # pyupgrade
    "ANN", # {{Comment_TypeAnnotations}}
]
ignore = ["D203", "D213"]

[tool.ruff.lint.pydocstyle]
convention = "pep257"

[tool.ruff.format]
indent-style = "space"
quote-style = "double"
