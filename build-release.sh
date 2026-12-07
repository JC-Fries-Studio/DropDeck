#!/bin/sh
# Builds the DropDeck release on Linux: tests, DropDeck.exe, the installer and the zips.
# Needs: .NET 10 SDK, nsis (makensis), zip. The starter MP3s are not in git: see tools/starter-sounds/README.md.
set -e
cd "$(dirname "$0")"
V=1.1.10
export PATH="$HOME/.dotnet:$PATH"
OUT="$(pwd)/out"
rm -rf "$OUT" dist && mkdir -p "$OUT" dist/DropDeck

[ "$(ls starter/effects/*.mp3 2>/dev/null | wc -l)" = 36 ] && [ "$(ls starter/music/*.mp3 2>/dev/null | wc -l)" = 10 ] || { echo "Starter MP3s missing: see tools/starter-sounds/README.md"; exit 1; }

(cd tests && dotnet run -c Release) > test-results.txt || { tail -20 test-results.txt; echo "TESTS FAILED"; exit 1; }
tail -1 test-results.txt

dotnet publish src/DropDeck.csproj -p:EnableWindowsTargeting=true -c Release -o dist/publish | tail -2
cp dist/publish/DropDeck.exe dist/publish/onnxruntime.dll dist/publish/onnxruntime_providers_shared.dll publish/README.txt publish/LICENSES.txt dist/DropDeck/
cp starter/CREDITS.txt "dist/DropDeck/Sound credits.txt"
# The full key list as a text file, generated from the same source the F1 list uses.
(cd tests && dotnet run -c Release -- keys "../dist/DropDeck/Shortcut keys.txt")
mkdir -p dist/DropDeck/Starter && cp -r starter/. dist/DropDeck/Starter/

(cd installer && makensis -V2 -DVERSION=$V -DSRCDIR=../dist/DropDeck -DOUTFILE="$OUT/DropDeck-$V-Setup.exe" DropDeck.nsi)

# The checksum files the auto-update checks the downloads against. Upload them to the GitHub release, names unchanged.
(cd "$OUT" && sha256sum "DropDeck-$V-Setup.exe" > "DropDeck-$V-Setup.exe.sha256")

mkdir -p dist/setup
cp "$OUT/DropDeck-$V-Setup.exe" publish/README.txt publish/LICENSES.txt "dist/DropDeck/Shortcut keys.txt" dist/setup/
cp starter/CREDITS.txt "dist/setup/Sound credits.txt"
(cd dist/setup && zip -q -9 "$OUT/DropDeck-$V-Setup.zip" DropDeck-$V-Setup.exe README.txt LICENSES.txt "Sound credits.txt" "Shortcut keys.txt")
(cd dist && mv DropDeck DropDeck-$V && zip -q -9 -r "$OUT/DropDeck-$V-portable.zip" DropDeck-$V && mv DropDeck-$V DropDeck)
# The portable checksum is made after the portable zip exists: the portable update needs it on the release.
(cd "$OUT" && sha256sum "DropDeck-$V-portable.zip" > "DropDeck-$V-portable.zip.sha256")
zip -q -9 -r "$OUT/DropDeck-$V-source.zip" src tests tools starter/starter.txt starter/CREDITS.txt installer publish/README.txt publish/LICENSES.txt publish/diagnose.bat publish/diagnose.ps1 build-release.sh README.md LICENSE CHANGELOG.md docs RELEASING.md .gitignore \
  -x '*/bin/*' '*/obj/*' 'tools/starter-sounds/raw/*' 'tools/starter-sounds/out/*'
ls -la "$OUT"
