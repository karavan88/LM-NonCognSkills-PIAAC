# =============================================================================
# R/piaac_simulate.R
# Creates FAKE data with the same columns and attributes as prepare_country()
# output, so that a paper can be rendered end to end without the PIAAC files
# (params$demo = TRUE). The numbers it produces mean nothing.
# =============================================================================

simulate_country <- function(cc, n = 700, n_reps = 20, seed = NULL,
                             has_occ2 = TRUE, has_long = TRUE) {
  if (is.null(seed)) seed <- sum(utf8ToInt(cc))
  set.seed(seed)
  shift <- stats::rnorm(1, 0, 0.01)              # small country differences
  tn <- c("EXTR", "CONS", "OPEM", "EMOS", "AGRE")
  Z <- matrix(stats::rnorm(n * 5), n, 5) %*% chol(0.2 + diag(0.8, 5))
  true <- as.data.frame(Z); names(true) <- tn
  d <- true
  d$age_band <- factor(sample(c("25-34", "35-44", "45-54"), n, TRUE))
  d$gender <- factor(sample(c("Women", "Men"), n, TRUE))
  d$born_in_country <- factor(sample(c("yes", "no", NA), n, TRUE, c(.85, .1, .05)))
  d$mother_education <- factor(sample(c("low", "mid", "high", NA), n, TRUE))
  d$father_education <- factor(sample(c("low", "mid", "high", NA), n, TRUE))
  edu_l <- 0.3 * true$CONS + 0.3 * true$OPEM + stats::rnorm(n)
  d$education <- cut(edu_l, stats::quantile(edu_l, 0:6 / 6), include.lowest = TRUE,
                     labels = c("Lower secondary or less", "Upper secondary", "Post-secondary non-tertiary",
                                "Tertiary professional", "Bachelor", "Master or research"))
  abil <- 0.25 * true$OPEM + 0.5 * edu_l + stats::rnorm(n)
  for (i in 1:10) {
    d[[paste0("PVLIT", i)]] <- 270 + 40 * abil + stats::rnorm(n, 0, 15)
    d[[paste0("PVNUM", i)]] <- 265 + 40 * abil + stats::rnorm(n, 0, 18)
    d[[paste0("PVAPS", i)]] <- 250 + 35 * abil + stats::rnorm(n, 0, 18)
  }
  occ_l <- 0.5 * edu_l + 0.2 * true$EXTR - 0.15 * true$AGRE + stats::rnorm(n)
  d$occupation <- cut(occ_l, stats::quantile(occ_l, 0:4 / 4), include.lowest = TRUE,
                      labels = paste0("skill", 1:4))
  d$occupation2 <- if (has_occ2)
    factor(paste0("o", as.integer(cut(occ_l + stats::rnorm(n, 0, .5), 12)))) else NA
  d$sector <- factor(sample(c("private", "public", "non-profit"), n, TRUE, c(.65, .3, .05)))
  d$establishment_size <- factor(sample(1:6, n, TRUE))
  sq <- function(x) pmin(pmax(round(stats::plogis(x) * 4) / 4, 0), 1)
  d$influence    <- sq(0.4 * true$EXTR + 0.4 * occ_l + stats::rnorm(n))
  d$organisation <- sq(0.3 * true$CONS + 0.3 * occ_l + stats::rnorm(n))
  d$learning     <- sq(0.3 * true$OPEM + 0.3 * occ_l + stats::rnorm(n))
  d$pressure     <- sq(0.1 * true$EMOS + stats::rnorm(n))
  d$cooperation  <- sq(0.2 * true$AGRE + stats::rnorm(n))
  d$tenure_years <- stats::rexp(n, 1 / 8)
  d$numeracy_use <- sq(0.5 * abil + stats::rnorm(n))
  d$supervisor <- stats::rbinom(n, 1, stats::plogis(-1 + 0.3 * true$EXTR))
  d$team <- stats::rbinom(n, 1, 0.6)
  d$satisfied <- stats::rbinom(n, 1, stats::plogis(0.8 + 0.3 * true$EMOS - 0.5 * d$pressure))
  d$weekly_hours <- pmin(60, round(stats::rnorm(n, 39, 6)))
  d$log_wage <- 2.5 + (0.03 + shift) * true$CONS + 0.02 * true$EXTR - 0.03 * true$AGRE +
    0.02 * true$EMOS + 0.12 * edu_l + 0.10 * abil + 0.15 * occ_l +
    0.2 * d$influence + 0.05 * true$EXTR * (d$influence - 0.5) +
    0.04 * abil * d$numeracy_use + stats::rnorm(n, 0, .4)
  d$log_wage <- round(d$log_wage, 2)
  for (t in tn) {
    if (has_long) d[[paste0(t, "_B")]] <- true[[t]] + stats::rnorm(n, 0, .8)
    d[[t]] <- true[[t]] + stats::rnorm(n, 0, .8)       # observed = noisy
  }
  d$SPFWT0 <- stats::runif(n, 500, 3000)
  for (r in seq_len(n_reps))
    d[[paste0("SPFWT", r)]] <- d$SPFWT0 * sample(c(0.3, 1.7), n, TRUE)
  d$country <- cc
  d$log_wage_nobonus <- d$log_wage - stats::rexp(n, 20)
  d$wage_reported_directly <- stats::rbinom(n, 1, 0.9) == 1
  d$VEMETHOD <- "FAY"; d$VEFAYFAC <- 0.3
  attr(d, "country") <- cc; attr(d, "ve_method") <- "fay"; attr(d, "fay") <- 0.3
  attr(d, "n_reps") <- n_reps
  attr(d, "n_eligible_before_wage_rules") <- n + 10L; attr(d, "n_dropped_by_wage_rules") <- 10L
  d
}
