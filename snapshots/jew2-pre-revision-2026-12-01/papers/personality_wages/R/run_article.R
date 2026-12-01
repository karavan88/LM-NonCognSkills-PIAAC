# =============================================================================
# papers/personality_wages/R/run_article.R
# Estimates everything the journal article needs beyond the cache written by
# personality_wages_paper.qmd. Run from the project root:
#
#   Rscript papers/personality_wages/R/run_article.R          (make article-estimates)
#
# Environment: PIAAC_CORES (countries estimated in parallel, default 1),
#              PIAAC_REFRESH=1 (re-estimate even if a cached file exists),
#              PIAAC_REPS_ON_PV (replicate loop on PVs 1..k; default 1).
# Output: papers/personality_wages/results/art_*.rds
# =============================================================================

here::i_am("papers/personality_wages/R/run_article.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))
source(file.path(root, "R", "piaac_estimators.R"))
source(file.path(root, "papers", "personality_wages", "R", "article_estimators.R"))

options(piaac.cores = max(1L, as.integer(Sys.getenv("PIAAC_CORES", "1"))))
refresh <- Sys.getenv("PIAAC_REFRESH", "0") == "1"
reps_on_pv <- seq_len(max(1L, as.integer(Sys.getenv("PIAAC_REPS_ON_PV", "1"))))
# PIAAC_VARIANT=decile: outcome is the earnings decile (1-10), 19 countries,
# data from 02_derived_decile/ (R/decile_build.R), results to results_decile/.
variant <- Sys.getenv("PIAAC_VARIANT", "main")
results_dir <- file.path(root, "papers", "personality_wages", if (variant == "decile") "results_decile" else "results")
dir.create(results_dir, showWarnings = FALSE)

if (variant == "decile") {
  ddir <- file.path(root, "02_derived_decile")
  paper_countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country
  country_list <- lapply(load_country_data(paper_countries, dir = ddir), add_numeracy_use_cell)
} else {
paper_countries <- c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP")
country_list <- lapply(load_country_data(paper_countries), add_numeracy_use_cell)
}
names(country_list) <- paper_countries
has <- function(v) sapply(country_list, function(d) v %in% names(d) && any(!is.na(d[[v]])))
A_countries <- names(which(has("influence_d")))          # two-digit occupation released

cached <- function(name, expr) {
  f <- file.path(results_dir, paste0("art_", name, ".rds"))
  if (file.exists(f) && !refresh) return(invisible(readRDS(f)))
  t0 <- Sys.time(); val <- expr; saveRDS(val, f)
  message(sprintf("%-22s %6.1f s", name, as.numeric(difftime(Sys.time(), t0, units = "secs"))))
  invisible(val)
}
rc <- function(fun, countries = paper_countries, data = country_list)
  run_countries(data[countries], fun, n_pv = 10, reps_on_pv = reps_on_pv)

# ---- RQ1: channels with education and cognitive skills as separate blocks --------------
cached("channels",   rc(channel_estimator(b = blocks4)))
cached("sequence",   rc(sequential_estimator(b = blocks4)))
cached("rho",        rc(rho_star_estimator(b = blocks4)))
cached("yardstick",  rc(yardstick_estimator()))

# ---- RQ2: complementarity -----------------------------------------------------------------
cached("skills_compl", rc(skills_complementarity_estimator()))
cached("pc_variants",  rc(with_cell_demand(pc_variants_estimator())))
cached("mp_A",         rc(with_cell_demand(all_pairs_estimator("_d", "occupation2")), countries = A_countries))
cached("mp_B",         rc(with_cell_demand(all_pairs_estimator("_z", "occupation"))))
cached("mp_C",         rc(with_cell_demand(all_pairs_estimator("_c", "occupation"))))
cached("mp_nojob_B",   rc(with_cell_demand(all_pairs_nojob_estimator("_z"))))
cached("mp_nojob_A",   rc(with_cell_demand(all_pairs_nojob_estimator("_d")), countries = A_countries))

# ---- RQ3: allocation (co-worker demand inside the replicate loop) ------------------------------
cached("alloc_own",    rc(allocation_estimator()))
cached("alloc_job",    rc(allocation_estimator(job_controls = TRUE)))
cached("alloc_cell",   rc(with_cell_demand(allocation_estimator(suffix = "_c"))))
tenure_countries <- names(which(has("tenure_years")))
cached("alloc_tenure", rc(allocation_estimator(tenure = TRUE), countries = tenure_countries))

# ---- RQ4: gender ---------------------------------------------------------------------------
cached("g_channels", rc(by_gender(channel_estimator(base = base_nog, b = blocks4))))
cached("g_sequence", rc(by_gender(sequential_estimator(base = base_nog, b = blocks4))))
cached("g_alloc",    rc(by_gender(allocation_estimator())))
cached("gap",        rc(gender_gap_estimator()))
gap_traits_blocks <- c(stats::setNames(as.list(trait_names), trait_names), blocks4)
cached("gap_traits", rc(channel_estimator(base = gap_base, b = gap_traits_blocks, focal = "genderWomen")))

# ---- sensitivity -----------------------------------------------------------------------------
b_sup <- blocks4; b_sup$job_sorting <- c(b_sup$job_sorting, "supervisor")
cached("channels_sup", rc(channel_estimator(b = b_sup)))
b_occ2 <- blocks4; b_occ2$job_sorting <- c("occupation2", "sector", "establishment_size")
cached("channels_occ2",  rc(channel_estimator(b = b_occ2), countries = A_countries))
cached("channels_broadA", rc(channel_estimator(b = blocks4), countries = A_countries))

# ---- check: replicate loop on all ten plausible values (three countries) -------------------------
if (variant == "main") cached("pv_check", do.call(rbind, lapply(c("CHL", "ITA", "EST"), function(cc) {
  a <- with_uncertainty(country_list[[cc]], channel_estimator(b = blocks4), reps_on_pv = 1)
  b <- with_uncertainty(country_list[[cc]], channel_estimator(b = blocks4), reps_on_pv = 1:10)
  data.frame(country = cc, term = a$term, se1 = a$se, se10 = b$se, ratio = b$se / a$se)
})))

message("All article estimates are in ", results_dir)
