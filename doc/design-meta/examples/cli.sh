# First milestone command examples. Select a local glossary fixture before running them.
# After installing gh-chish-chosh-gloss, configure the local alias:
# gh alias set gloss chish-chosh-gloss
# Each example also works with gh chish-chosh-gloss in place of gh gloss.
# Illustrative successful outputs assume a glossary with the matching entries.

# Ask for naming advice in a specific context and surface (human-friendly concise output)
gh gloss advise "get current user" --context ts --surface function --format concise
# Expected stdout: getCurrentUser

# Ask for naming advice with detailed explanation
gh gloss advise "get current user" --context ts --surface function --format explicit
# See Expected output examples → Explicit advice.

# Get structured JSON output (ideal for AI agents)
gh gloss advise "get current user" --context ts --surface function --json
# See Expected output examples → JSON advice.

# Generate naming variants across multiple surfaces automatically
gh gloss generate "get current user" --surfaces ts:function,api:route,sql:column
# See Expected output examples → Multi-surface generation.

# Resolve a phrase or synonym to a known concept
gh gloss resolve "authenticated user"
# Expected match: current_user

# Explain a concept, including preferred expressions and rationale
gh gloss explain current_user
# See Expected output examples → Concept explanation.

# Count vocabulary visible in the active project
gh gloss stats
# See Expected output examples → Glossary counts.

# Search for related terms and concepts
gh gloss search user
# Expected matches include: current_user, get_user, fetch_user

# Search for deprecated terms matching a query
gh gloss search user --deprecated
# Expected stdout: no deprecated matches in this example glossary.

# Validate glossary configuration for errors or conflicts
gh gloss validate
# Expected exit status: 0 for a valid glossary. Success text is open.

# Batch advice (useful for scripts or AI pipelines)
echo '["get user","fetch user","user name"]' | gh gloss advise-batch --context ts --surface function --json
# See Expected output examples → Batch advice.

# Resolve a shared alias in a topic and explain the resulting concept.
gh gloss resolve "runner" --topic tooling
# Expected match: task_runner
gh gloss explain task_runner --topic tooling
# Expected definition: Tool that runs a project task.
