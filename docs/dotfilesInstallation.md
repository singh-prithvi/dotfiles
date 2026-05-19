# Dotfiles Installation — Post-Omarchy Quickstart

> **Prerequisites:** Omarchy is already installed and you're inside a live Hyprland session.  
> For a full guide (fresh Arch install → Omarchy → dotfiles), see [`docs/INSTALLATION.md`](docs/INSTALLATION.md).

---

## Step 1 — Clone the Repo

```bash
# SSH (recommended — switch to this after setting up keys)
git clone git@github.com:singh-prithvi/dotfiles.git ~/.dotfiles

# HTTPS (if SSH isn't set up yet)
git clone https://github.com/singh-prithvi/dotfiles.git ~/.dotfiles
```

---

## Step 2 — Run Bootstrap

```bash
~/.dotfiles/scripts/bootstrap.sh
```

That's the main command. It will:

1. Check that Omarchy is present at `~/.local/share/omarchy`
2. Install packages from `packages/pacman.txt`, `aur.txt`, `flatpak.txt`, `python.txt`
3. Create all config symlinks via `install.sh`
4. Run a health check via `system-check.sh`
5. Log everything to `~/.dotfiles/backups/bootstrap-<timestamp>.log`

If you only want symlinks (packages already installed):

```bash
~/.dotfiles/scripts/install.sh
```

---

## Step 3 — Machine-Specific Config (required)

```bash
cp ~/.dotfiles/shell/local.sh.template ~/.dotfiles/shell/local.sh
nvim ~/.dotfiles/shell/local.sh
```

Add anything specific to this machine — API keys, proxy settings, custom aliases.  
`local.sh` is gitignored and safe for secrets.

---

## Step 4 — Adjust for Your Hardware

### Monitors

Edit `~/.dotfiles/hypr/monitors.conf` to match your display setup:

```bash
hyprctl monitors   # see your port names (DP-1, HDMI-A-1, eDP-1, etc.)
nvim ~/.dotfiles/hypr/monitors.conf
```

Key things to update:
- Port names (e.g. `DP-1`, `eDP-1`, `HDMI-A-1`)
- Resolution and refresh rate
- `GDK_SCALE` (use `1` for 1080p/1440p, `2` for 4K/HiDPI)
- Workspace-to-monitor assignments at the bottom

**Single monitor example:**
```ini
env = GDK_SCALE,1
monitor = eDP-1, preferred, auto, 1
monitor = ,preferred,auto,auto   # always keep this fallback
```

### GPU

Edit `~/.dotfiles/hypr/envs.conf`:

- **NVIDIA** — keep the `NVD_BACKEND` and `__GLX_VENDOR_LIBRARY_NAME` lines as-is
- **AMD or Intel** — comment out or delete both env lines

```bash
nvim ~/.dotfiles/hypr/envs.conf
```

### DDC Brightness & Input Switching (optional)

The `SUPER+F1/F2/F3` and `RCtrl+RShift+1–6` bindings use `ddcutil` to control
monitors over DDC/CI. To enable:

```bash
# Load the i2c kernel module
sudo modprobe i2c-dev

# Make it load on every boot
echo "i2c-dev" | sudo tee /etc/modules-load.d/i2c.conf

# Find your monitor's VCP values (look for code 60 = Input Source)
ddcutil detect
ddcutil capabilities --display 1

# Edit the three DDC scripts to match your VCP values
nvim ~/.dotfiles/scripts/ddc-dp1.sh
nvim ~/.dotfiles/scripts/ddc-hdmi.sh
nvim ~/.dotfiles/scripts/ddc-both.sh
```

---

## Step 5 — First Neovim Launch

```bash
nvim
```

On first launch, Neovim will:
1. Auto-clone `lazy.nvim`
2. Install all plugins (~1–2 min)
3. Mason will install LSP servers: `clangd`, `pyright`, `rust-analyzer`, `codelldb`

If Mason doesn't auto-install, run inside nvim:
```
:MasonInstall clangd pyright rust-analyzer codelldb
```

---

## Step 6 — Verify Everything

```bash
system-check.sh
```

All symlinks should be green. Common issues:

| Symptom | Fix |
|---------|-----|
| Hyprland won't start | Check GPU drivers; verify `envs.conf` matches your GPU |
| Wrong monitor layout | Run `hyprctl monitors`, update `monitors.conf` |
| Neovim LSP not working | Run `:LspInfo` and `:Mason` inside nvim |
| ddcutil can't see monitors | `sudo modprobe i2c-dev` and retry |
| AUR packages failed | Ensure `yay` or `paru` is installed |

---

## Ongoing Commands

```bash
dotpush.sh "my change"   # commit + push dotfiles
update.sh                # pull latest + re-apply symlinks
update.sh --packages     # also update all system packages
system-check.sh          # health check
dotsync.sh               # read-only symlink status
backup.sh                # rsync backup to ~/backup/
temp-clean.sh            # clear stale cache/temp files
```

---

## SSH Key Setup (if not done)

```bash
ssh-keygen -t ed25519 -C "your@email.com"
cat ~/.ssh/id_ed25519.pub   # add this to GitHub → Settings → SSH Keys

# Test
ssh -T git@github.com

# Switch remote from HTTPS to SSH
cd ~/.dotfiles
git remote set-url origin git@github.com:singh-prithvi/dotfiles.git
```
