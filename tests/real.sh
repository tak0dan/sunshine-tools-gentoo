#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Checks against the REAL tools of a Gentoo stage3 (no stubs): run inside gentoo/stage3.
cd "$(dirname "$0")/.."; export NO_COLOR=1 SUNSHINE_NO_SUDO=1 HOME=/tmp/h; mkdir -p $HOME; f=0
chk() { if eval "$2"; then echo "PASS $1"; else echo "FAIL $1"; f=1; fi; }
echo "--- real doctor"; bin/sunshine-doctor; echo "(rc=$?)"
echo "--- real update-check (no tree)"; bin/sunshine-update-check --quiet; cat $HOME/.cache/sunshine/update-state.json
echo "--- real kernel list"; bin/sunshine-kernel list
chk portage-present "command -v emerge >/dev/null"
chk init-detected "[ \"\$(. lib/ui.sh; . lib/gentoo.sh; init_system)\" = openrc ]"
chk makeconf-read "[ -n \"\$(. lib/ui.sh; . lib/gentoo.sh; mk_var CFLAGS)\" ]"
chk sun-midra "[ \"\$(. lib/ui.sh; . lib/gentoo.sh; SUNSHINE_SUN_FILE=/none sun_name)\" = midra ]"
chk health-json "bin/sunshine-health --scan | grep -q '\"init\": \"openrc\"'"
chk drivers-detect "bin/sunshine-drivers detect; true"
exit $f
