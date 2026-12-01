# =============================================================================
# papers/personality_wages/R/run_mediation_field.R
# Mediation estimates with 7 mediator blocks, 1 December 2026. A copy of the submission's
# R/04_mediation.R (public repository) with 2 changes:
# 1. The level of education has 7 categories: the 6 PIAAC categories (EDCAT6_TC1) with upper
#    secondary split into general and vocational. They nest the 3 levels of the paper:
#    general secondary or below; secondary vocational (vocational upper secondary,
#    post-secondary non-tertiary, tertiary professional); higher education (bachelor or above).
#    Upper-secondary graduates are vocational if they name a field of study (see run_rq2_level.R).
# 2. The field of study of the highest qualification (B2_Q04a: 16 areas, plus "no field
#    recorded") enters as its own block, after the level of education. Level and field are
#    kept apart because they can have opposite signs.
#    The field index is centred within each level of education, so the field block compares
#    fields among workers at the same level (see one_country()).
# Countries run in parallel (PIAAC_CORES).
#
#   Rscript papers/personality_wages/R/run_mediation_field.R                       # 12 countries
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_mediation_field.R  # 19 countries
#
# Reads the prepared data of the public repository (../piaac-ncs-wages-mediation/data) and the
# raw public-use files in 01_data/; writes to results_mediation_field[_decile]/.
# Environment: MED_SIMS (default 1000), MED_PV ("mean" or "1"), MED_RHO_SIMS (200).
# =============================================================================

here::i_am("papers/personality_wages/R/run_mediation_field.R")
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

one_country <- function(d, cc) {
  d <- set_cognitive(d)
  d <- complete_for(d, full_rhs, c("log_wage", "SPFWT0")); d$.w <- d$SPFWT0
  d$field <- droplevels(d$field); d$education7 <- droplevels(d$education7)
  d <- block_indices(d)
  # Field of study is recorded only at some levels of education, so "no field recorded" is tied to
  # the level. The field index is therefore centred within each level (weighted mean), and the
  # level means move to the education index. The field block then holds differences between fields
  # among workers at the same level; the 2 indices still sum to the same fitted contribution, and
  # the coefficients of the outcome equation on the indices remain 1.
  m_f <- ave(d$H_field * d$.w, d$education7, FUN = sum) / ave(d$.w, d$education7, FUN = sum)
  d$H_field <- d$H_field - m_f; d$H_education <- d$H_education + m_f
  m_med <- lapply(stats::setNames(H_names, H_names), function(h) wls(paste(h, "~", base_rhs), d))
  m_out <- wls(paste("log_wage ~", base_rhs, "+", paste(H_names, collapse = " + ")), d)
  m_med_all <- wls(paste("H_all ~", base_rhs), d)
  m_out_all <- wls(paste("log_wage ~", base_rhs, "+ H_all"), d)
  rows <- list(); add_check <- c()
  for (tr in trait_names) {
    set.seed(20261109)
    ma <- mediation::mediate(m_med_all, m_out_all, treat = tr, mediator = "H_all",
                             control.value = -0.5, treat.value = 0.5, sims = sims)
    rows[[length(rows) + 1]] <- med_row(paste("mean", tr, "total", sep = "|"), ma$tau.coef, ma$tau.sims, ma$tau.ci, ma$tau.p)
    rows[[length(rows) + 1]] <- med_row(paste("mean", tr, "direct", sep = "|"), ma$z0, ma$z0.sims, ma$z0.ci, ma$z0.p)
    acme_sum <- 0
    for (k in names(blocks4)) {
      set.seed(20261109)
      mk <- mediation::mediate(m_med[[paste0("H_", k)]], m_out, treat = tr, mediator = paste0("H_", k),
                               control.value = -0.5, treat.value = 0.5, sims = sims)
      rows[[length(rows) + 1]] <- med_row(paste("mean", tr, k, sep = "|"), mk$d0, mk$d0.sims, mk$d0.ci, mk$d0.p)
      acme_sum <- acme_sum + mk$d0
    }
    add_check[tr] <- acme_sum - ma$d0     # the block ACMEs add up to the ACME through H_all
  }
  out <- do.call(rbind, rows)
  # rho*: medsens() on the cumulative indices, one skill (rho* does not depend on the skill); main blocks only.
  # The full sensitivity grid is kept: the ACME under each assumed error correlation rho, with its interval.
  sens <- if (blocks_mode != "main") NULL else lapply(seq_along(blocks4), function(k) {
    d$Hc <- rowSums(d[, H_names[seq_len(k)], drop = FALSE])
    mm <- wls(paste("Hc ~", base_rhs), d); mo <- wls(paste("log_wage ~", base_rhs, "+ Hc"), d)
    set.seed(20261109)
    md <- mediation::mediate(mm, mo, treat = "CONS", mediator = "Hc", control.value = -0.5, treat.value = 0.5, sims = rho_sims)
    s <- mediation::medsens(md, rho.by = 0.01, effect.type = "indirect", sims = rho_sims)
    list(rho_star = s$err.cr.d[1],
         grid = data.frame(blocks = k, rho = s$rho, acme = s$d0, lo = s$lower.d0, hi = s$upper.d0))
  })
  rho <- if (is.null(sens)) rep(NA_real_, length(blocks4)) else sapply(sens, `[[`, "rho_star")
  message(sprintf("%s  n = %5d  max |sum ACME_k - ACME_all| = %.2e  rho* = %s", cc, nrow(d),
                  max(abs(add_check)), paste(sprintf("%.2f", rho), collapse = " ")))
  list(channels = out, additivity = add_check,
       rho = data.frame(term = paste0("rho_star|blocks_1to", seq_along(blocks4)), estimate = rho, se = NA_real_),
       sens_grid = if (is.null(sens)) NULL else do.call(rbind, lapply(sens, `[[`, "grid")))
}

t0 <- Sys.time()
cores <- max(1L, as.integer(Sys.getenv("PIAAC_CORES", "1")))
res <- parallel::mclapply(paper_countries, function(cc) one_country(country_list[[cc]], cc), mc.cores = cores, mc.preschedule = FALSE)
stopifnot(!any(sapply(res, inherits, "try-error")))
names(res) <- paper_countries
message(sprintf("done in %.1f min", as.numeric(difftime(Sys.time(), t0, units = "mins"))))

channels_full <- lapply(res, `[[`, "channels")
channels <- lapply(channels_full, function(x) x[, c("term", "estimate", "se")])   # term, estimate, se: the shape of every result file
saveRDS(channels, file.path(out_dir, paste0(out_name, ".rds")))
saveRDS(channels_full, file.path(out_dir, paste0(out_name, "_full.rds")))
if (blocks_mode == "main") {
  saveRDS(lapply(res, `[[`, "rho"), file.path(out_dir, "art_rho.rds"))          # rho* by country (Figure 3a)
  saveRDS(lapply(res, `[[`, "sens_grid"), file.path(out_dir, "med_sens_grid.rds"))  # ACME under each rho (Figure 3b)
  saveRDS(list(variant = variant, sims = sims, rho_sims = rho_sims, pv = pv_mode, date = Sys.time(),
               mediation_version = as.character(utils::packageVersion("mediation"))),
          file.path(out_dir, "run_info.rds"))
}
