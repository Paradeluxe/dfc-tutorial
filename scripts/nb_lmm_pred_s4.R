# Marginal predictions for FO_S4 (paper Fig 3): equal-weight over 4 conditions.
# Args: lmm_input.csv outdir
args <- commandArgs(trailingOnly = TRUE)
if (length(args) < 2) stop("usage: nb_lmm_pred_s4.R <lmm_input.csv> <outdir>")
inp <- args[[1]]; outdir <- args[[2]]
dir.create(outdir, showWarnings = FALSE, recursive = TRUE)

suppressPackageStartupMessages({
  library(nlme)
})

dfc <- read.csv(inp, check.names = FALSE)
names(dfc)[names(dfc) == "Age_grp"] <- "Age_Grp"
dfc$Condition <- factor(dfc$Condition, levels = c("AX", "AY", "BX", "BY"))
dfc$Participant <- factor(dfc$Participant)
dfc$Age_Grp <- factor(dfc$Age_Grp)

# FO grid
fo_grid <- seq(0, 1, length.out = 51)

pred_one <- function(dv) {
  fml <- as.formula(paste0(dv, " ~ FO_S4 * Age_Grp * Condition"))
  m <- lme(fml, random = ~ 1 + Condition | Participant, data = dfc, method = "REML")
  b <- fixef(m)
  V <- vcov(m)
  nm <- names(b)

  # Design row for Age_Grp level + Condition, FO = x
  # Treatment contrasts: Age_Grp1, ConditionAY/BX/BY, interactions
  design_row <- function(fo, age1, cond) {
    # base AX, YA
    x <- setNames(rep(0, length(nm)), nm)
    x["(Intercept)"] <- 1
    x["FO_S4"] <- fo
    if (age1 == 1) {
      if ("Age_Grp1" %in% nm) x["Age_Grp1"] <- 1
      if ("FO_S4:Age_Grp1" %in% nm) x["FO_S4:Age_Grp1"] <- fo
    }
    if (cond != "AX") {
      cn <- paste0("Condition", cond)
      if (cn %in% nm) x[cn] <- 1
      fcn <- paste0("FO_S4:Condition", cond)
      if (fcn %in% nm) x[fcn] <- fo
      if (age1 == 1) {
        ac <- paste0("Age_Grp1:Condition", cond)
        if (ac %in% nm) x[ac] <- 1
        fac <- paste0("FO_S4:Age_Grp1:Condition", cond)
        if (fac %in% nm) x[fac] <- fo
      }
    }
    as.numeric(x[nm])
  }

  rows <- list()
  for (age1 in c(0, 1)) {
    for (fo in fo_grid) {
      # equal-weight mean over 4 conditions
      X <- do.call(rbind, lapply(c("AX", "AY", "BX", "BY"), function(cd)
        design_row(fo, age1, cd)))
      xbar <- colMeans(X)
      mu <- as.numeric(xbar %*% b)
      se <- sqrt(as.numeric(xbar %*% V %*% xbar))
      rows[[length(rows) + 1]] <- data.frame(
        FO_S4 = fo,
        Age_Grp = if (age1 == 0) "YA" else "OA",
        predicted = mu,
        se = se,
        lower = mu - 1.96 * se,
        upper = mu + 1.96 * se,
        dv = dv
      )
    }
  }
  do.call(rbind, rows)
}

er <- pred_one("ER")
rt <- pred_one("RT")
write.csv(er, file.path(outdir, "er_predicted_s4.csv"), row.names = FALSE)
write.csv(rt, file.path(outdir, "rt_predicted_s4.csv"), row.names = FALSE)
# also combined
write.csv(rbind(er, rt), file.path(outdir, "lmm_pred_s4.csv"), row.names = FALSE)
cat("wrote er_predicted_s4.csv rt_predicted_s4.csv lmm_pred_s4.csv\n")
