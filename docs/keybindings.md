# Keybindings Reference

Full reference for all custom Hyprland keybindings.
Omarchy defaults are loaded first; these files override or extend them.

---

## Window Management

| Key | Action |
|-----|--------|
| `Super + H/J/K/L` | Move focus left/down/up/right |
| `Super + Shift + H/J/K/L` | Swap window left/down/up/right |
| `Super + Ctrl + H/J/K/L` | Resize window |
| `Super + B` | Toggle workspace layout |

## Workspaces

| Key | Action |
|-----|--------|
| `Super + 1–9, 0` | Switch to workspace 1–10 |
| `Super + Shift + 1–9, 0` | Move window to workspace 1–10 |

**Monitor assignment:**
- Workspaces 1–5 → HDMI-A-1
- Workspaces 6–10 → DP-1

## Applications

| Key | Action |
|-----|--------|
| `Super + Return` | Open terminal |
| `Super + Alt + Return` | Open terminal with tmux |
| `Super + Shift + Return` | Floating terminal (foot) |
| `Super + Shift + F` | Nautilus file manager |
| `Super + Shift + B` | Browser |
| `Super + Shift + N` | Editor (nvim) |
| `Super + Shift + M` | Spotify |
| `Super + Shift + O` | Obsidian |
| `Super + Shift + W` | Typora |
| `Super + Shift + /` | 1Password |
| `Super + Shift + D` | lazydocker |
| `Super + Shift + G` | Signal |

## Web Apps

| Key | Action |
|-----|--------|
| `Super + Shift + A` | ChatGPT |
| `Super + Alt + Shift + A` | Grok |
| `Super + Shift + C` | Color picker |
| `Super + Shift + E` | HEY Email |
| `Super + Shift + Y` | YouTube |
| `Super + Shift + X` | X (Twitter) |
| `Super + Shift + P` | Google Photos |

## System

| Key | Action |
|-----|--------|
| `Super + D` | App launcher (Walker) |
| `Super + Space` | Omarchy menu |
| `Super + Shift + S` | Screenshot |
| `Super + Shift + R` | Screen recording |
| `Super + Shift + T` | OCR (extract text from screenshot) |

## Display / Brightness

| Key | Action |
|-----|--------|
| `RCtrl + RShift + 1` | Brightness: 100% / 70% |
| `RCtrl + RShift + 2` | Brightness: 75% / 45% |
| `RCtrl + RShift + 3` | Brightness: 60% / 20% |
| `RCtrl + RShift + 4` | Brightness: 35% / 5% |
| `RCtrl + RShift + 5` | Brightness: 10% / 0% |
| `RCtrl + RShift + 6` | Brightness: 0% / 0% (all off) |
| `Super + F1` | Switch monitor input to DP-1 |
| `Super + F2` | Switch monitor input to HDMI-A-1 |
| `Super + F3` | Enable both monitors |
| `Super + F4` | Turn on display (DPMS on) |

---

## Neovim Keybindings

| Key | Mode | Action |
|-----|------|--------|
| `F5` | n/i/t | Run current file (C++/Python/Rust) |
| `jk` | insert | Escape (only after non-letter char) |
| `Ctrl+L` | insert | Jump past closing bracket/quote |
| `Ctrl+BS` | insert | Delete word |
| `<leader>k` | n/i/t | Toggle focus to terminal window |
| `<leader>tc` | normal | Smart close buffer |
| `<leader>1–9` | normal | Go to buffer by number |
| `<leader>r` | n/v | SnipRun current line/selection |
| `<leader>y` | n/v | Yank to system clipboard |
| `<leader>Y` | n | Yank line to system clipboard |
| `<leader>p` | v | Paste without overwriting register |
| `Alt+H/L` | normal | Previous / next buffer |
| `<C-d>/<C-u>` | normal | Scroll half-page (cursor centred) |

### Debugging (C/C++)

| Key | Action |
|-----|--------|
| `F6` | Toggle breakpoint + start debugger |
| `<leader>dt` | Toggle breakpoint |
| `<leader>dc` | Continue |
| `<leader>do` | Step over |
| `<leader>di` | Step into |
| `<leader>dO` | Step out |
| `<leader>dx` | Terminate session |
