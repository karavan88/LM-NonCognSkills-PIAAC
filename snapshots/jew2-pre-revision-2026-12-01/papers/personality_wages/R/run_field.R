# =============================================================================
# papers/personality_wages/R/run_field.R
# Does the field of study account for the negative direct effect of open-mindedness?
# 1 December 2026. Reads the prepared data of the submission and the raw public-use
# files (for B2_Q04a, the area of study of the highest qualification).
#
#   Rscript papers/personality_wages/R/run_field.R                       # 12 countries, log wages
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_field.R  # deciles
#
# Full wage equation (the outcome equation of the mediation model): 5 skills, baseline
# controls and all 6 blocks. The field of study (16 areas, plus "no field recorded" for
# respondents who were not asked or did not answer) is then added.
#   direct      : coefficient on the skill in the full equation (direct effect)
#   direct_f    : the same with field of study added
#   via_field   : direct - direct_f, the part of the direct effect that field accounts for
#   sort_<f>    : association of the skill with having studied field f (linear probability
#                 model on the full equation's regressors), x100 = percentage points
#   pay_<f>     : wage differential of field f relative to "no field recorded"
#   contrib_<f> : sort_<f> x pay_<f>; these add up to via_field
# Replicate weights x 10 plausible values; mean of country estimates.
# =============================================================================

here::i_am("papers/personality_wages/R/run_field.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))
source(file.path(root, "R", "piaac_estimators.R"))
source(file.path(root, "papers", "personality_wages", "R", "article_estimators.R"))

options(piaac.cores = max(1L, as.integer(Sys.getenv("PIAAC_CORES", "1"))))
variant <- Sys.getenv("PIAAC_VARIANT", "main")
out_dir <- file.path(root, "papers", "personality_wages", "results_field")
dir.create(out_dir, showWarnings = FALSE)
data_root <- Sys.getenv("RQ2_DATA", file.path(dirname(root), "piaac-ncs-wages-mediation", "data"))
ddir <- file.path(data_root, if (variant == "decile") "derived_decile" else "derived")
countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country
main12 <- c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP")
if (variant != "decile") countries <- intersect(main12, countries)

field_lab <- c("Business", "Law", "Health", "Welfare", "Social sciences", "Journalism", "ICT", "Science and maths",
               "Engineering", "Construction", "Agriculture", "Personal services", "Security and transport",
               "Education", "Humanities and arts", "General programme")
add_field <- function(d, cc) {
  f <- c(file.path(root, "01_data", sprintf("PRG%sP2.sav", cc)),
         file.path(root, "01_data", sprintf("prg%sp2_sav", tolower(cc)), sprintf("PRG%sP2.sav", cc)))
  f <- f[file.exists(f)][1]
  if (is.na(f)) return(NULL)
  raw <- haven::read_sav(f, col_select = c("SEQID", "B2_Q04a"))
  q <- as.numeric(raw$B2_Q04a)[match(d$SEQID, raw$SEQID)]
  d$field <- ifelse(q %in% 1:16, q, 0)                      # 0 = no field recorded
  if (mean(d$field[!is.na(d$log_wage)] > 0) < 0.3) return(NULL)
  d
}
country_list <- load_country_data(countries, dir = ddir); names(country_list) <- countries
country_list <- Filter(Negate(is.null), Map(add_field, country_list, names(country_list)))
message("Countries with field of study: ", paste(names(country_list), collapse = " "))

full_rhs <- paste(base_rhs, "+", paste(unlist(blocks4), collapse = " + "))
field_estimator <- function() function(d, w) {
  d <- complete_for(d, full_rhs, c("log_wage", w)); d$.w <- d[[w]]
  for (k in 1:16) d[[paste0("f", k)]] <- as.numeric(d$field == k)
  fv <- paste0("f", 1:16); fv <- fv[sapply(fv, function(v) sum(d[[v]]) >= 5)]   # fields present in the country
  c0 <- stats::coef(wls(paste("log_wage ~", full_rhs), d))
  c1 <- stats::coef(wls(paste("log_wage ~", full_rhs, "+", paste(fv, collapse = " + ")), d))
  out <- c(stats::setNames(c0[trait_names], paste0(trait_names, "|direct")),
           stats::setNames(c1[trait_names], paste0(trait_names, "|direct_f")),
           stats::setNames(c0[trait_names] - c1[trait_names], paste0(trait_names, "|via_field")))
  for (k in 1:16) {
    v <- paste0("f", k)
    a <- if (v %in% fv) stats::coef(wls(paste(v, "~", full_rhs), d))[trait_names] else stats::setNames(rep(0, 5), trait_names)
    b <- if (v %in% fv && is.finite(c1[[v]])) c1[[v]] else 0
    out[paste0(trait_names, "|sort_", k)] <- a
    out[paste0(trait_names, "|contrib_", k)] <- a * b
    out[paste0("pay_", k)] <- b
  }
  out[is.na(out)] <- 0
  out
}

shares <- t(sapply(country_list, function(d) { d <- d[!is.na(d$log_wage), ]; round(100 * prop.table(table(factor(d$field, 0:16))), 1) }))
colnames(shares) <- c("None", field_lab)
res <- run_countries(country_list, field_estimator(), n_pv = 10)
tag <- if (variant == "decile") "_decile" else ""
saveRDS(list(res = res, shares = shares, field_lab = field_lab), file.path(out_dir, paste0("field", tag, ".rds")))

avg <- average_terms(res)
npos <- sapply(avg$term, function(tm) sum(sapply(res, function(r) r$estimate[r$term == tm]) > 0))
s <- data.frame(term = avg$term, mean = 100 * avg$pooled, se = 100 * avg$se, p = avg$p, n_pos = npos, k = avg$k)
utils::write.csv(s, file.path(out_dir, paste0("field_summary", tag, ".csv")), row.names = FALSE)
print(round(colMeans(shares), 1))
print(format(s[grepl("direct|via_field", s$term), ], digits = 2), row.names = FALSE)
op <- s[grepl("^OPEM\\|(sort|contrib)_", s$term), ]
k <- as.integer(sub(".*_", "", op$term)); op$field <- field_lab[k]
pay <- s[grepl("^pay_", s$term), ]; pay$field <- field_lab[as.integer(sub("pay_", "", pay$term))]
cat("\nOpen-mindedness: sorting into fields (pp per SD), field pay (vs no field), contribution\n")
tab <- merge(merge(op[grepl("sort", op$term), c("field", "mean", "p")], pay[, c("field", "mean")], by = "field", suffixes = c("_sort", "_pay")),
             setNames(op[grepl("contrib", op$term), c("field", "mean", "p")], c("field", "contrib", "p_contrib")), by = "field")
print(format(tab[order(tab$contrib), ], digits = 2), row.names = FALSE)
