# =============================================================================
# papers/personality_wages/R/run_compl_cog_check.R
# Robustness of RQ2 (trait x cognitive skill), 30 November 2026: is the
# complementarity between a trait and cognitive skills an education x cognitive
# skill interaction in disguise?
#
#   Rscript papers/personality_wages/R/run_compl_cog_check.R                       # 12 countries
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_compl_cog_check.R  # 19 countries
#
# Base model (as run_compl_cog.R, "edu" controls):
#   y ~ 5 traits + baseline + education + m_z + m_z^2 + traits x m_z
# Checks:
#   edu_x_cog : + education x m_z       (the return to cognitive skills differs by education)
#   plus_ter  : + education x m_z + traits x tertiary
# m = literacy, numeracy, or the joint index (mean of the two), standardized within
# country for every plausible value and replicate.
# =============================================================================

here::i_am("papers/personality_wages/R/run_compl_cog_check.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))
source(file.path(root, "R", "piaac_estimators.R"))
source(file.path(root, "papers", "personality_wages", "R", "article_estimators.R"))

options(piaac.cores = max(1L, as.integer(Sys.getenv("PIAAC_CORES", "1"))))
variant <- Sys.getenv("PIAAC_VARIANT", "main")
out_dir <- file.path(root, "papers", "personality_wages", "results_rq2check")
data_root <- Sys.getenv("RQ2_DATA", file.path(dirname(root), "piaac-ncs-wages-mediation", "data"))
ddir <- file.path(data_root, if (variant == "decile") "derived_decile" else "derived")
countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country
main12 <- c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP")
if (variant != "decile") countries <- intersect(main12, countries)
country_list <- load_country_data(countries, dir = ddir); names(country_list) <- countries

measures <- c(lit = "literacy", num = "numeracy", cog = "cog")
specs <- list(edu_x_cog = "education:m_z",
              plus_ter  = paste("education:m_z +", paste(paste0(trait_names, ":tertiary"), collapse = " + ")))

check_estimator <- function() function(d, w) {
  d$cog <- (d$literacy + d$numeracy) / 2
  d$tertiary <- as.numeric(as.integer(d$education) >= 4)
  dd <- complete_for(d, paste(base_rhs, "+ education + literacy + numeracy"), c("log_wage", w)); dd$.w <- dd[[w]]
  out <- c()
  for (mn in names(measures)) {
    dd$m_z <- wstd(dd[[measures[[mn]]]], dd$.w)
    for (sn in names(specs)) {
      rhs <- paste(base_rhs, "+ education + m_z + I(m_z^2) +", specs[[sn]], "+",
                   paste(paste0(trait_names, ":m_z"), collapse = " + "))
      cf <- stats::coef(wls(paste("log_wage ~", rhs), dd))
      out[paste0(sn, ":", mn, "|", trait_names)] <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "m_z"))
    }
  }
  out
}

res <- run_countries(country_list, check_estimator(), n_pv = 10)
tag <- if (variant == "decile") "_decile" else ""
saveRDS(res, file.path(out_dir, paste0("compl_cog_check", tag, ".rds")))
avg <- average_terms(res); pool <- pool_terms(res)
npos <- sapply(avg$term, function(tm) sum(sapply(res, function(r) r$estimate[r$term == tm]) > 0))
s <- data.frame(term = avg$term, mean = 100 * avg$pooled, se = 100 * avg$se, p = avg$p,
                re_est = 100 * pool$pooled[match(avg$term, pool$term)], re_p = pool$p[match(avg$term, pool$term)],
                n_pos = npos, k = avg$k)
s <- s[order(s$term), ]
utils::write.csv(s, file.path(out_dir, paste0("compl_cog_check_summary", tag, ".csv")), row.names = FALSE)
print(format(s, digits = 2), row.names = FALSE)
