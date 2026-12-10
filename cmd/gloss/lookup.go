package main

import (
	"errors"
	"flag"
	"fmt"
	"io"
	"os"
	"path/filepath"
	"strings"
	"unicode"

	"github.com/flarebyte/gh-chish-chosh-gloss/internal/glossary"
)

type lookupOptions struct {
	path    string
	project string
	topic   string
}

func runLookup(action string, args []string, stdout, stderr io.Writer) int {
	options, operand, err := parseLookupOptions(args)
	if errors.Is(err, flag.ErrHelp) {
		operandName := "PHRASE"
		if action == "explain" {
			operandName = "CONCEPT"
		}
		fmt.Fprintf(stdout, "Usage: %s %s [--glossary PATH] [--project ID] [--topic ID] %s\n",
			invocation, action, operandName)
		return 0
	}
	if err != nil {
		fmt.Fprintf(stderr, "%s: %v\n", action, err)
		return 2
	}
	if options.project == "" {
		directory, err := os.Getwd()
		if err != nil {
			fmt.Fprintf(stderr, "%s: %v\n", action, err)
			return 1
		}
		options.project = filepath.Base(directory)
	}
	view, err := glossary.OpenView(options.path, options.project)
	if err == nil {
		err = writeLookup(view, action, operand, options.topic, stdout)
	}
	if err != nil {
		fmt.Fprintf(stderr, "%s: %v\n", action, err)
		return 1
	}
	return 0
}

func writeLookup(view *glossary.View, action, operand, topic string, stdout io.Writer) error {
	if action == "resolve" {
		id, err := view.Resolve(operand, topic)
		if err != nil {
			return err
		}
		_, err = fmt.Fprintln(stdout, id)
		return err
	}
	explanation, err := view.Explain(operand, topic)
	if err != nil {
		return err
	}
	var output strings.Builder
	fmt.Fprintf(&output, "%s: %s\n", explanation.Concept.ID, explanation.Concept.Meaning)
	if len(explanation.Preferences) > 0 {
		fmt.Fprintln(&output, "Preferred expressions:")
		for _, expression := range explanation.Preferences {
			fmt.Fprintf(&output, "  %s: %s\n", expression.ID, expression.Meaning)
		}
	}
	_, err = io.WriteString(stdout, output.String())
	return err
}

// Lookup accepts options on either side of its single operand.
func parseLookupOptions(args []string) (lookupOptions, string, error) {
	options := lookupOptions{path: "./glossary.yaml"}
	var operands []string
	for len(args) > 0 {
		arg := args[0]
		args = args[1:]
		if arg == "--" {
			operands = append(operands, args...)
			break
		}
		if !strings.HasPrefix(arg, "-") || arg == "-" {
			operands = append(operands, arg)
			continue
		}
		if arg == "--help" || arg == "-h" {
			return options, "", flag.ErrHelp
		}
		name, value, inline := strings.Cut(arg, "=")
		switch name {
		case "--glossary", "--project", "--topic":
		default:
			return options, "", fmt.Errorf("unknown flag %q", name)
		}
		if !inline {
			if len(args) == 0 || strings.HasPrefix(args[0], "--") {
				return options, "", fmt.Errorf("%s requires a value", name)
			}
			value, args = args[0], args[1:]
		}
		if strings.TrimSpace(value) == "" || (name != "--glossary" && strings.ContainsFunc(value, unicode.IsSpace)) {
			return options, "", fmt.Errorf("invalid value for %s", name)
		}
		switch name {
		case "--glossary":
			options.path = value
		case "--project":
			options.project = value
		case "--topic":
			if options.topic != "" {
				return options, "", errors.New("--topic may be supplied only once")
			}
			options.topic = value
		}
	}
	if len(operands) != 1 || strings.TrimSpace(operands[0]) == "" {
		return options, "", errors.New("expected one nonblank operand")
	}
	return options, operands[0], nil
}
