# Chish Chosh Gloss specification

## Overview and milestones

### Specification sources

#### Scope and open decisions

```markdown
Chish Chosh Gloss is a CLI for developers who need consistent names for code and data, maintainers who curate a shared glossary, and scripts and AI agents that consume naming advice.

A glossary describes atoms (verbs, nouns, adjectives and optional qualifiers), compounds, expressions and concept overrides. Advice tokenizes a phrase, matches a fixed pattern, validates its parts and target surface, ranks eligible matches and renders the chosen expression. Concepts can supply preferred expressions for important meanings. Surface renderers turn a structured expression into names appropriate for functions, routes and database columns.

**First milestone — Exact TypeScript function advice.** Load a local YAML fixture with atoms and function expressions for `get user` and `fetch user`. Support `validate` and concise `advise` for the `verb + noun` pattern on `ts:function`. Valid advice prints one name and a newline. Failures emit diagnostics on stderr and leave stdout empty. Verify through CLI subprocesses with Ollama unavailable. Use the acceptance table as the pass/fail checklist. A proposed starting convention is one `glossary.yaml` in the working directory.

**Later milestones.** Add glossary browsing, deprecation filtering, synonym resolution and concept explanations. Add multi-surface rendering, explicit advice, machine-readable output and batch advice after settling their contracts. Add embedding-assisted lookup after defining ranking and failure behavior. Semantic retrieval suggests existing glossary expressions and uses the same validation and rendering rules as exact advice.

**Open decisions**

- Confirm the main implementation language. The repository build settings currently name Go.
- Settle first-milestone glossary discovery, schema and diagnostics. Decide normalization, duplicate handling and numeric failure codes. Decide how to merge glossaries if multiple sources are introduced.
- Specify concepts, synonyms and override precedence. The draft YAML fragments are incomplete: `name` and `current` need definitions for the examples that use them.
- Define context and surface combinations and their renderers. Use one expression when comparing names across surfaces.
- Assign the JSON sketches to commands and decide field semantics, including concept or expression IDs versus rendered names, confidence, errors and batch ordering. The existing advice sketch prefers `fetchUser` and is separate from the CLI sketch for `get current user`.
- Select the embedding model, similarity thresholds, tie-breaking, cache invalidation and behavior when Ollama is unavailable for a semantic request.
```

## Requirements

### Specification sources

#### First milestone acceptance criteria

| action | concept | expected | id | setup |
| --- | --- | --- | --- | --- |
| Run gloss validate | glossary | Exit zero | validate-valid | Complete local fixture with get fetch and user |
| Run gloss validate | glossary | Exit nonzero and identify the expression and missing part on stderr | validate-broken | Fixture containing an expression with an undefined part |
| Ask for concise ts:function advice for get user and fetch user | naming | Exit zero and print getUser or fetchUser respectively to stdout | advise-exact | Valid fixture defining get_user and fetch_user for functions |
| Ask for ts:function advice for get widget | naming | Exit nonzero with a diagnostic on stderr and no recommendation on stdout | reject-unknown | Valid fixture without widget |
| Ask for ts:function advice for user get | naming | Exit nonzero with a diagnostic and no reordered recommendation | reject-order | Valid fixture with only the verb-plus-noun expressions for get and fetch |
| Ask for advice on a surface unsupported in the first milestone | cli | Exit nonzero with a diagnostic and no recommendation | reject-surface | Valid fixture with function-only expressions |
| Ask for advice in an unsupported context | cli | Exit nonzero with a diagnostic and no recommendation | reject-context | Valid fixture with function-only expressions |
| Run both known exact advice cases and validate the fixture | naming.semantic | Results and exit statuses match repeated runs with the same fixture | offline | Ollama unavailable |

#### Constraints

| concept | id | rule |
| --- | --- | --- |
| glossary | known-parts | Every part of an accepted expression must exist in the glossary |
| naming | word-order | Match fixed word patterns and preserve order when rendering |
| naming | verb-meaning | Preserve semantic distinctions such as get for available data and fetch for remote or asynchronous retrieval |
| naming | surface | Enforce allowed surfaces before rendering a name |
| naming.semantic | model-role | Use Ollama only for embeddings and derive names and explanations from glossary data and rules |
| naming.semantic | embedding-inputs | Precompute embeddings for terms and expressions at startup or reuse cached vectors |

#### Specification concept registry

| description | id | parent |
| --- | --- | --- |
| Glossary data and curation | glossary |  |
| Rule-based naming and rendering | naming |  |
| Embedding-assisted lookup | naming.semantic | naming |
| Command-line behavior and output | cli |  |

#### Use cases

