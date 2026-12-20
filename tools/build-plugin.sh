#!/bin/sh
set -eu

ROOT=$(cd "$(dirname "$0")/.." && pwd)

WORKDIR=$(mktemp -d)
trap 'rm -rf "$WORKDIR"' EXIT

cd "$ROOT/plugin"

xmllint --noout META-INF/plugin.xml

zip -X "$WORKDIR/phpstorm-swephp-plugin.jar" \
    META-INF/ \
    META-INF/plugin.xml \
    swephp/ \
    swephp/constants.stub.php \
    swephp/swisseph3.stub.php \
    swephp/swisseph3_context.stub.php

unzip -t "$WORKDIR/phpstorm-swephp-plugin.jar"

cp "$WORKDIR/phpstorm-swephp-plugin.jar" .

echo "[ OK ] Plugin built successfully."
