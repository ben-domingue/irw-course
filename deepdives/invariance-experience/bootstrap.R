# Parametric bootstrap for the pretest likelihood-ratio test of sigma_zeta in the
# lesson "Measurement invariance under treatment and life events".
#
# The lesson compares
#   m0: resp ~ treat + (1 | id) + (1 | item)
#   m1: resp ~ treat + (1 | id) + (treat | item)
# on gilbert_meta_20's pretest (wave 0) and refers the likelihood ratio to a 50:50
# mixture of chi-square(1) and chi-square(2) (Stram & Lee, 1994). That reference is
# asymptotic; here the responses are binary, m1 is often singular, and the
# correlation in m1 is undefined under the null. This script checks the reference by
# simulation: draw responses from the fitted m0 (new person and item effects each
# time, the same students, items, arms and missing-response pattern), refit m0 and m1,
# and compare the observed likelihood ratio with the simulated ones.
#
# Run by hand from the repository root (no token needed; it reads the IRW CSV):
#   Rscript deepdives/invariance-experience/bootstrap.R
# It writes deepdives/invariance-experience/bootstrap.rds (a small summary, committed);
# the lesson only reads that file.

suppressPackageStartupMessages(library(lme4))
set.seed(20261214)
B <- 200
dir <- file.path("deepdives", "invariance-experience")

url20 <- "https://redivis.com/api/v1/tables/datapages.item_response_warehouse:v60_0.gilbert_meta_20/rows?format=csv"
f20 <- read.csv(url20)
f20 <- f20[!is.na(f20$resp), ]
d <- f20[f20$wave == 0, c("id", "item", "treat", "resp")]

mix_p <- function(lr) 0.5 * pchisq(lr, 1, lower.tail = FALSE) + 0.5 * pchisq(lr, 2, lower.tail = FALSE)

# Fit both models, keeping any warnings and whether m1 is singular.
fit_pair <- function(d) {
  warn <- character()
  keep <- function(expr) withCallingHandlers(expr, warning = function(w) {
    warn <<- c(warn, conditionMessage(w)); invokeRestart("muffleWarning") })
  m0 <- keep(glmer(resp ~ treat + (1 | id) + (1 | item), d, family = binomial))
  m1 <- keep(glmer(resp ~ treat + (1 | id) + (treat | item), d, family = binomial))
  list(m0 = m0, lr = max(0, as.numeric(2 * (logLik(m1) - logLik(m0)))),
       singular = isSingular(m1), warnings = length(warn),
       convergence = any(grepl("converge", warn)))
}

t0 <- Sys.time()
obs <- fit_pair(d)
sims <- simulate(obs$m0, nsim = B)
reps <- lapply(seq_len(B), function(b) {
  db <- d; db$resp <- sims[[b]]
  r <- tryCatch(fit_pair(db), error = function(e) NULL)
  if (b %% 20 == 0) cat(sprintf("%d/%d, %.0f s\n", b, B, difftime(Sys.time(), t0, units = "secs")))
  if (is.null(r)) data.frame(lr = NA, singular = NA, warnings = NA, convergence = NA)
  else data.frame(lr = r$lr, singular = r$singular, warnings = r$warnings, convergence = r$convergence)
})
reps <- do.call(rbind, reps)
ok <- !is.na(reps$lr)

boot <- list(
  table = "gilbert_meta_20", wave = 0, seed = 20261214, replicates = B,
  lr_observed = obs$lr, observed_singular = obs$singular,
  p_mixture = mix_p(obs$lr),
  p_boot = (1 + sum(reps$lr[ok] >= obs$lr)) / (1 + sum(ok)),
  failed = sum(!ok), singular = sum(reps$singular[ok]),
  with_warnings = sum(reps$warnings[ok] > 0), convergence_warnings = sum(reps$convergence[ok]),
  # Calibration of the mixture reference: share of simulated p-values below .05, and
  # the simulated quantiles of the LR beside the mixture's.
  mixture_rejects_05 = mean(mix_p(reps$lr[ok]) < 0.05),
  lr_quantiles = rbind(bootstrap = quantile(reps$lr[ok], c(0.5, 0.9, 0.95)),
                       mixture = sapply(c(0.5, 0.9, 0.95), function(q)
                         uniroot(function(x) mix_p(x) - (1 - q), c(1e-8, 50))$root)),
  lr = reps$lr,
  seconds = as.numeric(difftime(Sys.time(), t0, units = "secs")),
  date_run = Sys.Date(), lme4 = as.character(packageVersion("lme4")))
saveRDS(boot, file.path(dir, "bootstrap.rds"))
str(boot[setdiff(names(boot), "lr")])
