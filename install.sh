#!/bin/sh

set -eu

if [ "$(id -u)" -eq 0 ]; then
    echo "Do not run this script as root." >&2
    exit 1
fi

log="$HOME/install.log"
temp=
exec 3>&1 >"$log" 2>&1

step() { printf '==> %s\n' "$*" >&3; }

cleanup() {
    status=$?
    [ -z "$temp" ] || rm -rf "$temp"
    [ "$status" -eq 0 ] || echo "Failed. See $log" >&3
}
trap cleanup EXIT

dot=https://github.com/rnicro/dot/raw/refs/heads/main/HOME
repo=https://github.com/rnicro/repo/releases/download/0.0.0

step "Installing base packages"
sudo xbps-install -Sy void-repo-nonfree
sudo xbps-install -Sy aria2 bluez dbus elogind gnupg grim intel-media-driver intel-ucode libspa-bluetooth linux-firmware-intel mesa-dri mesa-vulkan-intel mpv noto-fonts-ttf \
    pipewire polkit slurp tlp vim vulkan-loader yazi yt-dlp zramen

step "Configuring zram"
sudo tee /etc/sv/zramen/conf <<'EOF'
export ZRAM_COMP_ALGORITHM=lz4
export ZRAM_SIZE=13
export ZRAM_PRIORITY=100
EOF

sudo mkdir -p /etc/sysctl.d
sudo tee /etc/sysctl.d/99-zram.conf <<'EOF'
vm.swappiness=100
vm.page-cluster=0
EOF

step "Enabling selected services"
for service in dbus elogind tlp zramen; do
    sudo ln -sfn "/etc/sv/$service" "/var/service/$service"
done

sudo usermod -aG bluetooth "$USER"

step "Removing unused getty services"
for service in agetty-tty3 agetty-tty4 agetty-tty5 agetty-tty6; do
    sudo rm -f "/var/service/$service"
done

download() {
    aria2c -x4 --allow-overwrite=true --auto-file-renaming=false --dir="$2" "$1"
}

cd "$HOME"

step "Creating user directories"
mkdir -p .config/foot .config/fuzzel .config/gtk-3.0 .config/labwc .config/mpv .config/yambar .local/share/themes/Redtree/labwc Downloads Pictures/Wallpapers

step "Downloading configuration files and dotfiles"
download "$dot/.bash_profile" .
download "$dot/.bashrc" .
download "$dot/.config/foot/foot.ini" .config/foot
download "$dot/.config/fuzzel/fuzzel.ini" .config/fuzzel
download "$dot/.config/gtk-3.0/settings.ini" .config/gtk-3.0
download "$dot/.config/labwc/autostart" .config/labwc
download "$dot/.config/labwc/menu.xml" .config/labwc
download "$dot/.config/labwc/rc.xml" .config/labwc
download "$dot/.config/mpv/mpv.conf" .config/mpv
download "$dot/.config/yambar/bt-status.sh" .config/yambar
download "$dot/.config/yambar/config.yml" .config/yambar
download "$dot/.config/yambar/power-menu.sh" .config/yambar
download "$dot/.local/share/themes/Redtree/labwc/themerc" .local/share/themes/Redtree/labwc
download "$dot/Pictures/Wallpapers/redtree.png" Pictures/Wallpapers
download "$dot/aftermath" .
download "$dot/bookmarks.html.gpg" .

# mkdir .config/pipewire/pipewire.conf.d

# sed -i 's/exec labwc/exec dbus-run-session labwc/' .bash_profile

# ln -sfn /usr/share/examples/wireplumber/10-wireplumber.conf \
#     .config/pipewire/pipewire.conf.d/10-wireplumber.conf
# ln -sfn /usr/share/examples/pipewire/20-pipewire-pulse.conf \
#     .config/pipewire/pipewire.conf.d/20-pipewire-pulse.conf

# if grep -q '^#pipewire ' .config/labwc/autostart; then
#     sed -i 's/^#pipewire.*/pipewire \&/' .config/labwc/autostart
# elif ! grep -qxF 'pipewire &' .config/labwc/autostart; then
#     printf '\npipewire &\n' >> .config/labwc/autostart
# fi

rm -f .bash_logout .inputrc
chmod +x .config/yambar/*.sh

step "Downloading optional software"
temp=$(mktemp -d .rnicro-xbps.XXXXXX)

download "$repo/aria2-1.37.0_1.x86_64-musl.xbps" "$temp"
download "$repo/brightnessctl-0.5.1_1.x86_64-musl.xbps" "$temp"
download "$repo/foot-1.28.0_1.x86_64-musl.xbps" "$temp"
download "$repo/foot-terminfo-1.28.0_1.x86_64-musl.xbps" "$temp"
download "$repo/fuzzel-1.15.1_1.x86_64-musl.xbps" "$temp"
download "$repo/labwc-0.20.3_1.x86_64-musl.xbps" "$temp"
download "$repo/librewolf-162.0.1_1.x86_64-musl.xbps" "$temp"
download "$repo/linux7.3-7.3.10_1.x86_64-musl.xbps" "$temp"
download "$repo/linux7.3-headers-7.3.10_1.x86_64-musl.xbps" "$temp"
download "$repo/shoin-0.2.7_1.x86_64-musl.xbps" "$temp"
download "$repo/wawa-0.1.0_1.x86_64-musl.xbps" "$temp"
download "$repo/wlock-1.0.20250929_1.x86_64-musl.xbps" "$temp"
download "$repo/wlroots0.20-0.20.3_1.x86_64-musl.xbps" "$temp"
download "$repo/wlsunset-0.4.0_1.x86_64-musl.xbps" "$temp"
download "$repo/yambar-1.11.0_1.x86_64-musl.xbps" "$temp"

xbps-rindex -a "$temp"/*.xbps

sudo xbps-install -R "$temp" -yf aria2-1.37.0_1 brightnessctl-0.5.1_1 foot-1.28.0_1 foot-terminfo-1.28.0_1 fuzzel-1.15.1_1 labwc-0.20.3_1 librewolf-162.0.1_1 linux7.3-7.3.10_1 \
    linux7.3-headers-7.3.10_1 shoin-0.2.7_1 wawa-0.1.0_1 wlock-1.0.20250929_1 wlroots0.20-0.20.3_1 wlsunset-0.4.0_1 yambar-1.11.0_1

step "Holding custom packages"
for package in aria2 brightnessctl foot foot-terminfo fuzzel labwc linux6.18 linux7.3 linux7.3-headers wlroots0.20 wlsunset yambar; do
    sudo xbps-pkgdb -m hold "$package"
done

step "Setup complete. Review ~/aftermath for remaining tasks."
