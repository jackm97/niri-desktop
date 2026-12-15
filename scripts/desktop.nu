#!/usr/bin/env nu
#
# Start the desktop from a text console.

# The command that starts the desktop. Refuses when a graphical session is
# already running, which is when WAYLAND_DISPLAY or DISPLAY is set.
export def desktop-command [
    --environment: record
]: nothing -> list<string> {
    let vars = ($environment | default $env)
    for name in [WAYLAND_DISPLAY DISPLAY] {
        if not (($vars | get -o $name | default "") | is-empty) {
            error make {msg: $"desktop: ($name) is set, so a graphical session is already running; start the desktop from a text console"}
        }
    }
    [niri --session]
}

def main [] {
    let command = (desktop-command)
    exec ($command | first) ...($command | skip 1)
}
