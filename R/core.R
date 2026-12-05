# codeproof :: core -- normalization / RAMP ingestion / reliability and reference distribution (incl. excluded-coder design)

# [see package documentation]
# [see package documentation]
o15_norm_text <- function(x) {
  x <- as.character(x)
  if (requireNamespace("stringi", quietly = TRUE)) {
    x <- stringi::stri_trans_nfc(x)
  } else {
    warning("stringi not available: NFC normalization degraded to identity (Python-side hashes are canonical)")
  }
  x <- chartr("\u2018\u2019\u201C\u201D", "''\"\"", x)
  x <- gsub("\\s+", " ", x)
  trimws(x)
}

item_hash16 <- function(s) {
  s <- as.character(s)
  if (requireNamespace("digest", quietly = TRUE)) {
    substr(digest::digest(s, algo = "sha256", serialize = FALSE), 1, 16)
  } else {
# [see package documentation]
    h <- 0L
    for (ch in strsplit(s, "")[[1]]) {
      h <- (h * 31L + strtoi(paste0("0x", sprintf("%02x", utf8ToInt(ch)[1])), base = 16L)) %% 2^48
    }
    substr(sprintf("%012x", h), 1, 16)
  }
}

# [see package documentation]
# [see package documentation]
read_ramp_stage1 <- function(path, round = "6", coders = paste0("Coder", 1:6)) {
  d <- read.csv(path, fileEncoding = "UTF-8-BOM", check.names = FALSE, stringsAsFactors = FALSE)
  d <- d[d$Round == round, , drop = FALSE]
  items <- list()
  L <- NULL
  si <- 0
  strata <- character(0)
  texts <- character(0)
  hashes <- character(0)
  labels_mat <- NULL
  lab_rows <- list()
  for (i in seq_len(nrow(d))) {
    labs <- list()
    for (cd in coders) {
      v <- d[[cd]][i]
      vn <- suppressWarnings(as.numeric(as.character(v)))
      if (!is.na(vn)) labs[[cd]] <- as.integer(vn)
    }
    if (length(labs) < 2) next
    si <- si + 1
    vals <- unlist(labs)
    st <- if (length(unique(vals)) == 1) {
      if (mean(vals) >= 0.5) "cons_pos" else "cons_neg"
    } else "disagree"
    txt <- as.character(d$text[i])
    items[[si]] <- labs
    strata[si] <- st
    texts[si] <- txt
    hashes[si] <- item_hash16(o15_norm_text(txt))
    lv <- labs[coders[coders %in% names(labs)]]
    lab_rows[[si]] <- setNames(as.numeric(lv), names(lv))
  }
  labels_mat <- do.call(rbind, lab_rows)
  colnames(labels_mat) <- names(lab_rows[[1]])
  attr(items, "meta") <- list(
    round = round, n = length(items), strata = strata, texts = texts, hashes = hashes,
    labels = labels_mat, coder_names = coders[coders %in% colnames(labels_mat)],
    sample_index = sprintf("RAMP-R%s-%04d", round, seq_len(length(items)))
  )
  items
}

# [see package documentation]
stratum_of <- function(labs) {
  vals <- unlist(labs)
  if (length(unique(vals)) == 1) {
    if (mean(vals) >= 0.5) "cons_pos" else "cons_neg"
  } else "disagree"
}

# [see package documentation]
# [see package documentation]
krippendorff_alpha <- function(units) {
  nprime <- 0
  o <- matrix(0, 2, 2)   # row/col index 1 = value 0, 2 = value 1
  for (u in units) {
    vs <- as.numeric(u)
    m <- length(vs)
    if (m < 2) next
    nprime <- nprime + m
    w <- 1 / (m - 1)
    for (a in seq_len(m)) for (b in seq_len(m)) {
      if (a == b) next
      o[vs[a] + 1, vs[b] + 1] <- o[vs[a] + 1, vs[b] + 1] + w
    }
  }
  if (nprime < 2) return(NA_real_)
  Do <- (sum(o) - sum(diag(o))) / nprime
  rowsums <- rowSums(o)
  De <- (nprime^2 - sum(rowsums^2)) / (nprime * (nprime - 1))
  1 - Do / De
}

