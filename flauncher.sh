#!/bin/bash

PREFIX_DIR="$HOME/wineprefixes/flstudio"
ARCH="win64"
FL_PATH="C:/Program Files/Image-Line/FL Studio/"
SOUND_BACKEND="alsa" # can be alsa, pipewire-pulse, etc.

export WINEARCH=$ARCH
export WINEPREFIX="$PREFIX_DIR"

create_prefix() {
    mkdir -p "$PREFIX_DIR"
    echo "Creating a new Wine prefix for FL Studio at: $WINEPREFIX"
    echo "Architecture: $WINEARCH"
    winecfg

    if [ "$SOUND_BACKEND" == "alsa" ]; then
        echo ""
        echo "Configuring ALSA audio backend with winetricks..."
        winetricks -q sound=alsa
    else
        echo ""
        echo "Skipping ALSA configuration (SOUND_BACKEND=$SOUND_BACKEND)."
    fi

    echo ""
    echo "✅ FL Studio prefix created with audio backend: $SOUND_BACKEND"
    echo "To install FL Studio, run:"
    echo "  $0 --runexe setup_flstudio.exe"
    echo "Make sure to install it to \"$FL_PATH\""
}

run_exe() {
    if [ -z "$1" ]; then
        echo "❌ No executable specified!"
        exit 1
    fi
    echo "Running '$1' in prefix: $WINEPREFIX"
    wine "$@"
}

# Ensure prefix exists
if [ ! -d "$PREFIX_DIR" ]; then
    echo "⚠️ Prefix not found, creating..."
    create_prefix
fi

# CLI arguments
if [ "$1" == "--runexe" ]; then
    shift
    run_exe "$@"

elif [ "$1" == "--deleteprefix" ]; then
    echo "⚠️ Deleting Wine prefix at $PREFIX_DIR ..."
    rm -rf "$PREFIX_DIR"
    echo "✅ Prefix deleted."

elif [ "$1" == "--recreateprefix" ]; then
    echo "⚠️ Deleting old prefix at $PREFIX_DIR ..."
    rm -rf "$PREFIX_DIR"
    echo "♻️  Recreating prefix..."
    create_prefix

elif [ $# -eq 0 ]; then
    echo "Launching FL Studio..."
    wine "${FL_PATH}FL.exe"

else
    echo "Usage:"
    echo "  $0                   -> Run FL Studio"
    echo "  $0 --runexe file     -> Run a specific exe inside the prefix"
    echo "  $0 --deleteprefix    -> Delete the current Wine prefix"
    echo "  $0 --recreateprefix  -> Delete and recreate the Wine prefix"
fi
