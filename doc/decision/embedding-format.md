# Embedding model format and runtime shortlist

## Problem

### Title
Model packaging for a bespoke embedding backend

### Goal
Shortlist deployment paths for local semantic glossary lookup on Apple Silicon macOS.

### Description
Proposed and conditional on choosing a bespoke backend. Gloss is a software engineering CLI used interactively by developers and in batches by scripts and AI agents. The backend embeds text locally and returns vectors. Gloss owns glossary visibility, matching policy and output. Each option includes the model artifact and the runtime needed to use it.

### Notes
- ![Conceptual chart from low-level hardware execution to the high-level inference API for five embedding technologies](embedding-format.svg)
- Provisional shortlist: try GGUF with llama.cpp first for low-friction local packaging, and ONNX with ONNX Runtime as the portable comparison. Keep Core ML as the Apple-native candidate if the first two miss macOS startup, memory or batch targets. Consider MLX for model experimentation or an Apple-specific pipeline and Safetensors as a source artifact for conversion.
- Scores are qualitative estimates of deployment fit. Set acceptable startup time, warm latency, peak memory and artifact-size budgets before measuring. Compare the same embedding checkpoint and revision where possible, record each export and quantization, and verify tokenizer, query and document prefixes, truncation, pooling and normalization against the reference model.
- Use a labelled set of short engineering terms, identifiers and ambiguous glossary phrases. Compare top-k retrieval quality, cold CLI startup, warm single-query latency, batch throughput, peak memory, disk footprint and install steps on an Apple Silicon Mac. Verify offline execution after provisioning and machine-readable output without runtime logs on stdout. Check licenses and redistribution terms for the model and runtime. Pin the package and preprocessing configuration and invalidate cached vectors when that identity changes.
- Ecosystem outlook is a projection from design and ecosystem incentives. ONNX interoperability and Safetensors weight exchange address durable needs. GGUF depends on ongoing architecture support in local runtimes. Core ML is strong within Apple platforms. MLX is promising for Apple Silicon and its deployment ecosystem is still evolving.

## Alternatives

