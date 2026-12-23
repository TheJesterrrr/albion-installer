#!/usr/bin/env bash
set -euo pipefail

APP_ID="com.albiononline.AlbionOnline"
DATA_DIR="$HOME/.var/app/$APP_ID"

info() { printf '\033[1;32m[*]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[!]\033[0m %s\n' "$*" >&2; exit 1; }
ask()  { local a; read -rp "$1 [y/N] " a || return 1; [[ $a =~ ^[Yy]$ ]]; }

[[ $EUID -ne 0 ]] || die "Jangan jalankan sebagai root/sudo."
command -v flatpak >/dev/null || die "flatpak tidak terpasang, tidak ada yang perlu dihapus."

ask "Hapus Albion Online?" || { info "Dibatalkan."; exit 0; }

flatpak kill "$APP_ID" 2>/dev/null || true

found=0
for scope in --user --system; do
    if flatpak info "$scope" "$APP_ID" >/dev/null 2>&1; then
        info "Menghapus instalasi ${scope#--}..."
        flatpak uninstall "$scope" -y "$APP_ID"
        found=1
    fi
done
[[ $found -eq 1 ]] || info "Aplikasi tidak terpasang."

if [[ -d $DATA_DIR ]] && ask "Hapus juga data game dan pengaturan di $DATA_DIR?"; then
    rm -rf -- "$DATA_DIR"
    info "Data dihapus."
fi

if ask "Bersihkan runtime Flatpak yang tidak terpakai (termasuk sisa aplikasi lain)?"; then
    flatpak uninstall --user --unused
fi

info "Selesai. Flatpak dan Flathub tidak dihapus."
