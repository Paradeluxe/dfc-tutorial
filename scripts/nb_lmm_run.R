# dFC LMM — aligned with scripts/_all_states_fix.R + _paper_final.R
# Usage: Rscript scripts/nb_lmm_run.R <lmm_input.csv> <out_dir>
#
# Protocol (paper):
#   random: ~1+Condition|Participant
#   method: REML, anova type=marginal
#   Bonferroni: alpha = 0.05 / K_states  (per DV, across states)
#   State with YA FO ~ 0: DV ~ FO * Condition (no Age)
#   Else: DV ~ FO * Age_Grp * Condition
#   Simple slopes YA/OA + 95% CI on FO:Age diff (baseline condition)
#   R2m / R2c via MuMIn when available

args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) {
  stop("Usage: Rscript nb_lmm_run.R <lmm_input.csv> <out_dir>")
}
csv_path <- args[[1]]
out_dir <- args[[2]]
dir.create(out_dir, recursive = TRUE, showWarnings = FALSE)

suppressPackageStartupMessages(library(nlme))
has_mumin <- requireNamespace("MuMIn", quietly = TRUE)
if (has_mumin) suppressPackageStartupMessages(library(MuMIn))

dfc <- read.csv(csv_path, stringsAsFactors = FALSE)
dfc$Age_Grp <- factor(dfc$Age_Grp)
dfc$Condition <- factor(dfc$Condition)
dfc$Participant <- factor(dfc$Participant)

fo_cols <- grep("^FO_S[0-9]+$", names(dfc), value = TRUE)
fo_cols <- fo_cols[order(as.integer(sub("FO_S", "", fo_cols)))]
K <- length(fo_cols)
ALPHA <- 0.05
ALPHA_BONF <- ALPHA / K

sink_file <- file.path(out_dir, "lmm_anova_log.txt")
zz <- file(sink_file, open = "wt")
sink(zz)
sink(zz, type = "message")

cat("=== dFC LMM (aligned with _all_states_fix / _paper_final) ===\n")
cat("input:", normalizePath(csv_path), "\n")
cat("N rows:", nrow(dfc), " participants:", nlevels(dfc$Participant), "\n")
cat("Random: (1+Condition|Participant) | method=REML | anova type=marginal\n")
cat(sprintf("Bonferroni per DV: alpha/%.0f = %.4f (K=%d states)\n\n", K, ALPHA_BONF, K))

anova_rows <- list()
key_rows <- list()
slope_rows <- list()

get_r2 <- function(m) {
  r2m <- NA_real_
  r2c <- NA_real_
  if (has_mumin) {
    r <- tryCatch(MuMIn::r.squaredGLMM(m), error = function(e) NULL)
    if (!is.null(r)) {
      r2m <- as.numeric(r[1, "R2m"])
      r2c <- as.numeric(r[1, "R2c"])
    }
  }
  c(r2m = r2m, r2c = r2c)
}

push_anova <- function(a, state, dv, formula, note, r2) {
  rn <- rownames(a)
  for (i in seq_len(nrow(a))) {
    p <- a[["p-value"]][i]
    anova_rows[[length(anova_rows) + 1]] <<- data.frame(
      state = state,
      dv = dv,
      formula = formula,
      note = note,
      term = rn[i],
      numDF = a$numDF[i],
      denDF = a$denDF[i],
      F_value = a[["F-value"]][i],
      p_value = p,
      p_bonf = min(p * K, 1),
      sig_raw = ifelse(!is.na(p) && p < ALPHA, "Y", ""),
      sig_bonf = ifelse(!is.na(p) && p < ALPHA_BONF, "Y", ""),
      R2m = unname(r2["r2m"]),
      R2c = unname(r2["r2c"]),
      stringsAsFactors = FALSE
    )
  }
}

