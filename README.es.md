[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# sunshine-tools-gentoo

Las herramientas de línea de comandos de Sunshine OS para los Suns basados en Gentoo: **Midra** (stage3 + Portage + KDE Plasma) y, junto a las herramientas de Arch, **Priorus** (base Arch, software de usuario mediante Portage / `sunshine-portage`). Los mismos nombres de comandos y el mismo aspecto que en Sol, de modo que `sunshine-doctor`, `sunshine-update`, `sunshine-snapshot`, `sunshine-backup` están donde esperas.

Estado: **0.1.1, scripts de calidad beta, probados con Portage simulado y en un contenedor Gentoo stage3; aún no ejecutados en un sistema Midra o Priorus instalado.** Midra es un Sun beta: se puede elegir en la Starmap, solo en línea, y la ruta de su instalador aún se está verificando.

| Comando | Qué hace aquí |
|---|---|
| `sunshine-doctor [--fix]` | Portage, make.conf, perfil, MAKEOPTS, binhost, árbol del repositorio, espacio en disco, enlace simbólico del kernel, archivo world, sistema de inicio |
| `sunshine-update [check\|run\|sync\|clean]` | `emaint sync`, luego `emerge --update --deep --newuse @world` con paquetes binarios primero cuando hay un binhost, `@preserved-rebuild`, vista previa de depclean. En Priorus se ejecuta antes la parte de Arch (`sunshine-update-run`) |
| `sunshine-update-check` | escribe `~/.cache/sunshine/update-state.json` para el widget de actualización |
| `sunshine-snapshot [list\|create\|delete\|rollback]` | puntos de restauración en btrfs (snapper si está instalado; si no, instantáneas de subvolumen de solo lectura); lo dice claramente cuando la raíz no es btrfs |
| `sunshine-kernel [list\|set\|install bin\|source\|clean]` | `eselect kernel`, kernels de distribución, `installkernel`, `eclean-kernel` |
| `sunshine-repos [list\|enable\|disable\|binhost\|sync]` | overlays mediante `eselect repository`, el host https de paquetes binarios en `binrepos.conf` |
| `sunshine-services` | OpenRC o systemd, detectado |
| `sunshine-drivers [detect\|suggest\|--write]` | `VIDEO_CARDS` según la GPU detectada, escrito en `make.conf.d/sunshine-video.conf` solo si se pide |
| `sunshine-health [--scan]`, `sunshine-fix` | resumen / JSON; las reparaciones seguras (bibliotecas preservadas, revdep-rebuild, eclean-dist) |
| `sunshine-backup`, `sunshine-visuals` | copia de seguridad de tus archivos con restic (igual que en Sol); fondos de pantalla |

No portado porque no aplica (véase la matriz en el repositorio de SunshineOS, `docs/tools-matrix.md`): `sunshine-fix-pacman`, `sunshine-pacnew`, `sunshine-keyring-ensure`, `sunshine-hold-explicit` (específicos de pacman); Portage se encarga de esas tareas.

## Instalación
```
git clone https://github.com/tak0dan/sunshine-tools-gentoo && cd sunshine-tools-gentoo
sudo make install            # PREFIX=/usr/local por defecto; se respetan DESTDIR y PREFIX
```
Requiere bash, coreutils, awk, sed, curl; opcional: `app-backup/restic`, `app-backup/snapper`, `app-portage/gentoolkit`, `app-eselect/eselect-repository`, `app-admin/eclean-kernel`, `sys-apps/pciutils`.
Ajustes: `~/.config/sunshine/tools.conf` o `/etc/sunshine/tools.conf` (`min_free_gb=`, `keep_kernels=`, `cozy=off`, `night=on|off`). El nombre del Sun sale de `/etc/sunshine/sun`.

## Pruebas
`tests/run.sh` (Portage simulado, cualquier Linux). Ejecución en contenedor (stage3, `eselect`/`portageq` reales en `tests/real.sh`):
```
docker run --rm --memory 2g -v "$PWD:/src:ro" gentoo/stage3 bash -c 'cp -r /src /t && /t/tests/run.sh && /t/tests/real.sh'
```
## Licencia
GPL-3.0-or-later. Cada comando es bash simple que puedes leer.
