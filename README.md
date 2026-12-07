# Habblaud Notch

**English** · [Português](README.pt-BR.md)

Your **Claude, Codex and Gemini** plan usage, always on screen, in a small notch on the edge of your monitor. For people who already use [Habblaud](https://github.com/marmottajr/habblaud).

![The notch open on the right edge, with the Claude card](docs/notch-open.png)

<sub>Illustrative values. Inner ring = 5-hour session, outer ring = week. Green, amber, red as it fills.</sub>

> Unofficial add-on, not affiliated with Habblaud. It only reads what Habblaud already collects on your own computer.

## Install (1 minute)

Open **PowerShell** (press the Windows key, type `PowerShell`, Enter) and paste:

```powershell
irm https://raw.githubusercontent.com/carlosferreirareis/habblaud-notch/main/get.ps1 | iex
```

That's it. A thin bar appears on the right edge of your screen, and it starts by itself every time you sign in to Windows, with no console window. **Run the same command again any time to update.**

You can read [get.ps1](get.ps1) first; it is short. It downloads this repository as a ZIP into `%LOCALAPPDATA%\HabblaudNotch` and runs [install.ps1](install.ps1).

<details>
<summary>Prefer to do it by hand?</summary>

Download the ZIP from the green **Code** button (or `git clone`), unzip it anywhere you want to keep it, then in PowerShell, inside that folder:

```powershell
powershell -ExecutionPolicy Bypass -File .\install.ps1
```

</details>

**To remove it:** `powershell -ExecutionPolicy Bypass -File "$env:LOCALAPPDATA\HabblaudNotch\uninstall.ps1"` (add `-RemoveSettings` to also forget its saved position).

## Before you install

You need three things, all about Habblaud:

1. **Windows 10 or 11.** Nothing else to install; it uses the PowerShell that comes with Windows.
2. **Habblaud with its Claude Code mod** (the mod is what records your Claude usage). In the Habblaud folder: `npm run mod:install`. Tested with Habblaud 0.11.0.
3. **For Codex and Gemini:** the Habblaud server running. If it is off, the notch tries to start it. Without it you still see Claude.

Quick check: if Habblaud's office already shows your usage, the notch will too.

### Don't have Habblaud yet? Install it first (5 minutes)

[Habblaud](https://github.com/marmottajr/habblaud) is created by marmottajr (MIT). Use [this fork](https://github.com/carlosferreirareis/habblaud) so everything matches this notch; the original README has the full guide. The short path on Windows, without Docker:

1. Install **[Claude Code](https://code.claude.com)** (version 2.1.287 or newer), **[Node.js](https://nodejs.org) 22.12 or newer** and **[Git](https://git-scm.com/download/win)**.
2. In PowerShell, in the `Tools` folder of your user (where the notch looks by default):

```powershell
mkdir $env:USERPROFILE\Tools -Force; cd $env:USERPROFILE\Tools
git clone https://github.com/carlosferreirareis/habblaud.git
cd habblaud
npm install
npm run mod:install
npm run build
npm start
```

3. Open **http://localhost:4747** to see Habblaud running, use Claude Code in any project, and **then** install the notch (command above).

If you installed Habblaud somewhere else, set `HABBLAUD_DIR` (see *Settings*). Habblaud officially supports Windows 10/11 (its README lists it). The notch was built and tested against Habblaud 0.11.0; newer Habblaud versions are not tested yet.

## Using it

| You want to… | Do this |
|---|---|
| Open it | Click the thin bar on the screen edge |
| See details | Hover a ring |
| Fold it | Click the small arrow, or wait ~4 seconds |
| Move it | Drag it; let go near any edge of any monitor |
| Quit | Right-click → *Fechar o notch* |

It snaps to the nearest edge of the monitor where you drop it, and remembers the spot. It never takes keyboard focus, so clicking it won't pull you out of your editor.

| Bottom edge | Top edge |
|---|---|
| ![Notch on the bottom edge, Gemini card](docs/notch-bottom.png) | ![Notch on the top edge, Codex card](docs/notch-top.png) |

## Troubleshooting

- **I see the rings but they are empty.** That assistant has no recent reading. Claude fills in while a Claude Code session is working; Codex while a Codex session is running. Nothing is made up: no data shows as empty.
- **Only Claude shows; Codex and Gemini are dim.** The Habblaud server is off. Start Habblaud, or check the card: it says "Habblaud desligado".
- **Claude is empty too.** The Habblaud Claude Code mod is not installed. Run `npm run mod:install` in the Habblaud folder.
- **Where is it?** Look for a very thin dark bar in the middle of the right edge. Click it.
- **It did not start with Windows.** Run the install command again.
- **A number looks old.** Values older than 30 minutes are dimmed. After a reset time passes the card says "renovou" (renewed) until the next reading.

## Settings (optional)

Environment variables, if your setup is not the default:

| Variable | Default | What it does |
|---|---|---|
| `HABBLAUD_PORT` | `4747` | Port of the local Habblaud server |
| `HABBLAUD_DIR` | `%USERPROFILE%\Tools\habblaud` | Where Habblaud is installed, so the notch can start its server |
| `NOTCH_NO_START` | unset | Set to `1` so the notch never starts the Habblaud server |
| `HABBLAUD_USAGE_DIR` | `%USERPROFILE%\.habblaud\usage` | Where the Claude mod writes usage files |

## Privacy

It reads **no credentials** and makes **no internet requests**. Its only network traffic is to your own machine (`127.0.0.1`, the local Habblaud server). The code is a handful of short PowerShell scripts you can read in a few minutes.

## Good to know

- **Gemini** percent is an **estimate**: Habblaud's own token count divided by its default limits. The card says so.
- Windows only.

## License

MIT. See [LICENSE](LICENSE).