for (fo_col in fo_cols) {
  state <- as.integer(sub("FO_S", "", fo_col))
  ya_rows <- dfc[as.character(dfc$Age_Grp) == "0", fo_col]
  ya_mean <- mean(ya_rows, na.rm = TRUE)
  oa_mean <- mean(dfc[as.character(dfc$Age_Grp) == "1", fo_col], na.rm = TRUE)
  ya_zero <- length(ya_rows) > 0 && is.finite(max(ya_rows, na.rm = TRUE)) &&
    max(ya_rows, na.rm = TRUE) < 1e-12

  for (dv in c("ER", "RT")) {
    if (ya_zero) {
      form_txt <- sprintf("%s ~ %s * Condition", dv, fo_col)
      note <- "no Age_Grp (YA FO~0); paper S0-style"
    } else {
      form_txt <- sprintf("%s ~ %s * Age_Grp * Condition", dv, fo_col)
      note <- "full FO*Age*Condition"
    }
    cat(sprintf("\n--- State %d  %s  [%s] ---\n", state, dv, note))
    cat("YA mean FO=", sprintf("%.4f", ya_mean),
        " OA mean FO=", sprintf("%.4f", oa_mean), "\n", sep = "")
    cat("formula:", form_txt, "\n")

    fml <- as.formula(form_txt)
    m <- tryCatch(
      lme(fml, random = ~ 1 + Condition | Participant, data = dfc, method = "REML"),
      error = function(e) {
        cat("LME ERROR:", conditionMessage(e), "\n")
        NULL
      }
    )
    if (is.null(m)) next

    a <- anova(m, type = "marginal")
    print(a)
    r2 <- get_r2(m)
    cat(sprintf("R2m=%.3f R2c=%.3f\n", r2["r2m"], r2["r2c"]))
    push_anova(a, state, dv, form_txt, note, r2)

    ci <- tryCatch(intervals(m, which = "fixed")$fixed, error = function(e) NULL)
    cf <- fixef(m)

    if (ya_zero) {
      # Key term: FO main (OA-driven)
      p <- a[fo_col, "p-value"]
      Fv <- a[fo_col, "F-value"]
      bonf_ok <- !is.na(p) && p < ALPHA_BONF
      cat(sprintf(
        "KEY FO main: F=%.2f p=%.4f  Bonf(<%.4f): %s\n",
        Fv, p, ALPHA_BONF, ifelse(bonf_ok, "PASS", "ns")
      ))
      slope <- unname(cf[fo_col])
      lo <- if (!is.null(ci)) ci[fo_col, "lower"] else NA_real_
      hi <- if (!is.null(ci)) ci[fo_col, "upper"] else NA_real_
      cat(sprintf(
        "OA-only FO slope: %.4f  95%%CI [%.4f, %.4f]\n",
        slope, lo, hi
      ))
      key_rows[[length(key_rows) + 1]] <- data.frame(
        state = state, dv = dv, key_term = fo_col,
        F_value = Fv, numDF = a[fo_col, "numDF"], denDF = a[fo_col, "denDF"],
        p_value = p, p_bonf = min(p * K, 1),
        sig_bonf = ifelse(bonf_ok, "Y", ""),
        YA_FO_mean = ya_mean, OA_FO_mean = oa_mean,
        YA_slope = NA_real_, OA_slope = slope, OA_minus_YA = NA_real_,
        diff_CI_lo = lo, diff_CI_hi = hi,
        R2m = unname(r2["r2m"]), R2c = unname(r2["r2c"]),
        formula = form_txt, note = note,
        stringsAsFactors = FALSE
      )
      slope_rows[[length(slope_rows) + 1]] <- data.frame(
        state = state, dv = dv, condition = "(OA FO main)",
        YA_slope = NA_real_, OA_slope = slope, stringsAsFactors = FALSE
      )
    } else {
      term2 <- paste0(fo_col, ":Age_Grp")
      term3 <- paste0(fo_col, ":Age_Grp:Condition")
      p2 <- a[term2, "p-value"]
      p3 <- a[term3, "p-value"]
      F2 <- a[term2, "F-value"]
      F3 <- a[term3, "F-value"]
      b2 <- !is.na(p2) && p2 < ALPHA_BONF
      b3 <- !is.na(p3) && p3 < ALPHA_BONF
      cat(sprintf(
        "KEY FO×Age: F(%.0f,%.0f)=%.2f p=%.4f  Bonf: %s\n",
        a[term2, "numDF"], a[term2, "denDF"], F2, p2, ifelse(b2, "PASS", "ns")
      ))
      cat(sprintf(
        "KEY FO×Age×Cond: F(%.0f,%.0f)=%.2f p=%.4f  Bonf: %s\n",
        a[term3, "numDF"], a[term3, "denDF"], F3, p3, ifelse(b3, "PASS", "ns")
      ))

      # Baseline-condition simple slopes (paper_final style)
      age_fx <- paste0(fo_col, ":Age_Grp1")
      ya_s <- unname(cf[fo_col])
      if (age_fx %in% names(cf)) {
        oa_s <- unname(cf[fo_col] + cf[age_fx])
        diff <- unname(cf[age_fx])
        dlo <- if (!is.null(ci) && age_fx %in% rownames(ci)) ci[age_fx, "lower"] else NA_real_
        dhi <- if (!is.null(ci) && age_fx %in% rownames(ci)) ci[age_fx, "upper"] else NA_real_
      } else {
        oa_s <- NA_real_
        diff <- NA_real_
        dlo <- NA_real_
        dhi <- NA_real_
      }
      cat(sprintf(
        "Baseline slopes: YA=%.4f  OA=%.4f  OA-YA=%.4f  95%%CI [%.4f, %.4f]\n",
        ya_s, oa_s, diff, dlo, dhi
      ))

      # Equal-weight marginal slopes across conditions (_slopes_hand.R)
      conds <- levels(dfc$Condition)
      ya_all <- c(ya_s)
      oa_all <- c(oa_s)
      for (j in seq_along(conds)[-1]) {
        cj <- conds[j]
        term_c <- paste0(fo_col, ":Condition", cj)
        term_ac <- paste0(fo_col, ":Age_Grp1:Condition", cj)
        yaj <- unname(cf[fo_col] + ifelse(term_c %in% names(cf), cf[term_c], 0))
        oaj <- unname(
          cf[fo_col] +
            ifelse(age_fx %in% names(cf), cf[age_fx], 0) +
            ifelse(term_c %in% names(cf), cf[term_c], 0) +
            ifelse(term_ac %in% names(cf), cf[term_ac], 0)
        )
        ya_all <- c(ya_all, yaj)
        oa_all <- c(oa_all, oaj)
        slope_rows[[length(slope_rows) + 1]] <- data.frame(
          state = state, dv = dv, condition = cj,
          YA_slope = yaj, OA_slope = oaj, stringsAsFactors = FALSE
        )
      }
      slope_rows[[length(slope_rows) + 1]] <- data.frame(
        state = state, dv = dv, condition = conds[1],
        YA_slope = ya_s, OA_slope = oa_s, stringsAsFactors = FALSE
      )
      cat(sprintf(
        "Equal-weight marginal: YA=%.4f OA=%.4f diff=%.4f\n",
        mean(ya_all), mean(oa_all), mean(oa_all) - mean(ya_all)
      ))

      key_rows[[length(key_rows) + 1]] <- data.frame(
        state = state, dv = dv, key_term = term2,
        F_value = F2, numDF = a[term2, "numDF"], denDF = a[term2, "denDF"],
        p_value = p2, p_bonf = min(p2 * K, 1),
        sig_bonf = ifelse(b2, "Y", ""),
        YA_FO_mean = ya_mean, OA_FO_mean = oa_mean,
        YA_slope = ya_s, OA_slope = oa_s, OA_minus_YA = diff,
        diff_CI_lo = dlo, diff_CI_hi = dhi,
        R2m = unname(r2["r2m"]), R2c = unname(r2["r2c"]),
        formula = form_txt, note = note,
        stringsAsFactors = FALSE
      )
      key_rows[[length(key_rows) + 1]] <- data.frame(
        state = state, dv = dv, key_term = term3,
        F_value = F3, numDF = a[term3, "numDF"], denDF = a[term3, "denDF"],
        p_value = p3, p_bonf = min(p3 * K, 1),
        sig_bonf = ifelse(b3, "Y", ""),
        YA_FO_mean = ya_mean, OA_FO_mean = oa_mean,
        YA_slope = NA_real_, OA_slope = NA_real_, OA_minus_YA = NA_real_,
        diff_CI_lo = NA_real_, diff_CI_hi = NA_real_,
        R2m = unname(r2["r2m"]), R2c = unname(r2["r2c"]),
        formula = form_txt, note = "3-way interaction",
        stringsAsFactors = FALSE
      )
    }
  }
}

