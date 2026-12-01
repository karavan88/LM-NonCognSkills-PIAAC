# =============================================================================
# R/01_build_country_data.R
# Builds the prepared analysis data used by every paper.
#
#   Rscript R/01_build_country_data.R            all eligible countries
#   Rscript R/01_build_country_data.R CHL ISR    only these
#
# For each PIAAC Cycle 2 public-use file in 01_data/ the script checks whether
# the country releases continuous hourly earnings (the eligibility rule), runs
# prepare_country() and prepare_revised(), and writes 02_derived/<CC>.rds plus
# a manifest 02_derived/countries.csv with sample sizes and data availability.
# Files that are already up to date (newer than their source and than this
# code) are skipped unless --force is given.
# =============================================================================
suppressPackageStartupMessages({ library(haven) })
here::i_am("R/01_build_country_data.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))

args  <- commandArgs(trailingOnly = TRUE)
force <- "--force" %in% args
only  <- setdiff(args, "--force")

data_dir <- file.path(root, "01_data")
out_dir  <- file.path(root, "02_derived")
dir.create(out_dir, showWarnings = FALSE)

files <- list.files(data_dir, pattern = "^PRG[A-Z]{3}P2\\.sav$", full.names = TRUE, recursive = TRUE)
files <- files[!duplicated(file_country(files))]
if (length(only)) files <- files[file_country(files) %in% toupper(only)]
if (!length(files)) stop("No PIAAC files found in ", data_dir)

code_time <- file.mtime(file.path(root, "R", "piaac_prepare.R"))

has_continuous_wages <- function(path) {
  d <- haven::read_sav(path, col_select = tidyselect::any_of(c("EARNHRBONUSC2", "C2_D05", "D2_Q04", "AGEG10LFS")))
  w <- num(d$EARNHRBONUSC2)
  sum(is.finite(w) & w > 0 & d$C2_D05 %in% 1 & d$D2_Q04 %in% 1 & d$AGEG10LFS %in% 2:4, na.rm = TRUE) >= 500
}

rows <- list()
for (f in files) {
  cc <- file_country(f)
  out <- file.path(out_dir, paste0(cc, ".rds"))
  if (!force && file.exists(out) && file.mtime(out) > max(file.mtime(f), code_time)) {
    d <- readRDS(out)
    cat(sprintf("%s  up to date (n = %d)\n", cc, nrow(d)))
  } else {
    if (!has_continuous_wages(f)) { cat(sprintf("%s  skipped: no continuous hourly earnings\n", cc)); next }
    t0 <- Sys.time()
    d <- prepare_revised(prepare_country(f, cc))
    saveRDS(d, out)
    # the same respondents before the wage rules, for the "untrimmed" check
    dir.create(file.path(out_dir, "untrimmed"), showWarnings = FALSE)
    saveRDS(prepare_revised(prepare_country(f, cc, rules = list(trim = c(0, 1), median_ratio = Inf))),
            file.path(out_dir, "untrimmed", paste0(cc, ".rds")))
    cat(sprintf("%s  prepared: n = %d, %d replicate weights (%s), %d dropped by wage rules  [%.1fs]\n",
                cc, nrow(d), attr(d, "n_reps"), attr(d, "ve_method"),
                attr(d, "n_dropped_by_wage_rules"), as.numeric(Sys.time() - t0, units = "secs")))
  }
  avail <- function(v) all(v %in% names(d)) && all(sapply(v, function(x) any(!is.na(d[[x]]))))
  rows[[cc]] <- data.frame(
    country = cc, name = unname(country_names[cc]), n = nrow(d),
    n_eligible = attr(d, "n_eligible_before_wage_rules"),
    n_dropped_wage_rules = attr(d, "n_dropped_by_wage_rules"),
    ve_method = attr(d, "ve_method"), n_reps = attr(d, "n_reps"),
    has_occupation2 = avail("influence_d"), has_long_scales = avail(paste0(trait_names, "_B")),
    has_exact_age = avail("exact_age"), has_team = avail("team"), has_tenure = avail("tenure_years"),
    has_numeracy_use = avail("numeracy_use"),
    source_file = basename(f), prepared = format(Sys.time(), "%Y-%m-%d %H:%M"),
    stringsAsFactors = FALSE)
}
man <- do.call(rbind, rows)
man <- man[order(man$country), ]
# keep countries from earlier runs that were not requested this time
mf <- file.path(out_dir, "countries.csv")
if (length(only) && file.exists(mf)) {
  old <- utils::read.csv(mf, stringsAsFactors = FALSE)
  man <- rbind(old[!old$country %in% man$country, ], man); man <- man[order(man$country), ]
}
utils::write.csv(man, mf, row.names = FALSE)
cat("\nManifest written to", mf, "\n"); print(man[, c("country", "name", "n", "n_dropped_wage_rules", "ve_method", "n_reps",
                                                  "has_occupation2", "has_long_scales", "has_team", "has_tenure")], row.names = FALSE)
