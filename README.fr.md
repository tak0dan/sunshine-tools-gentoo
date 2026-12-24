[English](README.md) | [Українська](README.uk.md) | [Español](README.es.md) | [Français](README.fr.md)

# sunshine-tools-gentoo

Les outils en ligne de commande de Sunshine OS pour les Suns basés sur Gentoo : **Midra** (stage3 + Portage + KDE Plasma) et, à côté des outils Arch, **Priorus** (base Arch, logiciels utilisateur via Portage / `sunshine-portage`). Mêmes noms de commandes et même apparence que sur Sol, donc `sunshine-doctor`, `sunshine-update`, `sunshine-snapshot`, `sunshine-backup` sont là où vous les attendez.

État : **0.1.1, scripts de qualité bêta, testés avec un Portage simulé et dans un conteneur Gentoo stage3 ; pas encore exécutés sur un système Midra ou Priorus installé.** Midra est un Sun bêta : sélectionnable dans la Starmap, en ligne uniquement, et le chemin de son installateur est encore en cours de vérification.

| Commande | Ce qu'elle fait ici |
|---|---|
| `sunshine-doctor [--fix]` | Portage, make.conf, profil, MAKEOPTS, binhost, arbre du dépôt, espace disque, lien symbolique du noyau, fichier world, système d'init |
| `sunshine-update [check\|run\|sync\|clean]` | `emaint sync`, puis `emerge --update --deep --newuse @world` avec les paquets binaires d'abord lorsqu'un binhost existe, `@preserved-rebuild`, aperçu de depclean. Sur Priorus, la partie Arch (`sunshine-update-run`) s'exécute d'abord |
| `sunshine-update-check` | écrit `~/.cache/sunshine/update-state.json` pour le widget de mise à jour |
| `sunshine-snapshot [list\|create\|delete\|rollback]` | points de restauration sur btrfs (snapper s'il est installé, sinon instantanés de sous-volume en lecture seule) ; le dit clairement lorsque la racine n'est pas en btrfs |
| `sunshine-kernel [list\|set\|install bin\|source\|clean]` | `eselect kernel`, noyaux de la distribution, `installkernel`, `eclean-kernel` |
| `sunshine-repos [list\|enable\|disable\|binhost\|sync]` | overlays via `eselect repository`, l'hôte https de paquets binaires dans `binrepos.conf` |
| `sunshine-services` | OpenRC ou systemd, détecté |
| `sunshine-drivers [detect\|suggest\|--write]` | `VIDEO_CARDS` selon le GPU détecté, écrit dans `make.conf.d/sunshine-video.conf` uniquement sur demande |
| `sunshine-health [--scan]`, `sunshine-fix` | résumé / JSON ; les réparations sûres (bibliothèques préservées, revdep-rebuild, eclean-dist) |
| `sunshine-backup`, `sunshine-visuals` | sauvegarde restic de vos fichiers (comme sur Sol) ; fonds d'écran |

Non porté car sans objet (voir la matrice dans le dépôt SunshineOS, `docs/tools-matrix.md`) : `sunshine-fix-pacman`, `sunshine-pacnew`, `sunshine-keyring-ensure`, `sunshine-hold-explicit` (propres à pacman) ; Portage se charge de ces tâches.

## Installation
```
git clone https://github.com/tak0dan/sunshine-tools-gentoo && cd sunshine-tools-gentoo
sudo make install            # PREFIX=/usr/local par défaut ; DESTDIR et PREFIX sont respectés
```
Nécessite bash, coreutils, awk, sed, curl ; facultatif : `app-backup/restic`, `app-backup/snapper`, `app-portage/gentoolkit`, `app-eselect/eselect-repository`, `app-admin/eclean-kernel`, `sys-apps/pciutils`.
Réglages : `~/.config/sunshine/tools.conf` ou `/etc/sunshine/tools.conf` (`min_free_gb=`, `keep_kernels=`, `cozy=off`, `night=on|off`). Le nom du Sun vient de `/etc/sunshine/sun`.

## Tests
`tests/run.sh` (Portage simulé, tout Linux). Exécution en conteneur (stage3, vrais `eselect`/`portageq` dans `tests/real.sh`) :
```
docker run --rm --memory 2g -v "$PWD:/src:ro" gentoo/stage3 bash -c 'cp -r /src /t && /t/tests/run.sh && /t/tests/real.sh'
```
## Licence
GPL-3.0-or-later. Chaque commande est du bash simple que vous pouvez lire.
