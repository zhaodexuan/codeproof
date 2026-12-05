\name{human_anchor_check}
\alias{human_anchor_check}
\title{Human-anchor acceptance test (excluded-coder design)}
\usage{
human_anchor_check(ref)
}
\arguments{
\item{ref}{output of reference_distribution}
}
\value{
Data frame with one row per coder: LOO raw/kappa, the excluded-coder band, and
a pass/fail flag.
}
\description{
Verifies that every human coder's LOO agreement falls within the band
estimated from the OTHER coders. Any rejection indicates a defective judge
(the check must pass with zero rejections before LLM evaluation begins).
}
\examples{
\dontrun{
ref <- reference_distribution(items)
human_anchor_check(ref)
}
}
