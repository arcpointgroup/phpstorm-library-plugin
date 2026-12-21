#!/bin/sh
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

PACKAGE="$WORKDIR/package"
ARCHIVE="$WORKDIR/phpstorm-swephp-plugin.jar"

mkdir -p "$PACKAGE/META-INF" "$PACKAGE/swephp"

xmllint --noout "$ROOT/plugin/META-INF/plugin.xml"

cp "$ROOT/plugin/META-INF/plugin.xml" "$PACKAGE/META-INF/"
cp "$ROOT/LICENSE" "$PACKAGE/META-INF/LICENSE"

cp "$ROOT/plugin/swephp/constants.stub.php" "$PACKAGE/swephp/"
cp "$ROOT/plugin/swephp/swisseph3.stub.php" "$PACKAGE/swephp/"
cp "$ROOT/plugin/swephp/swisseph3_context.stub.php" "$PACKAGE/swephp/"

cd "$PACKAGE"

zip -X -r "$ARCHIVE" META-INF swephp

unzip -t "$ARCHIVE"

cp "$ARCHIVE" "$ROOT/plugin/"

echo "[ OK ] Plugin built successfully."
