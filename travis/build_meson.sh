#!/usr/bin/env bash

set -euo pipefail

PICS_URL=${PICS_URL:-""}
FIELDS_URL=${FIELDS_URL:-""}
COVERS_URL=${COVERS_URL:-""}
DISCORD_APP_ID=${DISCORD_APP_ID:-""}
UPDATE_URL=${UPDATE_URL:-""}
VCPKG_TRIPLET=${VCPKG_TRIPLET:-""}
BUILD_CONFIG=${BUILD_CONFIG:-"debug"}
MESON_CROSS_FILE=${MESON_CROSS_FILE:-""}
MESON_FLAGS=""

if [[ -f "NotoSansJP-Regular.otf" ]]; then
	MESON_FLAGS="$MESON_FLAGS -Dbundled-font=NotoSansJP-Regular.otf"
fi

if [[ -n "${MESON_CROSS_FILE:-""}" ]]; then
	MESON_FLAGS="$MESON_FLAGS --cross-file $MESON_CROSS_FILE"
fi

SOUND_BACKEND="sfml"

if [[ "$TARGET_OS" == "windows" ]]; then
	SOUND_BACKEND="miniaudio,sfml"
fi

if [[ "$TARGET_OS" == "ios" ]]; then
	SOUND_BACKEND="miniaudio"
fi

PROCS=""
if [[ "$TRAVIS_OS_NAME" == "macosx" ]]; then
    PROCS=$(sysctl -n hw.ncpu)
else
    PROCS=$(nproc)
fi

VCPKG_PATH=$(readlink -f $VCPKG_ROOT/installed/$VCPKG_TRIPLET)
LIBDIR=$VCPKG_PATH/lib
if [[ "$BUILD_CONFIG" == "release" && "$TARGET_OS" != "windows" ]]; then
	MESON_FLAGS="$MESON_FLAGS -Db_lto=true"
	if [[ "$TARGET_OS" != "macosx" && "$TARGET_OS" != "ios" ]]; then
		 MESON_FLAGS="$MESON_FLAGS -Db_lto_threads=$PROCS"
	fi
else
	LIBDIR=$VCPKG_PATH/debug/lib
fi

export PKG_CONFIG_PATH=$LIBDIR/pkgconfig/:$VCPKG_PATH/share/pkgconfig/
export PKG_CONFIG=pkg-config

meson setup $MESON_FLAGS -Dbuildtype=$BUILD_CONFIG -Dprefer_static=true -Db_ndebug=true -Ddynamic-core=true -Dsound=$SOUND_BACKEND -Dpics=$PICS_URL -Dfields=$FIELDS_URL -Dcovers=$COVERS_URL -Ddiscord=$DISCORD_APP_ID -Dupdate-url=$UPDATE_URL build

meson compile -C build
