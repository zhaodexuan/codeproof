\name{write_audit_jsonl}
\alias{write_audit_jsonl}
\title{Write audit artifacts as JSONL}
\usage{
write_audit_jsonl(artifacts, path, append = FALSE)
}
\arguments{
\item{artifacts}{list of audit artifacts}
\item{path}{output path (.jsonl)}
\item{append}{append to an existing file (default FALSE)}
}
\description{
Writes each artifact as one JSON line (schema v1.1). Requires jsonlite.
}
