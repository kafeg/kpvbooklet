#!/bin/sh
set -eu

package=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
registry=/var/local/appreg.db
application=/var/local/kpvbooklet-fb2
jar="$application/KPVBookletFB2.jar"
backup=/var/local/kpvbooklet-fb2-appreg-before-install.db
log="$package/registry.log"
lock=/var/local/kpvbooklet-fb2.lock
locked=0

exec > "$log" 2>&1
printf 'FB2 registry script started, UID %s\n' "$(id -u)"

show_status() {
    result=$?
    if [ "$locked" -eq 1 ]; then
        rm -f "$lock/candidate.jar" "$lock/previous.jar" "$lock/backup.db"
        rmdir "$lock"
    fi
    if [ "$result" -eq 0 ]; then
        message='FB2 setup complete. Restart Kindle.'
    else
        message='FB2 setup failed. Connect USB.'
    fi
    printf '%s\n' "$message"
    if command -v eips >/dev/null 2>&1; then
        eips 1 36 "$message" || :
    fi
}

trap show_status EXIT
trap 'exit 1' HUP INT TERM

case "${1:-}" in
    install|uninstall) action=$1 ;;
    *) printf 'Usage: %s {install|uninstall}\n' "$0"; exit 2 ;;
esac

if [ "$(cut -d ' ' -f 2 /etc/prettyversion.txt)" != 5.12.2.2 ]; then
    printf 'This package targets firmware 5.12.2.2.\n'
    exit 1
fi
if [ ! -w "$registry" ] || [ ! -w /var/local ]; then
    printf 'The current user cannot write the application registry.\n'
    exit 1
fi

mkdir "$lock"
locked=1

if [ "$action" = install ]; then
    if [ ! -x /mnt/us/hackedupreader/bin/cr3 ] || [ ! -s "$package/KPVBookletFB2.jar" ]; then
        printf 'Missing HackedUpReader executable or KPVBooklet JAR.\n'
        exit 1
    fi
    if [ ! -s "$backup" ]; then
        (umask 077; sqlite3 -batch "$registry" ".backup $lock/backup.db")
        mv "$lock/backup.db" "$backup"
    fi
    mkdir -p "$application"
    cp "$package/KPVBookletFB2.jar" "$lock/candidate.jar"
    chmod 0644 "$lock/candidate.jar"
    if [ -f "$jar" ]; then
        cp -p "$jar" "$lock/previous.jar"
    fi
    mv -f "$lock/candidate.jar" "$jar"
    if ! sqlite3 -batch "$registry" < "$package/install.sql"; then
        if [ -f "$lock/previous.jar" ]; then
            mv -f "$lock/previous.jar" "$jar"
        else
            rm -f "$jar"
        fi
        exit 1
    fi
else
    sqlite3 -batch "$registry" < "$package/uninstall.sql"
    rm -f "$jar"
    if [ -d "$application" ]; then
        rmdir "$application"
    fi
fi

sync
printf 'Completed %s. Restart the Kindle to reload its application registry.\n' "$action"
