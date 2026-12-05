# codeproof :: audit -- schema-v1.1 audit artifacts + ellmer batch evaluation

# [see package documentation]
build_audit_artifact <- function(run_id, probe_id, provider, model_snapshot_id,
                                 request_hash, rubric_version, prompt_version,
                                 temperature, sample_index, item_text_hash,
                                 parsed_label, parse_status,
                                 human_ref = NULL, round_tag = NULL,
                                 cost_tokens_in = NULL, cost_tokens_out = NULL,
                                 notes = NULL, served_as = NULL) {
  stopifnot(probe_id %in% c("consistency", "stability_option", "stability_position",
                            "stability_reverse", "stability_wording", "validity_blind",
                            "drift_sentinel", "drift_anchor"))
  stopifnot(parse_status %in% c("ok", "parse_error", "api_error", "refused"))
  if (parse_status != "ok" && !is.null(parsed_label) && !is.na(parsed_label) && parsed_label != "") {
    stop("V1: parsed_label must be NULL when parse_status != ok")
  }
  need_ref <- probe_id %in% c("consistency", "drift_sentinel", "drift_anchor")
  if (need_ref && is.null(human_ref)) stop("V2: human_ref is required for this probe type")
  aid_src <- paste(run_id, model_snapshot_id, sample_index, probe_id, as.numeric(Sys.time()))
  aid <- paste0("art_", substr(digest_hex(aid_src), 1, 12))
  art <- list(
    schema_version = "1.1", artifact_id = aid, run_id = run_id, probe_id = probe_id,
    timestamp_utc = format(as.POSIXct(Sys.time(), tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
    provider = provider, model_snapshot_id = model_snapshot_id, request_hash = request_hash,
    rubric_version = rubric_version, prompt_version = prompt_version,
    temperature = temperature, sample_index = sample_index, item_text_hash = item_text_hash,
    response_digest = "", parsed_label = if (is.null(parsed_label)) NULL else parsed_label,
    parse_status = parse_status
  )
  if (!is.null(human_ref)) art$human_ref <- human_ref
  if (!is.null(round_tag)) art$round_tag <- round_tag
  if (!is.null(cost_tokens_in)) art$cost_tokens_in <- cost_tokens_in
  if (!is.null(cost_tokens_out)) art$cost_tokens_out <- cost_tokens_out
  if (!is.null(notes)) art$notes <- notes
  if (!is.null(served_as) && served_as != model_snapshot_id) art$notes <- paste(art$notes, "; served_as=" %||% "", served_as)
  art
}

digest_hex <- function(s) {
  if (requireNamespace("digest", quietly = TRUE)) {
    digest::digest(s, algo = "sha256", serialize = FALSE)
  } else {
# [see package documentation]
    h <- 0L
    for (ch in strsplit(s, "")[[1]]) h <- (h * 31L + utf8ToInt(ch)[1]) %% 2^48
    sprintf("%012x", h)
  }
}

`%||%` <- function(a, b) if (is.null(a)) b else a

# [see package documentation]
write_audit_jsonl <- function(artifacts, path, append = FALSE) {
  if (requireNamespace("jsonlite", quietly = TRUE)) {
    lines <- vapply(artifacts, function(a) jsonlite::toJSON(a, auto_unbox = TRUE, null = "null"), "")
    con <- file(path, open = if (append) "at" else "wt", encoding = "UTF-8")
    writeLines(lines, con, useBytes = TRUE)
    close(con)
  } else {
    stop("writing audit artifacts requires jsonlite (Suggests)")
  }
  invisible(path)
}

# [see package documentation]
# [see package documentation]
cp_evaluate_batch <- function(items, model, provider = c("deepseek", "openai", "lmstudio"),
                              role, prompt_tpl, rubric_version, prompt_version,
                              run_id, probe_id = "consistency", temperature = 0,
                              max_tokens = 1024, n_repeats = 1, audit_dir = "evidence_packs") {
  if (!requireNamespace("ellmer", quietly = TRUE)) {
    stop("ellmer is not installed: install.packages('ellmer', lib = <writable library>)")
  }
  provider <- match.arg(provider)
  key_env <- switch(provider, deepseek = "DEEPSEEK_API_KEY", openai = "OPENAI_API_KEY", lmstudio = NA)
  key <- if (is.na(key_env)) "" else Sys.getenv(key_env)
  if (provider != "lmstudio" && key == "") stop("environment variable ", key_env, " is not set")
  base_url <- switch(provider, deepseek = "https://api.deepseek.com",
                     openai = "https://api.openai.com/v1", lmstudio = "http://localhost:1234/v1")
  ch <- ellmer::chat_openai(system_prompt = role, base_url = base_url,
                            api_key = if (nzchar(key)) key else "lm-studio",
                            model = model,
                            params = list(temperature = temperature, max_tokens = max_tokens))
  if (length(gregexpr("\\{\\}", prompt_tpl)[[1]]) != 1 || prompt_tpl == "") stop("prompt template placeholder not unique")
  out <- list()
  audit_path <- file.path(audit_dir, paste0("audit_", run_id, ".jsonl"))
  dir.create(dirname(audit_path), showWarnings = FALSE, recursive = TRUE)
  for (it in items) {
    user <- gsub("{}", it$text, prompt_tpl, fixed = TRUE)
    for (rep in seq_len(n_repeats)) {
      t0 <- Sys.time()
      ans <- tryCatch(ch$chat(user), error = function(e) paste0("__ERR__", conditionMessage(e)))
      dt <- as.numeric(difftime(Sys.time(), t0, units = "secs"))
      status <- "ok"; label <- NA
      if (grepl("^__ERR__", ans)) { status <- "api_error"; ans <- substr(ans, 8, 200) }
      else {
        m <- regmatches(tolower(ans), regexpr("^(yes|no)\\b", tolower(ans)))
        if (length(m) == 0) { status <- "parse_error" } else { label <- if (m == "yes") 1L else 0L }
      }
      art <- list(
        schema_version = "1.1",
        artifact_id = paste0("art_", substr(digest_hex(paste(run_id, model, it$sample_index, rep, Sys.time())), 1, 12)),
        run_id = run_id, probe_id = probe_id,
        timestamp_utc = format(as.POSIXct(Sys.time(), tz = "UTC"), "%Y-%m-%dT%H:%M:%SZ", tz = "UTC"),
        provider = provider, model_snapshot_id = model,
        request_hash = substr(digest_hex(paste(role, user, temperature, max_tokens, model)), 1, 16),
        rubric_version = rubric_version, prompt_version = prompt_version,
        temperature = temperature, sample_index = it$sample_index,
        item_text_hash = it$item_hash, response_digest = substr(digest_hex(ans), 1, 16),
        parsed_label = if (status == "ok") label else NULL,
        parse_status = status,
        human_ref = list(ref_coder_id = "consensus_or_majority", gold_label = it$majority_label),
        round_tag = it$round_tag %||% NULL,
        notes = paste0("cfg=R_pkg; rep=", rep, "; secs=", round(dt, 1),
                       if (status == "api_error") paste0("; ellmer_err=", ans))
      )
      out[[length(out) + 1]] <- art
      write_audit_jsonl(list(art), audit_path, append = file.exists(audit_path))
    }
  }
  invisible(out)
}
