\name{calibrate_verdict}
\alias{calibrate_verdict}
\title{Run the full calibration battery}
\usage{
calibrate_verdict(ref, sim, majority, strata, weights, n_boot = 1000)
}
\arguments{
\item{ref}{reference_distribution output}
\item{sim}{simulate_raters output}
\item{majority}{majority label vector}
\item{strata}{stratum vector}
\item{weights}{stratum weights}
\item{n_boot}{bootstrap draws}
}
\value{
Table with per-rater verdict, plus false-rejection count for perfect humans
(acceptance line: must be 0) and rejection count for pathological raters.
}
\description{
Evaluates every simulated rater under the frozen verdict rule. Humans are
evaluated under the excluded-coder design; pathological raters under the
all-coder band.
}
\examples{
\dontrun{
cal <- calibrate_verdict(ref, sim, maj4, strata, ref$weights)
cal$table
}
}
