[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# sunshine-tools-gentoo

The Sunshine OS command-line tools for the Gentoo-based suns: **Midra** (stage3 + Portage + KDE Plasma) and, next to the Arch tools, **Priorus** (Arch base, user software through Portage / `sunshine-portage`). Same command names and the same look as on Sol, so `sunshine-doctor`, `sunshine-update`, `sunshine-snapshot`, `sunshine-backup` are where you expect them.

Status: **0.1.1, beta-quality scripts, tested with stubbed Portage and on a Gentoo stage3 container; not yet run on an installed Midra or Priorus system.** Midra itself is a beta Sun: selectable in the Starmap, online-only, its installer path still being verified.

| Command | What it does here |
|---|---|
| `sunshine-doctor [--fix]` | Portage, make.conf, profile, MAKEOPTS, binhost, repository tree, disk space, kernel symlink, world file, init system |
| `sunshine-update [check\|run\|sync\|clean]` | `emaint sync`, then `emerge --update --deep --newuse @world` with binary packages first when a binhost exists, `@preserved-rebuild`, depclean preview. On Priorus the Arch part (`sunshine-update-run`) runs first |
| `sunshine-update-check` | writes `~/.cache/sunshine/update-state.json` for the update widget |
| `sunshine-snapshot [list\|create\|delete\|rollback]` | restore points on btrfs (snapper if installed, else read-only subvolume snapshots); says plainly when the root is not btrfs |
| `sunshine-kernel [list\|set\|install bin\|source\|clean]` | `eselect kernel`, distribution kernels, `installkernel`, `eclean-kernel` |
| `sunshine-repos [list\|enable\|disable\|binhost\|sync]` | overlays via `eselect repository`, the https binary package host in `binrepos.conf` |
| `sunshine-services` | OpenRC or systemd, detected |
| `sunshine-drivers [detect\|suggest\|--write]` | `VIDEO_CARDS` from the detected GPU, written to `make.conf.d/sunshine-video.conf` only on request |
| `sunshine-health [--scan]`, `sunshine-fix` | summary / JSON; the safe repairs (preserved libs, revdep-rebuild, eclean-dist) |
| `sunshine-backup`, `sunshine-visuals` | restic backup of your files (same as Sol); wallpapers |

Not ported because they do not apply (see the matrix in the SunshineOS repo, `docs/tools-matrix.md`): `sunshine-fix-pacman`, `sunshine-pacnew`, `sunshine-keyring-ensure`, `sunshine-hold-explicit` (pacman specific); Portage owns those jobs.

## Install
```
git clone https://github.com/tak0dan/sunshine-tools-gentoo && cd sunshine-tools-gentoo
sudo make install            # PREFIX=/usr/local by default; DESTDIR and PREFIX are honoured
```
Needs bash, coreutils, awk, sed, curl; optional: `app-backup/restic`, `app-backup/snapper`, `app-portage/gentoolkit`, `app-eselect/eselect-repository`, `app-admin/eclean-kernel`, `sys-apps/pciutils`.
Settings: `~/.config/sunshine/tools.conf` or `/etc/sunshine/tools.conf` (`min_free_gb=`, `keep_kernels=`, `cozy=off`, `night=on|off`). The sun name comes from `/etc/sunshine/sun`.

## Tests
`tests/run.sh` (stubbed Portage, any Linux). Container run (stage3, real `eselect`/`portageq` in `tests/real.sh`):
```
docker run --rm --memory 2g -v "$PWD:/src:ro" gentoo/stage3 bash -c 'cp -r /src /t && /t/tests/run.sh && /t/tests/real.sh'
```
## License
GPL-3.0-or-later. Every command is plain bash you can read.
