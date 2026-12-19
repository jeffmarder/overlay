# gentoo-overlay

My local Gentoo overlay (repo name `local`). It holds two things:

- `app-meta/environment`, one metapackage that lists every program I install, with roles
  as USE flags;
- packages for software Gentoo lacks, or gets wrong. The Gentoo counterpart of `packages/`
  in my NixOS repo.

## Packages

| Package | What |
|---|---|
| `app-meta/environment` | The metapackage. Installs nothing itself; depends on everything I want. Programs outside a `role? ( ... )` block go on every machine, the rest only where that role is switched on. See "The metapackage" below |
| `app-backup/rewind` | Rewind (my app): browse and restore earlier versions of files from Btrfs/Snapper home snapshots, plus its on-demand D-Bus helper, launcher entry and Dolphin menu items. Needs `dev-python/pyside quick` in `package.use` |
| `app-laptop/framework-charge-limit` | Boot-time systemd oneshot running `framework_tool --charge-limit`; the limit (default 80) is `CHARGE_LIMIT` in `/etc/framework-charge-limit.conf` |
| `app-laptop/fw-fanctrl` | Framework fan curve daemon (TamtamHero/fw-fanctrl), built with distutils-r1 instead of upstream's install.sh (which pip-installs into `/usr` and drops its own `framework_tool` in `/usr/bin`). Uses `app-laptop/framework_tool` from ::gentoo |
| `app-misc/libation-bin` | Libation from upstream's self-contained RPM. GURU's `app-misc/libation` builds from source and requires the source-built .NET SDK |
| `dev-lang/babashka-bin` | Babashka (`bb`), the fast-starting Clojure scripting interpreter, from upstream's static release binary. Not in ::gentoo or GURU |
| `media-gfx/dotwork` | Dotwork (my app): a QR code designer for Plasma, with its launcher entry and icon. Needs `dev-python/pyside quick` in `package.use`, like Rewind |
| `sys-fs/btrfs-autoscrub` | Template units `btrfs-scrub@.service/.timer`: monthly scrub at idle I/O priority, one instance per filesystem (`btrfs-scrub@-.timer` for `/`). Like NixOS `services.btrfs.autoScrub`. ::gentoo's `sys-fs/btrfsmaintenance` also schedules scrubs, along with balance, trim and defrag; this is the scrub-only alternative |
| `net-vpn/netbird-bin` | NetBird client from upstream's release binaries, with a systemd unit (journal logging, socket limited to `wheel`). `gui` (default) adds the tray app; it needs `net-libs/webkit-gtk:6`, which is prebuilt with `net-libs/webkit-gtk keyring` in `package.use` |

## This repo and /etc/portage

Two Git repositories that work together:

| | This overlay | My `/etc/portage` repository |
|---|---|---|
| Holds | Ebuilds: *what* can be installed, and the list of what is | *How* things build: USE flags, keywords, masks, `make.conf`, `repos.conf`, and each machine's roles |
| Lives in | `/var/db/repos/local`, owned by me: edit and commit without sudo | `/etc/portage` itself, owned by root: commit with sudo |

They meet in three files, all in `/etc/portage`:

- `repos.conf/local.conf` registers this overlay with Portage;
- `package.accept_keywords/local` accepts its `~amd64` packages (`*/*::local ~amd64`);
- `hosts/NAME/package.use` has the line `app-meta/*::local role role ...`, which says which roles
  that machine gets.

The USE flags the packages above ask for (`dev-python/pyside quick`,
`net-libs/webkit-gtk keyring`) are in `/etc/portage/package.use/` too.

The full description of the setup is `gentoo-pattern.md` in the `/etc/portage` repository;
setting up a new machine is its `README.md`.

## Using it on a machine

`/etc/portage` is cloned first and brings the three files above, so the overlay only has
to be put in place:

```sh
sudo install -d -o $USER -g $USER /var/db/repos/local
git clone <this repo> /var/db/repos/local
sudo emerge --ask app-meta/environment          # no -1: this one belongs in world
```

The overlay lives in `/var/db/repos/local`, owned by me, because Portage reads it as user
`portage` and my home is 700. `auto-sync = no` in `repos.conf/local.conf` means
`emerge --sync` leaves it alone; update it with `git pull`.

## The metapackage

`/var/lib/portage/world` holds one line, `app-meta/environment`. The metapackage lists
the programs I choose, and the system profile keeps its own packages installed. The
kernel is listed twice, the current `gentoo-kernel-bin` and a 6.18 fallback
(`=sys-kernel/gentoo-kernel-bin-6.18*`); change that line to switch the fallback series.

The base includes snapshot tools. The desktop role adds Btrfs Assistant and Rewind.
Development and virtualization work independently of the desktop. With the desktop
enabled, they also bring in VSCodium and Zed, and virt-manager, respectively.

| To | Do |
|---|---|
| Try a program | `sudo emerge -1 category/foo` (does not touch world) |
| Keep it | add `category/foo` to `RDEPEND`, under a role or outside one; commit |
| Remove a program everywhere | delete its line; commit |
| Add a role | add the flag to `IUSE` and a `flag? ( ... )` block; switch it on in a machine's host file |

**After any change**, run the usual update. The ebuild keeps its name and version:

```sh
sudo emerge -avuDN --changed-deps=y @world
sudo emerge --ask --depclean
```

Read the `--depclean` list before saying yes.

This works because Portage reads an installed package's dependencies from the overlay's
ebuild, not from its record of the install (`--dynamic-deps`, on by default; see
emerge(1)). Checked with pretend runs on Portage 3.0.83: a line added at the same version
is offered by the world update, and a line removed is offered by `--depclean`.

The update uses `--changed-deps=y` to refresh installed dependency records,
including the one used by `equery depends` and `qdepends`. This option applies
to the whole update. Review the proposed rebuilds.

Only the dependency list gets this treatment. Bump the revision when changing
what a package installs. Keep patches for local packages in their own `files/`
directories, as in `app-laptop/fw-fanctrl`.

## Updating a -bin package

1. `git mv app-misc/libation-bin/libation-bin-OLD.ebuild app-misc/libation-bin/libation-bin-NEW.ebuild`
2. `DISTDIR=~/.cache/distfiles ebuild app-misc/libation-bin/libation-bin-NEW.ebuild manifest`
   (downloads the new release and records its checksums in `Manifest`).
3. Check upstream's changes for new runtime dependencies:
   `ldd` the bundled binaries and look for "not found".
4. `sudo emerge -av1 app-misc/libation-bin`, then commit.

## Adding a package

List new local categories in `profiles/categories`. The repository rule
`*/*::local ~amd64` covers new packages. Add each program you want to keep
to the metapackage under the appropriate role.
