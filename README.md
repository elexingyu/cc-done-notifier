# cc-done-notifier

A Claude Code / OpenAI Codex skill that fires a native **macOS notification** every time a task finishes — with one-click jump back to your editor (Zed, Cursor, VS Code, iTerm2, Warp, Ghostty, Terminal).

No extra permissions, no `terminal-notifier` dependency — uses `osascript` (built into macOS).

> 支持中文 — see [`SKILL.md`](./SKILL.md) for the full Chinese + English documentation, installation workflow, troubleshooting steps, and known issues.

## Features

- **Dual-tool support**: Claude Code (`hooks.Stop`) + OpenAI Codex (`config.toml` `notify` field)
- **Smart editor detection**: auto-detects which editor is running and activates it when you click the notification
- **Zero external dependencies**: pure `osascript`, no `brew install` required
- **Auto source detection**: the same `notify.sh` script figures out whether it was called by Claude or Codex and sets the notification title accordingly

## Requirements

- macOS (Linux / Windows not supported)
- Claude Code and/or OpenAI Codex CLI installed

## Install

### As a Claude Code skill

Place this directory (or a symlink to it) inside one of Claude Code's skill search paths, e.g.:

```bash
# Project-scoped
mkdir -p <your-project>/.claude/skills
ln -s "$(pwd)/cc-done-notifier" <your-project>/.claude/skills/cc-done-notifier

# User-scoped
mkdir -p ~/.claude/skills
ln -s "$(pwd)/cc-done-notifier" ~/.claude/skills/cc-done-notifier
```

Then in a Claude Code session say **"install cc-done-notifier"** — the skill will walk through detection, deployment, and validation.

### Manual install (no skill runtime)

```bash
# Claude Code
mkdir -p ~/.claude/hooks
cp scripts/notify.sh ~/.claude/hooks/notify.sh
chmod +x ~/.claude/hooks/notify.sh
bash ~/.claude/hooks/notify.sh   # sanity check — you should see a banner

# Codex
mkdir -p ~/.codex/hooks
cp scripts/notify.sh ~/.codex/hooks/notify.sh
chmod +x ~/.codex/hooks/notify.sh
bash ~/.codex/hooks/notify.sh
```

Then wire the hook into your config:

**Claude Code** — append to `hooks.Stop` in `~/.claude/settings.json`:

```json
{
  "matcher": "",
  "hooks": [
    { "type": "command", "command": "bash /Users/<you>/.claude/hooks/notify.sh" }
  ]
}
```

**OpenAI Codex** — add to `~/.codex/config.toml`:

```toml
notify = [ "/bin/sh", "/Users/<you>/.codex/hooks/notify.sh" ]
```

## No notification popped up?

See the **Troubleshooting** section in [`SKILL.md`](./SKILL.md) — covers script permissions, direct `osascript` test, Automation permission, notification permission, and Do-Not-Disturb checks.

Common fix: **System Settings → Privacy & Security → Automation** — grant your terminal app permission to control `System Events` / `Script Editor`.

## Supported editors

| Editor | Detected as |
|--------|-------------|
| Zed | `Zed` |
| Cursor | `Cursor` |
| VS Code | `Code` |
| iTerm2 | `iTerm2` |
| Warp | `Warp` |
| Ghostty | `Ghostty` |
| Terminal.app | `Terminal` |

Detection order matches the table above. To add more, edit the `for APP in ...` loop in `scripts/notify.sh` — find the Bundle ID with `osascript -e 'id of app "AppName"'`.

## License

[MIT](./LICENSE) © 2026 elexingyu
