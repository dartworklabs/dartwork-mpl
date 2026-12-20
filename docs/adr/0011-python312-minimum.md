---
orphan: true
---

# ADR 0011 — Python 3.12 minimum

Status: Accepted on 2026-12-20. Replaces the Python minimum in
[ADR 0007](0007-python311-security-dependency-floor.md).

NumPy 2.5 requires Python 3.12 or later. Supporting Python 3.11 therefore
requires a separate dependency resolution on NumPy 2.4. The owner approved
the coordinated move to Python 3.12 across the affected projects.

- Require Python 3.12 or later for new releases. Use 3.12 for both CI jobs
  and as the local default, Ruff target and basedpyright target.
- Resolve the development lock with NumPy 2.5.5 and pandas 3.1.2. Preserve
  the existing declared dependency ranges so downstream projects with
  compatible dependencies can install the library.

Python 3.11 users can continue using earlier releases and need to upgrade
Python to install new ones. Verify the lock with `uv lock --check` and run
the [Handbook gates](../handbook/verification.md) on Python 3.12.