sink(type = "message")
sink()
close(zz)

res <- do.call(rbind, anova_rows)
write.csv(res, file.path(out_dir, "lmm_anova_results.csv"), row.names = FALSE)

keys <- do.call(rbind, key_rows)
write.csv(keys, file.path(out_dir, "lmm_key_terms.csv"), row.names = FALSE)

if (length(slope_rows)) {
  slopes <- do.call(rbind, slope_rows)
  write.csv(slopes, file.path(out_dir, "lmm_simple_slopes.csv"), row.names = FALSE)
}

notes <- unique(res[, c("state", "dv", "formula", "note")])
write.csv(notes, file.path(out_dir, "lmm_model_notes.csv"), row.names = FALSE)

# Human summary (paper RESULTS style)
sum_path <- file.path(out_dir, "lmm_results_summary.txt")
con <- file(sum_path, open = "wt")
cat("dFC LMM summary (reviewer path)\n", file = con)
cat(sprintf("Bonferroni: 0.05/%d = %.4f per DV\n\n", K, ALPHA_BONF), file = con)
cat("Key terms (FO main if YA~0; else FO×Age and FO×Age×Cond):\n", file = con)
if (!is.null(keys) && nrow(keys)) {
  for (i in seq_len(nrow(keys))) {
    r <- keys[i, ]
    cat(sprintf(
      "  S%d %s  %s  F(%.0f,%.0f)=%.2f  p=%.4f  p_bonf=%.4f  Bonf=%s\n",
      r$state, r$dv, r$key_term, r$numDF, r$denDF, r$F_value,
      r$p_value, r$p_bonf, ifelse(r$sig_bonf == "Y", "PASS", "ns")
    ), file = con)
    if (!is.na(r$OA_minus_YA)) {
      cat(sprintf(
        "       YA_slope=%.4f OA_slope=%.4f OA-YA=%.4f CI[%.4f, %.4f]  R2m=%.3f R2c=%.3f\n",
        r$YA_slope, r$OA_slope, r$OA_minus_YA, r$diff_CI_lo, r$diff_CI_hi, r$R2m, r$R2c
      ), file = con)
    } else if (!is.na(r$OA_slope)) {
      cat(sprintf(
        "       OA FO slope=%.4f CI[%.4f, %.4f]  R2m=%.3f R2c=%.3f\n",
        r$OA_slope, r$diff_CI_lo, r$diff_CI_hi, r$R2m, r$R2c
      ), file = con)
    }
  }
}
close(con)

message("Wrote lmm_anova_results.csv (with p_bonf)")
message("Wrote lmm_key_terms.csv")
message("Wrote lmm_simple_slopes.csv")
message("Wrote lmm_results_summary.txt")
message("Log ", sink_file)
message("DONE")
