#env LOCK=
# A stand-in systemctl, so "Sleep" only leaves a note.
mkdir -p $HOME/bin; printf '#!/bin/sh\necho "$@" >>$HOME/slept\n' >$HOME/bin/systemctl; chmod +x $HOME/bin/systemctl
locked() { dbus-send --session --print-reply --dest=org.freedesktop.ScreenSaver /ScreenSaver org.freedesktop.ScreenSaver.GetActive | grep -q 'true'; }
shot 0-idle
context 178 24; shot 1-context; click 290 50; shot 2-config
for y in 295 355; do click 850 226; shot 3-presets-$y; click 836 $y; shot 4-added-$y; done
click 818 720; shot 5-closed
click 178 24; shot 6-menu; click 180 100; check "Sleep asks systemd to suspend" 'grep -qx suspend $HOME/slept 2>/dev/null'
check "not locked yet" '! locked'
click 178 24; shot 7-menu; click 180 68; check "Lock Screen locks" locked
