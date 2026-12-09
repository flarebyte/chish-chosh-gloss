package seer

config: {
	problem: {
		name:        "embedding-format"
		title:       "Model packaging for a bespoke embedding backend"
		goal:        "Shortlist deployment paths for local semantic glossary lookup on Apple Silicon macOS."
		description: "Proposed and conditional on choosing a bespoke backend. Gloss is a software engineering CLI used interactively by developers and in batches by scripts and AI agents. The backend embeds text locally and returns vectors. Gloss owns glossary visibility, matching policy and output. Each option includes the model artifact and the runtime needed to use it."
		notes: [
			"![Conceptual chart from low-level hardware execution to the high-level inference API for five embedding technologies](embedding-format.svg)",
			"Provisional shortlist: try GGUF with llama.cpp first for low-friction local packaging, and ONNX with ONNX Runtime as the portable comparison. Keep Core ML as the Apple-native candidate if the first two miss macOS startup, memory or batch targets. Consider MLX for model experimentation or an Apple-specific pipeline and Safetensors as a source artifact for conversion.",
			"Scores are qualitative estimates of deployment fit. Set acceptable startup time, warm latency, peak memory and artifact-size budgets before measuring. Compare the same embedding checkpoint and revision where possible, record each export and quantization, and verify tokenizer, query and document prefixes, truncation, pooling and normalization against the reference model.",
			"Use a labelled set of short engineering terms, identifiers and ambiguous glossary phrases. Compare top-k retrieval quality, cold CLI startup, warm single-query latency, batch throughput, peak memory, disk footprint and install steps on an Apple Silicon Mac. Verify offline execution after provisioning and machine-readable output without runtime logs on stdout. Check licenses and redistribution terms for the model and runtime. Pin the package and preprocessing configuration and invalidate cached vectors when that identity changes.",
			"Ecosystem outlook is a projection from design and ecosystem incentives. ONNX interoperability and Safetensors weight exchange address durable needs. GGUF depends on ongoing architecture support in local runtimes. Core ML is strong within Apple platforms. MLX is promising for Apple Silicon and its deployment ecosystem is still evolving.",
		]
	}
	reports: [{
		name:     "decision"
		title:    "Embedding model format and runtime shortlist"
		format:   "markdown"
		filepath: "../decision/embedding-format.md"
		arguments: ["detail=full", "include-context=true", "include-weights=true", "include-alternative-descriptions=true", "include-evaluation-notes=true", "include-tradeoffs=true"]
	}]
	criteriaCatalog: [
		{name: "package_readiness", polarity: "benefit", valueType: "number", description: "How much of the embedding pipeline a distributable artifact describes, including tokenizer and model metadata."},
		{name: "cli_integration", polarity: "benefit", valueType: "number", description: "Effort to install, invoke, pin and update the local runtime and its companion assets."},
		{name: "macos_execution", polarity: "benefit", valueType: "number", description: "Maturity and suitability of the execution path on Apple Silicon. Actual performance requires measurement."},
		{name: "portability", polarity: "benefit", valueType: "number", description: "Ability to deploy the same model artifact and inference contract on another OS without conversion or reimplementation."},
	]
	alternatives: [
		{
			name:        "gguf_llama_cpp"
			title:       "GGUF with llama.cpp"
			description: "Packages tensors, quantization and metadata, typically including tokenizer data, for efficient local inference. llama.cpp owns the architecture and CPU or Metal execution. Embedding support and pooling are specific to the selected model and runtime. New architectures can require runtime changes. [GGUF specification](https://github.com/ggml-org/ggml/blob/master/docs/gguf.md) · [llama.cpp](https://github.com/ggml-org/llama.cpp)"
		},
		{
			name:        "onnx_runtime"
			title:       "ONNX with ONNX Runtime"
			description: "Standardizes operators and a graph with weights or external tensor data for interoperable execution. The graph can include pooling and normalization if exported that way. A typical export still needs tokenizer assets and a text-to-tensor wrapper. ONNX Runtime supplies CPU execution and an optional Core ML provider for supported operators. Check opset coverage, graph partitioning and CPU fallback. [ONNX introduction](https://onnx.ai/onnx/intro/) · [Core ML execution provider](https://onnxruntime.ai/docs/execution-providers/CoreML-ExecutionProvider.html)"
		},
		{
			name:        "core_ml"
			title:       "Core ML model package"
			description: "Deploys a converted model through Apple's framework, which schedules execution across allowed CPU, GPU and Neural Engine resources where supported. Gloss needs a native integration or helper, tokenizer and any processing omitted from the converted graph. A usable package depends on exporting and converting the chosen checkpoint for the minimum macOS version. Check operator and input-shape support, then compare embeddings and retrieval rankings against the reference model. Repeat those checks when the checkpoint or conversion settings change. Verify actual device placement. [Apple model conversion workflow](https://apple.github.io/coremltools/docs-guides/source/convert-pytorch-workflow.html) · [Apple Core ML](https://developer.apple.com/documentation/coreml)"
		},
		{
			name:        "mlx_safetensors"
			title:       "Safetensors with MLX"
			description: "MLX is a compute framework built around unified memory. It runs the model implementation, commonly loading weights from Safetensors. An embedding library or helper supplies architecture and preprocessing. Packaging that code and its dependencies is part of the CLI deployment. [MLX documentation](https://ml-explore.github.io/mlx/build/html/index.html) · [MLX embeddings library](https://github.com/Blaizzy/mlx-embeddings)"
		},
		{
			name:        "safetensors_framework"
			title:       "Safetensors with Transformers and PyTorch"
			description: "Safetensors standardizes non-executable tensor serialization. The surrounding stack supplies architecture code, configuration, tokenization, pooling, normalization and hardware execution. Useful as a reference or conversion input. The score assumes shipping the reference framework with the CLI. [Safetensors documentation](https://huggingface.co/docs/safetensors/index)"
		},
	]
	scenarios: [
		{
			name:        "macos_cli"
			title:       "Primary Apple Silicon CLI"
			description: "Prioritize installation and local execution for interactive and batch use. Portability is considered separately."
			activeCriteria: [for c in _active.macos_cli {criterionName: c}]
			preferences: {
				method: "ahp_pairwise"
				scale:  "saaty_1_9"
				comparisons: [
					{moreImportantCriterionName: "cli_integration", lessImportantCriterionName: "package_readiness", strength: 1},
					{moreImportantCriterionName: "macos_execution", lessImportantCriterionName: "package_readiness", strength: 1},
					{moreImportantCriterionName: "cli_integration", lessImportantCriterionName: "macos_execution", strength: 1},
				]
			}
		},
		{
			name:        "portable_cli"
			title:       "Portable deployment sensitivity"
			description: "If running the same model on another OS becomes a priority, assess artifact portability alongside CLI integration."
			activeCriteria: [for c in _active.portable_cli {criterionName: c}]
			preferences: {
				method: "ahp_pairwise"
				scale:  "saaty_1_9"
				comparisons: [{moreImportantCriterionName: "portability", lessImportantCriterionName: "cli_integration", strength: 3}]
			}
		},
	]
	evaluations: [for scenario in ["macos_cli", "portable_cli"] {
		scenarioName: scenario
		description:  "Ordinal estimates from 1 (substantial extra work or platform restriction) through 3 (viable with integration work) to 5 (strong fit)."
		evaluations: [for candidate in _scores {
			alternativeName: candidate.name
			description:     candidate.reason
			values: {for key in _active[scenario] {
				(key): {kind: "number", value: candidate.scores[key]}
			}}
		}]
	}]
	aggregation: method: "equal_average"
}

