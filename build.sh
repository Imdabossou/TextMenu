#!/bin/sh
# Packs the widget into TextMenu-<version>.plasmoid, the file the KDE Store and kpackagetool6 take.
set -e
cd "$(dirname "$0")"
version=$(sed -n 's/.*"Version": "\(.*\)".*/\1/p' package/metadata.json)
out="$PWD/TextMenu-$version.plasmoid"
trap 'rm -f package/LICENSE' EXIT
cp LICENSE package/LICENSE
rm -f "$out"
(cd package && python3 -m zipfile -c "$out" metadata.json LICENSE contents)
echo "$out"
