// Package gloss contains release metadata for the Gloss GitHub CLI extension.
package gloss

import (
	_ "embed"
	"strings"
)

//go:embed main.project.yaml
var projectManifest string

// Version returns the version declared in the single-line release manifest.
func Version() string {
	return strings.TrimSpace(strings.TrimPrefix(projectManifest, "version:"))
}
