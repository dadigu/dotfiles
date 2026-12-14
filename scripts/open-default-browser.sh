#!/bin/sh
# Focus/launch whatever macOS has set as the default browser (System Settings → Desktop & Dock).
# Used by the browser hotkeys in skhd, aerospace and leader-key, so switching browsers needs no dotfile edits.
app=$(osascript -l JavaScript -e 'ObjC.import("AppKit"); $.NSWorkspace.sharedWorkspace.URLForApplicationToOpenURL($.NSURL.URLWithString("https://example.com")).path.js')
open -a "$app"
