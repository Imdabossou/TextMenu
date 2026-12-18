has() { dbus-send --session --print-reply --dest=org.freedesktop.DBus / org.freedesktop.DBus.ListNames | grep -q "$1"; }
shot 0-idle
context 178 24; shot 1-context; click 290 50; shot 2-config
for y in 265 385 415 325; do click 850 226; shot 3-presets-$y; click 836 $y; shot 4-added-$y; done
click 818 720; shot 5-closed
click 178 24; shot 6-menu
# Only ever opens the prompts and cancels them. The prompt darkens the whole screen, so wait for that before pressing Escape.
dark() { spectacle -b -n -f -o $O/now.png >/dev/null 2>&1; [ "$(magick $O/now.png -colorspace gray -format '%[fx:mean<0.15]' info:)" = 1 ]; }
try() { click 180 $2; check "$1 asks first" dark; shot "7-$1"; xdotool key Escape; check "$1 can be cancelled" '! has org.kde.LogoutPrompt && ! dark'; click 178 24; shot "8-after-$1"; }
try Restart 100; try PowerOff 129; try LogOut 161
click 180 68; check "System Settings opens" 'has systemsettings'; shot 9-settings
