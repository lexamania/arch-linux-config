Create a Customized Arch Linux ISO
==================================

Run the build steps on an Arch Linux host from this repository's root.

1. Install ArchISO and the build dependencies once:

     sudo pacman -S archiso
     ./scripts/install_iso_build_pack.sh

2. Start from ArchISO's official ``releng`` profile when creating a fresh
   project::

     cp -a /usr/share/archiso/configs/releng ./arch-live-iso

   This checkout already contains the customized profile, so do not overwrite
   it when rebuilding this project.

3. Configure the image in ``arch-live-iso``:

   * Edit ``packages.x86_64`` to choose the software in the live image.
   * Edit ``profiledef.sh`` for ISO metadata, boot modes, image format, and
     special file permissions. This profile uses generic Arch Linux branding.
   * Add or edit files under ``airootfs/`` to place them at the same paths in
     the live system. For example, ``airootfs/etc/...`` becomes ``/etc/...``.
   * Keep only the visual customizations you intend to ship. The added theme,
     cursor, and wallpaper assets and PowerDevil override were removed here;
     live sound support under ``airootfs/usr/local/share/livecd-sound`` remains.
   * Keep desktop and login setup in sync: the SDDM config selects
     ``liveuser`` and Plasma; ``root/.zlogin`` runs
     ``root/customize_airootfs.sh``, which creates or prepares that user,
     grants passwordless sudo, copies the installer shortcut, and starts
     NetworkManager and SDDM. ``profiledef.sh`` must preserve execute
     permission for the startup script.

4. Build Calamares into the local package repository. The pinned recipe is
   ``packages/calamares/PKGBUILD``; ``arch-live-iso/packages.x86_64`` includes
   the resulting package. No manual repository setup is needed.

5. Build the ISO:

     ./scripts/build_iso.sh

   Run this as a regular user; it builds Calamares, creates a temporary pacman
   config for the local repository, and invokes ``mkarchiso`` with ``sudo``.
   The ISO is written to ``~/arch-iso-output`` by default. Change the output
   directory with ``ISO_OUTPUT_DIR=/path/to/output``.

6. Boot the ISO in a VM or on test hardware. Check that SDDM logs in as
   ``liveuser`` and the desktop has an ``Install Arch Linux`` icon.

7. Calamares configuration is provided under
   ``arch-live-iso/airootfs/etc/calamares``. The installer uses the live
   ``C.UTF-8`` locale, which keeps its UI in English by default. The locale
   page offers English (``en_US.UTF-8``), Ukrainian (``uk_UA.UTF-8``; the
   language code is ``uk``, not ``ua``), and Russian (``ru_RU.UTF-8``).
   ``arch-live-iso/airootfs/usr/share/i18n/SUPPORTED`` is intentionally
   limited to those three choices for Calamares.
