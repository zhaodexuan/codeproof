# codeproof :: verdict -- A-tier verdict / simulated raters / calibration / gold sampler

# [see package documentation]
std_raw_stat <- function(labels, majority, strata, weights, n_boot = 2000, seed = 20261203) {
  ok <- !is.na(labels)
  labels <- labels[ok]; majority <- majority[ok]; strata <- strata[ok]
  per <- sapply(names(weights), function(st) {
    idx <- strata == st
    if (sum(idx) == 0) return(NA_real_)
    mean(labels[idx] == majority[idx])
  })
  std <- sum(weights[names(per)] * per, na.rm = TRUE)
  set.seed(seed)
  bvals <- numeric(n_boot)
  for (b in seq_len(n_boot)) {
    tot <- 0
    for (st in names(weights)) {
      idx <- which(strata == st)
      if (length(idx) == 0) next
      smp <- labels[idx][sample.int(length(idx), length(idx), replace = TRUE)]
      tot <- tot + weights[[st]] * mean(smp == majority[idx])
    }
    bvals[b] <- tot
  }
  ci <- round(quantile(bvals, c(0.025, 0.975)), 4)
  list(std = round(std, 4), ci = ci,
       per_stratum = lapply(as.list(per), function(v) if (is.na(v)) "n/a" else round(v, 4)))
}

kappa_binary <- function(gold, pred) {
  ok <- !is.na(pred)
  gold <- gold[ok]; pred <- pred[ok]
  tp <- sum(gold == 1 & pred == 1); tn <- sum(gold == 0 & pred == 0)
  fp <- sum(gold == 0 & pred == 1); fn <- sum(gold == 1 & pred == 0)
  n <- tp + tn + fp + fn
  pe <- ((tp + fp) * (tp + fn) + (tn + fp) * (tn + fn)) / n^2
  po <- (tp + tn) / n
  if (1 - pe == 0) return(NA_real_)
  round((po - pe) / (1 - pe), 4)
}

# [see package documentation]
# [see package documentation]
a_tier_verdict <- function(llm_labels, majority, strata, weights, ref, n_boot = 2000, seed = 20261203) {
  st <- std_raw_stat(llm_labels, majority, strata, weights, n_boot, seed)
  kap <- kappa_binary(majority, llm_labels)
  hum_min <- min(ref$loo_raw)
  verdict <- if (st$std >= ref$band_all[1] && st$std <= ref$band_all[3]) "PASS-band" else "FAIL"
  list(std_raw = st$std, ci = st$ci, kappa = kap, verdict = verdict,
       human_min = hum_min, human_band_all = ref$band_all,
       per_stratum = st$per_stratum)
}

# [see package documentation]
# [see package documentation]
simulate_raters <- function(meta, seed = 20261203) {
  L <- meta$labels
  coders <- meta$coder_names
  n <- nrow(L)
  maj4 <- as.integer(rowMeans(L) >= 0.5)
  set.seed(seed)
  sim <- list()
  for (j in seq_along(coders)) sim[[paste0("human_", coders[j])]] <- L[, j]
  sim$flatten0 <- rep(0L, n)
  sim$random50 <- rbinom(n, 1, 0.5)
  # (dead placeholder removed in v0.1.0 review: biased_pos is computed directly below)
  sim$biased_pos <- ifelse(meta$strata == "cons_pos", 0L, maj4)
  half <- rep(c(FALSE, TRUE), length.out = n)
  sim$drift_half <- ifelse(half, 1L - maj4, maj4)
  sim
}

# [see package documentation]
# [see package documentation]
calibrate_verdict <- function(ref, sim, majority, strata, weights, n_boot = 1000) {
  tab <- data.frame(rater = character(0), std_raw = numeric(0), verdict = character(0),
                    is_human = logical(0), stringsAsFactors = FALSE)
  for (nm in names(sim)) {
    is_human <- grepl("^human_", nm)
    if (is_human) {
      cc <- sub("^human_", "", nm)
      bd <- ref$bands_others[[cc]]
      stat <- ref$loo_raw[[cc]]
      pass <- stat >= bd[1] && stat <= bd[3]
      tab <- rbind(tab, data.frame(rater = nm, std_raw = stat,
                                   verdict = if (pass) "PASS-band" else "FAIL",
                                   is_human = TRUE, stringsAsFactors = FALSE))
    } else {
      v <- a_tier_verdict(sim[[nm]], majority, strata, weights, ref, n_boot = n_boot)
      tab <- rbind(tab, data.frame(rater = nm, std_raw = v$std_raw, verdict = v$verdict,
                                   is_human = FALSE, stringsAsFactors = FALSE))
    }
  }
  tab$rejected <- tab$verdict != "PASS-band"
  list(table = tab,
       false_rejection_humans = sum(tab$rejected[tab$is_human]),
       n_humans = sum(tab$is_human),
       rejection_pathological = sum(tab$rejected[!tab$is_human]),
       n_pathological = sum(!tab$is_human))
}

# [see package documentation]
gold_sampler <- function(p, h, a = 0.90, min_class = 30, z = 1.96) {
  n_stat <- ceiling(z^2 * p * (1 - p) / h^2)
  n_floor <- ceiling(max(min_class / p, min_class / (1 - p)))
  list(mode_A_n = max(n_stat, n_floor), mode_A_stat = n_stat, mode_A_floor = n_floor,
       mode_B_per_class = ceiling(z^2 * a * (1 - a) / h^2))
}
