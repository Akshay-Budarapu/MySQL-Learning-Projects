.PHONY: help test test-static test-mysql-docker test-mysql check-links check-privacy lint lint-optional

help:
	@echo "MySQL-Learning-Projects Release Engineering Task Runner"
	@echo "  make test               Run Category A Offline Validator (Full-repo privacy scan, link check, static DDL check, 84 SQLite supplementary assertions + 14 SQLite constraint checks)"
	@echo "  make test-mysql-docker  Run Categories B & C safely inside an isolated disposable MySQL 8.0.44 Docker container (84 MySQL assertions + 14 MySQL negative constraint checks)"
	@echo "  make test-mysql         Run Categories B & C against an opted-in dedicated test MySQL 8.0.44 server (requires ALLOW_DISPOSABLE_MYSQL_TEST=1)"
	@echo "  make check-links        Verify all relative Markdown links across the repository"
	@echo "  make check-privacy      Run full-repository filename and content-based privacy & secret scanner"
	@echo "  make lint               Run SQLFluff MySQL 8.0 dialect linter (strictly requires sqlfluff to be installed)"
	@echo "  make lint-optional      Run SQLFluff if installed, or fall back to built-in static SQL validator in offline environments"

test:
	PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py

test-static:
	PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py

test-mysql-docker:
	bash "$(CURDIR)/tests/run_mysql_tests.sh" --docker-disposable

test-mysql:
	bash "$(CURDIR)/tests/run_mysql_tests.sh"

check-links:
	PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py --links-only

check-privacy:
	PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py --privacy-only

lint:
	@if ! command -v sqlfluff >/dev/null 2>&1; then \
		echo "ERROR: 'sqlfluff' is not installed in this environment."; \
		echo "Install it with: pip install sqlfluff==3.0.7"; \
		echo "Or use 'make lint-optional' for offline static DDL validation."; \
		exit 1; \
	fi
	sqlfluff lint projects/ sql-queries/ --dialect mysql

lint-optional:
	@if command -v sqlfluff >/dev/null 2>&1; then \
		sqlfluff lint projects/ sql-queries/ --dialect mysql; \
	else \
		echo "NOTICE: sqlfluff not installed; falling back to Category A static SQL validator (make lint-optional)..."; \
		PYTHONDONTWRITEBYTECODE=1 python3 -B tests/validate_repository.py; \
	fi
