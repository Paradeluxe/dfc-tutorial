# Install R packages for notebook 03 (run once per machine)
#   Rscript scripts/install_r_deps.R
pkgs <- c("nlme", "MuMIn")
for (p in pkgs) {
  if (!requireNamespace(p, quietly = TRUE)) {
    install.packages(p, repos = "https://cloud.r-project.org")
  }
}
stopifnot(requireNamespace("nlme", quietly = TRUE))
cat("R deps OK: nlme required; MuMIn optional (present=",
    requireNamespace("MuMIn", quietly = TRUE), ")\n", sep = "")
