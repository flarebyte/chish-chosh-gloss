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
