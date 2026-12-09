#!/bin/sh
set -eu

cd "$(dirname -- "$0")"
ebook=${KINDLE_EBOOK:?Set KINDLE_EBOOK to a local copy of the Kindle ebook SDK}
output="$PWD/build/pw2"
classes=$(mktemp -d)
trap 'rm -rf "$classes"' EXIT
trap 'exit 1' HUP INT TERM

classpath="$ebook/booklet/*:$ebook/lib/*"
javac -source 8 -target 8 -encoding UTF-8 -cp "$classpath" -d "$classes" \
    src/com/github/chrox/kpvbooklet/FB2Booklet.java \
    src/com/github/chrox/kpvbooklet/util/Log.java
printf 'Main-Class: com.github.chrox.kpvbooklet.FB2Booklet\n' > "$classes/manifest"
mkdir -p "$output/kpvbooklet-fb2"
jar cfm "$output/kpvbooklet-fb2/KPVBookletFB2.jar" "$classes/manifest" -C "$classes" com
cp pw2/config.xml pw2/menu.json pw2/registry.sh pw2/install.sql pw2/uninstall.sql "$output/kpvbooklet-fb2/"
printf '%s\n' "$output/kpvbooklet-fb2"
