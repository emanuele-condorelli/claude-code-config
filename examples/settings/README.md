# Settings fragments

These are **fragments**. Merge them into your own `settings.json`; do not overwrite it. Before any change: `cp settings.json settings.json.bak-<date>`.

| File | Purpose |
|---|---|
| `settings-security-baseline.json` | `deny` / `ask` rules and the bypass-mode lock. Why each exists: [`docs/security-model.md`](../../docs/security-model.md) |
| `settings-notify-hooks.json` | Wires `examples/hooks/notify.ps1` to the `Stop` and `Notification` events (Windows) |

## Notes

- Tested on Claude Code `2.1.332`, Windows 11. The `Bash(...)` / `PowerShell(...)` patterns are Windows-oriented. On macOS/Linux, replace the Windows system tools with your own (`mkfs`, `dd`, `sudo`, ...) and test each with a harmless decoy.
- `deny` wins over `ask`; `ask` prompts you every time. A pattern matches command text, so it stops accidents, not a determined bypass.
- `disableBypassPermissionsMode` follows the documented key. Its effect on the bypass flag is `deduced`, not tested, and not verified in the desktop app or in subagents.
- Replace `<CLAUDE_HOME>` with your config folder path in the hook command.
- Validate the result after merging:
  ```sh
  node -e "JSON.parse(require('fs').readFileSync(process.argv[1],'utf8'));console.log('valid JSON')" <CLAUDE_HOME>/settings.json
  ```
- Test a rule with a **decoy**, never with a real secret: create a throwaway `.env` in a scratch folder and ask the agent to read it; the call must be blocked.
