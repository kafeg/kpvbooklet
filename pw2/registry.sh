#!/bin/sh
set -eu

package=$(CDPATH= cd -- "$(dirname -- "$0")" && pwd)
registry=/var/local/appreg.db
application=/var/local/kpvbooklet-fb2
jar="$application/KPVBookletFB2.jar"
backup=/var/local/kpvbooklet-fb2-appreg-before-install.db
log="$package/registry.log"
lock=/var/local/kpvbooklet-fb2.lock

exec > "$log" 2>&1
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
trap 'rm -f "$lock/candidate.jar" "$lock/previous.jar" "$lock/backup.db"; rmdir "$lock"' EXIT
trap 'exit 1' HUP INT TERM

if [ "$action" = install ]; then
    test -x /mnt/us/hackedupreader/bin/cr3
    test -s "$package/KPVBookletFB2.jar"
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
