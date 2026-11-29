# SQLFluff Cleanup Review Notes

**Review date:** 2026-11-29
**Baseline commit:** `6293960` (`Add MySQL learning projects`)
**SQLFluff version used by CI:** `3.0.7`

## Scope

This review used the uploaded repository archive, its included Git history, and the full SQLFluff JSON report. The CI lint scope is `projects/` and `sql-queries/`.

The uploaded report contained 710 findings across 47 files:
- 696 rule findings
- 10 parser errors (`PRS`)
- 4 lexer errors (`LXR`)

## Changes in this candidate

1. Applied safe formatting fixes reported by SQLFluff for indentation, select-target layout, line length, comma placement, and explicit table aliases.
2. Added explicit aliases to recursive CTE expressions where SQLFluff required them.
3. Added explicit `ASC` where an `ORDER BY` mixed implicit and explicit directions.
4. Wrapped long SQL comments and expressions without changing their intended values.
5. Removed a redundant `ELSE NULL` from a `CASE` expression; the implicit result remains `NULL`.
6. Reordered the two sides of one equality join predicate. The join condition is logically equivalent.
7. Added narrowly scoped `noqa` annotations for intentional `SELECT *` examples, MySQL session variables, and a legacy quoted source column containing a space.
8. Added narrowly scoped parser/lexer suppression around MySQL `DELIMITER $$` blocks and on the two MySQL constructs that SQLFluff 3.0.7 does not parse in this repository (`CREATE OR REPLACE VIEW` and `SHOW DATABASES`).
9. Updated `.sqlfluff` to preserve source-dataset identifier casing and avoid SQLFluff false positives for MySQL routine calls and MySQL-valid identifiers.
10. Updated `tests/validate_repository.py` so it accepts SQLFluff's spacing around `ENGINE = InnoDB` and correctly strips the table-engine clause during SQLite compatibility translation.

The archived original SQL files and dataset files were restored to their committed versions to avoid unrelated line-ending-only changes. The generated `sqlfluff-report.txt` artifact and Git metadata are not included in the candidate ZIP.

## Validation completed in this review environment

The repository's offline validator passed all six gates:
- Repository/artifact integrity: PASS
- Privacy and secret scan: PASS
- Static MySQL DDL audit: PASS (43 SQL scripts)
- Markdown relative links: PASS (237 links)
- SQLite supplementary assertions: PASS (84/84)
- SQLite supplementary constraint checks: PASS (14/14)

`git diff --check` also passed.

## Validation still required on the developer's machine / CI

This environment did not have SQLFluff installed and could not reach the package index, so **the final SQLFluff 3.0.7 lint run was not executed here**. The candidate includes fixes and documented suppressions based on the supplied report, but it must be confirmed with:

```powershell
py -m sqlfluff lint projects/ sql-queries/ --dialect mysql
```

The live MySQL 8.0.44 integration tests were also not run in this environment. The offline 84/84 and 14/14 results are SQLite compatibility checks, not a substitute for live MySQL execution. Run the repository's disposable MySQL test workflow or let GitHub Actions run it before committing and pushing.

## Important

This is a **review candidate**, not a claim that GitHub CI has already passed. Do not commit or push until the local SQLFluff command and live MySQL CI checks have passed.
