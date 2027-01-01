{
  "permissions": {
    "ask": [
      "Bash(git commit*)",
      "PowerShell(git commit*)"
    ],
    "deny": [
      "Bash(git push --force*)",
      "Bash(git push -f*)",
      "Bash(git push origin {{ProductionBranch}}*)",
      "Bash(git push origin {{IntegrationBranch}}*)",
      "PowerShell(git push --force*)",
      "PowerShell(git push -f*)",
      "PowerShell(git push origin {{ProductionBranch}}*)",
      "PowerShell(git push origin {{IntegrationBranch}}*)",
      "Bash(gh pr merge*)",
      "PowerShell(gh pr merge*)",
      "Read(.claude/settings.local.json)"
    ]
  },
  "hooks": {
    "PreToolUse": [
      {
        "matcher": "Bash|PowerShell",
        "hooks": [
          {
            "type": "command",
            "command": "node \"$CLAUDE_PROJECT_DIR/.claude/hooks/guard-protected-branches.js\""
          }
        ]
      },
      {
        "matcher": "Write|Edit|NotebookEdit",
        "hooks": [
          {
            "type": "command",
            "command": "node \"$CLAUDE_PROJECT_DIR/.claude/hooks/guard-protected-files.js\""
          }
        ]
      }
    ]
  }
}
