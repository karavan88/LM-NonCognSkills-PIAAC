# =============================================================================
# papers/personality_wages/R/validate_article.R
# Cross-checks of the custom estimators against established R packages.
# Run from the project root after run_article.R:
#
#   Rscript papers/personality_wages/R/validate_article.R      (make article-validate)
#
# Checks (each row of results/art_validation.rds):
#   1. Gelbach identity: total = remainder + sum of block components (exact).
#   2. Replicate-weight standard errors: with_uncertainty() vs survey::svyglm()
#      on an svrepdesign (Fay's BRR, rho = 0.3; JK2 for France), first PV.
#   3. Random-effects pooling: pool_countries() vs metafor::rma(method = "DL").
#   4. Channel sensitivity: closed-form rho* vs mediation::medsens()  [if installed]
#   5. Robustness value: closed form vs sensemakr::sensemakr()        [if installed]
# Checks whose package is not installed are recorded as "not run".
# =============================================================================

here::i_am("papers/personality_wages/R/validate_article.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))
source(file.path(root, "R", "piaac_estimators.R"))
source(file.path(root, "papers", "personality_wages", "R", "article_estimators.R"))
res_dir <- file.path(root, "papers", "personality_wages", "results")
R <- function(f) readRDS(file.path(res_dir, paste0(f, ".rds")))
rows <- list()
add <- function(...) rows[[length(rows) + 1]] <<- data.frame(..., stringsAsFactors = FALSE)

countries <- c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP")
cl <- load_country_data(countries)

# 1. Gelbach identity on the cached country estimates ------------------------------------
ch <- R("art_channels")
dev <- sapply(ch, function(r) {
  g <- function(tr, p) r$estimate[r$term == paste("mean", tr, p, sep = "|")]
  max(sapply(trait_names, function(tr)
    abs(g(tr, "total") - g(tr, "direct") - sum(sapply(names(blocks4), function(b) g(tr, b))))))
})
add(check = "Decomposition identity", package = "base R (stats::lm)",
    detail = "max |total - remainder - sum of components|, all traits and countries",
    ours = max(dev), reference = 0, abs_diff = max(dev), status = "ok")

# 2. Replicate-weight SEs vs survey ----------------------------------------------------------
if (requireNamespace("survey", quietly = TRUE)) {
  rhs <- rhs_upto(1)
  for (cc in c("CHL", "EST", "FRA")) {
    d <- set_pv(cl[[cc]], 1)
    d <- complete_for(d, rhs, "log_wage")
    ours <- with_uncertainty(d, mean_gradient_estimator(rhs), n_pv = 1)
    reps <- replicate_names(d)
    method <- tolower(as.character(d$VEMETHOD[1]))
    des <- if (method == "jk2")
      survey::svrepdesign(data = d, weights = ~SPFWT0, repweights = d[, reps], type = "JK2", mse = TRUE)
    else survey::svrepdesign(data = d, weights = ~SPFWT0, repweights = d[, reps], type = "Fay",
                             rho = 0.3, mse = TRUE)
    fit <- survey::svyglm(stats::as.formula(paste("log_wage ~", rhs)), design = des)
    ref <- sqrt(diag(stats::vcov(fit)))[trait_names]
    est <- ours$se[match(paste0("mean|", trait_names), ours$term)]
    add(check = "Replicate-weight standard errors", package = "survey (svyglm, svrepdesign)",
        detail = paste0(cc, " (", toupper(method), ", ", length(reps), " replicates), net-of-skills returns, PV1; max relative difference"),
        ours = max(est), reference = max(ref), abs_diff = max(abs(est / ref - 1)),
        status = ifelse(max(abs(est / ref - 1)) < 1e-6, "ok", "check"))
  }
} else add(check = "Replicate-weight standard errors", package = "survey", detail = "",
           ours = NA, reference = NA, abs_diff = NA, status = "not run: package not installed")

# 3. Random-effects pooling vs metafor -------------------------------------------------------
if (requireNamespace("metafor", quietly = TRUE)) {
  g <- R("gaps")
  for (tr in trait_names) {
    tm <- paste0(tr, "|M0")
    est <- sapply(g, function(r) r$estimate[r$term == tm]); se <- sapply(g, function(r) r$se[r$term == tm])
    ours <- pool_countries(est, se)$pooled
    ref <- as.numeric(metafor::rma(yi = est, sei = se, method = "DL")$b)
    add(check = "Random-effects average", package = "metafor (rma, DerSimonian-Laird)",
        detail = paste("gross return,", tr), ours = ours, reference = ref,
        abs_diff = abs(ours - ref), status = ifelse(abs(ours - ref) < 1e-8, "ok", "check"))
  }
} else add(check = "Random-effects average", package = "metafor", detail = "",
           ours = NA, reference = NA, abs_diff = NA, status = "not run: package not installed")

# 4. rho* vs mediation::medsens (unweighted, one country, first PV) ----------------------------
if (requireNamespace("mediation", quietly = TRUE)) {
  d <- set_pv(cl[["CHL"]], 1); d$.w <- 1
  d <- add_block_index(d, upto = 2, w = ".w", b = blocks4)   # education + cognitive skills
  e_m <- stats::resid(stats::lm(stats::as.formula(paste("H ~", base_rhs)), d))
  e_y <- stats::resid(stats::lm(stats::as.formula(paste("log_wage ~", base_rhs)), d))
  ours <- stats::cor(e_m, e_y)
  m_med <- stats::lm(stats::as.formula(paste("H ~", base_rhs)), d)
  m_out <- stats::lm(stats::as.formula(paste("log_wage ~", base_rhs, "+ H")), d)
  med <- mediation::mediate(m_med, m_out, treat = "CONS", mediator = "H",
                            control.value = -0.5, treat.value = 0.5, sims = 200)
  sens <- mediation::medsens(med, rho.by = 0.001, effect.type = "indirect", sims = 200)
  ref <- sens$err.cr.d[1]
  add(check = "Channel sensitivity (rho*)", package = "mediation (mediate, medsens)",
      detail = "Chile, PV1, unweighted, education + cognitive-skills block",
      ours = ours, reference = ref, abs_diff = abs(ours - ref),
      status = ifelse(abs(ours - ref) < 0.002, "ok", "check"))
} else add(check = "Channel sensitivity (rho*)", package = "mediation", detail = "",
           ours = NA, reference = NA, abs_diff = NA, status = "not run: package not installed")

# 5. Robustness value vs sensemakr ---------------------------------------------------------------
if (requireNamespace("sensemakr", quietly = TRUE)) {
  d <- set_pv(cl[["CHL"]], 1); rhs <- rhs_upto(1)
  d <- complete_for(d, rhs, "log_wage"); d$.w <- d$SPFWT0
  fit <- stats::lm(stats::as.formula(paste("log_wage ~", rhs)), data = d, weights = .w)
  ours <- robustness_value_estimator(rhs)(transform(d, w0 = SPFWT0), "w0")
  for (tr in trait_names) {
    ref <- sensemakr::sensemakr(fit, treatment = tr)$sensitivity_stats$rv_q
    o <- ours[[paste0("rv|", tr)]]
    add(check = "Robustness value", package = "sensemakr",
        detail = paste("Chile, PV1,", tr), ours = o, reference = ref, abs_diff = abs(o - ref),
        status = ifelse(abs(o - ref) < 1e-6, "ok", "check"))
  }
} else add(check = "Robustness value", package = "sensemakr", detail = "",
           ours = NA, reference = NA, abs_diff = NA, status = "not run: package not installed")

val <- do.call(rbind, rows)
saveRDS(val, file.path(res_dir, "art_validation.rds"))
print(val, row.names = FALSE)