### GGUF with llama.cpp
Packages tensors, quantization and metadata, typically including tokenizer data, for efficient local inference. llama.cpp owns the architecture and CPU or Metal execution. Embedding support and pooling are specific to the selected model and runtime. New architectures can require runtime changes. [GGUF specification](https://github.com/ggml-org/ggml/blob/master/docs/gguf.md) · [llama.cpp](https://github.com/ggml-org/llama.cpp)

### ONNX with ONNX Runtime
Standardizes operators and a graph with weights or external tensor data for interoperable execution. The graph can include pooling and normalization if exported that way. A typical export still needs tokenizer assets and a text-to-tensor wrapper. ONNX Runtime supplies CPU execution and an optional Core ML provider for supported operators. Check opset coverage, graph partitioning and CPU fallback. [ONNX introduction](https://onnx.ai/onnx/intro/) · [Core ML execution provider](https://onnxruntime.ai/docs/execution-providers/CoreML-ExecutionProvider.html)

### Core ML model package
Deploys a converted model through Apple's framework, which schedules execution across allowed CPU, GPU and Neural Engine resources where supported. Gloss needs a native integration or helper, tokenizer and any processing omitted from the converted graph. A usable package depends on exporting and converting the chosen checkpoint for the minimum macOS version. Check operator and input-shape support, then compare embeddings and retrieval rankings against the reference model. Repeat those checks when the checkpoint or conversion settings change. Verify actual device placement. [Apple model conversion workflow](https://apple.github.io/coremltools/docs-guides/source/convert-pytorch-workflow.html) · [Apple Core ML](https://developer.apple.com/documentation/coreml)

### Safetensors with MLX
MLX is a compute framework built around unified memory. It runs the model implementation, commonly loading weights from Safetensors. An embedding library or helper supplies architecture and preprocessing. Packaging that code and its dependencies is part of the CLI deployment. [MLX documentation](https://ml-explore.github.io/mlx/build/html/index.html) · [MLX embeddings library](https://github.com/Blaizzy/mlx-embeddings)

### Safetensors with Transformers and PyTorch
Safetensors standardizes non-executable tensor serialization. The surrounding stack supplies architecture code, configuration, tokenization, pooling, normalization and hardware execution. Useful as a reference or conversion input. The score assumes shipping the reference framework with the CLI. [Safetensors documentation](https://huggingface.co/docs/safetensors/index)

## Scenarios

### Primary Apple Silicon CLI
Prioritize installation and local execution for interactive and batch use. Portability is considered separately.

### Portable deployment sensitivity
If running the same model on another OS becomes a priority, assess artifact portability alongside CLI integration.

## Decision Drivers

### Criteria

#### package_readiness
How much of the embedding pipeline a distributable artifact describes, including tokenizer and model metadata.

#### cli_integration
Effort to install, invoke, pin and update the local runtime and its companion assets.

#### macos_execution
Maturity and suitability of the execution path on Apple Silicon. Actual performance requires measurement.

#### portability
Ability to deploy the same model artifact and inference contract on another OS without conversion or reimplementation.

### Preference Justifications
- Primary Apple Silicon CLI: cli_integration over package_readiness (strength 1.000000)
- Primary Apple Silicon CLI: macos_execution over package_readiness (strength 1.000000)
- Primary Apple Silicon CLI: cli_integration over macos_execution (strength 1.000000)
- Portable deployment sensitivity: portability over cli_integration (strength 3.000000)

### Criteria Weights
- Primary Apple Silicon CLI: cli_integration=0.333333, macos_execution=0.333333, package_readiness=0.333333
- Portable deployment sensitivity: cli_integration=0.250000, portability=0.750000

## Scenario Rankings

### Primary Apple Silicon CLI
1. GGUF with llama.cpp (1.000000)
2. Core ML model package (0.590126)
3. ONNX with ONNX Runtime (0.562014)
4. Safetensors with MLX (0.353172)
5. Safetensors with Transformers and PyTorch (0.000000)

#### Evaluation Notes
Ordinal estimates from 1 (substantial extra work or platform restriction) through 3 (viable with integration work) to 5 (strong fit).

##### GGUF with llama.cpp
A compatible GGUF is typically close to a single model artifact. A local runtime or helper still needs distribution. Architecture and embedding conventions remain runtime-dependent.

Scores:
- package_readiness: 5
- cli_integration: 4
- macos_execution: 5

##### ONNX with ONNX Runtime
Portable graph and runtime with separate text handling and native-library packaging. Core ML acceleration varies with the export.

Scores:
- package_readiness: 3
- cli_integration: 3
- macos_execution: 4

##### Core ML model package
The OS provides the runtime. Package readiness assumes a reproducible model export, conversion and embedding parity check. The CLI still needs a native integration, and the resulting package targets Apple platforms.

Scores:
- package_readiness: 3
- cli_integration: 3
- macos_execution: 5

##### Safetensors with MLX
Strong Apple Silicon compute path. Portability and CLI packaging depend on the embedding implementation and its framework dependencies.

Scores:
- package_readiness: 2
- cli_integration: 2
- macos_execution: 5

##### Safetensors with Transformers and PyTorch
Portable numerical weights with significant framework packaging. Accelerator coverage depends on the selected model and runtime.

Scores:
- package_readiness: 1
- cli_integration: 1
- macos_execution: 3

### Portable deployment sensitivity
1. ONNX with ONNX Runtime (0.911512)
2. GGUF with llama.cpp (0.763397)
3. Safetensors with Transformers and PyTorch (0.462321)
4. Safetensors with MLX (0.257407)
5. Core ML model package (0.164551)

#### Evaluation Notes
Ordinal estimates from 1 (substantial extra work or platform restriction) through 3 (viable with integration work) to 5 (strong fit).

##### GGUF with llama.cpp
A compatible GGUF is typically close to a single model artifact. A local runtime or helper still needs distribution. Architecture and embedding conventions remain runtime-dependent.

Scores:
- cli_integration: 4
- portability: 4

##### ONNX with ONNX Runtime
Portable graph and runtime with separate text handling and native-library packaging. Core ML acceleration varies with the export.

Scores:
- cli_integration: 3
- portability: 5

##### Core ML model package
The OS provides the runtime. Package readiness assumes a reproducible model export, conversion and embedding parity check. The CLI still needs a native integration, and the resulting package targets Apple platforms.

Scores:
- cli_integration: 3
- portability: 1

##### Safetensors with MLX
Strong Apple Silicon compute path. Portability and CLI packaging depend on the embedding implementation and its framework dependencies.

Scores:
- cli_integration: 2
- portability: 2

##### Safetensors with Transformers and PyTorch
Portable numerical weights with significant framework packaging. Accelerator coverage depends on the selected model and runtime.

Scores:
- cli_integration: 1
- portability: 3

## Final Ranking

1. GGUF with llama.cpp (0.881699)
2. ONNX with ONNX Runtime (0.736763)
3. Core ML model package (0.377338)
4. Safetensors with MLX (0.305289)
5. Safetensors with Transformers and PyTorch (0.231161)

## Notes and Tradeoffs

- Aggregation method: equal_average

### Scenario Weights
- Primary Apple Silicon CLI: 0.500000
- Portable deployment sensitivity: 0.500000

### Scenario Criteria Weights
- Primary Apple Silicon CLI: cli_integration=0.333333, macos_execution=0.333333, package_readiness=0.333333
- Portable deployment sensitivity: cli_integration=0.250000, portability=0.750000
