#!/bin/sh
set -eu

if ! command -v php >/dev/null 2>&1
then
    >&2 echo "ERROR: php is not installed. Install it with 'dnf install php-cli' or 'apt install php-cli'."
    exit 1
fi

cd "$(dirname "$0")"
mkdir -p bin
installer=$(mktemp)
trap 'rm -f "$installer"' EXIT

EXPECTED_CHECKSUM=$(curl -fsSL https://composer.github.io/installer.sig)
curl -fsSL https://getcomposer.org/installer -o "$installer"
ACTUAL_CHECKSUM=$(php -r 'echo hash_file("sha384", $argv[1]);' "$installer")

if [ "$EXPECTED_CHECKSUM" != "$ACTUAL_CHECKSUM" ]
then
    >&2 echo 'ERROR: Invalid installer checksum'
    exit 1
fi

php "$installer" --install-dir=bin --filename=composer

curl -fsSL https://get.symfony.com/cli/installer -o "$installer"
bash "$installer" --install-dir="$PWD/bin"
test -x bin/composer
test -x bin/symfony

legacy="${HOME:?}/.symfony5"
rm -f "$legacy/bin/symfony"
rmdir "$legacy/bin" "$legacy" 2>/dev/null || true


