#!/usr/bin/env bash
# Run in the environment just installed, including in unlocked candidate jobs.
set -euo pipefail
python=${UV_PROJECT_ENVIRONMENT:-.venv}/bin/python
results=${RUNNER_TEMP:-$(mktemp -d)}
case "$1" in
  full) targets=() ;;
  representative)
    targets=(
      src/dartwork_mpl/check/tests/test_surface.py::test_an_axis_of_numbers_needs_a_name_but_not_dates_or_a_named_row
      src/dartwork_mpl/ticks/tests/test_tick_text.py
      tests/robustness
      tests/test_shipped_colors_hash.py
      tests/visual
    )
    ;;
  *) echo "Expected full or representative" >&2; exit 2 ;;
esac

"$python" -m pytest -q -rs -n auto --dist worksteal --mpl \
  --mpl-results-path="$results/mpl-results" --junitxml="$results/tests.xml" "${targets[@]}"
"$python" - "$results/tests.xml" <<'PY'
import sys
import xml.etree.ElementTree as ET

report = ET.parse(sys.argv[1])
if report.find(".//skipped") is not None:
    sys.exit("A regression check was skipped. See pytest -rs for details.")
PY
