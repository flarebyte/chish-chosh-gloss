package seer

config: {
	problem: {
		name:        "embedding-role"
		title:       "Local embedding backend for Gloss"
		goal:        "Choose how Gloss should run embeddings on Apple Silicon macOS for developers, scripts and AI agents."
		description: "Both paths generate vectors only. Gloss owns project and topic filtering, ranking policy, naming rules and explanations. Exact lookup and validation must still work without an embedding backend."
		notes: [
			"![Ollama is the provisional choice for easier integration and model swaps. A direct GGUF runtime offers more control and adds packaging work. Overall qualitative Seer scores are 0.81 and 0.19, respectively. Performance is unmeasured.](embedding-role.svg)",
			"Provisional recommendation: start with Ollama for semantic lookup. Keep a narrow internal contract for batch text-to-vector calls and embedding identity so a direct runtime can be evaluated later. The ranking is a qualitative estimate, not a performance result or a claim about how many developers have Ollama installed.",
			"Treat setup separately on an existing Ollama machine and a clean Mac. Record installation steps, first model acquisition, disk footprint, minimum macOS version and whether the semantic command works offline once provisioned. Include the time to diagnose a missing service, missing model or incompatible artifact in a noninteractive agent session.",
			"Benchmark the same checkpoint, precision and preprocessing where possible. Measure cold command latency with the model unloaded, warm single-query latency, batch indexing throughput and peak memory across all involved processes. Compare top-k quality on engineering terms and ambiguous glossary phrases. Set target budgets before testing and revisit the backend if measured performance, model support or service setup becomes a blocker.",
			"A model change on either path requires pinning the artifact or revision and verifying query and document prefixes, truncation, pooling, normalization and vector dimensions. Rebuild cached glossary vectors when model identity or preprocessing changes, even when dimensions match. Test one change within a supported model family and one across architectures to measure developer effort separately from download time.",
		]
	}
	reports: [{
		name:     "decision"
		title:    "Ollama versus a direct embedding runtime"
		format:   "markdown"
		filepath: "../decision/embedding-role.md"
		arguments: ["detail=full", "include-context=true", "include-weights=true", "include-alternative-descriptions=true", "include-evaluation-notes=true", "include-tradeoffs=true"]
	}]
	criteriaCatalog: [
		{name: "installation", title: "Installation and configuration", description: "Effort to provision the runtime and model, configure local execution and diagnose setup failures."},
		{name: "model_choice", title: "Model choice and installation", description: "Ease of selecting, acquiring, pinning and installing a compatible embedding model, including custom artifacts."},
		{name: "model_evolution", title: "Model evolution and flexibility", description: "Ability to adopt emerging architectures or different packaging and control preprocessing and runtime behavior."},
		{name: "integration", title: "Code integration", description: "Effort to implement and maintain runtime calls, batching, cancellation, diagnostics and packaging."},
		{name: "expertise", title: "Specialist knowledge", description: "How much inference, model export and native build expertise maintainers need."},
		{name: "performance", title: "Performance", description: "Cold and warm latency, batch throughput and memory under the Gloss workload. Both paths score neutral pending measurement."},
		{name: "switch_cost", title: "Developer cost of changing models", description: "Code, conversion, compatibility and release work when changing models. Both paths incur validation and cache rebuilding."},
	] & [for _ in _keys {{polarity: "benefit", valueType: "number"}}]
	alternatives: [
		{
			name:        "ollama"
			title:       "Ollama local embedding API"
			description: "Call the local batch-capable /api/embed endpoint. An existing compatible Ollama install can be reused, although the service must be running and the selected embedding model installed. Choose from compatible catalog models or import a supported artifact. The API shields Gloss from most native inference details, while model architecture and import support depend on Ollama releases. [Embedding API](https://docs.ollama.com/api/embed) · [macOS installation](https://docs.ollama.com/macos) · [Model import](https://docs.ollama.com/import)"
		},
		{
			name:        "direct_runtime"
			title:       "Direct runtime owned by Gloss"
			description: "Use a pinned GGUF embedding model with llama.cpp via a packaged local helper as the baseline. Gloss owns binary and model distribution, the helper contract, and model compatibility checks. A warm helper can retain the model, while per-command loading can add startup cost. Evaluate ONNX Runtime for portable graph exports or Core ML for Apple-native execution if GGUF support or performance falls short. The format record also covers Safetensors and MLX. [Embedding format decision](embedding-format.md)"
		},
	]
	scenarios: [for scenario in _scenarios {
		name:        scenario.name
		title:       scenario.title
		description: scenario.description
		activeCriteria: [for key in _keys {criterionName: key}]
		preferences: {
			method: "ahp_pairwise"
			scale:  "saaty_1_9"
			comparisons: [for i, a in _keys for j, b in _keys if i < j {
				moreImportantCriterionName: a
				lessImportantCriterionName: b
				strength:                   1
			}]
		}
	}]
	evaluations: [for scenario in _scenarios {
		scenarioName: scenario.name
		description:  "Qualitative scores from 1 (high friction or limited fit) to 5 (strong fit). Criteria are equally weighted. Performance is scored equally at 3 until measured."
		evaluations: [for candidate in _candidates {
			alternativeName: candidate.name
			description:     scenario.rationale[candidate.name] + " " + candidate.rationale
			values: {
				installation: {kind: "number", value: scenario.install[candidate.name]}
				for key, score in candidate.scores {
					(key): {kind: "number", value: score}
				}
			}
		}]
	}]
	aggregation: method: "equal_average"
}

_keys: ["installation", "model_choice", "model_evolution", "integration", "expertise", "performance", "switch_cost"]

_scenarios: [
	{
		name:        "existing_ollama"
		title:       "Developer Mac with Ollama available"
		description: "Assumes a compatible Ollama install already exists. Model provisioning and endpoint readiness still need checking."
		install: {ollama: 5, direct_runtime: 3}
		rationale: {
			ollama:         "Reuse the runtime and provision the embedding model."
			direct_runtime: "Provision a separate helper and compatible artifact even when Ollama is already available."
		}
	},
	{
		name:        "clean_mac"
		title:       "Clean Apple Silicon Mac"
		description: "Tests the setup assumption with no existing Ollama install. Assumes a documented install path for each option."
		install: {ollama: 3, direct_runtime: 4}
		rationale: {
			ollama:         "Install and start Ollama, then pull or import the embedding model."
			direct_runtime: "A bundled helper can remove separate service setup. The score assumes Gloss releases and provisions that helper reliably."
		}
	},
]

_candidates: [
	{
		name: "ollama"
		scores: {model_choice: 5, model_evolution: 3, integration: 5, expertise: 5, performance: 3, switch_cost: 4}
		rationale: "Supported models can usually be swapped through configuration with the same HTTP integration. New architectures may require an Ollama upgrade or may be unavailable. Maintainers still need to specify text preparation, handle endpoint failures and revalidate ranking."
	},
	{
		name: "direct_runtime"
		scores: {model_choice: 3, model_evolution: 4, integration: 2, expertise: 2, performance: 3, switch_cost: 2}
		rationale: "Gloss can select compatible local artifacts, pin newer runtime builds and control execution. Each architecture still needs runtime support. Replacing a compatible GGUF may only require artifact and configuration changes. Moving across architectures or formats can require an export, runtime update or adapter rewrite plus release testing. Maintainers own the native distribution and model compatibility work."
	},
]
