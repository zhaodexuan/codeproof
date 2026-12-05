\name{o15_norm_text}
\alias{o15_norm_text}
\title{Canonical text normalization (schema V5 entry point)}
\usage{
o15_norm_text(x)
}
\arguments{
\item{x}{character vector}
}
\value{
A character vector with Unicode NFC normalization, curly quotes mapped to
straight quotes, whitespace runs collapsed, and leading/trailing whitespace
trimmed.
}
\description{
Applies the frozen normalization pipeline so that item hashes are byte-identical
across the Python and R implementations. Requires the 'stringi' package for
NFC normalization; if unavailable, normalization degrades and a warning is
emitted (hashes will then match only the R implementation).
}
\examples{
\dontrun{
o15_norm_text(c("café  test", "it\u2019s fine"))
}
}