8. The required base packages and the initial KDE desktop are listed in
   ``arch-live-iso/airootfs/etc/calamares/modules/packages.conf``. Add
   optional choices in
   ``arch-live-iso/airootfs/etc/calamares/modules/netinstall.conf``. To show
   a friendly checkbox label while hiding package names, make each choice a
   visible group with a nested hidden package payload. Official and AUR
   packages can be mixed in that payload::

     - name: "Friendly checkbox name"
       description: "What this choice installs."
       selected: false
       subgroups:
         - name: "Package payload"
           description: "Hidden list of packages installed for this choice."
           hidden: true
           selected: true
           packages:
             - firefox
             - aur:aur-package-base

   Plain names such as ``firefox`` are installed from the enabled Arch
   repositories. Names prefixed with ``aur:`` are fetched from the AUR,
   built as an unprivileged user, and installed with Pacman. Their declared
   dependencies must be available in the enabled official repositories;
   AUR-on-AUR dependencies are not resolved automatically. Review each
   PKGBUILD before offering it: build scripts are untrusted code, and package
   install scripts run with system privileges.
   Friendly names and descriptions are maintained manually in the config;
   repository mirror metadata is not used to generate them. Netinstall and
   AUR builds need an internet connection. The base install uses
   ``plasma-meta`` and includes Plasma network/audio integration, SDDM
   settings, Bluetooth, and PipeWire. ``services-systemd.conf`` enables
   NetworkManager, SDDM, and Bluetooth. PipeWire and WirePlumber are user
   services and start through systemd socket activation when a user logs in.
   The installed-system package list explicitly includes NetworkManager
   (enabled as a required service), ``dosfstools`` for formatting EFI/FAT
   partitions, and both CPU microcode packages; the matching microcode is
   used by the installed CPU.
   ``os-prober`` is installed by default, and the installer sets
   ``GRUB_DISABLE_OS_PROBER=false`` before Calamares generates GRUB's
   configuration. GRUB can then add other operating systems it can detect on
   available disks; detection depends on the disks and filesystems being
   visible during installation.
   The optional Laptop power management category offers KDE Power Profiles
   (integrated with Plasma) or TLP (advanced tuning, with NetworkManager radio
   integration and KDE profile support). Select only one: the installer
   rejects choosing both. The selected service is enabled in the installed
   system; TLP also masks systemd-rfkill units to avoid conflicting radio
   management.
   The Development category has a hidden ``Common development packages``
   payload. Packages listed there are installed whenever any Development
   option is selected; add shared official names or ``aur:`` entries to its
   ``packages`` list.
   The Graphics drivers category offers AMD Radeon, Intel, NVIDIA's open
   kernel module for Turing-and-newer cards, and Nouveau choices. Select
   based on the hardware in the computer where Arch will be installed; the
   installer does not detect the target GPU automatically. For NVIDIA, choose
   only one of the two NVIDIA options because Calamares presents checkboxes
   and does not enforce mutual exclusion. Older NVIDIA cards may need a
   version-specific legacy driver; check current Arch support before adding
   one. Vulkan driver packages bring their matching Vulkan loader as a
   dependency. The 32-bit Mesa/Vulkan packages support 32-bit games and
   Proton; the installer enables the target's multilib repository before
   package installation. Intel includes the current media driver plus the
   legacy VA-API driver for older hardware; Mesa provides video acceleration
   on supported AMD and Nouveau hardware. An optional diagnostics choice
   includes ``vulkan-tools`` (``vulkaninfo``) and ``libva-utils`` (``vainfo``).
9. To copy prepared theme files into the installed system, put them under
   ``arch-live-iso/airootfs/usr/share/archlinux-custom-iso/target-overlay``.
   Treat that directory as the target system's ``/``: for example, put
   system-wide KDE themes under ``usr/share/plasma/look-and-feel``, icon
   themes under ``usr/share/icons``, and SDDM themes under
   ``usr/share/sddm/themes``. Put per-user KDE settings under
   ``etc/skel/.config`` or ``etc/skel/.local/share``; Calamares copies these
   defaults when it creates the user. The installer copies the overlay after
   the target is mounted but before packages are installed and the user is
   created. Keep the directory structure and filenames intact. This can
   overwrite matching files in the target, so only include files you intend
   to install.
10. To install a GRUB theme, put its files in
    ``arch-live-iso/airootfs/usr/share/archlinux-custom-iso/target-overlay/boot/grub/themes/<theme-name>/``.
    The theme's ``theme.txt`` must be directly inside that directory, for
    example ``.../themes/my-theme/theme.txt``. Use only letters, numbers,
    dots, underscores, and hyphens in ``<theme-name>``. The installer copies
    the files to the installed system, then configures
    ``/etc/default/grub`` before Calamares runs its GRUB bootloader step,
    which regenerates ``/boot/grub/grub.cfg``. Leave the theme directory
    empty/absent to keep the default GRUB appearance. Exactly one GRUB theme
    directory is supported; multiple theme directories stop the installation
    at the configuration step rather than choosing an arbitrary one.

For future package updates, change ``pkgver``, ``pkgrel``, and the verified
source checksum in ``packages/calamares/PKGBUILD``. Calamares is packaged and
launchable and now has an Arch-oriented installation sequence and module
configuration in the ISO airootfs.
