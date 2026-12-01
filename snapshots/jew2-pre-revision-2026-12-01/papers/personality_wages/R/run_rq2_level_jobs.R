# =============================================================================
# papers/personality_wages/R/run_rq2_level_jobs.R
# Do jobs account for the differences in returns across levels of education? 1 December 2026.
# The model of run_rq2_level.R (5 skills x 3 levels of education; controls: baseline, level,
# 6 education categories, literacy quadratic) is re-estimated with job characteristics added:
#   base : as run_rq2_level.R
#   occ  : + occupation and sector, and industry
#   task : + occupation and sector, industry, and the 5 task indices
#   full : + experience and tenure as well (all job-related blocks of the mediation model)
# If a difference between levels shrinks when jobs are held fixed, it reflects the kind of
# job workers at each level hold; if it stays, pay differs among workers in similar jobs.
#   Rscript papers/personality_wages/R/run_rq2_level_jobs.R
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_rq2_level_jobs.R
# =============================================================================

here::i_am("papers/personality_wages/R/run_rq2_level_jobs.R")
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

ctrl0 <- paste(base_rhs, "+ track + education + literacy + I(literacy^2)")
jb <- function(k) paste(unlist(blocks4[k]), collapse = " + ")
ctrls <- list(base = ctrl0,
              occ  = paste(ctrl0, "+", jb(c("job_sorting", "industry"))),
              task = paste(ctrl0, "+", jb(c("job_sorting", "industry", "tasks"))),
              full = paste(ctrl0, "+", jb(c("experience", "job_sorting", "industry", "tasks"))))
ints <- paste(c(paste0(trait_names, ":voc"), paste0(trait_names, ":ter")), collapse = " + ")
track_estimator <- function() function(d, w) {
  d$voc <- as.numeric(d$track == "vocational"); d$ter <- as.numeric(d$track == "higher")
  d <- complete_for(d, paste(ctrls$full, "+", ints), c("log_wage", w)); d$.w <- d[[w]]   # same respondents in every model
  out <- c()
  for (cn in names(ctrls)) {
    cf <- stats::coef(wls(paste("log_wage ~", ctrls[[cn]], "+", ints), d))
    gen <- cf[trait_names]
    v <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "voc"))
    t <- sapply(trait_names, function(tr) pick_interaction(cf, tr, "ter"))
    out[paste0(cn, "|", trait_names, "|secondary")] <- gen
    out[paste0(cn, "|", trait_names, "|vocational")] <- gen + v
    out[paste0(cn, "|", trait_names, "|higher")] <- gen + t
    out[paste0(cn, "|", trait_names, "|voc_minus_sec")] <- v
    out[paste0(cn, "|", trait_names, "|high_minus_sec")] <- t
  }
  out
}

# group sizes in the wage sample
sizes <- t(sapply(country_list, function(d) table(d$track[!is.na(d$log_wage)])))
print(sizes)

res <- run_countries(country_list, track_estimator(), n_pv = 10)
tag <- if (variant == "decile") "_decile" else ""
saveRDS(list(res = res, sizes = sizes), file.path(out_dir, paste0("rq2_level_jobs", tag, ".rds")))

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
utils::write.csv(s, file.path(out_dir, paste0("rq2_level_jobs_summary", tag, ".csv")), row.names = FALSE)
print(format(s, digits = 2), row.names = FALSE)
