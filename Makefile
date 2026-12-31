.PHONY: help setup validate teardown test test-file

help:
	@printf '%s\n' \
		'make setup                  Install locked module dependencies (PHP 8.2, Composer 2)' \
		'make validate               Validate composer.json and composer.lock' \
		'make test                   Run module unit tests in MAGENTO_ROOT' \
		'make test-file FILE=Test/Unit/...Test.php  Run one unit test file in MAGENTO_ROOT' \
		'make teardown               No managed services to release. Keeps vendor/.' \
		'Set MAGENTO_ROOT to the Magento installation containing this checkout at app/code/Fintoc/Payment.' \
		'No standalone start, lint or typecheck is configured.'

validate:
	@test -f composer.lock || { echo 'Restore composer.lock before running make setup.' >&2; exit 1; }
	@composer validate --no-check-publish --no-plugins

setup: validate
	@composer install --no-plugins --no-scripts --no-interaction

teardown:
	@echo 'No managed services to release. Keeping vendor/ and the Magento installation.'

test test-file:
	@bash scripts/unit-tests.sh $@
