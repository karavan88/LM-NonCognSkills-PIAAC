# =============================================================================
# explore_split_samples.R  (exploratory; not part of the public pipeline)
# Returns to the 5 non-cognitive skills estimated in separate samples: tertiary graduates and
# non-graduates; top and bottom thirds of literacy. Same wage equation in each sample
# (skills, baseline controls, education, literacy quadratic), weighted least squares, with the
# design-based inference of the paper (replicate weights x 10 plausible values). Terms:
#   <group>|<SKILL>   return in the group;   diff_edu|<SKILL>, diff_lit|<SKILL>   first minus second.
#   Rscript papers/personality_wages/R/explore_split_samples.R   (PIAAC_VARIANT=decile for deciles)
# Output: papers/personality_wages/results_internal/split_samples_<variant>.rds
# =============================================================================
repo <- Sys.getenv("PIAAC_REPO", "/Users/karavan88/Documents/GitHub/piaac-ncs-wages-mediation")
out_dir <- "/Users/karavan88/Documents/GitHub/NonCognSkillsPIIAC/papers/personality_wages/results_internal"
variant <- Sys.getenv("PIAAC_VARIANT", "main")
source(file.path(repo, "R", "piaac_prepare.R")); source(file.path(repo, "R", "estimators.R"))
options(piaac.cores = max(1L, as.integer(Sys.getenv("PIAAC_CORES", "4"))))
if (variant == "decile") { ddir <- file.path(repo, "data", "derived_decile")
  countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country; data <- load_country_data(countries, dir = ddir)
} else { countries <- main_countries; data <- load_country_data(countries, dir = file.path(repo, "data", "derived")) }
names(data) <- countries
rhs <- paste(base_rhs, "+ education + literacy + I(literacy^2)")
split_estimator <- function(d, w) {
  d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
  ter <- as.integer(d$education) >= 4
  o <- order(d$literacy); cw <- cumsum(d$.w[o]) / sum(d$.w); third <- integer(nrow(d)); third[o] <- 1L + (cw > 1/3) + (cw > 2/3)
  fit <- function(keep) { x <- droplevels(d[keep, , drop = FALSE]); stats::coef(wls(paste("log_wage ~", rhs), x))[trait_names] }
  g <- list(graduates = fit(ter), non_graduates = fit(!ter), lit_top = fit(third == 3L), lit_bottom = fit(third == 1L))
  out <- unlist(lapply(names(g), function(n) stats::setNames(g[[n]], paste0(n, "|", trait_names))))
  c(out, stats::setNames(g$graduates - g$non_graduates, paste0("diff_edu|", trait_names)),
         stats::setNames(g$lit_top - g$lit_bottom, paste0("diff_lit|", trait_names)))
}
res <- run_countries(data, split_estimator, n_pv = 10, reps_on_pv = 1)
dir.create(out_dir, showWarnings = FALSE); saveRDS(res, file.path(out_dir, paste0("split_samples_", variant, ".rds")))
message("saved ", variant, ": ", length(res), " countries")
