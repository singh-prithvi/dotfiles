# Installation Guide — New Laptop Setup

Step-by-step instructions to go from a fresh machine to a fully working
Omarchy + personal dotfiles environment.

---

## Prerequisites

- Arch Linux (fresh install — see [Arch Installation Guide](https://wiki.archlinux.org/title/Installation_guide))
- Internet connection
- UEFI boot (recommended); BIOS works too

---

## Part 1 — Fresh Arch Install (if starting from scratch)

> Skip to Part 2 if Arch is already installed.

### 1.1 Boot the Arch ISO

1. Download the Arch ISO from [archlinux.org](https://archlinux.org/download/)
2. Flash to USB: `dd if=archlinux.iso of=/dev/sdX bs=4M status=progress`
3. Boot from USB, select "Arch Linux install medium"

### 1.2 Partition + Format

```bash
# Check your disk name
lsblk

# Partition (example for NVMe — adjust for your disk)
cfdisk /dev/nvme0n1
# Create: EFI partition (512MB, type EFI System)
#         Root partition (remaining, type Linux filesystem)

# Format
mkfs.fat -F32 /dev/nvme0n1p1   # EFI
mkfs.ext4 /dev/nvme0n1p2       # Root (or btrfs if you prefer)

# Mount
mount /dev/nvme0n1p2 /mnt
mount --mkdir /dev/nvme0n1p1 /mnt/boot
```

### 1.3 Install Base System

```bash
pacstrap -K /mnt base linux linux-firmware base-devel
genfstab -U /mnt >> /mnt/etc/fstab
arch-chroot /mnt
```

### 1.4 Configure System

```bash
# Timezone
ln -sf /usr/share/zoneinfo/Asia/Kolkata /etc/localtime
hwclock --systohc

# Locale
echo "en_US.UTF-8 UTF-8" >> /etc/locale.gen
locale-gen
echo "LANG=en_US.UTF-8" > /etc/locale.conf

# Hostname
echo "your-hostname" > /etc/hostname

# Root password
passwd

# Create user
useradd -m -G wheel -s /bin/bash prithvi
passwd prithvi

# Enable sudo for wheel group
EDITOR=nano visudo
# Uncomment: %wheel ALL=(ALL:ALL) ALL

# Install bootloader
pacman -S grub efibootmgr
grub-install --target=x86_64-efi --efi-directory=/boot --bootloader-id=GRUB
grub-mkconfig -o /boot/grub/grub.cfg

# Enable essential services
pacman -S networkmanager git
systemctl enable NetworkManager

exit
umount -R /mnt
reboot
```

---

## Part 2 — Install Omarchy

Omarchy provides the base Hyprland environment that this dotfiles repo builds on top of.

```bash
# After rebooting and logging in as your user:
sudo pacman -S git curl

# Install Omarchy (follow the prompt — it installs Hyprland, Waybar, etc.)
curl -s https://omarchy.org/install | bash
```

> After Omarchy installs, **log out and back in** to start the Hyprland session.

---

## Part 3 — Install Dotfiles

### 3.1 Clone the Repo

```bash
git clone git@github.com:singh-prithvi/dotfiles.git ~/.dotfiles

# If SSH isn't set up yet, use HTTPS then switch later:
git clone https://github.com/singh-prithvi/dotfiles.git ~/.dotfiles
```

### 3.2 Set Up SSH Key (if not done)

```bash
ssh-keygen -t ed25519 -C "your@email.com"
cat ~/.ssh/id_ed25519.pub  # Copy this and add to GitHub → Settings → SSH Keys

# Test connection
ssh -T git@github.com

# Switch remote to SSH
cd ~/.dotfiles
git remote set-url origin git@github.com:singh-prithvi/dotfiles.git
```

### 3.3 Run Bootstrap

```bash
~/.dotfiles/scripts/bootstrap.sh
```

`bootstrap.sh` does in order:
1. Checks that Omarchy is installed
2. Installs packages from `packages/pacman.txt`, `aur.txt`, `flatpak.txt`, `python.txt`
3. Creates all config symlinks via `install.sh`
4. Runs a health check via `system-check.sh`

The full output is logged to `~/.dotfiles/backups/bootstrap-<timestamp>.log`.

---

## Part 4 — Post-Install Setup

### 4.1 Machine-Specific Config

```bash
cp ~/.dotfiles/shell/local.sh.template ~/.dotfiles/shell/local.sh
nvim ~/.dotfiles/shell/local.sh
```

Edit `local.sh` to set anything machine-specific:

```bash
# Example entries in local.sh:
export MACHINE="laptop"                  # useful for conditional logic
export ANTHROPIC_API_KEY="sk-..."        # private API keys (never commit)
alias vpn="sudo openconnect vpn.work.com"
```

`local.sh` is gitignored — safe for secrets and host-specific overrides.

### 4.2 Monitor Configuration

Edit `~/.dotfiles/hypr/monitors.conf` to match your display hardware:

```bash
# List your monitors and their capabilities:
hyprctl monitors
```

Key things to update:
- Port names (e.g. `DP-1`, `eDP-1`, `HDMI-A-1`)
- Resolution and refresh rate
- `GDK_SCALE` (1 for 1080p, 2 for HiDPI/4K, 1.5–1.75 for in-between)
- Workspace assignments at the bottom of `monitors.conf`

**Laptop-only (single monitor):**
```ini
# monitors.conf — single display example
env = GDK_SCALE,1
monitor = eDP-1, preferred, auto, 1
monitor = ,preferred,auto,auto   # keep this fallback line
```

**Remove workspace assignments** for HDMI-A-1/DP-1 if you only have one screen.

### 4.3 GPU Environment Variables

Edit `~/.dotfiles/hypr/envs.conf`:

- **NVIDIA GPU:** keep the existing `NVD_BACKEND` and `__GLX_VENDOR_LIBRARY_NAME` lines
- **AMD or Intel GPU:** comment out or remove both lines entirely

```bash
nvim ~/.dotfiles/hypr/envs.conf
```

### 4.4 DDC Monitor Control (brightness/input switching)

The display bindings in `hypr/bindings/60_display.conf` use `ddcutil` to
control monitor brightness and switch inputs over DDC/CI.

```bash
# Load the i2c kernel module (required for ddcutil)
sudo modprobe i2c-dev

# Make it permanent
echo "i2c-dev" | sudo tee /etc/modules-load.d/i2c.conf

# Verify ddcutil can see your monitors
ddcutil detect

# Check VCP codes for your monitor (look for code 60 = Input Source)
ddcutil capabilities --display 1
```

Then edit the three DDC scripts to match your monitor's VCP values:

```bash
nvim ~/.dotfiles/scripts/ddc-dp1.sh
nvim ~/.dotfiles/scripts/ddc-hdmi.sh
nvim ~/.dotfiles/scripts/ddc-both.sh
```

### 4.5 Neovim First Launch

On first launch, Neovim will:
1. Auto-download `lazy.nvim`
2. Install all plugins (takes ~1–2 minutes)
3. Mason will install LSP servers: `clangd`, `pyright`, `rust-analyzer`, `codelldb`

```bash
nvim  # wait for plugins to install, then :q
```

If Mason doesn't auto-install, run `:MasonInstall clangd pyright rust-analyzer codelldb` manually.

### 4.6 ActivityWatch

ActivityWatch auto-starts via `hypr/autostart.conf` (`exec-once = awatcher`).

To restore category rules from this repo:

1. Open ActivityWatch web UI: http://localhost:5600
2. Go to **Settings → Categories**
3. Import `~/.dotfiles/ActivityWatch/aw-category-export.json`

---

## Part 5 — Verify Everything

```bash
system-check.sh
```

Expected output: all symlinks green, core tools present, shell syntax OK.

To check individual things:
```bash
dotsync.sh       # Show symlink status
hyprctl monitors # Confirm monitor detection
nvim --version   # Confirm neovim version
```

---

## Ongoing Maintenance

```bash
# Pull latest dotfiles + re-apply symlinks
update.sh

# Push local changes to GitHub
dotpush.sh "describe your change"

# Also update all system packages
update.sh --packages

# Backup documents + dotfiles
backup.sh

# Clean stale cache/temp files
temp-clean.sh
```

---

## Common Issues

### Hyprland doesn't start / black screen
- Check `~/.local/share/hyprland/hyprland.log` for errors
- Make sure GPU drivers are installed (AMD: `mesa`, NVIDIA: `nvidia nvidia-utils`)
- Verify `envs.conf` matches your GPU

### Monitors not detected
- Run `hyprctl monitors` inside a session to see port names
- Update `monitors.conf` with the correct port names

### Neovim LSP not working
- Run `:LspInfo` inside nvim to check LSP status
- Run `:Mason` to verify servers are installed
- Ensure `clang`/`gcc` is installed for clangd to work

### ddcutil not detecting monitors
- Run `sudo modprobe i2c-dev` and retry
- Some monitors/GPUs don't support DDC over HDMI — check your monitor's manual

### AUR packages fail
- Make sure `yay` or `paru` is installed: `pacman -S yay` (if in AUR) or build from source
- Omarchy installs an AUR helper — check which one with `which yay paru`

---

## Notes

- The `~/.dotfiles/shell/local.sh` file is gitignored — safe for secrets
- SSH keys stay in `~/.ssh/` — never commit them
- Backups go to `~/backup/` (see `backup.sh`) — also gitignored
- The `backups/` folder in this repo only stores install logs, not file backups