_scores: [
	{name: "gguf_llama_cpp", scores: {package_readiness: 5, cli_integration: 4, macos_execution: 5, portability: 4}, reason: "A compatible GGUF is typically close to a single model artifact. A local runtime or helper still needs distribution. Architecture and embedding conventions remain runtime-dependent."},
	{name: "onnx_runtime", scores: {package_readiness: 3, cli_integration: 3, macos_execution: 4, portability: 5}, reason: "Portable graph and runtime with separate text handling and native-library packaging. Core ML acceleration varies with the export."},
	{name: "core_ml", scores: {package_readiness: 3, cli_integration: 3, macos_execution: 5, portability: 1}, reason: "The OS provides the runtime. Package readiness assumes a reproducible model export, conversion and embedding parity check. The CLI still needs a native integration, and the resulting package targets Apple platforms."},
	{name: "mlx_safetensors", scores: {package_readiness: 2, cli_integration: 2, macos_execution: 5, portability: 2}, reason: "Strong Apple Silicon compute path. Portability and CLI packaging depend on the embedding implementation and its framework dependencies."},
	{name: "safetensors_framework", scores: {package_readiness: 1, cli_integration: 1, macos_execution: 3, portability: 3}, reason: "Portable numerical weights with significant framework packaging. Accelerator coverage depends on the selected model and runtime."},
]

_active: {
	macos_cli: ["package_readiness", "cli_integration", "macos_execution"]
	portable_cli: ["cli_integration", "portability"]
}
