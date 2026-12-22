#!/usr/bin/env bash
# SPDX-License-Identifier: GPL-3.0-or-later
# Behaviour tests with stubbed portage tools; works on any Linux (host or the Gentoo stage3 container). Exits 1 on any FAIL.
cd "$(dirname "$0")/.."; ROOT=$PWD; pass=0; fail=0
T=$(mktemp -d); trap 'rm -rf "$T"' EXIT
export HOME=$T/home XDG_CONFIG_HOME=$T/home/.config; mkdir -p "$HOME" "$T/p/make.conf.d" "$T/repos/gentoo/profiles"; export STUB_LOG=$T/log; : > "$STUB_LOG"
export PATH=$ROOT/tests/stubs:$PATH NO_COLOR=1 SUNSHINE_NO_SUDO=1 SUNSHINE_PORTAGE_CONF=$T/p SUNSHINE_REPOS=$T/repos SUNSHINE_SUN_FILE=$T/sun SUNSHINE_CONF_SYS=$T/tools.conf SUNSHINE_REPORT=$T/world SUNSHINE_SYSTEMD_DIR=$T/nosystemd
echo midra > "$T/sun"; printf 'MAKEOPTS="-j4"\n' > "$T/p/make.conf"; ln -s "$T/repos/gentoo/profiles" "$T/p/make.profile"; printf 'app-misc/a\napp-misc/b\n' > "$T/world"
t() { local name=$1 want=$2; shift 2; local out; out=$("$@" 2>&1); local rc=$?
  if [[ $out == *"$want"* ]]; then pass=$((pass+1)); echo "PASS $name"; else fail=$((fail+1)); echo "FAIL $name (rc=$rc)"; echo "$out" | sed 's/^/     /'; fi; }
logged() { if grep -q -- "$2" "$STUB_LOG"; then pass=$((pass+1)); echo "PASS $1"; else fail=$((fail+1)); echo "FAIL $1 (no '$2' in log)"; sed 's/^/     /' "$STUB_LOG"; fi; }
B=$ROOT/bin
t doctor-ok "MAKEOPTS=-j4" $B/sunshine-doctor
t doctor-nobinhost "no binhost" $B/sunshine-doctor
t doctor-world "world file: 2 packages" $B/sunshine-doctor
t doctor-kernel "kernel symlink" $B/sunshine-doctor
rm "$T/p/make.profile"; t doctor-noprofile "1 problem(s)" bash -c "$B/sunshine-doctor 2>&1; true"; ln -s "$T/repos/gentoo/profiles" "$T/p/make.profile"
t repos-binhost-bad "must be https" $B/sunshine-repos binhost http://x
t repos-binhost-set "binhost set" $B/sunshine-repos binhost https://example.org/binpkgs
t doctor-binhost "binary package host is configured" $B/sunshine-doctor
: > "$STUB_LOG"; t update-check "2 package(s) would be updated" $B/sunshine-update check
logged update-check-binpkg "--getbinpkg"
: > "$STUB_LOG"; t update-run "update finished" $B/sunshine-update run
logged update-run-sync "emaint sync -a"; logged update-run-world "emerge --update --deep --newuse"
STUB_FAIL="emerge --update" t update-fail "keeps running on what is installed" $B/sunshine-update run
t update-clean "old source files cleaned" $B/sunshine-update clean; logged update-clean-call "--depclean"
t update-usage "sunshine-update [check" $B/sunshine-update bogus
t uc-json '"state": "dot"' env SUNSHINE_RELEASE_URL=file:///nonexistent $B/sunshine-update-check
t uc-count '"packages": 2' cat "$HOME/.cache/sunshine/update-state.json"
SUNSHINE_FSTYPE=ext2/ext3 t snap-notbtrfs "not btrfs" $B/sunshine-snapshot list
export SUNSHINE_FORCE_BTRFS=1 SUNSHINE_SNAPDIR=$T/snaps
t snap-create "restore point nightly created" $B/sunshine-snapshot create nightly
t snap-badname "letters, digits" $B/sunshine-snapshot create 'a b'
logged snap-btrfs-call "btrfs subvolume snapshot -r /"
t snap-rollback-nosnapper "needs snapper" $B/sunshine-snapshot rollback 1
t kernel-list "Kernels" $B/sunshine-kernel list
t kernel-set-bad "must be a number" $B/sunshine-kernel set x
t kernel-install "gentoo-kernel-bin installed" $B/sunshine-kernel install bin
logged kernel-install-call "gentoo-kernel-bin"
t kernel-install-src "gentoo-kernel installed" $B/sunshine-kernel install source
t kernel-install-bad "bin or source" $B/sunshine-kernel install nonsense
mkdir -p "$T/sd"; t services-openrc "enable" env SUNSHINE_SYSTEMD_DIR=$T/nosystemd $B/sunshine-services enable sshd
logged services-rcupdate "rc-update add sshd default"
printf '00:02.0 VGA compatible controller [0300]: AMD/ATI Navi 23\n' > "$T/lspci"
SUNSHINE_LSPCI_FILE=$T/lspci t drivers-suggest 'VIDEO_CARDS="amdgpu radeonsi"' $B/sunshine-drivers suggest
SUNSHINE_LSPCI_FILE=$T/lspci t drivers-write "sunshine-video.conf" $B/sunshine-drivers --write
t drivers-file 'VIDEO_CARDS="amdgpu radeonsi"' cat "$T/p/make.conf.d/sunshine-video.conf"
t health-json '"world": 2' $B/sunshine-health --scan
t health "Sunshine health" $B/sunshine-health
t fix-yes "preserved libraries rebuilt" $B/sunshine-fix --yes
logged fix-revdep "revdep-rebuild -q"
t backup-usage "sunshine-backup init PATH" $B/sunshine-backup
mkdir -p "$T/w"; touch "$T/w/dawn.png"; SUNSHINE_WALLPAPERS=$T/w t visuals-list "dawn.png" $B/sunshine-visuals list
echo priorus > "$T/sun"; t priorus-label "priorus" $B/sunshine-doctor
echo "passed $pass failed $fail"; [ $fail = 0 ]
