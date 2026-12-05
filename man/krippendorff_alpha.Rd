\name{krippendorff_alpha}
\alias{krippendorff_alpha}
\title{Krippendorff's alpha for nominal data (binary specialization)}
\usage{
krippendorff_alpha(units)
}
\arguments{
\item{units}{list of numeric vectors; each element is one unit's coder labels}
}
\value{
Krippendorff's alpha (nominal metric), computed via the coincidence-matrix
algorithm with missingness tolerance. Validated against the RAMP publication
value (alpha = .79 reported, .7909 computed on the same data).
}
\description{
Binary specialization of the coincidence-matrix algorithm. Units with fewer
than two labels are skipped. Multi-class support is planned.
}
\examples{
units <- list(c(1, 0, 1), c(1, 1, 0), c(0, 1, 1))
krippendorff_alpha(units)
}
