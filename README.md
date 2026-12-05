# codeproof

[![DOI](https://zenodo.org/badge/DOI/10.5281/zenodo.24861048.svg)](https://doi.org/10.5281/zenodo.24861048)

Reference-band verdicts and audit artifacts for validating LLM text coders.

`codeproof` implements a defensible validation framework for large language
models (LLMs) used as text coders: an LLM passes validation when its agreement
with the human majority falls **within a bootstrap reference band** estimated
from the human coders' own leave-one-out reproducibility -- a criterion that a
perfect additional human rater satisfies by construction.

## The framework

- **A-tier verdict (reference-band membership)**: the rater's standardized raw
  agreement with the human majority must fall inside the human coders' own
  bootstrap reference band. Band membership replaces absolute agreement
  thresholds, which are prevalence-dependent and do not transport across
  annotation systems (empirically demonstrated: the same four LLM
  configurations produce nearly identical kappa across two construct domains
  while verdicts flip).
- **Human-anchor check (excluded-coder design)**: every human coder is tested
  against the band estimated from the *other* coders. A framework that rejects
  an actual human coder is defective; this check gates every LLM evaluation.
- **Stability and reverse probes**: role-prompt insertion, question rewording,
  and semantically inverted questions, with thresholds frozen from the measured
  distributions.
- **Drift audit (guard + certificate)**: a fixed sentinel item set re-evaluated
  at every run with a pre-declared minimum detectable effect, plus a pinned
  local self-check model whose deterministic outputs alarm on any
  measurement-pipeline change (alarm-halts-publication semantics).
- **Evidence pack**: every LLM call writes a schema-versioned JSONL audit
  artifact (model snapshot, request hash, rubric and prompt versions,
  temperature, response digest, human reference), making every reported number
  traceable to a hashed measurement.

## Installation

```r
# from CRAN (after release) or GitHub:
# install.packages("codeproof")
remotes::install_github("zhaodexuan/codeproof")
```

## Usage

See the package documentation (`?reference_distribution`, `?a_tier_verdict`,
`?human_anchor_check`) and the methods manuscript for the full protocol.

## Citation

- Software: Dexuan Zhao, Zhizhong Xu, and Dan Zhu (2026). *codeproof - Reference-band
  verdicts for LLM text coders* (Version v0.1.0) [Computer software]. Zenodo.
  https://doi.org/10.5281/zenodo.24861049
- Methods: Dexuan Zhao, Zhizhong Xu, and Dan Zhu. *Reference bands, not thresholds: a
  defensible framework for validating large language models as text coders.*
  Manuscript in preparation (2026).

## License

GPL-3.
