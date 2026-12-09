#!/bin/sh
set -eu

cd "$(dirname -- "$0")"
device=${1:?Usage: stage-pw2.sh /path/to/Kindle}
if ! grep -q '^Kindle 5\.12\.2\.2 ' "$device/system/version.txt" || [ ! -d "$device/extensions" ]; then
    printf 'Expected a mounted Kindle on firmware 5.12.2.2 with KUAL.\n' >&2
    exit 1
fi

package="$PWD/build/pw2/kpvbooklet-fb2"
destination="$device/extensions/kpvbooklet-fb2"
test -s "$package/KPVBookletFB2.jar"
mkdir -p "$destination"
for file in KPVBookletFB2.jar install.sql uninstall.sql registry.sh config.xml menu.json; do
    cat "$package/$file" > "$destination/$file.new"
    mv -f "$destination/$file.new" "$destination/$file"
done
chmod +x "$destination/registry.sh"
sync
printf '%s\n' 'On the Kindle, choose Install FB2 Library Handler in KUAL, then restart.'
