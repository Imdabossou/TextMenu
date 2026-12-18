#!/bin/bash
# Runs a private Plasma on a virtual screen with its own home, bus and runtime folder. Never touches the real desktop.
P=$(dirname "$(realpath "$0")"); T=$(mktemp -d); export P STEPS=${1:-steps} O=$P/out-${1:-steps} HOME=$T/home XDG_RUNTIME_DIR=$T/run
cd "$P"; export SCALE=1 EDGE=top THEME=light SETUP=setup.js LOCK=--no-lockscreen
# A steps file can change these with a line such as: #env THEME=dark
eval "$(sed -n "s/^#env //p" "$P/$STEPS.sh")"
mkdir -p $HOME/Downloads "$HOME/My Music" $HOME/.config $O; mkdir -m700 $XDG_RUNTIME_DIR; rm -f $O/*
unset DISPLAY WAYLAND_DISPLAY DBUS_SESSION_BUS_ADDRESS XDG_CONFIG_HOME XDG_DATA_HOME XDG_CACHE_HOME XDG_STATE_HOME XAUTHORITY
export PATH=$HOME/bin:$PATH
export QT_FORCE_STDERR_LOGGING=1 KWIN_SCREENSHOT_NO_PERMISSION_CHECKS=1 XDG_CURRENT_DESKTOP=KDE XDG_SESSION_TYPE=wayland KDE_FULL_SESSION=true KDE_SESSION_VERSION=6
printf '[Xwayland]\nXwaylandEisNoPrompt=true\n' >$HOME/.config/kwinrc
printf '[Module-kded_plasma_welcome]\nautoload=false\n' >$HOME/.config/kded6rc
printf '[General]\nLastSeenVersion=99.0.0\n' >$HOME/.config/plasma-welcomerc
# No system bus: nothing in here can reach logind and shut the real computer down.
export DBUS_SYSTEM_BUS_ADDRESS=unix:path=$T/no-system-bus
trap 'rm -rf "$T"' EXIT
kpackagetool6 -t Plasma/Applet -i $P/../package >/dev/null || exit 1
timeout -k 5 ${LIMIT:-75} dbus-run-session -- kwin_wayland --virtual --xwayland --width $((1280*SCALE)) --height $((800*SCALE)) $LOCK --exit-with-session "bash $P/inner.sh" >$O/kwin.log 2>&1
cat $O/result.log
! grep -q "^FAIL" $O/result.log && grep -q "^ok    plasmashell alive" $O/result.log
