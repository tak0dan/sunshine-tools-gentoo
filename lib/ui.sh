# SPDX-License-Identifier: GPL-3.0-or-later
# Shared look of the Sunshine tools on every sun (same API as the Arch sunshine ui.sh, without the animation):
#   say ok bad warn sec      coloured lines;  loc TEXT  text (English only here);  sun_run "label" cmd...  run, then an ok line or the output and a fix hint
#   sun_conf KEY DEFAULT     reads KEY from ~/.config/sunshine/tools.conf then /etc/sunshine/tools.conf
# NO_COLOR, a non-terminal or TERM=dumb give plain text.
[ -n "${SUN_UI_LOADED:-}" ] && return 0; SUN_UI_LOADED=1
SUN_CONF_SYS=${SUNSHINE_CONF_SYS:-/etc/sunshine/tools.conf}
SUN_CONF_USER=${XDG_CONFIG_HOME:-${HOME:-/root}/.config}/sunshine/tools.conf
sun_conf() { local f v; for f in "$SUN_CONF_USER" "$SUN_CONF_SYS"; do [ -r "$f" ] && v=$(sed -n "s/^$1=//p" "$f" | tail -1) && [ -n "$v" ] && { printf '%s' "$v"; return; }; done; printf '%s' "$2"; }
SUN_COZY=$(sun_conf cozy on); SUN_NIGHT=0
case "$(sun_conf night auto)" in on) SUN_NIGHT=1;; off) ;; *) h=$(date +%H 2>/dev/null); [ -n "$h" ] && { [ "$((10#$h))" -ge 22 ] || [ "$((10#$h))" -lt 8 ]; } && SUN_NIGHT=1;; esac
if [ -t 1 ] && [ -z "${NO_COLOR:-}" ] && [ "${TERM:-dumb}" != dumb ] && [ "${TERM:-}" != linux ]; then
  B=$'\e[1m'; Y=$'\e[38;5;220m'; O=$'\e[38;5;208m'; G=$'\e[32m'; R=$'\e[31m'; D=$'\e[2m'; N=$'\e[0m'
  PINE=$'\e[38;2;156;207;216m'
else B=; Y=; O=; G=; R=; D=; N=; PINE=; fi
OKC=$G; BADI='✘ 🫖'; [ "$SUN_NIGHT" = 1 ] && { OKC=$PINE; BADI='✘ 🌑'; }
[ "$SUN_COZY" = off ] && BADI='✘'
loc() { printf '%s' "$*"; }
say()  { printf '%s\n' "$*"; }
ok()   { printf '%s✔%s %s\n' "$OKC" "$N" "$*"; }
bad()  { printf '%s%s%s %s\n' "$R" "$BADI" "$N" "$*" >&2; }
warn() { printf '%s!%s %s\n' "$O" "$N" "$*"; }
sec()  { printf '%s%s☀ %s%s\n' "$B" "$Y" "$*" "$N"; }
SUN_FIX_HINT=${SUN_FIX_HINT:-"Check the output above; sunshine-doctor --fix repairs what is safe."}
sun_run() { local label=$1 out; shift
  if out=$("$@" 2>&1); then ok "$label"; else bad "$label"; printf '%s\n' "$out" >&2; say "${D}$SUN_FIX_HINT${N}" >&2; return 1; fi; }
# sun_priv cmd... : run as root (sudo when needed)
sun_priv() { if [ "$(id -u)" -eq 0 ] || [ -n "${SUNSHINE_NO_SUDO:-}" ]; then "$@"; else sudo "$@"; fi; }
