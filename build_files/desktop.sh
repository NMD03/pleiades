#!/usr/bin/bash
set -ouex pipefail

DESKTOP_PACKAGES=(
    sway 
    sway-systemd # starts graphical-session.target, required by xdg-desktop-portal
    wl-mirror # screen mirroring, see pleiades-mirror
    pavucontrol # audio devices/volumes per app ($mod+Shift+a)
    wdisplays # arrange screens with the mouse ($mod+Shift+d)
    swaybg 
    gtklock # lock screen, styled in /etc/xdg/gtklock/style.css
    swayidle 
    alacritty 
    i3status 
    kanshi 
    dunst 
    grim 
    slurp 
    wl-clipboard 
    brightnessctl 
    pamixer 
    playerctl 
    xdg-desktop-portal 
    xdg-desktop-portal-wlr 
    polkit 
    greetd 
    tuigreet 
    NetworkManager 
    NetworkManager-wifi 
    NetworkManager-tui 
    pipewire 
    pipewire-pulseaudio 
    wireplumber 
    fontconfig 
    libxkbcommon
    zsh
    zsh-autosuggestions
    bluez
    bluez-tools
    cargo 
    rust 
    rust-analyzer 
    clippy
    rustfmt
    rust-src
    rust-doc
    rust-gdb
    gcc 
    gcc-c++ 
    make 
    pkgconf-pkg-config 
    wayland-devel 
    fontconfig-devel 
    libxkbcommon-devel 
    dbus-devel
    java-devel
)

dnf5 install --setopt=install_weak_deps=False -y "${DESKTOP_PACKAGES[@]}"

RUST_PACKAGES=(
    kickoff
    bluetui
)

export CARGO_HOME=/var/cache/cargo
mkdir -p "$CARGO_HOME"

for crate in "${RUST_PACKAGES[@]}"; do
    cargo install "$crate" --locked --root /usr
done

# Install Ubuntu Nerd Fonts
dnf5 install -y curl xz

mkdir -p /usr/share/fonts/nerd-fonts/UbuntuMono

curl -L \
  https://github.com/ryanoasis/nerd-fonts/releases/latest/download/UbuntuMono.tar.xz \
  -o /tmp/UbuntuMono.tar.xz

tar -xf /tmp/UbuntuMono.tar.xz \
  -C /usr/share/fonts/nerd-fonts/UbuntuMono

fc-cache -fv

# --- enable services ---
systemctl enable greetd.service
systemctl enable NetworkManager.service
systemctl enable bluetooth.service

dnf5 clean all
