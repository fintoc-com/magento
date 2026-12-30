set -eu

fail() {
    echo "$1" >&2
    exit 1
}

target=Test/Unit
if [[ $1 == test-file ]]; then
    [[ ${FILE:-} =~ ^Test/Unit/([A-Za-z0-9_]+/)*[A-Za-z0-9_]+Test\.php$ && -f $FILE ]] ||
        fail 'Pass one existing unit test, e.g. make test-file FILE=Test/Unit/Utils/AmountUtilsTest.php'
    target=$FILE
fi

module=app/code/Fintoc/Payment
[[ -n ${MAGENTO_ROOT:-} && "$MAGENTO_ROOT/$module" -ef . ]] ||
    fail "Set MAGENTO_ROOT to a Magento installation with this checkout at $module."

cd "$MAGENTO_ROOT"
config=dev/tests/unit/phpunit.xml.dist
[[ -x vendor/bin/phpunit && -f $config ]] ||
    fail "Install Magento dev dependencies with composer install and check $config."

exec vendor/bin/phpunit -c "$config" "$module/$target"
