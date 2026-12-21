#!/bin/sh
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)
PHP_BIN=${PHP_BIN:-php}

if [ "$#" -ne 1 ]; then
    echo "Usage: $0 <swisseph3-php-source-directory>" >&2
    exit 1
fi

SOURCE=$(cd "$1" && pwd)
MODULE="$SOURCE/modules/swisseph3.so"
DEST="$ROOT/plugin/swephp"

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

test -f "$MODULE"

cp "$SOURCE/swisseph3.stub.php" "$WORKDIR/"
cp "$SOURCE/swisseph3_context.stub.php" "$WORKDIR/"

# Apply the additional Apache 2.0 license to the IDE stub copies.
perl -0pi -e '
    s{\A<\?php(\r?\n)}{<?php$1// SPDX-License-Identifier: Apache-2.0$1}
    unless /SPDX-License-Identifier: Apache-2\.0/
' "$WORKDIR/swisseph3.stub.php" \
  "$WORKDIR/swisseph3_context.stub.php"

# Normalize required nullable starname parameters.
perl -0pi -e '
    s/(\bfunction\s+(?:swe_)?rise_trans(?:_true_hor)?\s*\([^)]*?\?string\s+\$starname)\s*=\s*null\b/$1/g
' "$WORKDIR/swisseph3.stub.php" \
  "$WORKDIR/swisseph3_context.stub.php"

"$PHP_BIN" -n -d "extension=$MODULE" \
    "$ROOT/tools/generate-constants.php" \
    > "$WORKDIR/constants.stub.php"

for file in "$WORKDIR/"*.stub.php; do
    "$PHP_BIN" -n -d error_reporting=-1 -l "$file"
done

"$PHP_BIN" -n -d "extension=$MODULE" \
    "$ROOT/tools/export-api.php" > "$WORKDIR/native.json"

"$PHP_BIN" -n "$ROOT/tools/export-api.php" \
    "$WORKDIR" > "$WORKDIR/stubs.json"

diff -u "$WORKDIR/native.json" "$WORKDIR/stubs.json"

cp "$WORKDIR/"*.stub.php "$DEST/"
rm -f "$DEST/swephp.stub.php"

echo "[ OK ] All API declarations match."
echo "[ OK ] Plugin stubs updated."
