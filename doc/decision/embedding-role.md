# Ollama's role in glossary advice

## Problem

### Title
Use Ollama for embeddings only

## Alternatives

### embeddings_only
Embed glossary terms and expressions for lookup. Derive names and explanations from glossary rules.

### free_text_generation
Ask the model to generate advice text directly.

## Scenario

### glossary_advice

## Decision Drivers

### Criteria

#### glossary_control

### Criteria Weights
- glossary_advice: glossary_control=1.000000

## Scenario Ranking

### glossary_advice
1. embeddings_only (1.000000)
2. free_text_generation (0.000000)

#### Evaluation Notes

##### embeddings_only

Scores:
- glossary_control: 1

##### free_text_generation

Scores:
- glossary_control: 0

## Final Ranking

1. embeddings_only (1.000000)
2. free_text_generation (0.000000)

## Notes and Tradeoffs

- Aggregation method: equal_average

### Scenario Weights
- glossary_advice: 1.000000

### Scenario Criteria Weights
- glossary_advice: glossary_control=1.000000
