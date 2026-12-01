# =============================================================================
# papers/personality_wages/R/run_rq2_track.R
# RQ2 by educational track, 30 November 2026: do the returns to the Big Five differ
# between workers with general secondary education or less, vocational
# qualifications, and tertiary degrees?
#
#   Rscript papers/personality_wages/R/run_rq2_track.R                       # log wages
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_rq2_track.R  # deciles
#
# Track, from B2_Q01 (highest qualification, national ISCED 2011 with orientation):
#   general    : ISCED 0-2, and general ISCED 3 and 4
#   vocational : vocational ISCED 3 and 4, and all short-cycle tertiary (ISCED 5)
#   tertiary   : bachelor or higher (ISCED 6-8)
# B2_Q01 is suppressed in Estonia and France, and no raw file is available for Korea,
# so those countries are dropped. One model per country: the trait interacted with
# vocational and tertiary (general = reference), controls: baseline, track, the 6
# education categories, literacy and literacy^2. Replicate weights x 10 plausible values.
# =============================================================================

here::i_am("papers/personality_wages/R/run_rq2_track.R")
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

track_of <- function(q) {
  q <- as.numeric(q); g <- rep(NA_character_, length(q))
  g[q %in% c(0:4, 6, 9, 11, 13, 16, 18)] <- "general"
  g[q %in% c(5, 8, 10, 12, 15, 17, 19:21)] <- "vocational"
  g[q %in% 22:29] <- "tertiary"
  factor(g, levels = c("general", "vocational", "tertiary"))
}
add_track <- function(d, cc) {
  f <- file.path(root, "01_data", sprintf("PRG%sP2.sav", cc))
  if (!file.exists(f)) return(NULL)
  raw <- haven::read_sav(f, col_select = c("SEQID", "B2_Q01"))
  raw$track <- track_of(raw$B2_Q01)
  d$track <- raw$track[match(d$SEQID, raw$SEQID)]
  if (mean(!is.na(d$track[!is.na(d$log_wage)])) < 0.5) return(NULL)
  d
}
country_list <- load_country_data(countries, dir = ddir); names(country_list) <- countries
country_list <- Filter(Negate(is.null), Map(add_track, country_list, names(country_list)))
message("Countries with track: ", paste(names(country_list), collapse = " "))

ctrl <- paste(base_rhs, "+ track + education + literacy + I(literacy^2)")
track_estimator <- function() function(d, w) {
  d$voc <- as.numeric(d$track == "vocational"); d$ter <- as.numeric(d$track == "tertiary")
  rhs <- paste(ctrl, "+", paste(c(paste0(trait_names, ":voc"), paste0(trait_names, ":ter")), collapse = " + "))
  d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
  cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
  gen <- cf[trait_names]
  v <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "voc"))
  t <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "ter"))
  c(stats::setNames(gen, paste0(trait_names, "|general")),
    stats::setNames(gen + v, paste0(trait_names, "|vocational")),
    stats::setNames(gen + t, paste0(trait_names, "|tertiary")),
    stats::setNames(v, paste0(trait_names, "|voc_minus_gen")),
    stats::setNames(t, paste0(trait_names, "|ter_minus_gen")),
    stats::setNames(t - v, paste0(trait_names, "|ter_minus_voc")))
}

# group sizes in the wage sample
sizes <- t(sapply(country_list, function(d) table(d$track[!is.na(d$log_wage)])))
print(sizes)

res <- run_countries(country_list, track_estimator(), n_pv = 10)
tag <- if (variant == "decile") "_decile" else ""
saveRDS(list(res = res, sizes = sizes), file.path(out_dir, paste0("rq2_track", tag, ".rds")))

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
utils::write.csv(s, file.path(out_dir, paste0("rq2_track_summary", tag, ".csv")), row.names = FALSE)
print(format(s, digits = 2), row.names = FALSE)
