# Run each example with the glossary fixture selected through the agreed discovery mechanism.
gloss validate
gloss advise "get user" --context ts --surface function --format concise
gloss advise "fetch user" --context ts --surface function --format concise
gloss advise "get widget" --context ts --surface function --format concise
gloss advise "user get" --context ts --surface function --format concise
gloss advise "get user" --context ts --surface route --format concise
gloss advise "get user" --context unknown --surface function --format concise
