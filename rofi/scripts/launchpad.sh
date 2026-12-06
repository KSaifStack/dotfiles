#!/bin/bash
if [[ "$1" == "" ]]; then
    echo "Open Fullscreen Grid"
else
    nwg-drawer -ovl -mt 100 -mb 100 -ml 250 -mr 250 &
fi
