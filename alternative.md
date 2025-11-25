https://github.com/keepassxreboot/keepassxc-browser/issues/1631#issuecomment-1153736766

There is a WIP pull request that will add support for interacting with native messaging hosts across sandboxed app (snap and flatpak) boundaries, flatpak/xdg-desktop-portal#705

Until it's ready and supported in browsers, I came up with this workaround for connecting flatpaked Firefox with flatpaked KeePassXC (should be applicable to Chromium-based, too):

1. Granted the browser access to KeePassXC flatpak app and KDE runtime installations, and to the KeePassXC proxy socket:

   ```sh
   flatpak override --user \
     --filesystem={/var/lib,xdg-data}/flatpak/{app/org.keepassxc.KeePassXC,runtime/org.kde.Platform}:ro \
     --filesystem=xdg-run/app/org.keepassxc.KeePassXC:create \
     org.mozilla.firefox
   ```

1. Created a wrapper script that will launch the official keepassxc-proxy from KeePassXC flatpak, at a path accessible by the Firefox flatpak, e.g.

   ```sh
   ~/.var/app/org.mozilla.firefox/data/bin/keepassxc-proxy-wrapper.sh
   ```

   This script requires Flatpak 1.12 or newer.

   ```bash
   #!/bin/bash

   APP_REF="org.keepassxc.KeePassXC/x86_64/stable"

   for inst in "$HOME/.local/share/flatpak" "/var/lib/flatpak"; do
       if [ -d "$inst/app/$APP_REF" ]; then
           FLATPAK_INST="$inst"
   break
   fi
   done
   [ -z "$FLATPAK_INST" ] && exit 1

   APP_PATH="$FLATPAK_INST/app/$APP_REF/active"

   RUNTIME_REF=$(awk -F'=' '$1=="runtime" { print $2 }' < "$APP_PATH/metadata")
   RUNTIME_PATH="$FLATPAK_INST/runtime/$RUNTIME_REF/active"

   exec flatpak-spawn \
   --env=LD_LIBRARY_PATH=/app/lib \
   --app-path="$APP_PATH/files" \
       --usr-path="$RUNTIME_PATH/files" \
   -- keepassxc-proxy "$@"
   ```

   Fun fact: this script makes use of the mechanism initially implemented for Steam flatpak to allow it launching Proton containers; now it allows Firefox flatpak to launch KeePassXC container.

1. Put the native messaging host json manifest to a the path where flatpaked Firefox will look for it, e.g.

   ```sh
   ~/.var/app/org.mozilla.firefox/.mozilla/native-messaging-hosts/org.keepassxc.keepassxc_browser.json
   ```

   and edited its contents to launch the previously created wrapper, e.g.

   ```json
   {
     "allowed_extensions": ["keepassxc-browser@keepassxc.org"],
     "description": "KeePassXC integration with native messaging support",
     "name": "org.keepassxc.keepassxc_browser",
     "path": "/home/username/.var/app/org.mozilla.firefox/data/bin/keepassxc-proxy-wrapper.sh",
     "type": "stdio"
   }
   ```

@rugk may be interested in updating their guide to use the official keepassxc-proxy instead of the keepassxc-proxy-rust that appears to work unstable.
