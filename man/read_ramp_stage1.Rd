\name{read_ramp_stage1}
\alias{read_ramp_stage1}
\title{Ingest RAMP Stage-1 coder labels}
\usage{
read_ramp_stage1(path, round = "6", coders = paste0("Coder", 1:6))
}
\arguments{
\item{path}{path to RAMP_Stage1.csv}
\item{round}{coder round to filter (default "6")}
\item{coders}{coder column names}
}
\value{
A list of items, each a named list of coder labels, with an attribute
"meta" containing sample_index, strata, texts, item hashes, and the coder
label matrix.
}
\description{
Reads the RAMP Stage-1 CSV and returns per-item coder labels for items with
at least two coders in the requested round. Text fields are normalized and
hashed per the schema-v1.1 rules.
}
\examples{
\dontrun{
items <- read_ramp_stage1("data/ramp_osf/RAMP_Stage1.csv")
}
}
