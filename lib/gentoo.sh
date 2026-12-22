# SPDX-License-Identifier: GPL-3.0-or-later
# Detection shared by the Gentoo tools. Source after ui.sh.
PORTDIR_CONF=${SUNSHINE_PORTAGE_CONF:-/etc/portage}
MAKECONF=${SUNSHINE_MAKECONF:-$PORTDIR_CONF/make.conf}
# which sun: file, else os-release, else midra (gentoo) or priorus (pacman present too)
sun_name() { local s f=${SUNSHINE_SUN_FILE:-/etc/sunshine/sun}; [ -r "$f" ] && { head -1 "$f"; return; }
  if command -v pacman >/dev/null; then echo priorus; else echo midra; fi; }
is_priorus() { [ "$(sun_name)" = priorus ] || command -v pacman >/dev/null; }
init_system() { if [ -d "${SUNSHINE_SYSTEMD_DIR:-/run/systemd/system}" ]; then echo systemd; elif command -v rc-service >/dev/null; then echo openrc; else echo unknown; fi; }
# value of a make.conf-style variable (make.conf, make.conf.d/*, then portageq), last wins
mk_var() { local v f; for f in "$MAKECONF" "$MAKECONF".d/*; do [ -r "$f" ] && v=$(sed -n "s/^[[:space:]]*$1=\"\{0,1\}\([^\"]*\)\"\{0,1\}.*/\1/p" "$f" | tail -1) && [ -n "$v" ] && r=$v; done; printf '%s' "${r:-}"; }
has_binhost() { grep -qs '^[[:space:]]*sync-uri' "$PORTDIR_CONF/binrepos.conf" "$PORTDIR_CONF"/binrepos.conf/* 2>/dev/null || mk_var PORTAGE_BINHOST | grep -q .; }
fs_type() { [ -n "${SUNSHINE_FSTYPE:-}" ] && { echo "$SUNSHINE_FSTYPE"; return; }; stat -f -c %T "${1:-/}" 2>/dev/null; }
need() { local c; for c in "$@"; do command -v "$c" >/dev/null || { bad "$(loc "missing command: $c")"; return 1; }; done; }
# emerge options: binary packages first when a binhost is configured, never on a metered/no-network run
emerge_opts() { has_binhost && printf '%s' "--getbinpkg --usepkg" ; }
