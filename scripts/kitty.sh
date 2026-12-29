#!/bin/bash

SOCKET="unix:/tmp/kitty-single"

if ! [ -S /tmp/kitty-single ]; then
    /usr/bin/kitty --listen-on "$SOCKET" &
    exit
fi

/usr/bin/kitty @ --to "$SOCKET" launch --type=tab --cwd="$PWD"