#!/bin/sh
# makes Whatis.app for apple and intel macs. it only needs xcode or its command line tools
set -eu
cd "$(dirname "$0")"

for arch in arm64 x86_64; do
  swift build -c release --triple "$arch-apple-macosx13.0" --scratch-path ".build/$arch"
done
built() {
  swift build -c release --triple "$1-apple-macosx13.0" --scratch-path ".build/$1" --show-bin-path
}

rm -rf Whatis.app
mkdir -p Whatis.app/Contents/MacOS Whatis.app/Contents/Resources
lipo -create "$(built arm64)/Whatis" "$(built x86_64)/Whatis" -output Whatis.app/Contents/MacOS/Whatis
cp support/Info.plist Whatis.app/Contents/
cp support/Whatis.icns Whatis.app/Contents/Resources/
cp -R lua Whatis.app/Contents/Resources/
cp LICENSE Whatis.app/Contents/Resources/LICENSE.txt
cp Sources/CLua/LICENSE Whatis.app/Contents/Resources/LICENSE-lua.txt
codesign --force --sign "${IDENTITY:--}" --options runtime --entitlements support/Whatis.entitlements Whatis.app
echo "Whatis.app is ready, put it into /Applications"
