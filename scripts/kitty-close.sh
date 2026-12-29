#!/bin/bash

SOCKET="unix:/tmp/kitty-single"

/usr/bin/kitty @ --to "$SOCKET" close-window