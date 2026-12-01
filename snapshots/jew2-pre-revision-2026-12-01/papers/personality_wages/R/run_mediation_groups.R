# =============================================================================
# papers/personality_wages/R/run_mediation_groups.R
# Mediation estimates for 2 groups of blocks, 1 December 2026: education in total (level of
# education + field of study + cognitive skills) and jobs in total (experience and tenure +
# occupation and sector + industry + tasks). Same model, indices, seed and settings as
# run_mediation_field.R; the group index is the sum of the block indices, so the group effect
# equals the sum of the block effects, and mediate() gives its interval.
#   Rscript papers/personality_wages/R/run_mediation_groups.R
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_mediation_groups.R
# Output: results_mediation_field[_decile]/art_groups.rds (terms mean|SKILL|edu_total, |jobs_total).
# =============================================================================

here::i_am("papers/personality_wages/R/run_mediation_groups.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))
source(file.path(root, "R", "piaac_estimators.R"))
source(file.path(root, "papers", "personality_wages", "R", "article_estimators.R"))
stopifnot(requireNamespace("mediation", quietly = TRUE))

variant  <- Sys.getenv("PIAAC_VARIANT", "main")
sims     <- as.integer(Sys.getenv("MED_SIMS", "1000"))
rho_sims <- as.integer(Sys.getenv("MED_RHO_SIMS", "200"))
pv_mode  <- Sys.getenv("MED_PV", "mean")
# MED_BLOCKS: "main" (the 6 blocks), "sup" (supervisory responsibility added to the occupation
# and sector block), "occ2" (2-digit occupations instead of the 4 groups, countries that release
# them), "broadA" (the 6 blocks in those same countries). Appendix Table A7.
blocks_mode <- "main"
out_dir  <- file.path(root, "papers", "personality_wages", if (variant == "decile") "results_mediation_field_decile" else "results_mediation_field")
data_root <- Sys.getenv("MED_DATA", file.path(dirname(root), "piaac-ncs-wages-mediation", "data"))
main_countries <- c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP")
# field of study as its own block, after education
blocks4 <- c(list(education = "education7", field = "field"), blocks4[setdiff(names(blocks4), "education")])
add_field <- function(d, cc) {
  f <- c(file.path(root, "01_data", sprintf("PRG%sP2.sav", cc)),
         file.path(root, "01_data", sprintf("prg%sp2_sav", tolower(cc)), sprintf("PRG%sP2.sav", cc)))
  raw <- haven::read_sav(f[file.exists(f)][1], col_select = c("SEQID", "B2_Q04a"))
  q <- as.numeric(raw$B2_Q04a)[match(d$SEQID, raw$SEQID)]
  d$field <- factor(ifelse(q %in% 1:16, q, 0), levels = 0:16)     # 0 = no field recorded
  e <- as.integer(d$education)                                    # 7 levels: upper secondary split by orientation
  e7 <- ifelse(e == 1, 1, ifelse(e == 2 & !(q %in% 1:15), 2, e + 1))
  d$education7 <- factor(e7, levels = 1:7, labels = c("Lower secondary or less", "Upper secondary, general",
    "Upper secondary, vocational", "Post-secondary non-tertiary", "Tertiary professional", "Bachelor", "Master or research"))
  d
}
dir.create(out_dir, showWarnings = FALSE, recursive = TRUE)
out_name <- if (blocks_mode == "main") "art_channels" else paste0("art_channels_", blocks_mode)
if (blocks_mode == "sup")  blocks4$job_sorting <- c(blocks4$job_sorting, "supervisor")
if (blocks_mode == "occ2") blocks4$job_sorting <- c("occupation2", "sector", "establishment_size")

if (variant == "decile") {
  ddir <- file.path(data_root, "derived_decile")
  paper_countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country
  country_list <- load_country_data(paper_countries, dir = ddir)
} else {
  paper_countries <- main_countries
  country_list <- load_country_data(paper_countries, dir = file.path(data_root, "derived"))
}
names(country_list) <- paper_countries
country_list <- Map(add_field, country_list, names(country_list))
if (blocks_mode %in% c("occ2", "broadA"))   # countries that release 2-digit occupations
  paper_countries <- paper_countries[sapply(country_list[paper_countries], function(d)
    "occupation2" %in% names(d) && any(!is.na(d$occupation2)))]

set_cognitive <- function(d) {
  # literacy and numeracy in 50-point units centred at 250, from PV1 or the mean of the 10 PVs
  if (pv_mode == "1") return(set_pv(d, 1))
  d$literacy <- (rowMeans(d[, paste0("PVLIT", 1:10)]) - 250) / 50
  d$numeracy <- (rowMeans(d[, paste0("PVNUM", 1:10)]) - 250) / 50
  d
}

full_rhs <- paste(c(base_rhs, unlist(blocks4)), collapse = " + ")
H_names  <- paste0("H_", names(blocks4))

block_indices <- function(d) {
  # H_k = X_k beta_k from the full weighted wage equation, one column per block.
  m <- wls(paste("log_wage ~", full_rhs), d)
  X <- stats::model.matrix(m); beta <- stats::coef(m); beta[is.na(beta)] <- 0
  tl <- attr(stats::terms(m), "term.labels"); asg <- attr(X, "assign")
  for (k in names(blocks4)) {
    cols <- which(asg > 0 & tl[pmax(asg, 1)] %in% blocks4[[k]])
    d[[paste0("H_", k)]] <- drop(X[, cols, drop = FALSE] %*% beta[cols])
  }
  d$H_all <- rowSums(d[, H_names])
  d
}

med_row <- function(term, est, draws, ci, p)
  data.frame(term = term, estimate = est, se = stats::sd(draws), lo = ci[1], hi = ci[2], p = p,
             stringsAsFactors = FALSE)

groups <- list(edu_total = c("education", "field", "cognitive"),
               jobs_total = c("experience", "job_sorting", "industry", "tasks"))
one_country <- function(d, cc) {
  d <- set_cognitive(d)
  d <- complete_for(d, full_rhs, c("log_wage", "SPFWT0")); d$.w <- d$SPFWT0
  d$field <- droplevels(d$field); d$education7 <- droplevels(d$education7)
  d <- block_indices(d)
  for (g in names(groups)) d[[paste0("G_", g)]] <- rowSums(d[, paste0("H_", groups[[g]]), drop = FALSE])
  G <- paste0("G_", names(groups))
  m_med <- lapply(stats::setNames(G, G), function(h) wls(paste(h, "~", base_rhs), d))
  m_out <- wls(paste("log_wage ~", base_rhs, "+", paste(G, collapse = " + ")), d)
  rows <- list()
  for (tr in trait_names) for (g in names(groups)) {
    set.seed(20261109)
    mk <- mediation::mediate(m_med[[paste0("G_", g)]], m_out, treat = tr, mediator = paste0("G_", g),
                             control.value = -0.5, treat.value = 0.5, sims = sims)
    rows[[length(rows) + 1]] <- med_row(paste("mean", tr, g, sep = "|"), mk$d0, mk$d0.sims, mk$d0.ci, mk$d0.p)
  }
  message(cc, " done")
  do.call(rbind, rows)
}
t0 <- Sys.time()
cores <- max(1L, as.integer(Sys.getenv("PIAAC_CORES", "1")))
res <- parallel::mclapply(paper_countries, function(cc) one_country(country_list[[cc]], cc), mc.cores = cores, mc.preschedule = FALSE)
stopifnot(!any(sapply(res, inherits, "try-error")))
names(res) <- paper_countries
message(sprintf("done in %.1f min", as.numeric(difftime(Sys.time(), t0, units = "mins"))))
saveRDS(lapply(res, function(x) x[, c("term", "estimate", "se")]), file.path(out_dir, "art_groups.rds"))
saveRDS(res, file.path(out_dir, "art_groups_full.rds"))
