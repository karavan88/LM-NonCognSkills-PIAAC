# =============================================================================
# papers/personality_wages/R/run_rq2_level.R
# Returns to the Big Five by level of education, 1 December 2026 (the author's grouping).
# Levels, defined for every country:
#   secondary  : general secondary or below (lower secondary or less; upper secondary with no
#                vocational field of study)
#   vocational : secondary vocational (upper secondary with a field of study, post-secondary
#                non-tertiary, and tertiary professional, ISCED 5B)
#   higher     : bachelor, master or research degree
# Level comes from EDCAT6_TC1. Upper-secondary graduates are vocational if they name a field
# of study (B2_Q04a = 1-15); PIAAC records a field only for programmes with a specialisation.
# Against the official orientation code (B2_Q01), released in 15 of the 19 countries, this rule
# agrees for 97-99% of upper-secondary graduates (Italy 89%, Korea 93%).
# One model per country: each skill interacted with vocational and higher (secondary =
# reference); controls: baseline, the 6 education categories, literacy and literacy^2.
# Replicate weights x 10 plausible values. Mean of countries and random-effects pool.
#
#   Rscript papers/personality_wages/R/run_rq2_level.R                       # 12 countries
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_rq2_level.R  # 19 countries
# =============================================================================

here::i_am("papers/personality_wages/R/run_rq2_level.R")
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

add_level <- function(d, cc) {
  f <- c(file.path(root, "01_data", sprintf("PRG%sP2.sav", cc)),
         file.path(root, "01_data", sprintf("prg%sp2_sav", tolower(cc)), sprintf("PRG%sP2.sav", cc)))
  raw <- haven::read_sav(f[file.exists(f)][1], col_select = c("SEQID", "B2_Q04a"))
  fld <- as.numeric(raw$B2_Q04a)[match(d$SEQID, raw$SEQID)]
  e <- as.integer(d$education)
  voc <- (e == 2 & fld %in% 1:15) | e %in% 3:4
  d$track <- factor(ifelse(e >= 5, "higher", ifelse(voc, "vocational", "secondary")), levels = c("secondary", "vocational", "higher"))
  d
}
country_list <- load_country_data(countries, dir = ddir); names(country_list) <- countries
country_list <- Map(add_level, country_list, names(country_list))

ctrl <- paste(base_rhs, "+ track + education + literacy + I(literacy^2)")
track_estimator <- function() function(d, w) {
  d$voc <- as.numeric(d$track == "vocational"); d$ter <- as.numeric(d$track == "higher")
  rhs <- paste(ctrl, "+", paste(c(paste0(trait_names, ":voc"), paste0(trait_names, ":ter")), collapse = " + "))
  d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
  cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
  gen <- cf[trait_names]
  v <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "voc"))
  t <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "ter"))
  c(stats::setNames(gen, paste0(trait_names, "|secondary")),
    stats::setNames(gen + v, paste0(trait_names, "|vocational")),
    stats::setNames(gen + t, paste0(trait_names, "|higher")),
    stats::setNames(v, paste0(trait_names, "|voc_minus_sec")),
    stats::setNames(t, paste0(trait_names, "|high_minus_sec")),
    stats::setNames(t - v, paste0(trait_names, "|high_minus_voc")))
}

# group sizes in the wage sample
sizes <- t(sapply(country_list, function(d) table(d$track[!is.na(d$log_wage)])))
print(sizes)

res <- run_countries(country_list, track_estimator(), n_pv = 10)
tag <- if (variant == "decile") "_decile" else ""
saveRDS(list(res = res, sizes = sizes), file.path(out_dir, paste0("rq2_level", tag, ".rds")))

avg <- average_terms(res); pool <- pool_terms(res)
signs <- do.call(rbind, lapply(avg$term, function(tm) {
  est <- sapply(res, function(r) r$estimate[r$term == tm]); se <- sapply(res, function(r) r$se[r$term == tm])
  data.frame(term = tm, n_pos = sum(est > 0), n_pos_sig = sum(est / se > 1.96), n_neg_sig = sum(est / se < -1.96))
}))
s <- merge(merge(avg[, c("term", "pooled", "se", "p", "I2", "k")],
                 setNames(pool[, c("term", "pooled", "se", "p")], c("term", "re_est", "re_se", "re_p")), by = "term"),
           signs, by = "term")
num <- c("pooled", "se", "re_est", "re_se")
s[num] <- lapply(s[num], function(x) 100 * x)
names(s)[names(s) == "pooled"] <- "mean"
s <- s[order(s$term), ]
utils::write.csv(s, file.path(out_dir, paste0("rq2_level_summary", tag, ".csv")), row.names = FALSE)
print(format(s, digits = 2), row.names = FALSE)
