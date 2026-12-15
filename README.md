# Athena

![Athena Logo](./playground/public/logo.png)

Athena helps instructors assess text, programming, and modeling exercises. Its assessment modules can suggest feedback for submissions in [Artemis](https://github.com/ls1intum/Artemis).

[Documentation](https://ls1intum.github.io/Athena/) · [Installation](https://ls1intum.github.io/Athena/docs/dev/setup/install) · [Docker setup](https://ls1intum.github.io/Athena/docs/dev/run/docker) · [Issues](https://github.com/ls1intum/Athena/issues)

The original CoFee reference implementation is available in [Athena-CoFee](https://github.com/ls1intum/Athena-CoFee).

## Artemis compatibility

These Athena versions shipped with EduTelligence. The links point to the releases that contain Athena. Future standalone releases will get a row after testing with Artemis.

| Artemis | Athena release |
| --- | --- |
| 10.9.x | [3.9.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.9) |
| 10.8.x | [3.8.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.8) |
| 10.7.x | [3.7.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.7) |
| 10.6.x | [3.6.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.6) |
| 10.5.x | [3.5.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.5) |
| 10.4.x | [3.4.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.4) |
| 10.3.x | [3.3.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.3) |
| 10.2.x | [3.2.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.2) |
| 10.1.x | [3.1.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.1) |
| 10.0.x | [3.0.x](https://github.com/ls1intum/edutelligence/releases/tag/v3.0) |

## LLM cost reporting

LLM modules forward `usage.cost` as `totalCostUsd` when the response explicitly
states `cost_currency: USD`.
The amount must be finite and non-negative; a reported zero is kept. The
LangChain ChatOpenAI nonstreaming response retains this information in its raw
token usage. For providers other than Logos, if the model or streaming adapter
drops those extra usage fields, Athena uses an explicitly configured USD estimate instead.

For Logos, omitted costs indicate local inference and are reported as zero, with
no configured-price fallback. Its `totalUsage.cost` sums the reported USD costs.

The optional environment variables
`LLM_DEFAULT_MODEL_COST_PER_MILLION_INPUT_TOKEN_USD`,
`LLM_DEFAULT_MODEL_COST_PER_MILLION_OUTPUT_TOKEN_USD`,
`LLM_DEFAULT_MODEL_COST_PER_MILLION_CACHED_INPUT_TOKEN_USD` and
`LLM_DEFAULT_MODEL_COST_PER_MILLION_CACHE_WRITE_INPUT_TOKEN_USD` set the fallback
USD rates. Each token class used by the call needs its own rate. Missing
prices stay unpriced. The older variables without `_USD` retain their
existing meaning.
