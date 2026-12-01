# =============================================================================
# papers/personality_wages/R/run_compl_cog.R
# Complementarity between the Big Five and cognitive skills, 30 November 2026.
#
#   Rscript papers/personality_wages/R/run_compl_cog.R                       # 12 countries, log wages
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_compl_cog.R  # 19 countries, deciles
#
# Cognitive measures (each standardized within country, recomputed for every
# plausible value and replicate): literacy, numeracy, and a joint index (the mean of
# literacy and numeracy, standardized).
# Two control sets: "noedu" = other traits + baseline; "edu" = + 6 education categories.
#
# Test 1, interactions. One model per measure and control set:
#   y ~ 5 traits + m_z + m_z^2 + traits x m_z + controls
#   reported: trait x m_z (complementarity) and the return to m_z at average traits.
# Test 3, quadrants (Weinberger 2014). One model per trait, measure and control set:
#   y ~ hiT + hiM + hiT x hiM + other 4 traits + controls,
#   hi = above the weighted within-country median. Reported: hiT (high trait, low
#   cognitive), hiM (high cognitive, low trait), and hiT x hiM, the premium for being
#   high in both beyond the two separate premiums.
# Replicate weights x 10 plausible values; mean of country estimates and random-effects pool.
# =============================================================================

here::i_am("papers/personality_wages/R/run_compl_cog.R")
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
country_list <- load_country_data(countries, dir = ddir); names(country_list) <- countries

ctrls <- list(noedu = base_rhs, edu = paste(base_rhs, "+ education"))
measures <- c(lit = "literacy", num = "numeracy", cog = "cog")

compl_estimator <- function() function(d, w) {
  d$cog <- (d$literacy + d$numeracy) / 2
  out <- c()
  for (cn in names(ctrls)) {
    dd <- complete_for(d, paste(ctrls[[cn]], "+ literacy + numeracy"), c("log_wage", w)); dd$.w <- dd[[w]]
    for (mn in names(measures)) {
      dd$m_z <- wstd(dd[[measures[[mn]]]], dd$.w)
      # Test 1: interactions (all five traits in one model)
      rhs <- paste(ctrls[[cn]], "+ m_z + I(m_z^2) +", paste(paste0(trait_names, ":m_z"), collapse = " + "))
      cf <- stats::coef(wls(paste("log_wage ~", rhs), dd))
      key <- paste(cn, mn, sep = ":")
      out[paste0("int|", key, "|", trait_names)] <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "m_z"))
      out[paste0("int|", key, "|return_m")] <- cf[["m_z"]]
      # Test 3: quadrants, one model per trait
      dd$hiM <- as.numeric(dd$m_z > wtd_quantile(dd$m_z, dd$.w, 0.5))
      for (tr in trait_names) {
        dd$hiT <- as.numeric(dd[[tr]] > wtd_quantile(dd[[tr]], dd$.w, 0.5))
        others <- paste(setdiff(trait_names, tr), collapse = " + ")
        rq <- sub("^EXTR \\+ CONS \\+ OPEM \\+ EMOS \\+ AGRE", others, ctrls[[cn]])
        cq <- stats::coef(wls(paste("log_wage ~ hiT * hiM +", rq), dd))
        out[paste0("quad|", key, "|", tr, "|hiT")] <- cq[["hiT"]]
        out[paste0("quad|", key, "|", tr, "|hiM")] <- cq[["hiM"]]
        out[paste0("quad|", key, "|", tr, "|both")] <- cq[["hiT:hiM"]]
      }
    }
  }
  out
}

stopifnot(grepl("^EXTR \\+ CONS \\+ OPEM \\+ EMOS \\+ AGRE", base_rhs))
res <- run_countries(country_list, compl_estimator(), n_pv = 10)
tag <- if (variant == "decile") "_decile" else ""
saveRDS(res, file.path(out_dir, paste0("compl_cog", tag, ".rds")))

avg <- average_terms(res); pool <- pool_terms(res)
signs <- do.call(rbind, lapply(avg$term, function(tm) {
  est <- sapply(res, function(r) r$estimate[r$term == tm]); se <- sapply(res, function(r) r$se[r$term == tm])
  data.frame(term = tm, n_pos = sum(est > 0), n_pos_sig = sum(est / se > 1.96), n_neg_sig = sum(est / se < -1.96))
}))
s <- merge(merge(avg[, c("term", "pooled", "se", "p", "k")],
                 setNames(pool[, c("term", "pooled", "se", "p")], c("term", "re_est", "re_se", "re_p")), by = "term"),
           signs, by = "term")
num <- c("pooled", "se", "re_est", "re_se")
s[num] <- lapply(s[num], function(x) 100 * x)
names(s)[names(s) == "pooled"] <- "mean"
s <- s[order(s$term), ]
utils::write.csv(s, file.path(out_dir, paste0("compl_cog_summary", tag, ".csv")), row.names = FALSE)
print(format(s, digits = 2), row.names = FALSE)
