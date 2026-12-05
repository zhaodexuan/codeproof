\name{reference_distribution}
\alias{reference_distribution}
\title{Estimate the human reference distribution (excluded-coder design)}
\usage{
reference_distribution(items, coders = NULL, n_boot = 2000, seed = 20261203)
}
\arguments{
\item{items}{list from read_ramp_stage1}
\item{coders}{coder names (default: all in meta)}
\item{n_boot}{number of bootstrap draws}
\item{seed}{random seed}
}
\value{
List with alpha, per-coder LOO raw/kappa, per-stratum raw, the full bootstrap
matrix, excluded-coder bands (band_others), the all-coder band (band_all), and
weights.
}
\description{
Computes each coder's leave-one-out agreement with the majority of the other
coders, bootstrap resamples items to estimate the reference band, and returns
excluded-coder bands (for the human-anchor check) plus the all-coder band (for
external-rater verdicts).
}
\examples{
\dontrun{
ref <- reference_distribution(read_ramp_stage1("data/ramp_osf/RAMP_Stage1.csv"))
ref$band_all
}
}
