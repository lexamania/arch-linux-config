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

For future package updates, change ``pkgver``, ``pkgrel``, and the verified
source checksum in ``packages/calamares/PKGBUILD``. Calamares is packaged and
launchable; distribution-specific Calamares settings and module configuration
for the target installation still need to be added before using it to install
the finished system.