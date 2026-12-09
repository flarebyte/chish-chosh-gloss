# Finding glossary specifications

From the repository root, find a concept and its associated records.

```bash
rg -n '^naming(\.[^,]+)?,' doc/design-meta/examples/concepts.csv
rg -n '(^|,)naming\.semantic(,|$)' doc/design-meta/examples -g '*.csv'
head -n 1 doc/design-meta/examples/acceptance.csv
```

Read the table headers before interpreting matches. Use a CSV parser for exact column filtering. Check `app.flyb.cue` for source references and the generated report for the full scope. Edit the sources and regenerate with `gh flarebyte doc` from the repository root.
