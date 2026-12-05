\name{item_hash16}
\alias{item_hash16}
\title{Truncated SHA-256 item hash}
\usage{
item_hash16(s)
}
\arguments{
\item{s}{character string (the normalized text)}
}
\value{
First 16 hex characters of the SHA-256 digest.
}
\description{
Computes the schema-v1.1 item_text_hash field. Requires the 'digest' package.
}
\examples{
\dontrun{
item_hash16(o15_norm_text("some comment text"))
}
}
