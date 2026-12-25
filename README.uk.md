[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# sunshine-tools-gentoo

Консольні інструменти Sunshine OS для сонць на основі Gentoo: **Midra** (stage3 + Portage + KDE Plasma) і, поряд з інструментами Arch, **Priorus** (основа Arch, користувацьке програмне забезпечення через Portage / `sunshine-portage`). Ті самі назви команд і той самий вигляд, що й на Sol, тож `sunshine-doctor`, `sunshine-update`, `sunshine-snapshot`, `sunshine-backup` там, де ви їх очікуєте.

Стан: **0.1.1, скрипти якості beta, протестовані із заглушеним Portage та в контейнері Gentoo stage3; ще не запускалися на встановленій системі Midra чи Priorus.** Сама Midra — бета-сонце: її можна вибрати в Starmap, лише онлайн, шлях встановлення ще перевіряється.

| Команда | Що вона робить тут |
|---|---|
| `sunshine-doctor [--fix]` | Portage, make.conf, профіль, MAKEOPTS, binhost, дерево репозиторію, місце на диску, символічне посилання ядра, файл world, система ініціалізації |
| `sunshine-update [check\|run\|sync\|clean]` | `emaint sync`, потім `emerge --update --deep --newuse @world` спершу з бінарними пакетами, коли binhost існує, `@preserved-rebuild`, попередній перегляд depclean. На Priorus спочатку виконується частина Arch (`sunshine-update-run`) |
| `sunshine-update-check` | записує `~/.cache/sunshine/update-state.json` для віджета оновлення |
| `sunshine-snapshot [list\|create\|delete\|rollback]` | точки відновлення на btrfs (snapper, якщо встановлено, інакше знімки підтомів лише для читання); чесно повідомляє, коли корінь не на btrfs |
| `sunshine-kernel [list\|set\|install bin\|source\|clean]` | `eselect kernel`, ядра дистрибутива, `installkernel`, `eclean-kernel` |
| `sunshine-repos [list\|enable\|disable\|binhost\|sync]` | оверлеї через `eselect repository`, https-хост бінарних пакетів у `binrepos.conf` |
| `sunshine-services` | OpenRC або systemd, визначається автоматично |
| `sunshine-drivers [detect\|suggest\|--write]` | `VIDEO_CARDS` за виявленим GPU, записується до `make.conf.d/sunshine-video.conf` лише на запит |
| `sunshine-health [--scan]`, `sunshine-fix` | підсумок / JSON; безпечні виправлення (збережені бібліотеки, revdep-rebuild, eclean-dist) |
| `sunshine-backup`, `sunshine-visuals` | резервна копія ваших файлів через restic (як на Sol); шпалери |

Не портовано, бо не застосовні (див. матрицю в репозиторії SunshineOS, `docs/tools-matrix.md`): `sunshine-fix-pacman`, `sunshine-pacnew`, `sunshine-keyring-ensure`, `sunshine-hold-explicit` (специфічні для pacman); ці завдання виконує Portage.

## Встановлення
```
git clone https://github.com/tak0dan/sunshine-tools-gentoo && cd sunshine-tools-gentoo
sudo make install            # PREFIX=/usr/local типово; DESTDIR і PREFIX враховуються
```
Потрібні bash, coreutils, awk, sed, curl; необов'язково: `app-backup/restic`, `app-backup/snapper`, `app-portage/gentoolkit`, `app-eselect/eselect-repository`, `app-admin/eclean-kernel`, `sys-apps/pciutils`.
Налаштування: `~/.config/sunshine/tools.conf` або `/etc/sunshine/tools.conf` (`min_free_gb=`, `keep_kernels=`, `cozy=off`, `night=on|off`). Назва сонця береться з `/etc/sunshine/sun`.

## Тести
`tests/run.sh` (заглушений Portage, будь-який Linux). Запуск у контейнері (stage3, справжні `eselect`/`portageq` у `tests/real.sh`):
```
docker run --rm --memory 2g -v "$PWD:/src:ro" gentoo/stage3 bash -c 'cp -r /src /t && /t/tests/run.sh && /t/tests/real.sh'
```
## Ліцензія
GPL-3.0-or-later. Кожна команда — звичайний bash, який можна прочитати.
