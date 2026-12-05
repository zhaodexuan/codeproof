\name{a_tier_verdict}
\alias{a_tier_verdict}
\title{A-tier verdict: reference-band membership}
\usage{
a_tier_verdict(llm_labels, majority, strata, weights, ref,
               n_boot = 2000, seed = 20261203)
}
\arguments{
\item{llm_labels}{named or ordered vector of LLM labels (NA = no label)}
\item{majority}{human majority labels (aligned)}
\item{strata}{stratum per item}
\item{weights}{named stratum weights (from ref$weights)}
\item{ref}{output of reference_distribution}
\item{n_boot}{bootstrap draws for the CI}
\item{seed}{random seed}
}
\value{
List with standardized raw agreement, bootstrap CI, kappa (recorded only),
verdict (PASS-band / FAIL), and per-stratum breakdown.
}
\description{
The A-tier verdict: PASS-band iff the rater's standardized raw agreement falls
within the human reference band. Kappa is recorded for reference only
(prevalence dependence places it on the C-tier list).
}
\examples{
\dontrun{
v <- a_tier_verdict(llm_labels, maj4, strata, ref$weights, ref)
v$verdict
}
}
