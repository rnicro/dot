#!/bin/sh

#it has no use. kept for dwl only

#pipewire 2>&1 & pipewire-pulse 2>&1 & wireplumber 2>&1 &
brightnessctl -q set 20%
exec dwl
