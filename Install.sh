#!/usr/bin/env bash
set -euo pipefail

APP_ID="com.albiononline.AlbionOnline"
REPO_URL="https://dl.flathub.org/repo/flathub.flatpakrepo"

info() { printf '\033[1;32m[*]\033[0m %s\n' "$*"; }
die()  { printf '\033[1;31m[!]\033[0m %s\n' "$*" >&2; exit 1; }

[[ $EUID -ne 0 ]] || die "Jangan jalankan sebagai root/sudo. Skrip akan meminta sudo jika perlu."
command -v pacman >/dev/null || die "pacman tidak ditemukan. Skrip ini khusus Arch Linux dan turunannya."
[[ $(uname -m) == x86_64 ]] || die "Albion Online hanya mendukung x86_64."

if ! command -v flatpak >/dev/null; then
    info "Memasang flatpak..."
    sudo pacman -S --needed flatpak \
        || die "Gagal memasang flatpak. Jalankan 'sudo pacman -Syu' lalu coba lagi."
fi

info "Menambahkan repositori Flathub..."
flatpak remote-add --user --if-not-exists flathub "$REPO_URL"

if flatpak info "$APP_ID" >/dev/null 2>&1; then
    info "Albion Online sudah terpasang, memeriksa pembaruan..."
    flatpak update -y "$APP_ID"
else
    info "Memasang Albion Online..."
    flatpak install --user -y flathub "$APP_ID"
fi


