set -eu

host=$(mktemp -d)
trap 'rm -rf "$host"' EXIT
export MAGENTO_ROOT="$host"
file=Test/Unit/Utils/AmountUtilsTest.php

reject() {
    if make test-file FILE="$1" >"$host/output" 2>&1 || [[ -e $host/args ]]; then
        echo "Unexpected PHPUnit invocation or success for '$1'" >&2
        exit 1
    fi
}

mkdir -p "$host"/{app/code/Fintoc/Payment,dev/tests/unit,vendor/bin}
touch "$host/dev/tests/unit/phpunit.xml.dist"
cat > "$host/vendor/bin/phpunit" <<'STUB'
#!/bin/sh
echo "$@" > args
STUB
chmod +x "$host/vendor/bin/phpunit"
reject "$file"
rmdir "$host/app/code/Fintoc/Payment"
ln -s "$PWD" "$host/app/code/Fintoc/Payment"
mv "$host/dev/tests/unit/phpunit.xml.dist" "$host/config"
reject "$file"
mv "$host/config" "$host/dev/tests/unit/phpunit.xml.dist"
reject ''
reject Test/Unit
reject Test/Unit/MissingTest.php
reject Test/Unit/../TransactionStorageTest.php
make test-file FILE="$file"
grep -Fx -- "-c dev/tests/unit/phpunit.xml.dist app/code/Fintoc/Payment/$file" "$host/args"
