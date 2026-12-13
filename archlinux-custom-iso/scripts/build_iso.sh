#!/usr/bin/env bash

set -euo pipefail

if (( EUID == 0 )); then
	printf 'Run this script as a regular user; it invokes sudo only for mkarchiso.\n' >&2
	exit 1
fi

script_dir="$(cd -- "$(dirname -- "${BASH_SOURCE[0]}")" && pwd)"
repo_root="$(cd -- "$script_dir/.." && pwd)"
profile_dir="$repo_root/arch-live-iso"
pkgbuild_dir="$repo_root/packages/calamares"
repository_dir="$repo_root/repository/x86_64"
output_dir="${ISO_OUTPUT_DIR:-$repo_root/builds}"
work_dir="$output_dir/tmp"

for tool in makepkg repo-add mkarchiso sudo; do
	if ! command -v "$tool" >/dev/null 2>&1; then
		printf 'Required command not found: %s\n' "$tool" >&2
		exit 1
	fi
done

mkdir -p "$repository_dir" "$output_dir"
makepkg --syncdeps --cleanbuild --clean --force --noconfirm --dir "$pkgbuild_dir"

mapfile -t package_files < <(find "$pkgbuild_dir" -maxdepth 1 -type f -name 'calamares-*.pkg.tar.*' -print)
if (( ${#package_files[@]} == 0 )); then
	printf 'Calamares package build produced no package archive.\n' >&2
	exit 1
fi

install -m 0644 "${package_files[@]}" "$repository_dir/"
repo-add -n -R "$repository_dir/custom.db.tar.gz" "$repository_dir"/calamares-*.pkg.tar.*

build_pacman_conf="$(mktemp)"
trap 'rm -f "$build_pacman_conf"' EXIT
cp "$profile_dir/pacman.conf" "$build_pacman_conf"
printf '\n[custom]\nSigLevel = Optional DatabaseOptional\nServer = file://%s\n' \
	"$repository_dir" >> "$build_pacman_conf"

sudo mkarchiso -v -w "$work_dir" -o "$output_dir" -C "$build_pacman_conf" "$profile_dir"