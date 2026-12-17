#!/bin/bash

set -e

live_user=liveuser

# Enable graphical boot
systemctl set-default graphical.target

if id "$live_user" >/dev/null 2>&1; then
	usermod --shell /bin/bash --append --groups wheel "$live_user"
else
	useradd --create-home --shell /bin/bash --groups wheel "$live_user"
fi
passwd --delete "$live_user"

live_home="$(getent passwd "$live_user" | cut -d: -f6)"
if [[ -z "$live_home" || "$live_home" == / ]]; then
	live_home="/home/$live_user"
	usermod --home "$live_home" "$live_user"
fi
install -d -m 0750 -o "$live_user" -g "$(id -gn "$live_user")" "$live_home"
install -d -m 0755 -o "$live_user" -g "$(id -gn "$live_user")" "$live_home/Desktop"
install -m 0755 -o "$live_user" -g "$(id -gn "$live_user")" \
	/usr/share/applications/archlinux-installer.desktop "$live_home/Desktop/Install-Arch-Linux.desktop"
install -d -m 0750 -o "$live_user" -g "$(id -gn "$live_user")" "$live_home/.config"
cat > "$live_home/.config/kscreenlockerrc" <<'EOF'
[Daemon]
Autolock=false
LockOnResume=false
EOF
chown "$live_user:$(id -gn "$live_user")" "$live_home/.config/kscreenlockerrc"

printf '%s ALL=(ALL) NOPASSWD: ALL\n' "$live_user" > "/etc/sudoers.d/$live_user"
chmod 0440 "/etc/sudoers.d/$live_user"
visudo --check --file="/etc/sudoers.d/$live_user"

systemctl enable --now NetworkManager.service
systemctl enable --now sddm.service
