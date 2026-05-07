# Claude Code Permission Popup (macOS)

A floating, always-on-top popup that pops up with an animated emoji + sound whenever Claude Code asks for permission (1/2/3 prompts) — so you never miss a prompt while working in another tab.

## How it works

Uses Claude Code's official `Notification` hook with the `permission_prompt` matcher. When Claude is waiting for your input, Claude Code fires the hook → runs `popup.py` → shows the floating widget + plays a sound.

No terminal scraping, no fragile regex. This is the official API path.

## Setup (3 steps)

### 1. Move the folder to your home directory
```bash
mv claude-popup-notifier ~/
```

### 2. Make sure Python 3 + Tkinter work
macOS ships with Python 3 and Tkinter. Verify:
```bash
/usr/bin/python3 -c "import tkinter; print('ok')"
```
If that fails, install Python from python.org (the official installer includes Tkinter).

### 3. Add the hook to Claude Code's settings

Open (or create) `~/.claude/settings.json` and merge in the contents of `settings-snippet.json`. If the file is empty, just paste the whole snippet. If it already has content, add the `Notification` array under the existing `hooks` key.

Then restart Claude Code (or run `/hooks` inside Claude Code to reload).

### Test it
In Claude Code, ask Claude to do something that needs permission — like editing a file. The popup should appear with the bouncing emoji and the Glass sound.

## Customize

Edit the top of `popup.py`:

| Setting | What it does |
|---|---|
| `EMOJI` | Any emoji — 🐱 🦖 🚨 🔔 ⚡ 👀 🎯 |
| `TITLE_TEXT` | Main heading on the popup |
| `SOUND_NAME` | macOS system sound. List all: `ls /System/Library/Sounds/` |
| `POSITION` | `top-right`, `top-left`, `bottom-right`, `bottom-left` |
| `BG_COLOR` / `ACCENT_COLOR` / `TEXT_COLOR` | Hex colors |
| `ANIMATE_BOUNCE` | `True` for bouncing emoji, `False` for static |
| `AUTO_CLOSE_SECONDS` | `0` = stay until clicked, `>0` = auto-dismiss |

Click anywhere on the popup to dismiss it.

## Want a GIF instead of an emoji?

Tkinter can show animated GIFs but it's clunky. The cleanest path is to swap the `emoji_label` for an `Image` label using Pillow. Install Pillow (`pip3 install --user Pillow`) and ping me — I'll wire that variant up if you want it.

## Troubleshooting

- **Popup doesn't appear** → check `~/.claude/settings.json` syntax with `cat ~/.claude/settings.json | python3 -m json.tool`
- **No sound** → check the file exists: `ls /System/Library/Sounds/Glass.aiff`
- **Hook doesn't fire** → in Claude Code, press `Ctrl-O` to see the transcript / hook errors
- **Popup blocks Claude Code** → `tkinter.mainloop()` is blocking by design; the `timeout: 30` in the settings makes Claude Code move on after 30s
