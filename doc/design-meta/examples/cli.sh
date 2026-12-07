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

# Resolve a shared alias in a topic and explain the resulting concept.
gloss resolve "runner" --topic tooling
gloss explain task_runner --topic tooling
