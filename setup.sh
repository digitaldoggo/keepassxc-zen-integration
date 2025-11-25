# give zen browser permission to run executables
flatpak override --user --talk-name=org.freedesktop.Flatpak app.zen_browser.zen

# give zen browser permission to the firefox native message hosts
flatpak override --user --filesystem=~/.mozilla/native-messaging-hosts app.zen_browser.zen

ZEN_CONFIG_DIR=~/.var/app/app.zen_browser.zen
HELPER_FILE=$ZEN_CONFIG_DIR/data/bin/keepassxc-helper

# create proxy helper
cat << EOF > $HELPER_FILE
#!/bin/sh
exec flatpak-spawn --host /usr/bin/keepassxc-proxy "$@"
EOF

# make executable
chmod +x $HELPER_FILE
