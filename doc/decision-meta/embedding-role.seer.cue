package seer

config: {
	problem: {
		name:  "embedding-role"
		title: "Use Ollama for embeddings only"
	}
	reports: [{
		name:     "decision"
		title:    "Ollama's role in glossary advice"
		format:   "markdown"
		filepath: "../decision/embedding-role.md"
		arguments: ["detail=standard", "include-context=true", "include-alternative-descriptions=true"]
	}]
	criteriaCatalog: [{
		name:      "glossary_control"
		polarity:  "benefit"
		valueType: "number"
	}]
	alternatives: [{
		name:        "embeddings_only"
		description: "Embed glossary terms and expressions for lookup. Derive names and explanations from glossary rules."
	}, {
		name:        "free_text_generation"
		description: "Ask the model to generate advice text directly."
	}]
	scenarios: [{name: "glossary_advice", activeCriteria: [{criterionName: "glossary_control"}]}]
	// Binary evaluation of the documented constraint in examples/ideas.csv.
	evaluations: [{
		scenarioName: "glossary_advice"
		evaluations: [{
			alternativeName: "embeddings_only"
			values: glossary_control: {kind: "number", value: 1}
		}, {
			alternativeName: "free_text_generation"
			values: glossary_control: {kind: "number", value: 0}
		}]
	}]
	aggregation: method: "equal_average"
}
