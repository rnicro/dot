#!/bin/sh

prev=""

emit() {
    if bluetoothctl show 2>/dev/null | grep -q 'Powered: yes'; then
        powered=true
        devs=$(bluetoothctl devices Connected 2>/dev/null)
        if [ -n "$devs" ]; then
            count=$(printf '%s\n' "$devs" | wc -l)
            name=$(printf '%s\n' "$devs" | head -n1 | cut -d' ' -f3-)
        else
            count=0
            name=none
        fi
    else
        powered=false
        count=0
        name=off
    fi

    state="${powered}|${count}|${name}"
    if [ "$state" != "$prev" ]; then
        prev="$state"
        printf 'powered|bool|%s\nconnected|int|%d\nname|string|%s\n\n' \
            "$powered" "$count" "$name"
    fi
}

emit

dbus-monitor --system \
    "type='signal',sender='org.bluez',interface='org.freedesktop.DBus.Properties',member='PropertiesChanged'" \
    2>/dev/null |
    while IFS= read -r line; do
        case "$line" in
            *'string "Powered"'*|*'string "Connected"'*)
                emit
                ;;
        esac
    done
