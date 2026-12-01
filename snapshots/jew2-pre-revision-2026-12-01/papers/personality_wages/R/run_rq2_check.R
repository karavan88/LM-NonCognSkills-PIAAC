# =============================================================================
# papers/personality_wages/R/run_rq2_check.R
# Check of RQ2 (complementarity with education and literacy) with simple
# regressions, 30 November 2026. Decides whether RQ2 stays a central question.
# Reads the prepared data of the submission; nothing in the main pipeline changes.
#
#   Rscript papers/personality_wages/R/run_rq2_check.R                       # 12 countries, log wages
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_rq2_check.R  # 19 countries, decile
#
# Specifications (survey weight, replicate weights x 10 plausible values):
#   A  trait x tertiary and trait x literacy together (= results/art_skills_compl.rds)
#   B  trait x tertiary only; controls: baseline + education + literacy + literacy^2
#   C  trait x tertiary only; controls: baseline + education (no literacy)
#   D  separate regressions for graduates and non-graduates (all controls free to
#      differ), controls as B; difference computed inside each replicate
#   E  trait x literacy only; controls as B
#   F  3 education levels in one model (lower secondary or less; upper or
#      post-secondary non-tertiary; tertiary), controls as B: the return at each
#      level and the differences between adjacent levels
# Aggregation: mean of country estimates (as in the paper) and random-effects pool.
# =============================================================================

here::i_am("papers/personality_wages/R/run_rq2_check.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))
source(file.path(root, "R", "piaac_estimators.R"))
source(file.path(root, "papers", "personality_wages", "R", "article_estimators.R"))

options(piaac.cores = max(1L, as.integer(Sys.getenv("PIAAC_CORES", "1"))))
variant <- Sys.getenv("PIAAC_VARIANT", "main")
out_dir <- file.path(root, "papers", "personality_wages", "results_rq2check")
dir.create(out_dir, showWarnings = FALSE)
data_root <- Sys.getenv("RQ2_DATA", file.path(dirname(root), "piaac-ncs-wages-mediation", "data"))
ddir <- file.path(data_root, if (variant == "decile") "derived_decile" else "derived")
countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country
main12 <- c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP")
if (variant != "decile") countries <- intersect(main12, countries)
country_list <- load_country_data(countries, dir = ddir)
names(country_list) <- countries

prep <- function(d, w) {
  d$lit_z <- wstd(d$literacy, d[[w]])
  d$tertiary <- as.numeric(as.integer(d$education) >= 4)
  d
}
ctrl_lit <- paste(base_rhs, "+ education + literacy + I(literacy^2)")
ctrl_nolit <- paste(base_rhs, "+ education")
int_terms <- function(m) paste(paste0(trait_names, ":", m), collapse = " + ")

fit_ints <- function(d, w, rhs, mods) {
  d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
  cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
  unlist(lapply(mods, function(m) stats::setNames(
    sapply(trait_names, function(tr) pick_interaction(cf, tr, m)), paste0(trait_names, "|x_", m))))
}

rq2_estimator <- function() function(d, w) {
  d <- prep(d, w)
  A <- fit_ints(d, w, paste(ctrl_lit, "+", int_terms("lit_z"), "+", int_terms("tertiary")), c("lit_z", "tertiary"))
  B <- fit_ints(d, w, paste(ctrl_lit, "+", int_terms("tertiary")), "tertiary")
  C <- fit_ints(d, w, paste(ctrl_nolit, "+ tertiary +", int_terms("tertiary")), "tertiary")
  E <- fit_ints(d, w, paste(ctrl_lit, "+", int_terms("lit_z")), "lit_z")
  # D: split by tertiary attainment; education categories still vary within each group
  slope <- function(s) {
    s <- complete_for(s, ctrl_lit, c("log_wage", w)); s$.w <- s[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", ctrl_lit), s)); cf[trait_names]
  }
  g <- slope(d[d$tertiary == 1, , drop = FALSE]); n <- slope(d[d$tertiary == 0, , drop = FALSE])
  D <- c(stats::setNames(g, paste0(trait_names, "|graduates")),
         stats::setNames(n, paste0(trait_names, "|non_graduates")),
         stats::setNames(g - n, paste0(trait_names, "|diff")))
  # F: 3 levels in one model, controls as B: lower secondary or less (reference),
  # upper or post-secondary non-tertiary (secondary), tertiary. Slope at each level
  # and the differences between adjacent levels.
  d$secondary <- as.numeric(as.integer(d$education) %in% 2:3)
  rhsF <- paste(ctrl_lit, "+", int_terms("secondary"), "+", int_terms("tertiary"))
  dF <- complete_for(d, rhsF, c("log_wage", w)); dF$.w <- dF[[w]]
  cf <- stats::coef(wls(paste("log_wage ~", rhsF), dF))
  lo <- cf[trait_names]
  ms <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "secondary"))
  ht <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "tertiary"))
  F <- c(stats::setNames(lo, paste0(trait_names, "|lower_sec")),
         stats::setNames(lo + ms, paste0(trait_names, "|secondary")),
         stats::setNames(lo + ht, paste0(trait_names, "|tertiary")),
         stats::setNames(ms, paste0(trait_names, "|sec_minus_low")),
         stats::setNames(ht - ms, paste0(trait_names, "|ter_minus_sec")))
  c(stats::setNames(A, paste0("A|", names(A))), stats::setNames(B, paste0("B|", names(B))),
    stats::setNames(C, paste0("C|", names(C))), stats::setNames(D, paste0("D|", names(D))),
    stats::setNames(E, paste0("E|", names(E))), stats::setNames(F, paste0("F|", names(F))))
}

res <- run_countries(country_list, rq2_estimator(), n_pv = 10)
tag <- if (variant == "decile") "_decile" else ""
saveRDS(res, file.path(out_dir, paste0("rq2", tag, ".rds")))

avg <- average_terms(res); pool <- pool_terms(res)
signs <- do.call(rbind, lapply(avg$term, function(tm) {
  est <- sapply(res, function(r) r$estimate[r$term == tm]); se <- sapply(res, function(r) r$se[r$term == tm])
  data.frame(term = tm, n_pos = sum(est > 0), n_pos_sig = sum(est / se > 1.96), n_neg_sig = sum(est / se < -1.96))
}))
s <- merge(merge(avg[, c("term", "pooled", "se", "p", "I2", "k")],
                 setNames(pool[, c("term", "pooled", "se", "p")], c("term", "re_est", "re_se", "re_p")), by = "term"),
           signs, by = "term")
num <- c("pooled", "se", "re_est", "re_se")
s[num] <- lapply(s[num], function(x) 100 * x)   # % per SD (decile: percentile points x 10)
names(s)[names(s) == "pooled"] <- "mean"
s <- s[order(s$term), ]
utils::write.csv(s, file.path(out_dir, paste0("rq2_summary", tag, ".csv")), row.names = FALSE)
print(format(s, digits = 2), row.names = FALSE)
