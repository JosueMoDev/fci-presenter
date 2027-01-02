#!/bin/bash
HERE="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD="$HERE/build"
DEVELOPER="$(xcode-select -p)"
PLATFORM="$DEVELOPER/Platforms/MacOSX.platform/Developer"
SDK="$PLATFORM/SDKs/MacOSX.sdk"
SWIFTC="$DEVELOPER/Toolchains/XcodeDefault.xctoolchain/usr/bin/swiftc"
TARGET="x86_64-apple-macosx10.13"
export CLANG_MODULE_CACHE_PATH="$BUILD/module-cache"
