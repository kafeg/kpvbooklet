KPVBooklet for Kindle Touch, Kindle Paperwhite, New Kindle and Kindle Voyage
======================================

KPVBooklet is a Kindle booklet for starting KoReader/HackedUpReader
and updating last access and percentage finished information
in Kindle content catalog entry of the opened document. 

User can switch the open type in KUAL KPVBooklet extentions.

KPVBooklet is licensed under the MIT license. See the file
LICENSE for more details.

## Paperwhite 2 with firmware 5.12.2.2

This fork adds a dedicated FB2 handler for a Paperwhite 2 with working KUAL
and [HackedUpReader](https://github.com/kafeg/HackedUpReader/tree/pw2-5.12)
at `/mnt/us/hackedupreader/bin/cr3`. The handler passes the selected FB2
path directly to the reader and returns to the Kindle library when it exits.
It registers the Kindle scanner's existing generic extractor for `.fb2`
and leaves the PDF and TXT associations in place. This handler is for
uncompressed `.fb2` files.

### Build and stage

Use a JDK capable of targeting Java 8 and a local copy of the
`/opt/amazon/ebook` JARs from your own Kindle. The build expects the
`booklet/` and `lib/` folders under `KINDLE_EBOOK`. The SDK stays on
the build machine.

```sh
KINDLE_EBOOK=/absolute/path/to/local/kindle-ebook ./build-pw2.sh
./stage-pw2.sh /Volumes/Kindle
```

This adds `extensions/kpvbooklet-fb2` to the USB volume. Eject and
disconnect USB, then choose **Install FB2 Library Handler** in KUAL.
The action uses the current KUAL user's permissions to update the application
registry and install the JAR. It saves an on-device registry backup to
`/var/local/kpvbooklet-fb2-appreg-before-install.db`.

Restart the Kindle after installation. Put an FB2 in `documents/` for
the library test. After disconnecting USB, check the downloaded books
in the Kindle library and tap the file. For a file that was on the device
before registration, reconnect USB and give the test copy a fresh filename
to trigger a scan.

### Rollback and diagnostics

Choose **Remove FB2 Library Handler** in KUAL and restart. The uninstaller
removes the fork's registry entries and JAR. It leaves books and the
HackedUpReader installation in place.

Install and removal report to
`extensions/kpvbooklet-fb2/registry.log` on the USB volume. The booklet
writes launch and exit information on the Kindle to `/tmp/kpvbooklet.log`.
