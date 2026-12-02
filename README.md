# gentoo-overlay

My local Gentoo overlay (repo name `local`): software Gentoo lacks, or packages it
gets wrong. The Gentoo counterpart of `packages/` in my NixOS repo.

| Package | What |
|---|---|
| `app-misc/libation-bin` | Libation from upstream's self-contained RPM. GURU's `app-misc/libation` builds from source and requires the source-built .NET SDK |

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
echo 'app-misc/libation-bin ~amd64' | sudo tee /etc/portage/package.accept_keywords/local
sudo emerge -av app-misc/libation-bin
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
