Chish Chosh Gloss is a CLI for developers who need consistent names for code and data, maintainers who curate a shared glossary, and scripts and AI agents that consume naming advice.

A glossary describes atoms (verbs, nouns, adjectives and optional qualifiers), compounds, expressions and concept overrides. Advice tokenizes a phrase, matches a fixed pattern, validates its parts and target surface, ranks eligible matches and renders the chosen expression. Concepts can supply preferred expressions for important meanings. Surface renderers turn a structured expression into names appropriate for functions, routes and database columns.

**Project scope.** On each command, use the current working directory’s basename as the default project ID. For example, running in `/work/chish-chosh-gloss` selects `chish-chosh-gloss`. An explicit `--project <id>` overrides that selection. Compare IDs exactly and case-sensitively. Commands select one active project per invocation. Entries can belong to several projects.

Maintainers can add `projects: [chish-chosh-gloss, another-project]` or `global: true` directly to an existing atom or concept. A declaration may use either a nonempty list of unique, nonblank IDs or the literal flag `global: true`. Existing entries without either field are global. The same vocabulary IDs and definitions are reused across projects.

Apply the project filter before advice, generation, resolution, explanations, listing, search and batch results. An expression is eligible only if all of its component atoms are visible, including atoms within compounds. A visible concept can offer only eligible expressions. Embedding search ranks eligible entries and must never return an out-of-scope entry as an alternative. `gloss validate` checks the whole glossary so a maintainer can catch invalid scope declarations and references from any directory.

**First milestone — Exact TypeScript function advice.** Load a local YAML fixture with atoms and function expressions for `get user` and `fetch user`. Include working-directory selection, the project override and atom scoping. Apply concept scoping when concept commands are added. Support `validate` and concise `advise` for the `verb + noun` pattern on `ts:function`. Valid advice prints one name and a newline. Failures emit diagnostics on stderr and leave stdout empty. Verify through CLI subprocesses with Ollama unavailable. Use the acceptance table as the pass/fail checklist. A proposed starting convention is one `glossary.yaml` in the working directory.

**Later milestones.** Add glossary browsing, deprecation filtering, synonym resolution and concept explanations. Add multi-surface rendering, explicit advice, machine-readable output and batch advice after settling their contracts. Add embedding-assisted lookup after defining ranking and failure behavior. Semantic retrieval suggests existing glossary expressions and uses the same validation and rendering rules as exact advice.

**Open decisions**

- Confirm the main implementation language. The repository build settings currently name Go.
- Settle first-milestone glossary discovery, schema and diagnostics. Decide normalization, duplicate handling and numeric failure codes. Decide how to merge glossaries if multiple sources are introduced. Confirm whether nested invocations should eventually discover a project root. The proposed baseline uses the immediate directory basename.
- Specify concepts, synonyms and override precedence. The draft YAML fragments are incomplete: `name` and `current` need definitions for the examples that use them.
- Define context and surface combinations and their renderers. Use one expression when comparing names across surfaces.
- Assign the JSON sketches to commands and decide field semantics, including concept or expression IDs versus rendered names, confidence, errors and batch ordering. The existing advice sketch prefers `fetchUser` and is separate from the CLI sketch for `get current user`.
- Select the embedding model, similarity thresholds, tie-breaking, cache invalidation and behavior when Ollama is unavailable for a semantic request.
