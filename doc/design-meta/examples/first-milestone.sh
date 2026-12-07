# Run each example with the glossary fixture selected through the agreed discovery mechanism.
gloss validate
gloss advise "get user" --context ts --surface function --format concise
gloss advise "fetch user" --context ts --surface function --format concise
gloss advise "get widget" --context ts --surface function --format concise
gloss advise "user get" --context ts --surface function --format concise
gloss advise "get user" --context ts --surface route --format concise
gloss advise "get user" --context unknown --surface function --format concise

# Run with the same shared glossary selected from each directory.
(cd /work/chish-chosh-gloss && gloss advise "get user" --context ts --surface function --format concise)
(cd /work/unlisted && gloss advise "get user" --project chish-chosh-gloss --context ts --surface function --format concise)
(cd /work/unlisted && gloss advise "get account" --context ts --surface function --format concise)
