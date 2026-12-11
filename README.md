# 🎲🎲 gnubg-neon ╰•̀ω•́╯
> **⚡ RAW INTERFACE // postsonde·**<br>
> **Communication is just noise until you decode the signal.**
<br><br>
> **The First Interactive 256-Color Neon Theme, Custom Checker & Smart-Move TUI Suite for GNU Backgammon (`gnubg -t`).**

![Bash](https://img.shields.io/badge/Bash-000000?logo=gnubash&logoColor=50FA7B)
![Shell](https://img.shields.io/badge/Shell-50FA7B)
![TUI](https://img.shields.io/badge/TUI-000000?logo=gnubash&logoColor=BD93F9)
![Farbpalette](https://img.shields.io/badge/🎨-256_Colors-FF79C6?style=flat&labelColor=282A36) ●  ![Lila](https://img.shields.io/badge/%20-%20-BD93F9) ○ ![Grün](https://img.shields.io/badge/%20-%20-50FA7B) ★ ![Pink](https://img.shields.io/badge/%20-%20-FF79C6) □ ![Gelb](https://img.shields.io/badge/%20-%20-F1FA8C) ◆ ![Blau](https://img.shields.io/badge/%20-%20-8BE9FD) ☆

![Game Demo](gnubg-neon-game.gif)

![Menu Demo](gnubg-neon-suite.gif)


By default, GNU Backgammon's terminal mode (`gnubg -t`) outputs flat, monochrome ASCII text (`X` and `O`) where dense `hint` evaluations, win probabilities, and board lines blur together—and `gnubg` reports its own moves from its opposite board perspective without showing the dice it rolled. Worse yet, standard line-buffered Linux colorizers (`grc`, `sed`, `awk`) freeze on `gnubg`'s interactive prompt.

**`gnubg-neon`** wraps `gnubg -t` in a zero-latency Python `pty` streaming engine with precompiled regexes—transforming the CLI into a crisp 256-color arena with **custom Unicode checkers**, **10 high-contrast themes**, **human-perspective opponent move & dice translation**, and **equity-graded tutor hints**, while keeping `.sgf` saves, sound effects, databases, and tab-completion 100% intact.

---

## ✨ What Makes It Unique

* **Zero-Latency Precompiled `pty` Engine:** Streams `gnubg -t` inside a native pseudo-terminal without line buffering—preserving smooth sound playback, full Readline history, and `.sgf` / database support.
* **Opponent Dice & Human-Perspective Move Translation:**
  * Automatically calculates and displays `gnubg`'s rolled dice (including doubles like `12/22(2)` → `[Wurf 55]`).
  * Mirrors `gnubg`'s move coordinates (`25 - point`) to match **your** board numbering, coloring split moves in two distinct tones so you can trace every checker at a glance.
  * Color-codes the opening roll-off cleanly by player color (`gnubg` vs. `user`).
* **Custom Unicode Checker Styles (6 Sets):** Replaces plain `X` and `O` characters on the board and legend with single-column Unicode pieces (`●`, `○`, `◆`, `■`, `□`, `★`, `☆`) without shifting a single border line.
* **10 High-Contrast 256-Color Palettes:** Hand-tuned palettes from *Cyberpunk Neon* and *Turkuaz* (plus *Turkuaz Inverted* to swap player colors) to *Emerald & Gold*, *Crimson & Ice*, and *Ultraviolet*.
* **Smart `hint` & Tutor Equity Grading:**
  * Highlights the top engine move (`1.`) in bright prompt green.
  * Splits win/gammon/backgammon probability columns into soft pastel tones matching each player's checker color.
  * Color-codes equity losses in parentheses by severity (`Neutral` vs. `Doubtful >= 0.08` vs. `Blunder >= 0.16`).
* **Aligned & Numbered `list game` History:** Formats `list game` into clean, numbered columns with `gnubg`'s moves mirrored to your board view.
* **Interactive Dual Live-Preview TUI:** Preview themes and checker styles on a live ASCII Backgammon board (`↑` / `↓` or `j` / `k`) before applying.
* **Bilingual & Self-Contained:** Supports **English** and **German** `gnubg` outputs in a single self-contained Bash installer (`nala`/`apt` checks, `.bak` snapshots, `--theme`, `--pieces`, `--list`, `--status`, `--backup`, `--uninstall`).

---

## 🚀 Quick Install

Run directly via `bash` (Debian / MX Linux / Ubuntu):

```bash
bash <(curl -fsSL https://raw.githubusercontent.com/postsonde/gnubg-neon/main/gnubg-neon.sh)
```

Or clone and run locally:

```bash
git clone https://github.com/postsonde/gnubg-neon.git
cd gnubg-neon
chmod +x gnubg-neon.sh
./gnubg-neon.sh
```

---

## 🎨 Built-in Neon Themes (10)

| # | Theme ID | Display Name | Player X vs. Player O |
| :--- | :--- | :--- | :--- |
| **01** | `cyberpunk` | Cyberpunk Neon | Neon Pink (`X`) & Electric Cyan (`O`) |
| **02** | `turkuaz` | Turkuaz | Electric Turquoise (`X`) & Neon Orange (`O`) |
| **03** | `turkuaz-inv` | Turkuaz Inverted | Neon Orange (`X`) & Electric Turquoise (`O`) |
| **04** | `dracula` | Dracula | Dracula Pink (`X`) & Vivid Cyan (`O`) |
| **05** | `gruvbox` | Gruvbox Neon | Copper Orange (`X`) & Electric Lime (`O`) |
| **06** | `synthwave-84` | Synthwave '84 | 80s Magenta (`X`) & Sunset Gold (`O`) |
| **07** | `emerald-gold` | Emerald & Gold | Toxic Emerald (`X`) & Radiant Gold (`O`) |
| **08** | `crimson-ice` | Crimson & Ice | Neon Crimson (`X`) & Glacier Cyan (`O`) |
| **09** | `ultraviolet` | Ultraviolet | Electric Violet (`X`) & Acid Lime (`O`) |
| **10** | `solarized-teal` | Solarized Ocean | Ocean Teal (`X`) & Warm Amber (`O`) |

---

## ⚪ Checker Styles (6)

| Style ID | Display Name | Symbols (`X` vs. `O`) | Description |
| :--- | :--- | :---: | :--- |
| `dual-discs` | **Dual Discs** | `●` vs. `●` | Solid round checkers separated by neon color |
| `discs` | **Discs & Rings** | `●` vs. `○` | Classic filled disc vs. hollow ring |
| `classic` | **Classic ASCII** | `X` vs. `O` | Original GNU Backgammon ASCII letters |
| `diamonds` | **Dual Diamonds** | `◆` vs. `◆` | Solid neon diamond pieces |
| `squares` | **Neon Squares** | `■` vs. `□` | Filled square vs. hollow square |
| `stars` | **Cyber Stars** | `★` vs. `☆` | Solid star vs. hollow star |

---

## 🎮 Usage & CLI Options

Launch colored GNU Backgammon in your terminal:

```bash
gnubg-neon        # Start GNU Backgammon CLI with active theme & checkers
gnubg-t           # Optional short alias (if enabled during setup)
```

### 🌐 Language Support
* **Board, Checkers & Probability Tables:** Work universally in any system locale.
* **Text & Move Parser:** Natively supports **English** and **German** `gnubg` outputs (including opponent dice calculation, mirrored coordinates, `hint` labels, and blunder alerts).
* **Other System Locales:** If your system uses another language (e.g., French, Spanish, Italian) and you want full text/move highlighting, launch with:
  ```bash
  LANG=C gnubg-neon
  ```

  
Customize or manage your installation anytime via `gnubg-neon.sh`:

```bash
./gnubg-neon.sh              # Full interactive setup (Theme + Checker selector)
./gnubg-neon.sh --theme      # Switch board theme with live preview
./gnubg-neon.sh --pieces     # Switch checker style with live preview
./gnubg-neon.sh --list       # List all 10 themes & 6 checker styles
./gnubg-neon.sh --status     # Check dependencies, binary & active settings
./gnubg-neon.sh --backup     # Create timestamped backup of configs & binary
./gnubg-neon.sh --uninstall  # Cleanly remove binary, config & ~/.bashrc hook
```

---

## 📄 License

* [![License: GPL v3](https://img.shields.io/badge/License-GPLv3-blue.svg)](LICENSE)  **🄯** ![All Lights Returned](https://img.shields.io/badge/All%20Lights%20Returned-D4AF37) **©** [postsonde](https://postsonde.github.io)·

---

<p align="center"><code>Status: Active | postsonde.github.io | License: GNU GPLv3 | Simulated Gemini/Web Hybrid</code></p>
