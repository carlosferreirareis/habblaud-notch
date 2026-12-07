# Habblaud Notch

**English** · [Português](README.pt-BR.md)

A small always-on-top notch for Windows that keeps your **Claude, Codex and Gemini** plan usage on screen, without opening the [Habblaud](https://github.com/marmottajr/habblaud) office.

- Two rings per assistant: **inner = 5-hour session, outer = week**. No numbers on the rings; the color goes green → amber → red.
- Hover a ring and a card shows the details: percent used, and when it resets.
- It sits on a screen edge as a thin bar. **Click the bar to open it.** It folds back by itself after about 4 seconds (or use the small arrow).
- **Drag it** to any edge of any monitor. It snaps to the nearest edge and remembers where you left it.
- Never takes keyboard focus, so clicking it won't pull you out of your editor or terminal.

> Unofficial add-on. Not affiliated with Habblaud. It only reads what Habblaud already collects on your machine.

## Privacy

It reads **no credentials** and makes **no internet requests**. The only network traffic is to your own machine (`127.0.0.1`, the local Habblaud server). Read the code: it is four short scripts.

## Requirements

- Windows 10 or 11 (uses the built-in Windows PowerShell 5.1; nothing to install).
- Habblaud with its **Claude Code mod** installed (that is what records your Claude usage). Tested with Habblaud 0.11.0.
- For **Codex and Gemini**: the Habblaud server must be running. If it is not, the notch tries to start it (see below). Without it you still get Claude.

## Install

```powershell
git clone https://github.com/carlosferreirareis/habblaud-notch.git
cd habblaud-notch
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

This creates a Startup shortcut (it opens at sign-in, with no console window) and opens the notch now. To remove it: `powershell -ExecutionPolicy Bypass -File .\uninstall.ps1` (add `-RemoveSettings` to forget the saved position).

## Using it

| You want to… | Do this |
|---|---|
| Open it | Click the thin bar on the screen edge |
| See details | Hover a ring |
| Fold it | Click the small arrow, or just wait ~4 s |
| Move it | Drag it; drop near any edge of any monitor |
| Quit | Right-click → *Fechar o notch* |

## Settings (environment variables)

| Variable | Default | What it does |
|---|---|---|
| `HABBLAUD_PORT` | `4747` | Port of the local Habblaud server |
| `HABBLAUD_DIR` | `%USERPROFILE%\Tools\habblaud` | Where Habblaud is installed, so the notch can start its server |
| `NOTCH_NO_START` | unset | Set to `1` so the notch never starts the Habblaud server |
| `HABBLAUD_USAGE_DIR` | `%USERPROFILE%\.habblaud\usage` | Where the Claude mod writes usage files |

## Good to know

- Claude numbers only move while a Claude Code session is working, because that is when the mod records them. A value older than 30 minutes is shown dimmed as outdated; after a reset time passes it shows "renovou" (renewed), never a made-up 0%.
- **Codex** has numbers only while a Codex session is running. Until then its rings stay empty.
- **Gemini** percent is an **estimate**: Habblaud's own token count divided by its default limits.
- Windows only.

## License

MIT. See [LICENSE](LICENSE).
