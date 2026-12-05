\name{stratum_of}
\alias{stratum_of}
\title{Classify a coder-label set into strata}
\usage{
stratum_of(labs)
}
\arguments{
\item{labs}{named list or vector of binary labels}
}
\value{
"cons_pos" (unanimous positive), "cons_neg" (unanimous negative), or
"disagree" (non-unanimous).
}
\description{Assigns the stratification label used by the reference-band estimator.}
