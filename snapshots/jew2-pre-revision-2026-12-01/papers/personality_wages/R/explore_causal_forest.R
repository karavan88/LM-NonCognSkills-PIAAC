# =============================================================================
# explore_causal_forest.R  (exploratory; not part of the public pipeline)
# Does the wage return to a non-cognitive skill differ with literacy and education?
# Generalized random forests (grf::causal_forest, continuous treatment) next to the
# linear interactions of the manuscript (art_skills_compl.rds).
#
# For each country and each of the 5 skills:
#   outcome    log hourly wage (or the earnings decile, PIAAC_VARIANT=decile)
#   treatment  the skill (within-country SD units), continuous
#   covariates the other 4 skills, literacy (mean of the 10 plausible values), education,
#              age group, gender, nativity, parental education
#   weights    final survey weight
# Saved per country and skill:
#   ape           average partial effect of the skill
#   calib         test_calibration: "differential.forest.prediction" > 0 indicates heterogeneity
#   blp           best linear projection of the conditional effect on literacy (SD) and tertiary
#   by_tertiary   average partial effect among tertiary and non-tertiary graduates, and the gap
#   by_literacy   average partial effect in the bottom and top literacy thirds, and the gap
#   importance    split-frequency importance of each covariate for the heterogeneity
# Standard errors are those of grf (no replicate weights, one literacy value): exploratory.
#
#   Rscript papers/personality_wages/R/explore_causal_forest.R
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/explore_causal_forest.R
# Output: papers/personality_wages/results_internal/causal_forest_<variant>.rds
# =============================================================================
suppressPackageStartupMessages(library(grf))
repo <- Sys.getenv("PIAAC_REPO", "/Users/karavan88/Documents/GitHub/piaac-ncs-wages-mediation")
out_dir <- Sys.getenv("PIAAC_OUT", "/Users/karavan88/Documents/GitHub/NonCognSkillsPIIAC/papers/personality_wages/results_internal")
variant <- Sys.getenv("PIAAC_VARIANT", "main")
only <- Sys.getenv("PIAAC_ONLY", "")                       # optional: one country code, for a test
n_trees <- as.integer(Sys.getenv("PIAAC_TREES", "2000"))
old <- setwd(repo); source(file.path("R", "piaac_prepare.R")); source(file.path("R", "estimators.R")); setwd(old)

if (variant == "decile") {
  ddir <- file.path(repo, "data", "derived_decile")
  countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country
  data <- load_country_data(countries, dir = ddir)
} else {
  countries <- main_countries
  data <- load_country_data(countries, dir = file.path(repo, "data", "derived"))
}
names(data) <- countries
if (nzchar(only)) { countries <- only; data <- data[only] }

covars <- "literacy + education + age_band + gender + born_in_country + mother_education + father_education"
z <- function(e, s) c(estimate = unname(e), se = unname(s))

one_country <- function(d, cc) {
  d$literacy <- (rowMeans(d[, paste0("PVLIT", 1:10)]) - 250) / 50
  d <- complete_for(d, paste(base_rhs, "+", covars), c("log_wage", "SPFWT0"))
  wt <- d$SPFWT0 / mean(d$SPFWT0)
  lit_z <- wstd(d$literacy, d$SPFWT0); tertiary <- as.numeric(as.integer(d$education) >= 4)
  lit3 <- cut(lit_z, stats::quantile(lit_z, c(0, 1/3, 2/3, 1)), labels = FALSE, include.lowest = TRUE)
  lapply(stats::setNames(trait_names, trait_names), function(tr) {
    others <- setdiff(trait_names, tr)
    X <- stats::model.matrix(stats::as.formula(paste("~", paste(others, collapse = " + "), "+", covars)), d)[, -1, drop = FALSE]
    X <- X[, apply(X, 2, stats::sd) > 0, drop = FALSE]
    cf <- causal_forest(X, d$log_wage, d[[tr]], sample.weights = wt, num.trees = n_trees, seed = 20261118)
    ape <- function(s = NULL) { a <- average_treatment_effect(cf, subset = s); z(a[["estimate"]], a[["std.err"]]) }
    gap <- function(a, b) c(estimate = unname(a["estimate"] - b["estimate"]), se = unname(sqrt(a["se"]^2 + b["se"]^2)))
    a_t <- ape(tertiary == 1); a_n <- ape(tertiary == 0); a_hi <- ape(lit3 == 3); a_lo <- ape(lit3 == 1)
    tc <- test_calibration(cf)
    blp <- tryCatch({ b <- best_linear_projection(cf, cbind(lit_z = lit_z, tertiary = tertiary))
                      list(lit_z = z(b["lit_z", 1], b["lit_z", 2]), tertiary = z(b["tertiary", 1], b["tertiary", 2])) },
                    error = function(e) list(error = conditionMessage(e)))
    vi <- variable_importance(cf)[, 1]; names(vi) <- colnames(X)
    grp <- sub("^(education|age_band|gender|born_in_country|mother_education|father_education).*$", "\\1", names(vi))
    list(n = nrow(d), ape = ape(),
         calib = c(mean = z(tc[1, 1], tc[1, 2]), differential = z(tc[2, 1], tc[2, 2]), p_differential = tc[2, 4]),
         blp = blp,
         by_tertiary = list(tertiary = a_t, non_tertiary = a_n, gap = gap(a_t, a_n)),
         by_literacy = list(top = a_hi, bottom = a_lo, gap = gap(a_hi, a_lo)),
         importance = tapply(vi, grp, sum))
  })
}

cores <- max(1L, as.integer(Sys.getenv("PIAAC_CORES", "1")))
t0 <- Sys.time()
res <- parallel::mclapply(countries, function(cc) one_country(data[[cc]], cc), mc.cores = min(cores, length(countries)))
names(res) <- countries
bad <- vapply(res, inherits, logical(1), "try-error"); if (any(bad)) stop(res[[which(bad)[1]]])
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
f <- file.path(out_dir, paste0("causal_forest_", variant, if (nzchar(only)) paste0("_", only) else "", ".rds"))
saveRDS(res, f)
message(sprintf("%s: %d countries, %.0f s", f, length(countries), as.numeric(difftime(Sys.time(), t0, units = "secs"))))
