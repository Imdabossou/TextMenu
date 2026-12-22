xdotool mousemove 640 600; shot 0-idle
top() { spectacle -b -n -f -o $O/now.png >/dev/null 2>&1; magick $O/now.png -crop 400x30+0+10 +repage rgb:- | md5sum; }
A=$(top); js 'panels()[0].hiding="autohide"' >/dev/null; check "panel hides" '[ "$(top)" != "$A" ]'; shot 1-hidden; H=$(top)
push() { for i in 1 2 3 4 5 6 7 8; do xdotool mousemove 178 $((i%2*2)); sleep 0.04; done; }
check "panel comes back" 'push; [ "$(top)" != "$H" ]'; xdotool mousemove 178 24; shot 2-shown; click 178 24; shot 3-menu
