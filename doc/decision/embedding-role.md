# Ollama versus a direct embedding runtime

## Problem

### Title
Local embedding backend for Gloss

### Goal
Choose how Gloss should run embeddings on Apple Silicon macOS for developers, scripts and AI agents.

### Description
Both paths generate vectors only. Gloss owns project and topic filtering, ranking policy, naming rules and explanations. Exact lookup and validation must still work without an embedding backend.

### Notes
- ![Ollama is the provisional choice for easier integration and model swaps. A direct GGUF runtime offers more control and adds packaging work. Overall qualitative Seer scores are 0.81 and 0.19, respectively. Performance is unmeasured.](embedding-role.svg)
- Provisional recommendation: start with Ollama for semantic lookup. Keep a narrow internal contract for batch text-to-vector calls and embedding identity so a direct runtime can be evaluated later. The ranking is a qualitative estimate, not a performance result or a claim about how many developers have Ollama installed.
- Treat setup separately on an existing Ollama machine and a clean Mac. Record installation steps, first model acquisition, disk footprint, minimum macOS version and whether the semantic command works offline once provisioned. Include the time to diagnose a missing service, missing model or incompatible artifact in a noninteractive agent session.
- Benchmark the same checkpoint, precision and preprocessing where possible. Measure cold command latency with the model unloaded, warm single-query latency, batch indexing throughput and peak memory across all involved processes. Compare top-k quality on engineering terms and ambiguous glossary phrases. Set target budgets before testing and revisit the backend if measured performance, model support or service setup becomes a blocker.
- A model change on either path requires pinning the artifact or revision and verifying query and document prefixes, truncation, pooling, normalization and vector dimensions. Rebuild cached glossary vectors when model identity or preprocessing changes, even when dimensions match. Test one change within a supported model family and one across architectures to measure developer effort separately from download time.

## Alternatives

