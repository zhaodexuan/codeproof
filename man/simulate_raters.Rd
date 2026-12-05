\name{simulate_raters}
\alias{simulate_raters}
\title{Generate simulated raters for verdict calibration}
\usage{
simulate_raters(meta, seed = 20261203)
}
\arguments{
\item{meta}{attribute list from read_ramp_stage1}
\item{seed}{random seed}
}
\value{
Named list of label vectors: four perfect human raters (the actual coders),
flatten0 (majority collapse), random50, biased_pos (consensus-positive flips),
and drift_half (second-half flips).
}
\description{
Constructs the five-rater calibration battery: perfect humans must never be
rejected (false-rejection = 0 is the acceptance line); pathological raters
must be rejected with known power.
}
\examples{
\dontrun{
sim <- simulate_raters(meta)
}
}
