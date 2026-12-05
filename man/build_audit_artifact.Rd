\name{build_audit_artifact}
\alias{build_audit_artifact}
\title{Build a schema-v1.1 audit artifact}
\usage{
build_audit_artifact(run_id, probe_id, provider, model_snapshot_id,
                     request_hash, rubric_version, prompt_version,
                     temperature, sample_index, item_text_hash,
                     parsed_label, parse_status, human_ref = NULL,
                     round_tag = NULL, cost_tokens_in = NULL,
                     cost_tokens_out = NULL, notes = NULL, served_as = NULL)
}
\arguments{
\item{run_id}{run identifier}
\item{probe_id}{probe type (see enum)}
\item{provider}{provider name}
\item{model_snapshot_id}{model identifier}
\item{request_hash}{truncated request hash}
\item{rubric_version}{rubric version string}
\item{prompt_version}{prompt version string}
\item{temperature}{temperature}
\item{sample_index}{item identifier}
\item{item_text_hash}{normalized text hash}
\item{parsed_label}{parsed label or NULL}
\item{parse_status}{one of ok/parse_error/api_error/refused}
\item{human_ref}{optional human reference (required for consistency and drift probes)}
\item{round_tag}{optional round tag}
\item{cost_tokens_in}{optional input tokens}
\item{cost_tokens_out}{optional output tokens}
\item{notes}{optional notes}
\item{served_as}{optional served-model name}
}
\value{
A list conforming to the schema-v1.1 audit artifact specification, with rules
V1 (parse coherence) and V2 (probe-reference requirement) enforced at
construction time.
}
\description{
Builds and validates a single audit artifact at construction time. Every
LLM evaluation writes one artifact per call, recording the model snapshot,
request hash, rubric and prompt versions, response digest, and human
reference -- making every reported number traceable to a hashed measurement.
}
\examples{
\dontrun{
art <- build_audit_artifact(run_id = "run_20261204_hate_day0",
  probe_id = "drift_sentinel", provider = "deepseek",
  model_snapshot_id = "deepseek-flash", request_hash = "4f321e368bba5eb2",
  rubric_version = "codebook-ramp-v0", prompt_version = "p-yn-v0",
  temperature = 0, sample_index = "RAMP-R6-0033",
  item_text_hash = "c079b695901bd6ef", parsed_label = 1,
  parse_status = "ok",
  human_ref = list(ref_coder_id = "consensus_or_majority", gold_label = 1))
}
}
