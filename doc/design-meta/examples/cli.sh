# First milestone command examples. Select a local glossary fixture before running them.
# Illustrative successful outputs assume a glossary with the matching entries.

# Ask for naming advice in a specific context and surface (human-friendly concise output)
gloss advise "get current user" --context ts --surface function --format concise
# Expected stdout: getCurrentUser

# Ask for naming advice with detailed explanation
gloss advise "get current user" --context ts --surface function --format explicit
# See Expected output examples → Explicit advice.

# Get structured JSON output (ideal for AI agents)
gloss advise "get current user" --context ts --surface function --json
# See Expected output examples → JSON advice.

# Generate naming variants across multiple surfaces automatically
gloss generate "get current user" --surfaces ts:function,api:route,sql:column
# See Expected output examples → Multi-surface generation.

# Resolve a phrase or synonym to a known concept
gloss resolve "authenticated user"
# Expected match: current_user

# Explain a concept, including preferred expressions and rationale
gloss explain current_user
# See Expected output examples → Concept explanation.

# Count vocabulary visible in the active project
gloss stats
# See Expected output examples → Glossary counts.

# Search for related terms and concepts
gloss search user
# Expected matches include: current_user, get_user, fetch_user

# Search for deprecated terms matching a query
gloss search user --deprecated
# Expected stdout: no deprecated matches in this example glossary.

# Validate glossary configuration for errors or conflicts
gloss validate
# Expected exit status: 0 for a valid glossary. Success text is open.

# Batch advice (useful for scripts or AI pipelines)
echo '["get user","fetch user","user name"]' | gloss advise-batch --context ts --surface function --json
# See Expected output examples → Batch advice.

# Resolve a shared alias in a topic and explain the resulting concept.
gloss resolve "runner" --topic tooling
# Expected match: task_runner
gloss explain task_runner --topic tooling
# Expected definition: Tool that runs a project task.
