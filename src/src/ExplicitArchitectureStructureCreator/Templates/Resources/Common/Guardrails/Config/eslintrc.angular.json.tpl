{
  "root": true,
  "overrides": [
    {
      "files": ["*.ts"],
      "extends": [
        "eslint:recommended",
        "plugin:@typescript-eslint/recommended",
        "plugin:@angular-eslint/recommended",
        "plugin:@angular-eslint/template/process-inline-templates",
        "prettier"
      ],
      "rules": {
        "@angular-eslint/directive-selector": ["error", { "type": "attribute", "style": "camelCase" }],
        "@angular-eslint/component-selector": ["error", { "type": "element", "style": "kebab-case" }],
        "@typescript-eslint/no-explicit-any": "error"
      }
    },
    {
      "files": ["*.html"],
      "extends": ["plugin:@angular-eslint/template/recommended", "prettier"]
    }
  ]
}
