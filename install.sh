#!/bin/sh

set -e

if [ "$(id -u)" -eq 0 ]; then
    echo "Do not run this script as root."
    exit 1
fi

echo "Installing base packages"
sudo xbps-install -Sy void-repo-nonfree
sudo xbps-install -Sy pipewire wireplumber vim yazi elogind grim slurp libspa-bluetooth bluez polkit \
    mesa-dri mesa-vulkan-intel vulkan-loader intel-media-driver tlp \
    noto-fonts-ttf intel-ucode gnupg aria2 swaylock mpv yt-dlp

sudo xbps-reconfigure -f "linux$(uname -r | cut -d. -f1-2)"

cd "$HOME"

rnicro=https://github.com/rnicro/dot/raw/refs/heads/main/HOME

download() {
    aria2c -x16 -s16 -k1M --allow-overwrite=true "$1" -d "$2"
}

repo=https://github.com/rnicro/repo/releases/download/0.0.0

cd "$HOME"

echo "Enabling selected services"

sudo ln -s /etc/sv/tlp /var/service/tlp
sudo ln -s /etc/sv/dbus /var/service/dbus
sudo ln -s /etc/sv/elogind /var/service/elogind

sudo usermod -aG bluetooth "$USER"

echo "Removing unused services"

cd /var/service

sudo rm -f agetty-tty3
sudo rm -f agetty-tty4
sudo rm -f agetty-tty5
sudo rm -f agetty-tty6

cd "$HOME"

echo "Creating user directories"
mkdir -p .config/fuzzel .config/foot .config/velotype .config/gtk-3.0 .config/labwc .config/yambar .config/mpv
mkdir -p Downloads Pictures/Wallpapers

echo "Downloading configuration files and dotfiles"

download "$rnicro/.bash_profile" "$HOME"
download "$rnicro/.bashrc" "$HOME"

download "$rnicro/.config/foot/foot.ini" "$HOME/.config/foot"
download "$rnicro/.config/fuzzel/fuzzel.ini" "$HOME/.config/fuzzel"
download "$rnicro/.config/velotype/config.toml" "$HOME/.config/velotype"
download "$rnicro/.config/yambar/config.yml" "$HOME/.config/yambar"
download "$rnicro/.config/yambar/bt-status.sh" "$HOME/.config/yambar"
download "$rnicro/.config/yambar/power-menu.sh" "$HOME/.config/yambar"
download "$rnicro/.config/mpv/mpv.conf" "$HOME/.config/mpv"

download "$rnicro/bookmarks.html.gpg" "$HOME"
download "$rnicro/aftermath" "$HOME"
download "$rnicro/Pictures/Wallpapers/redtree.png" "$HOME/Pictures/Wallpapers/"
download "$rnicro/.config/gtk-3.0/settings.ini" "$HOME/.config/gtk-3.0/"
download "$rnicro/.config/labwc/autostart" "$HOME/.config/labwc/" 
download "$rnicro/.config/labwc/menu.xml" "$HOME/.config/labwc/" 
download "$rnicro/.config/labwc/rc.xml" "$HOME/.config/labwc/" 
download "$rnicro/.local/share/themes/Redtree/labwc" "$HOME/.local/share/themes/Redtree/"

rm -f .bash_logout .inputrc

chmod +x .config/yambar/*.sh

echo "Downloading optional software"

download $repo/aria2-1.37.0_1.x86_64-musl.xbps "$HOME"
download $repo/brightnessctl-0.5.1_1.x86_64-musl.xbps "$HOME"
download $repo/labwc-0.20.3_1.x86_64-musl.xbps "$HOME"
download $repo/foot-1.28.0_1.x86_64-musl.xbps "$HOME"
download $repo/foot-terminfo-1.28.0_1.x86_64-musl.xbps "$HOME"
download $repo/librewolf-162.0_1.x86_64-musl.xbps "$HOME"
download $repo/linux7.3-7.3.7_1.x86_64-musl.xbps "$HOME"
download $repo/linux7.3-headers-7.3.7_1.x86_64-musl.xbps "$HOME"
download $repo/wlsunset-0.4.0_1.x86_64-musl.xbps "$HOME"
download $repo/velotype-0.7.8_1.x86_64-musl.xbps "$HOME"
download $repo/wawa-0.1.0_3.x86_64-musl.xbps "$HOME"
download $repo/yambar-1.11.0_1.x86_64-musl.xbps "$HOME"
download $repo/fuzzel-1.15.1_1.x86_64-musl.xbps "$HOME"

xbps-rindex -a *.xbps

sudo xbps-install -R . -yf aria2-1.37.0_1 brightnessctl-0.5.1_1 fuzzel-1.15.1_1 linux7.3-7.3.7_1 linux7.3-headers-7.3.7_1 wlsunset-0.4.0_1 librewolf-162.0_1 labwc-0.20.3_1 foot-1.28.0_1 foot-terminfo-1.28.0_1 yambar-1.11.0_1 wawa-0.1.0_3

rm *.xbps x86_64-musl-repodata

#stops downloading original packages, instead of optimized packages
sudo xbps-pkgdb -m hold aria2 brightnessctl linux7.3 linux7.3-headers linux6.18 wlsunset foot labwc

echo "Setup complete. Review ~/aftermath for remaining tasks."
