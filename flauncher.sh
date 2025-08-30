#!/bin/bash

WINE_DIR="$HOME/.local/share/wine-ge-custom"
WINE_BIN="$WINE_DIR/bin/wine"
WINESERVER_BIN="$WINE_DIR/bin/wineserver"
PREFIX_DIR="$HOME/.local/share/wineprefixes/flstudio"
ARCH="win64"
FL_PATH="C:/Program Files/Image-Line/FL Studio/"
SOUND_BACKEND="alsa" # can be alsa, pipewire-pulse, etc.

export WINEARCH=$ARCH
export WINEPREFIX="$PREFIX_DIR"

install_custom_wine() {
    WINE_URL="https://github.com/GloriousEggroll/wine-ge-custom/releases/download/GE-Proton8-26/wine-lutris-GE-Proton8-26-x86_64.tar.xz"
    WINE_TARBALL="$(basename "$WINE_URL")"

    mkdir -p "$HOME/.local/share"
    cd "$HOME/.local/share"

    if [ ! -d "$WINE_DIR" ]; then
        echo "⬇️ Downloading Wine-GE-Custom..."
        wget -q --show-progress "$WINE_URL"

        echo "📦 Extracting $WINE_TARBALL ..."
        tar -xf "$WINE_TARBALL"
        rm "$WINE_TARBALL"

        # The tarball extracts to lutris-GE-Proton* (not wine-lutris-*)
        EXTRACTED_DIR=$(find . -maxdepth 1 -type d -name "lutris-GE-Proton*" | head -n 1)
        if [ -z "$EXTRACTED_DIR" ]; then
            echo "❌ Could not find extracted Wine-GE directory!"
            exit 1
        fi

        mv "$EXTRACTED_DIR" "$WINE_DIR"
        echo "✅ Installed Wine-GE-Custom to $WINE_DIR"
    else
        echo "✅ Wine-GE-Custom already installed at $WINE_DIR"
    fi
}

create_prefix() {
    mkdir -p "$PREFIX_DIR"
    echo "Creating a new Wine prefix for FL Studio at: $WINEPREFIX"
    echo "Architecture: $WINEARCH"
    "$WINE_BIN" winecfg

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
    "$WINE_BIN" "$@"
}

# Ensure that wine-ge is installed
if [ ! -d "$WINE_DIR" ]; then
    echo "⚠️ wine-ge-custom not found, installing..."
    install_custom_wine
fi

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
    "$WINE_BIN" "${FL_PATH}FL64.exe"

else
    echo "Usage:"
    echo "  $0                   -> Run FL Studio"
    echo "  $0 --runexe file     -> Run a specific exe inside the prefix"
    echo "  $0 --deleteprefix    -> Delete the current Wine prefix"
    echo "  $0 --recreateprefix  -> Delete and recreate the Wine prefix"
fi