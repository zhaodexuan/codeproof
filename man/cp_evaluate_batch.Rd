\name{cp_evaluate_batch}
\alias{cp_evaluate_batch}
\title{Batch LLM evaluation with audit artifacts}
\usage{
cp_evaluate_batch(items, model, provider = c("deepseek", "openai", "lmstudio"),
                  role, prompt_tpl, rubric_version, prompt_version, run_id,
                  probe_id = "consistency", temperature = 0,
                  max_tokens = 1024, n_repeats = 1, audit_dir = "evidence_packs")
}
\arguments{
\item{items}{list of items with sample_index, text, item_hash,
majority_label, and round_tag fields}
\item{model}{model identifier}
\item{provider}{one of "deepseek", "openai", "lmstudio"}
\item{role}{system prompt (codebook definition)}
\item{prompt_tpl}{prompt template with a single \{\} placeholder}
\item{rubric_version}{rubric version string}
\item{prompt_version}{prompt version string}
\item{run_id}{run identifier}
\item{probe_id}{probe type}
\item{temperature}{temperature}
\item{max_tokens}{max tokens}
\item{n_repeats}{repeats per item}
\item{audit_dir}{output directory}
}
\value{
Invisible list of audit artifacts (also written to the JSONL file).
}
\description{
Evaluates items through an OpenAI-compatible endpoint (DeepSeek, OpenAI, or a
local LM Studio server) and writes schema-v1.1 audit artifacts. Requires the
'ellmer' package.
}
\examples{
\dontrun{
arts <- cp_evaluate_batch(items, model = "deepseek-flash", provider = "deepseek",
                          role = role, prompt_tpl = tpl,
                          rubric_version = "codebook-ramp-v0",
                          prompt_version = "p-yn-v0",
                          run_id = "run_20261204_hate_day0")
}
}
