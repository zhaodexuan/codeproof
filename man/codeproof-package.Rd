\name{codeproof-package}
\alias{codeproof-package}
\alias{codeproof}
\docType{package}
\title{
Reference-Band Verdicts and Audit Artifacts for Validating LLM Text Coders
}
\description{
Validates large language models as text coders against a human reference
standard using reference-band verdicts: an LLM passes when its agreement with
the human majority falls within a bootstrap reference band estimated from the
human coders' own leave-one-out reproducibility. Includes an excluded-coder
human-anchor acceptance test, stability and reverse probes, a two-layer drift
audit, and schema-versioned JSONL audit artifacts.
}
\details{
The A-tier verdict is band membership: the candidate rater's agreement with
the human majority must fall within the 2.5-97.5 percentile band of the human
coders' own leave-one-out agreement distribution (item bootstrap). An
excluded-coder design prevents self-vote contamination in the anchor check.
Stability probes (role-prompt insertion, question rewording) and reverse
validation supplement the verdict without entering it.
}
\author{
Dexuan Zhao, Zhizhong Xu, Dan Zhu (maintainer) \cr
Basic Education College, Putian University \cr
Maintainer: Dan Zhu <zhudan@ptu.edu.cn>
}
