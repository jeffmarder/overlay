# gentoo-overlay

My local Gentoo overlay (repo name `local`): software Gentoo lacks, or packages it
gets wrong. The Gentoo counterpart of `packages/` in my NixOS repo.

| Package | What |
|---|---|
| `app-backup/rewind` | Rewind (my app): browse and restore earlier versions of files from Btrfs/Snapper home snapshots, plus its on-demand D-Bus helper, launcher entry and Dolphin menu items. Needs `dev-python/pyside quick` in `package.use` |
| `app-laptop/framework-charge-limit` | Boot-time systemd oneshot running `framework_tool --charge-limit`; the limit (default 80) is `CHARGE_LIMIT` in `/etc/framework-charge-limit.conf` |
| `app-laptop/fw-fanctrl` | Framework fan curve daemon (TamtamHero/fw-fanctrl), built with distutils-r1 instead of upstream's install.sh (which pip-installs into `/usr` and drops its own `framework_tool` in `/usr/bin`). Uses `app-laptop/framework_tool` from ::gentoo |
| `app-misc/libation-bin` | Libation from upstream's self-contained RPM. GURU's `app-misc/libation` builds from source and requires the source-built .NET SDK |
| `media-gfx/dotwork` | Dotwork (my app): a QR code designer for Plasma, with its launcher entry and icon. Needs `dev-python/pyside quick` in `package.use`, like Rewind |
| `sys-fs/btrfs-autoscrub` | Template units `btrfs-scrub@.service/.timer`: monthly scrub at idle I/O priority, one instance per filesystem (`btrfs-scrub@-.timer` for `/`). Like NixOS `services.btrfs.autoScrub`; ::gentoo has no btrfsmaintenance |
| `net-vpn/netbird-bin` | NetBird client from upstream's release binaries, with a systemd unit (journal logging, socket limited to `wheel`). `gui` (default) adds the tray app; it needs `net-libs/webkit-gtk:6`, which is prebuilt with `net-libs/webkit-gtk keyring` in `package.use` |

## This repo vs. gentoo-config

Two separate git repos, easy to mix up:

| | This overlay | `~/Work/gentoo-config` |
|---|---|---|
| Holds | Ebuilds: *what* can be installed | A copy of `/etc/portage`: *how* things build (USE flags, keywords, `make.conf`, `repos.conf`) |
| Real location | `/var/db/repos/local` (`~/Work/gentoo-overlay` is a symlink to it) | `/etc/portage` (root-owned, not git); the repo is a backup copy |
| After a change | Commit here, in place. No rsync, ever | rsync `/etc/portage/` into it (command in its README), then commit there |

They meet in two places: `/etc/portage/repos.conf/local.conf` registers this
overlay with Portage, and `/etc/portage/package.accept_keywords/local` unmasks its
`~amd64` packages. Both files are in `/etc/portage`, so they're backed up in
gentoo-config, not here.

If a `portage/` directory ever shows up in this repo, the gentoo-config rsync was
run from the wrong directory: `git reset --hard` to the previous commit, then
delete any empty directories left behind (git doesn't track them).

## Using it on a machine

```sh
sudo install -d -o $USER -g $USER /var/db/repos/local
git clone <this repo> /var/db/repos/local
ln -s /var/db/repos/local ~/Work/gentoo-overlay      # convenience
sudo tee /etc/portage/repos.conf/local.conf >/dev/null <<'CONF'
[local]
location = /var/db/repos/local
auto-sync = no
CONF
printf 'app-backup/rewind ~amd64\napp-laptop/framework-charge-limit ~amd64\napp-laptop/fw-fanctrl ~amd64\napp-misc/libation-bin ~amd64\nmedia-gfx/dotwork ~amd64\nnet-vpn/netbird-bin ~amd64\nsys-fs/btrfs-autoscrub ~amd64\n' | sudo tee /etc/portage/package.accept_keywords/local
echo 'dev-python/pyside quick' | sudo tee /etc/portage/package.use/rewind
sudo emerge -av app-backup/rewind app-laptop/framework-charge-limit app-laptop/fw-fanctrl app-misc/libation-bin media-gfx/dotwork net-vpn/netbird-bin sys-fs/btrfs-autoscrub
```

The overlay lives in `/var/db/repos/local`, owned by me (edit and commit without
sudo), because Portage reads it as user `portage` and my home is 700.

## Updating a -bin package

1. `git mv app-misc/libation-bin/libation-bin-OLD.ebuild app-misc/libation-bin/libation-bin-NEW.ebuild`
2. `DISTDIR=~/.cache/distfiles ebuild app-misc/libation-bin/libation-bin-NEW.ebuild manifest`
   (downloads the new release and records its checksums in `Manifest`).
3. Check upstream's changes for new runtime dependencies:
   `ldd` the bundled binaries and look for "not found".
4. `sudo emerge -av app-misc/libation-bin`, then commit.
