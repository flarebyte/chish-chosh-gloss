# gh-chish-chosh-gloss

Chish Chosh Gloss is a GitHub CLI extension for working with structured glossaries. This scaffold provides the command entry point, help, and version output. See the [project design](./doc/design/project.md) for the planned glossary commands.

## Build and install locally

With Go 1.24 or later and the GitHub CLI installed, run these commands from the repository root.

```sh
go build -o gh-chish-chosh-gloss ./cmd/gloss
gh extension install .
gh chish-chosh-gloss --help
gh chish-chosh-gloss --version
```

To use the shorter command from the project design, run `gh alias set gloss chish-chosh-gloss`.

## Verify

The CLI smoke tests use Python 3.11 or later.

```sh
go test ./...
python3 -B -m unittest discover -s e2e
```

![Chimera atop a tower of books](./doc/chish-chosh-gloss-hero.png)
