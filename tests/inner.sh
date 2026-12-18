exec >$O/result.log 2>&1
dbus-update-activation-environment --all
[ $SCALE = 1 ] || kscreen-doctor output.Virtual-0.scale.$SCALE
[ $THEME = dark ] && plasma-apply-lookandfeel -a org.kde.breezedark.desktop
plasmashell --no-respawn >$O/shell.log 2>&1 & PS=$!
trap 'kill $PS 2>/dev/null' EXIT
js() { dbus-send --session --print-reply=literal --dest=org.kde.plasmashell /PlasmaShell org.kde.PlasmaShell.evaluateScript "string:$1" 2>&1; }
for _ in $(seq 300); do kill -0 $PS 2>/dev/null || { echo "plasmashell died"; exit 1; }; js 'print(panels().length)' | grep -qE '^ *[1-9]' && break; sleep 0.1; done
js "$(sed "s/@EDGE@/$EDGE/" $P/$SETUP)"
check() { for _ in $(seq 60); do eval "$2" && { echo "ok    $1"; return; }; sleep 0.1; done; echo "FAIL  $1"; }
shot() { local a b; for _ in $(seq 12); do spectacle -b -n -f -o $O/$1.png >/dev/null 2>&1; b=$(magick $O/$1.png rgb:- | md5sum); [ "$a" = "$b" ] && break; a=$b; done; echo "shot  $1"; }
click() { xdotool mousemove $1 $2; xdotool click ${3:-1}; }
# Right-clicks and waits for the menu, trying again if the panel was not ready for the click yet.
below() { spectacle -b -n -f -o $O/now.png >/dev/null 2>&1; magick $O/now.png -crop +0+$((48*SCALE)) +repage rgb:- | md5sum; }
context() {
  local before; xdotool mousemove $1 $2; before=$(below)
  for _ in 1 2 3 4 5; do xdotool click 3; for _ in $(seq 8); do [ "$(below)" != "$before" ] && return; done; done
  echo "FAIL  no context menu at $1 $2"
}
. $P/$STEPS.sh
check "plasmashell alive" 'kill -0 $PS'
echo "--- widget log"; grep -iE 'textmenu|Text Menu' $O/shell.log | sort -u | head -20