# [see package documentation]
# [see package documentation]
# [see package documentation]
# [see package documentation]
reference_distribution <- function(items, coders = NULL, n_boot = 2000, seed = 20261203) {
  meta <- attr(items, "meta")
  L <- meta$labels
  coders <- if (is.null(coders)) meta$coder_names else coders
  L <- L[, coders, drop = FALSE]
  n <- nrow(L)
  strata <- meta$strata
# Majority-of-others vector per coder
  M3 <- matrix(0, n, length(coders))
  for (j in seq_along(coders)) {
    others <- L[, -j, drop = FALSE]
    M3[, j] <- as.integer(rowMeans(others) >= 0.5)
  }
  A <- (L == M3) * 1            # per-item agreement with others-majority (0/1)
  colnames(A) <- coders
  colnames(M3) <- paste0("maj_others_", coders)
  loo_raw <- colMeans(A)
# [see package documentation]
  per_stratum <- lapply(c("cons_pos", "disagree", "cons_neg"), function(st) {
    idx <- strata == st
    colMeans(A[idx, , drop = FALSE])
  })
  names(per_stratum) <- c("cons_pos", "disagree", "cons_neg")
# [see package documentation]
  kappa <- numeric(length(coders))
  for (j in seq_along(coders)) {
    tp <- sum(L[, j] == 1 & M3[, j] == 1)
    tn <- sum(L[, j] == 0 & M3[, j] == 0)
    fp <- sum(L[, j] == 0 & M3[, j] == 1)
    fn <- sum(L[, j] == 1 & M3[, j] == 0)
    pe <- ((tp + fp) * (tp + fn) + (tn + fp) * (tn + fn)) / n^2
    po <- (tp + tn) / n
    kappa[j] <- (po - pe) / (1 - pe)
  }
  names(kappa) <- coders
  # bootstrap
  set.seed(seed)
  B <- matrix(0, n_boot, length(coders))
  for (b in seq_len(n_boot)) {
    idx <- sample.int(n, n, replace = TRUE)
    B[b, ] <- colMeans(A[idx, , drop = FALSE])
  }
  colnames(B) <- coders
# Excluded-coder bands: for testing coder c, the band comes from the other coders' bootstrap draws
  bands_others <- lapply(coders, function(cc) {
    others <- setdiff(coders, cc)
    v <- as.vector(B[, others, drop = FALSE])
    round(quantile(v, c(0.025, 0.5, 0.975)), 4)
  })
  names(bands_others) <- coders
  band_all <- round(quantile(as.vector(B), c(0.025, 0.5, 0.975)), 4)
  alpha <- krippendorff_alpha(items)
  list(
    alpha = round(alpha, 4), n = n, coders = coders,
    loo_raw = round(loo_raw, 4), loo_kappa = round(kappa, 4),
    per_stratum = lapply(per_stratum, function(x) round(x, 4)),
    boot = B, bands_others = bands_others, band_all = band_all,
    A = A, majority_others = M3, weights = round(table(strata) / n, 4)
  )
}

# [see package documentation]
# [see package documentation]
human_anchor_check <- function(ref) {
  coders <- ref$coders
  res <- data.frame(coder = coders, loo_raw = ref$loo_raw[coders],
                    loo_kappa = ref$loo_kappa[coders],
                    band_low = NA_real_, band_mid = NA_real_, band_high = NA_real_,
                    pass = NA, stringsAsFactors = FALSE)
  for (cc in coders) {
    bd <- ref$bands_others[[cc]]
    res$band_low[res$coder == cc] <- bd[1]
    res$band_mid[res$coder == cc] <- bd[2]
    res$band_high[res$coder == cc] <- bd[3]
    res$pass[res$coder == cc] <- (ref$loo_raw[[cc]] >= bd[1]) && (ref$loo_raw[[cc]] <= bd[3])
  }
  res
}
