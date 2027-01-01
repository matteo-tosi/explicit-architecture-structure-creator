{
  "root": true,
  "env": { "browser": true, "es2022": true },
  "extends": [
    "eslint:recommended",
    "plugin:vue/vue3-recommended",
    "@vue/eslint-config-typescript",
    "prettier"
  ],
  "parserOptions": { "ecmaVersion": "latest" },
  "rules": {
    "vue/multi-word-component-names": "error",
    "vue/block-order": ["error", { "order": ["script", "template", "style"] }],
    "@typescript-eslint/no-explicit-any": "error"
  }
}
