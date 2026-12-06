#!/bin/bash
wofi --show drun
EXIT_CODE=$?

if [[ $EXIT_CODE -eq 10 ]]; then
    nwg-drawer
fi
