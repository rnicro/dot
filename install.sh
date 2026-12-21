#!/bin/sh

set -eu

if [ "$(id -u)" -eq 0 ]; then
    echo "Do not run this script as root." >&2
    exit 1
fi

dot=https://github.com/rnicro/dot/raw/refs/heads/main/HOME
repo=https://github.com/rnicro/repo/releases/download/0.0.0

echo "Installing base packages"
sudo xbps-install -Sy void-repo-nonfree
sudo xbps-install -y aria2 bluez dbus elogind gnupg grim intel-media-driver intel-ucode libspa-bluetooth linux-firmware-intel mesa-dri mesa-vulkan-intel mpv noto-fonts-ttf \
    pipewire polkit slurp swaylock tlp vim vulkan-loader yazi yt-dlp

echo "Enabling selected services"
for service in dbus elogind tlp; do
    sudo ln -sfn "/etc/sv/$service" "/var/service/$service"
done

sudo usermod -aG bluetooth "$USER"

echo "Removing unused getty services"
for service in agetty-tty3 agetty-tty4 agetty-tty5 agetty-tty6; do
    sudo rm -f "/var/service/$service"
done

echo "Creating user directories"
mkdir -p "$HOME/.config/foot" "$HOME/.config/fuzzel" "$HOME/.config/gtk-3.0" "$HOME/.config/labwc" "$HOME/.config/mpv" \"$HOME/.config/pipewire/pipewire.conf.d" "$HOME/.config/velotype" "$HOME/.config/yambar" \
    "$HOME/.local/share/themes/Redtree" \
    "$HOME/Downloads" \
    "$HOME/Pictures/Wallpapers"

download() {
    aria2c -x4 -s4 -k1M --allow-overwrite=true --auto-file-renaming=false --dir="$2" "$1"
}

echo "Downloading configuration files and dotfiles"
download "$dot/.bash_profile" "$HOME"
download "$dot/.bashrc" "$HOME"
download "$dot/.config/foot/foot.ini" "$HOME/.config/foot"
download "$dot/.config/fuzzel/fuzzel.ini" "$HOME/.config/fuzzel"
download "$dot/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0"
download "$dot/.config/labwc/autostart" "$HOME/.config/labwc"
download "$dot/.config/labwc/menu.xml" "$HOME/.config/labwc"
download "$dot/.config/labwc/rc.xml" "$HOME/.config/labwc"
download "$dot/.config/mpv/mpv.conf" "$HOME/.config/mpv"
download "$dot/.config/velotype/config.toml" "$HOME/.config/velotype"
download "$dot/.config/yambar/bt-status.sh" "$HOME/.config/yambar"
download "$dot/.config/yambar/config.yml" "$HOME/.config/yambar"
download "$dot/.config/yambar/power-menu.sh" "$HOME/.config/yambar"
download "$dot/.local/share/themes/Redtree/labwc" "$HOME/.local/share/themes/Redtree"
download "$dot/Pictures/Wallpapers/redtree.png" "$HOME/Pictures/Wallpapers"
download "$dot/aftermath" "$HOME"
download "$dot/bookmarks.html.gpg" "$HOME"

# sed -i 's/exec labwc/exec dbus-run-session labwc/' "$HOME/.bash_profile"

# ln -sfn /usr/share/examples/wireplumber/10-wireplumber.conf \
#     "$HOME/.config/pipewire/pipewire.conf.d/10-wireplumber.conf"
# ln -sfn /usr/share/examples/pipewire/20-pipewire-pulse.conf \
#     "$HOME/.config/pipewire/pipewire.conf.d/20-pipewire-pulse.conf"

# if grep -q '^#pipewire ' "$HOME/.config/labwc/autostart"; then
#     sed -i 's/^#pipewire.*/pipewire \&/' "$HOME/.config/labwc/autostart"
# elif ! grep -qxF 'pipewire &' "$HOME/.config/labwc/autostart"; then
#     printf '\npipewire &\n' >> "$HOME/.config/labwc/autostart"
# fi

rm -f "$HOME/.bash_logout" "$HOME/.inputrc"
chmod +x "$HOME"/.config/yambar/*.sh

echo "Downloading optional software"
temp=$(mktemp -d "$HOME/.rnicro-xbps.XXXXXX")
trap 'rm -rf "$temp"' EXIT

download "$repo/aria2-1.37.0_1.x86_64-musl.xbps" "$temp"
download "$repo/brightnessctl-0.5.1_1.x86_64-musl.xbps" "$temp"
download "$repo/foot-1.28.0_1.x86_64-musl.xbps" "$temp"
download "$repo/foot-terminfo-1.28.0_1.x86_64-musl.xbps" "$temp"
download "$repo/fuzzel-1.15.1_1.x86_64-musl.xbps" "$temp"
download "$repo/labwc-0.20.3_1.x86_64-musl.xbps" "$temp"
download "$repo/librewolf-162.0.1_1.x86_64-musl.xbps" "$temp"
download "$repo/linux7.3-7.3.10_1.x86_64-musl.xbps" "$temp"
download "$repo/linux7.3-headers-7.3.10_1.x86_64-musl.xbps" "$temp"
download "$repo/wawa-0.1.0_3.x86_64-musl.xbps" "$temp"
download "$repo/wlroots0.20-0.20.3_1.x86_64-musl.xbps" "$temp"
download "$repo/wlsunset-0.4.0_1.x86_64-musl.xbps" "$temp"
download "$repo/yambar-1.11.0_1.x86_64-musl.xbps" "$temp"

xbps-rindex -a "$temp"/*.xbps

sudo xbps-install -R "$temp" -yf \
    aria2-1.37.0_1 brightnessctl-0.5.1_1 foot-1.28.0_1 foot-terminfo-1.28.0_1 fuzzel-1.15.1_1 labwc-0.20.3_1 librewolf-162.0.1_1 linux7.3-7.3.10_1 linux7.3-headers-7.3.10_1 wawa-0.1.0_3 \
    wlroots0.20-0.20.3_1 wlsunset-0.4.0_1 yambar-1.11.0_1

echo "Holding custom packages"
for package in aria2 brightnessctl foot \fuzzel labwc linux6.18 linux7.3 linux7.3-headers wlroots0.20 wlsunset; do
    sudo xbps-pkgdb -m hold "$package"
done

echo "Setup complete. Review ~/aftermath for remaining tasks."
