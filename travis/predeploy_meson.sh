#!/usr/bin/env bash

# Packages just the binaries into deploy

set -euxo pipefail

TARGET_OS=${TARGET_OS:-$TRAVIS_OS_NAME}
PLATFORM=${1:-$TARGET_OS}
ARCH=${ARCH:-""}
OBJCOPY="objcopy"
STRIP="strip"

function copy_if_exists {
    if [[ -f build/gframe/$1 ]]; then
        cp build/gframe/$1 deploy
    fi
}

function copy_compressed_if_exists {
    if [[ -f build/gframe/$1 ]]; then
		tar -Jcvf deploy/$1.tgx -C build/gframe $1
    fi
}

function compress_if_exist {
    if [[ -f build/gframe/$1 ]]; then
		if [[ -n "${CV2PDB:-""}" ]]; then
			# upx doesn't like binaries touched by cv2pdb
			./upx deploy/$1 -o deploy/compressed-$1 --force
		else
			./upx deploy/$1 -o deploy/compressed-$1
		fi
    fi
}

function strip_if_exists {
    if [[ -f build/gframe/$1 ]]; then
		$OBJCOPY --only-keep-debug build/gframe/$1 build/gframe/$1.debug
        $STRIP --strip-debug --strip-unneeded  build/gframe/$1
		$OBJCOPY --add-gnu-debuglink=build/gframe/$1.debug build/gframe/$1
		tar -Jcvf deploy/$1.debug.tgx -C build/gframe $1.debug
		if [[ -n "${CV2PDB:-""}" ]]; then
			PDBNAME=`echo "$1" | cut -d'.' -f1`.pdb
			$CV2PDB -p$PDBNAME build/gframe/$1
		fi
    fi
}

function bundle_if_exists {
    if [[ -f build/gframe/$1.app ]]; then
        mkdir -p deploy/$1.app/Contents/MacOS
        # Binary seems to be incorrectly named with the current premake
        cp build/gframe/$1.app deploy/$1.app/Contents/MacOS/EDOPro
        # dylibbundler -x deploy/$1.app/Contents/MacOS/$1 -b -d deploy/$1.app/Contents/Frameworks/ -p @executable_path/../Frameworks/ -cd

        mkdir -p deploy/$1.app/Contents/Resources
        cp gframe/ygopro.icns deploy/$1.app/Contents/Resources/edopro.icns
        cp gframe/Info.plist deploy/$1.app/Contents/Info.plist

        if [[ -f build/gframe/discord-launcher ]]; then
            mkdir -p deploy/$1.app/Contents/MacOS/discord-launcher.app/Contents/MacOS
            # Binary is named correctly and does not require external dylibs
            cp build/gframe/discord-launcher deploy/$1.app/Contents/MacOS/discord-launcher.app/Contents/MacOS
            defaults write "$PWD/deploy/$1.app/Contents/MacOS/discord-launcher.app/Contents/Info.plist" "CFBundleIdentifier" "io.github.edo9300.$1.discord"
        fi
    fi
}

function bundle_if_exists_ios {
    if [[ -f build/gframe/$1.app ]]; then
        mkdir -p deploy/$1.app
        # Binary seems to be incorrectly named with the current premake
        cp build/gframe/$1.app deploy/$1.app/$1

        # Fakesign binary
        ldid -S deploy/$1.app/$1

        cp -r ios-assets/* deploy/$1.app/
        cp gframe/ios-Info.plist deploy/$1.app/Info.plist

        mkdir -p deploy/Payload
        cp -r deploy/$1.app deploy/Payload/EDOPro.app

        rcodesign sign deploy/Payload/EDOPro.app

        cd deploy
        zip -0 -y -r EDOPro.ipa Payload
        rm -rf Payload
        cd ..
    fi
}

mkdir -p deploy

if [[ "$PLATFORM" == "windows" ]]; then
	if [[ -n "${MINGW_LITE_VARIANT:-""}" ]]; then
		strip_if_exists ygopro.exe
	fi
	copy_if_exists ygopro.exe
	compress_if_exist ygopro.exe
	copy_compressed_if_exists ygopro.pdb

	if [[ -n "${MINGW_LITE_VARIANT:-""}" ]]; then
		strip_if_exists ygoprodll.exe
	fi
	copy_if_exists ygoprodll.exe
	compress_if_exist ygoprodll.exe
	copy_compressed_if_exists ygoprodll.pdb
fi
if [[ "$PLATFORM" == "linux" ]]; then
	if [[ "$ARCH" == "arm64" ]]; then
		OBJCOPY="aarch64-linux-gnu-objcopy"
		STRIP="aarch64-linux-gnu-strip"
	fi
	strip_if_exists ygopro
	copy_if_exists ygopro
	compress_if_exist ygopro
	strip_if_exists ygoprodll
	copy_if_exists ygoprodll
	compress_if_exist ygoprodll
fi
if [[ "$PLATFORM" == "macosx" ]]; then
    # strip_if_exists discord-launcher
	# strip_if_exists ygopro.app
	bundle_if_exists ygopro
	# strip_if_exists ygoprodll.app
	bundle_if_exists ygoprodll
fi
if [[ "$PLATFORM" == "ios" ]]; then
    # strip_if_exists discord-launcher
	# strip_if_exists ygopro.app
	bundle_if_exists_ios ygopro
	# strip_if_exists ygoprodll.app
	bundle_if_exists_ios ygoprodll
fi