### Ollama local embedding API
Call the local batch-capable /api/embed endpoint. An existing compatible Ollama install can be reused, although the service must be running and the selected embedding model installed. Choose from compatible catalog models or import a supported artifact. The API shields Gloss from most native inference details, while model architecture and import support depend on Ollama releases. [Embedding API](https://docs.ollama.com/api/embed) · [macOS installation](https://docs.ollama.com/macos) · [Model import](https://docs.ollama.com/import)

### Direct runtime owned by Gloss
Use a pinned GGUF embedding model with llama.cpp via a packaged local helper as the baseline. Gloss owns binary and model distribution, the helper contract, and model compatibility checks. A warm helper can retain the model, while per-command loading can add startup cost. Evaluate ONNX Runtime for portable graph exports or Core ML for Apple-native execution if GGUF support or performance falls short. The format record also covers Safetensors and MLX. [Embedding format decision](embedding-format.md)

## Scenarios

### Developer Mac with Ollama available
Assumes a compatible Ollama install already exists. Model provisioning and endpoint readiness still need checking.

### Clean Apple Silicon Mac
Tests the setup assumption with no existing Ollama install. Assumes a documented install path for each option.

## Decision Drivers

### Criteria

#### Installation and configuration
Effort to provision the runtime and model, configure local execution and diagnose setup failures.

#### Model choice and installation
Ease of selecting, acquiring, pinning and installing a compatible embedding model, including custom artifacts.

#### Model evolution and flexibility
Ability to adopt emerging architectures or different packaging and control preprocessing and runtime behavior.

#### Code integration
Effort to implement and maintain runtime calls, batching, cancellation, diagnostics and packaging.

#### Specialist knowledge
How much inference, model export and native build expertise maintainers need.

#### Performance
Cold and warm latency, batch throughput and memory under the Gloss workload. Both paths score neutral pending measurement.

#### Developer cost of changing models
Code, conversion, compatibility and release work when changing models. Both paths incur validation and cache rebuilding.

### Preference Justifications
- Developer Mac with Ollama available: Installation and configuration over Model choice and installation (strength 1.000000)
- Developer Mac with Ollama available: Installation and configuration over Model evolution and flexibility (strength 1.000000)
- Developer Mac with Ollama available: Installation and configuration over Code integration (strength 1.000000)
- Developer Mac with Ollama available: Installation and configuration over Specialist knowledge (strength 1.000000)
- Developer Mac with Ollama available: Installation and configuration over Performance (strength 1.000000)
- Developer Mac with Ollama available: Installation and configuration over Developer cost of changing models (strength 1.000000)
- Developer Mac with Ollama available: Model choice and installation over Model evolution and flexibility (strength 1.000000)
- Developer Mac with Ollama available: Model choice and installation over Code integration (strength 1.000000)
- Developer Mac with Ollama available: Model choice and installation over Specialist knowledge (strength 1.000000)
- Developer Mac with Ollama available: Model choice and installation over Performance (strength 1.000000)
- Developer Mac with Ollama available: Model choice and installation over Developer cost of changing models (strength 1.000000)
- Developer Mac with Ollama available: Model evolution and flexibility over Code integration (strength 1.000000)
- Developer Mac with Ollama available: Model evolution and flexibility over Specialist knowledge (strength 1.000000)
- Developer Mac with Ollama available: Model evolution and flexibility over Performance (strength 1.000000)
- Developer Mac with Ollama available: Model evolution and flexibility over Developer cost of changing models (strength 1.000000)
- Developer Mac with Ollama available: Code integration over Specialist knowledge (strength 1.000000)
- Developer Mac with Ollama available: Code integration over Performance (strength 1.000000)
- Developer Mac with Ollama available: Code integration over Developer cost of changing models (strength 1.000000)
- Developer Mac with Ollama available: Specialist knowledge over Performance (strength 1.000000)
- Developer Mac with Ollama available: Specialist knowledge over Developer cost of changing models (strength 1.000000)
- Developer Mac with Ollama available: Performance over Developer cost of changing models (strength 1.000000)
- Clean Apple Silicon Mac: Installation and configuration over Model choice and installation (strength 1.000000)
- Clean Apple Silicon Mac: Installation and configuration over Model evolution and flexibility (strength 1.000000)
- Clean Apple Silicon Mac: Installation and configuration over Code integration (strength 1.000000)
- Clean Apple Silicon Mac: Installation and configuration over Specialist knowledge (strength 1.000000)
- Clean Apple Silicon Mac: Installation and configuration over Performance (strength 1.000000)
- Clean Apple Silicon Mac: Installation and configuration over Developer cost of changing models (strength 1.000000)
- Clean Apple Silicon Mac: Model choice and installation over Model evolution and flexibility (strength 1.000000)
- Clean Apple Silicon Mac: Model choice and installation over Code integration (strength 1.000000)
- Clean Apple Silicon Mac: Model choice and installation over Specialist knowledge (strength 1.000000)
- Clean Apple Silicon Mac: Model choice and installation over Performance (strength 1.000000)
- Clean Apple Silicon Mac: Model choice and installation over Developer cost of changing models (strength 1.000000)
- Clean Apple Silicon Mac: Model evolution and flexibility over Code integration (strength 1.000000)
- Clean Apple Silicon Mac: Model evolution and flexibility over Specialist knowledge (strength 1.000000)
- Clean Apple Silicon Mac: Model evolution and flexibility over Performance (strength 1.000000)
- Clean Apple Silicon Mac: Model evolution and flexibility over Developer cost of changing models (strength 1.000000)
- Clean Apple Silicon Mac: Code integration over Specialist knowledge (strength 1.000000)
- Clean Apple Silicon Mac: Code integration over Performance (strength 1.000000)
- Clean Apple Silicon Mac: Code integration over Developer cost of changing models (strength 1.000000)
- Clean Apple Silicon Mac: Specialist knowledge over Performance (strength 1.000000)
- Clean Apple Silicon Mac: Specialist knowledge over Developer cost of changing models (strength 1.000000)
- Clean Apple Silicon Mac: Performance over Developer cost of changing models (strength 1.000000)

### Criteria Weights
- Clean Apple Silicon Mac: Specialist knowledge=0.142857, Installation and configuration=0.142857, Code integration=0.142857, Model choice and installation=0.142857, Model evolution and flexibility=0.142857, Performance=0.142857, Developer cost of changing models=0.142857
- Developer Mac with Ollama available: Specialist knowledge=0.142857, Installation and configuration=0.142857, Code integration=0.142857, Model choice and installation=0.142857, Model evolution and flexibility=0.142857, Performance=0.142857, Developer cost of changing models=0.142857

## Scenario Rankings

### Developer Mac with Ollama available
1. Ollama local embedding API (0.837082)
2. Direct runtime owned by Gloss (0.162918)

#### Evaluation Notes
Qualitative scores from 1 (high friction or limited fit) to 5 (strong fit). Criteria are equally weighted. Performance is scored equally at 3 until measured.

##### Ollama local embedding API
Reuse the runtime and provision the embedding model. Supported models can usually be swapped through configuration with the same HTTP integration. New architectures may require an Ollama upgrade or may be unavailable. Maintainers still need to specify text preparation, handle endpoint failures and revalidate ranking.

Scores:
- Installation and configuration: 5
- Model choice and installation: 5
- Model evolution and flexibility: 3
- Code integration: 5
- Specialist knowledge: 5
- Performance: 3
- Developer cost of changing models: 4

##### Direct runtime owned by Gloss
Provision a separate helper and compatible artifact even when Ollama is already available. Gloss can select compatible local artifacts, pin newer runtime builds and control execution. Each architecture still needs runtime support. Replacing a compatible GGUF may only require artifact and configuration changes. Moving across architectures or formats can require an export, runtime update or adapter rewrite plus release testing. Maintainers own the native distribution and model compatibility work.

Scores:
- Installation and configuration: 3
- Model choice and installation: 3
- Model evolution and flexibility: 4
- Code integration: 2
- Specialist knowledge: 2
- Performance: 3
- Developer cost of changing models: 2

### Clean Apple Silicon Mac
1. Ollama local embedding API (0.774001)
2. Direct runtime owned by Gloss (0.225999)

#### Evaluation Notes
Qualitative scores from 1 (high friction or limited fit) to 5 (strong fit). Criteria are equally weighted. Performance is scored equally at 3 until measured.

##### Ollama local embedding API
Install and start Ollama, then pull or import the embedding model. Supported models can usually be swapped through configuration with the same HTTP integration. New architectures may require an Ollama upgrade or may be unavailable. Maintainers still need to specify text preparation, handle endpoint failures and revalidate ranking.

Scores:
- Installation and configuration: 3
- Model choice and installation: 5
- Model evolution and flexibility: 3
- Code integration: 5
- Specialist knowledge: 5
- Performance: 3
- Developer cost of changing models: 4

##### Direct runtime owned by Gloss
A bundled helper can remove separate service setup. The score assumes Gloss releases and provisions that helper reliably. Gloss can select compatible local artifacts, pin newer runtime builds and control execution. Each architecture still needs runtime support. Replacing a compatible GGUF may only require artifact and configuration changes. Moving across architectures or formats can require an export, runtime update or adapter rewrite plus release testing. Maintainers own the native distribution and model compatibility work.

Scores:
- Installation and configuration: 4
- Model choice and installation: 3
- Model evolution and flexibility: 4
- Code integration: 2
- Specialist knowledge: 2
- Performance: 3
- Developer cost of changing models: 2

## Final Ranking

1. Ollama local embedding API (0.805541)
2. Direct runtime owned by Gloss (0.194459)

## Notes and Tradeoffs

- Aggregation method: equal_average

### Scenario Weights
- Clean Apple Silicon Mac: 0.500000
- Developer Mac with Ollama available: 0.500000

### Scenario Criteria Weights
- Clean Apple Silicon Mac: Specialist knowledge=0.142857, Installation and configuration=0.142857, Code integration=0.142857, Model choice and installation=0.142857, Model evolution and flexibility=0.142857, Performance=0.142857, Developer cost of changing models=0.142857
- Developer Mac with Ollama available: Specialist knowledge=0.142857, Installation and configuration=0.142857, Code integration=0.142857, Model choice and installation=0.142857, Model evolution and flexibility=0.142857, Performance=0.142857, Developer cost of changing models=0.142857
