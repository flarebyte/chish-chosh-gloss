package flyb

source: "chish-chosh-gloss"
name:   "chish-chosh-gloss"
modules: ["gloss"]

reports: [{
	title:    "Chish Chosh Gloss specification"
	filepath: "../design/project.md"
	sections: [
		#Section & {title: "Overview and milestones", _entries: ["project", "milestones", "open-decisions"]},
		#Section & {title: "Requirements", _entries: ["usecases", "constraints", "acceptance", "glossary-concepts"]},
		#Section & {title: "Usage and draft contracts", _entries: ["grammar", "atoms", "compounds", "expressions", "cli", "first-milestone", "payloads", "project-scope", "topics"]},
	]
}]

#Section: {
	title: string
	_entries: [...string]
	sections: [{title: "Specification sources", notes: _entries}]
}

#Table: {arguments: ["format-csv=table"], labels: ["csv"], ...}

notes: [
	{name: "acceptance", title: "First milestone acceptance criteria", filepath: "examples/acceptance.csv"} & #Table,
	{name: "atoms", title: "Draft atoms", filepath: "examples/atom.yaml"},
	{name: "cli", title: "Draft CLI commands", filepath: "examples/cli.sh"},
	{name: "compounds", title: "Draft compounds", filepath: "examples/compound.yaml"},
	{name: "constraints", title: "Constraints", filepath: "examples/constraints.csv"} & #Table,
	{name: "expressions", title: "Draft expressions", filepath: "examples/expressions.yaml"},
	{name: "first-milestone", title: "First milestone command examples", filepath: "examples/first-milestone.sh"},
	{name: "glossary-concepts", title: "Specification concept registry", filepath: "examples/concepts.csv"} & #Table,
	{name: "grammar", title: "Draft grammar", filepath: "examples/grammar.yaml"},
	{name: "payloads", title: "Draft JSON payloads", filepath: "examples/payloads.ts"},
	{name: "project", title: "Glossary behavior and scope", filepath: "examples/project.yaml"},
	{name: "milestones", title: "Milestones", filepath: "examples/milestones.yaml"},
	{name: "open-decisions", title: "Open decisions", filepath: "examples/open-decisions.yaml"},
	{name: "project-scope", title: "Project scope fields on draft glossary entries", filepath: "examples/project-scope.yaml"},
	{name: "topics", title: "Topic labels on draft glossary entries", filepath: "examples/topics.yaml"},
	{name: "usecases", title: "Use cases", filepath: "examples/usecases.csv"} & #Table,
]
relationships: []

argumentRegistry: {
	version: "1"
	arguments: [{
		name:      "format-csv"
		valueType: "enum"
		scopes: ["note"]
		allowedValues: ["table", "raw"]
	}]
}
