#!/usr/bin/bash
# Turns the minimal quay.io/fedora/fedora-bootc into a workstation base:
# hardware, codecs, fonts, Flatpak, updates. The desktop itself is in desktop.sh.
set -ouex pipefail

# Writable /opt and /usr/local (kept in /var), as on Fedora Atomic desktops.
# fedora-bootc has real, read-only directories; both must be empty here.
test -z "$(find /opt /usr/local ! -type d)"
rm -rf /opt /usr/local
ln -s var/opt /opt
ln -s ../var/usrlocal /usr/local

dnf5 install -y dnf5-plugins

# Full codecs and hardware video acceleration; preferred over Fedora's packages
dnf5 config-manager addrepo --from-repofile=https://negativo17.org/repos/fedora-multimedia.repo
dnf5 config-manager setopt fedora-multimedia.enabled=1 fedora-multimedia.priority=90

BASE_PACKAGES=(
    # groups: firmware, graphics, network, printing, fonts, sound, VM guest tools
    @hardware-support
    @base-graphical # Mesa, graphical boot screen
    @networkmanager-submodules
    @printing
    @fonts
    @multimedia
    @guest-desktop-agents
    # hardware
    kernel-modules-extra
    alsa-firmware
    alsa-sof-firmware
    intel-lpmd
    thermald
    intel-vaapi-driver
    intel-mediasdk # Quick Sync video encoding, older Intel GPUs
    intel-vpl-gpu-rt # the same for newer ones
    libva-utils
    libcamera-gstreamer
    libcamera-tools
    libcamera-ipa
    pipewire-plugin-libcamera
    rtkit # realtime priority for PipeWire
    upower
    smartmontools
    cups-filters-driverless # driverless printing
    ipp-usb
    avahi-tools
    sane-airscan # scanners
    sane-backends-drivers-scanners
    usbmuxd # iPhone/iPad
    libimobiledevice-utils
    NetworkManager-ppp
    NetworkManager-config-connectivity-fedora # detects Wi-Fi login pages
    mobile-broadband-provider-info
    solaar-udev
    openrgb-udev-rules
    zram-generator-defaults # compressed swap in RAM
    systemd-oomd-defaults
    uresourced
    # security
    firewalld
    audit
    opensc
    gnupg2-scdaemon
    pam_yubico
    pamu2fcfg
    yubikey-manager
    # desktop
    firefox
    firefox-langpacks
    ffmpeg
    ffmpeg-libs
    pipewire-libs-extra
    flatpak-spawn
    xdg-desktop-portal-gtk # file dialogs for Flatpak apps
    xdg-utils # xdg-open: links and files from apps
    desktop-file-utils
    mailcap
    pulseaudio-utils # pactl
    xhost
    xorg-x11-xauth
    liberation-fonts
    google-noto-sans-cjk-fonts
    hunspell-en
    fedora-release-ostree-desktop # polkit rules: update without a password prompt
    glibc-all-langpacks
    langpacks-en
    # tools
    distrobox
    systemd-container # machinectl, systemd-nspawn
    just
    git
    buildah
    bc # used by /etc/tmux.conf
    btrfs-progs
    compsize
    cifs-utils
    samba-client
    fuse
    lshw
    man-db
    man-pages
    mtr
    nvtop
    pciutils
    tcpdump
    time
    traceroute
    tree
    usbutils
    vim-enhanced
    whois
    wireguard-tools
    zip
)
dnf5 install --setopt=install_weak_deps=False -y flatpak "${BASE_PACKAGES[@]}"

# Universal Blue helpers: `ujust`, daily staged updates, Flatpak updates
dnf5 -y copr enable ublue-os/packages
dnf5 install --setopt=install_weak_deps=False -y ublue-os-just ublue-os-update-services
dnf5 -y copr disable ublue-os/packages
cp /usr/share/ublue-os/update-services/etc/rpm-ostreed.conf /etc/rpm-ostreed.conf

# cosign: not packaged in Fedora
COSIGN_URL=https://github.com/sigstore/cosign/releases/latest/download
(
    cd /tmp
    curl --retry 3 -fsSLO "$COSIGN_URL/cosign-linux-amd64"
    curl --retry 3 -fsSL "$COSIGN_URL/cosign_checksums.txt" | grep ' cosign-linux-amd64$' | sha256sum -c -
    install -m 0755 cosign-linux-amd64 /usr/bin/cosign
)

# Flathub instead of Fedora's Flatpak remotes
mkdir -p /etc/flatpak/remotes.d
curl --retry 3 -fsSLo /etc/flatpak/remotes.d/flathub.flatpakrepo https://dl.flathub.org/repo/flathub.flatpakrepo
systemctl disable flatpak-add-fedora-repos.service

# --- services ---
# fedora-bootc's own timer installs updates and REBOOTS on its own; updates are
# staged by rpm-ostreed-automatic instead and wait for the next reboot.
systemctl disable bootc-fetch-apply-updates.timer
systemctl mask bootc-fetch-apply-updates.timer
systemctl disable sshd.service # enabled by default in fedora-bootc
systemctl enable rpm-ostreed-automatic.timer flatpak-system-update.timer
systemctl --global enable flatpak-user-update.timer
systemctl enable firewalld.service
systemctl disable kmsconvt@tty1.service # tty1 is for greetd

# --- initramfs: add the graphical boot screen (disk password prompt) ---
KERNEL=$(basename /usr/lib/modules/*)
mkdir -p /var/roothome # target of the /root link, copied into the initramfs
DRACUT_NO_XATTR=1 dracut --force --no-hostonly --reproducible \
    --kver "$KERNEL" "/usr/lib/modules/$KERNEL/initramfs.img"
