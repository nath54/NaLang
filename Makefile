# NaLang development checks.
#
# Usage:
#   make check          # lint + Python tests + headless Godot tests
#   make lint           # gdlint
#   make python-test    # pytest
#   make smoke          # boot the project and run the GDScript tests
#   make data           # validate the shipped BBCode courses

GODOT ?= godot
PYTHON ?= python
VERSION := $(shell sed -n 's/^config\/version="\(.*\)"//p' project.godot)

.PHONY: check check-webapp lint python-test data smoke import exports web

check: lint python-test data smoke

lint:
	gdlint global pages tests

python-test:
	$(PYTHON) -m pytest tests -q

data:
	$(PYTHON) data/verify_errors.py

import:
	# Run twice: the first pass imports assets and registers class_name scripts.
	-$(GODOT) --headless --editor --quit-after 5000 --path .
	-$(GODOT) --headless --editor --quit-after 5000 --path .

smoke:
	# `--quit` exits with status 1 in headless mode, so it is informational.
	-$(GODOT) --headless --path . --quit
	$(GODOT) --headless --path . res://tests/test_runner.tscn

exports:
	$(PYTHON) tools/export_all.py --godot "$(GODOT)"

web:
	$(GODOT) --headless --path . --export-release "Web" build/web/index.html

check-webapp:
	$(PYTHON) tools/check_webapp.py --godot "$(GODOT)"