| behavior | concept | delivery | id | user |
| --- | --- | --- | --- | --- |
| Get a preferred name for a phrase on a specific surface | naming | First milestone | advise | Developer |
| Detect invalid references and rules before distributing a glossary | glossary | First milestone | validate | Glossary maintainer |
| List and search entries and identify deprecated terms | glossary | Later | curate | Glossary maintainer |
| Resolve a phrase or synonym and explain the concept and preferred expressions | glossary | Later | resolve | Developer |
| Generate corresponding names for multiple surfaces | naming | Later | generate | Developer |
| Consume structured advice and submit batches | cli | Later | automate | Script or AI agent |
| Find relevant glossary expressions for a phrase without an exact match | naming.semantic | Later | semantic | Developer |

## Usage and draft contracts

### Specification sources

#### Draft atoms

```yaml
atoms:
  get:
    kind: verb
    meaning: "read already-available value"
  fetch:
    kind: verb
    meaning: "retrieve from external or asynchronous source"
  user:
    kind: noun
    meaning: "person using the product"
  active:
    kind: adjective
    meaning: "currently enabled or in active state"
```

#### Draft CLI commands

```bash
# Ask for naming advice in a specific context and surface (human-friendly concise output)
gloss advise "get current user" --context ts --surface function --format concise

# Ask for naming advice with detailed explanation
gloss advise "get current user" --context ts --surface function --format explicit

# Get structured JSON output (ideal for AI agents)
gloss advise "get current user" --context ts --surface function --json

# Generate naming variants across multiple surfaces automatically
gloss generate "get current user" --surfaces ts:function,api:route,sql:column

# Resolve a phrase or synonym to a known concept
gloss resolve "authenticated user"

# Explain a concept, including preferred expressions and rationale
gloss explain current_user

# List all glossary entries in the project
gloss list

# Search for related terms and concepts
gloss search user

# Show deprecated or discouraged terms
gloss list --deprecated

# Validate glossary configuration for errors or conflicts
gloss validate

# Batch advice (useful for scripts or AI pipelines)
echo '["get user","fetch user","user name"]' | gloss advise-batch --context ts --surface function --json
```

#### Draft compounds

```yaml
compounds:
  user_name:
    parts: [user, name]
    meaning: "human-readable user name"
```

#### Draft expressions

```yaml
expressions:
  get_user:
    pattern: [verb, noun]
    parts: [get, user]
    meaning: "read user from current context"
    allowed_surfaces: [function, method]

  fetch_user:
    pattern: [verb, noun]
    parts: [fetch, user]
    meaning: "retrieve user from remote source"
    allowed_surfaces: [function, method]
```

#### First milestone command examples

```bash
# Run each example with the glossary fixture selected through the agreed discovery mechanism.
gloss validate
gloss advise "get user" --context ts --surface function --format concise
gloss advise "fetch user" --context ts --surface function --format concise
gloss advise "get widget" --context ts --surface function --format concise
gloss advise "user get" --context ts --surface function --format concise
gloss advise "get user" --context ts --surface route --format concise
gloss advise "get user" --context unknown --surface function --format concise
```

#### Draft grammar

```markdown
## 1) Term types (keep minimal)

* **verb** → `get`, `fetch`, `create`
* **noun** → `user`, `account`
* **adjective** → `active`, `current`
* **qualifier** → `byId`, `fromApi` *(optional)*
* **compound** → `user_name`, `access_token`

---

## 2) Core patterns

* `verb + noun` → `getUser`
* `verb + adj + noun` → `getActiveUser`
* `adj + noun` → `activeUser`
* `noun + noun` → `userProfile`
* `verb + noun + qualifier` → `getUserById`

---

## 3) Rules

* fixed word order (no reordering)
* all parts must exist in glossary
* verbs carry meaning (`get` ≠ `fetch`)
* noun order matters (`userProfile` ≠ `profileUser`)

---

## 4) Rendering (automatic)

Same structure → different formats:

* function → `getUserById`
* route → `get-user-by-id`
* db → `user_id`

---

## 5) Concepts (override when needed)

Use for important meanings:

* `current_user`
* `access_token`

They define preferred expressions and prevent bad combinations.

---

## 6) Resolution flow

Input → tokenize → match pattern → validate → rank → render

---

## Core idea

**Small set of word types + fixed patterns + automatic formatting = consistent naming without complexity**
```

#### Draft JSON payloads

```ts
// Wire sketches from the existing examples. Command association and fields are open.
export type AdviceSketch = {
  preferred: string;
  alternatives: string[];
  notes: string[];
};

export const advice: AdviceSketch = {
  preferred: "fetchUser",
  alternatives: ["getUser"],
  notes: [
    "'fetch' is preferred when retrieval may trigger IO or remote access.",
    "'get' is reserved for local or already-available data.",
  ],
};

export type RankedMatchSketch = {
  input: string;
  match: string;
  confidence: number;
  alternatives: string[];
};

export const rankedMatch: RankedMatchSketch = {
  input: "receive current user",
  match: "get_current_user",
  confidence: 0.92,
  alternatives: ["fetch_current_user"],
};

export type BatchAdviceInputSketch = string[];
export const batchInput: BatchAdviceInputSketch = ["get user", "fetch user", "user name"];
```

