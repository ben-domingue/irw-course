# Acquiescence: what happens to a sum score when some respondents tend to agree with
# whatever they are asked? Ten four-point items measure one trait (self-esteem, say).
# `n_rev` of them are reverse-worded: agreeing means less of the trait, so we reverse
# their scores (key them) before summing. Base R only. New for this course
# (EDUC 252 c2 discusses reverse-worded items; the simulation is not in the 252 code).
set.seed(7)
n     <- 2000                   # respondents
acq   <- 0.5                    # spread (SD) of the tendency to agree (try 0, then 1)
n_rev <- 0                      # how many of the ten items are reverse-worded (try 5)

trait <- rnorm(n)
agree <- acq * rnorm(n)         # each respondent's tendency to agree, unrelated to the trait
rev   <- seq_len(10) <= n_rev   # which items are reverse-worded

# How much a respondent agrees with an item: the trait pushes agreement up on a forward
# item and down on a reverse-worded one; the tendency to agree pushes it up on both.
x <- sapply(rev, function(is_rev) {
  raw  <- (if (is_rev) -0.6 else 0.6) * trait + agree + 0.8 * rnorm(n)
  resp <- cut(raw, breaks = c(-Inf, -1, 0, 1, Inf), labels = FALSE)   # 1 to 4
  if (is_rev) 5 - resp else resp                                      # keyed
})

alpha <- function(m) { k <- ncol(m); k / (k - 1) * (1 - sum(apply(m, 2, var)) / var(rowSums(m))) }
s <- rowSums(x)                 # the sum score
# Squared correlations: the share of the sum score's variance that goes with each.
round(c(alpha = alpha(x), trait_share = cor(s, trait)^2,
        agreeing_share = if (acq > 0) cor(s, agree)^2 else 0), 2)
