# =============================================================================
# papers/personality_wages/R/run_oster.R
# Coefficient stability for the trait returns (Oster 2019, JBES 37(2): 187-204).
# Added 30 November 2026 after the Education Economics desk decision. It reads the
# prepared country data only; nothing in the main pipeline is changed.
#
#   Rscript papers/personality_wages/R/run_oster.R                          # 12 countries, log wages
#   PIAAC_VARIANT=decile Rscript papers/personality_wages/R/run_oster.R     # 19 countries, decile
#
# For each country and trait (the other four traits are held in every regression,
# as psacalc's mcontrol()):
#   short:  y ~ trait + other traits                          -> beta_o, R_o
#   long :  y ~ trait + other traits + W                      -> beta_t, R_t
# with three control sets W:
#   total  : baseline (age band, gender, born in country, parental education) = Figure 1
#   hc     : baseline + education + literacy                  = return net of education and skills
#   direct : baseline + all 6 blocks                          = the direct effect
# Reported: delta for beta = 0 (exact, Oster Proposition 2) and beta* at delta = 1
# (root of the quadratic closest to beta_t), for R_max = 1.3 R_t (Oster's rule) and
# R_max = 2 R_t (stricter). The identified set is [beta_t, beta*].
# Weighted least squares with the final survey weight; literacy is the mean of the
# 10 plausible values (as in run_mediation.R). Point estimates only.
# =============================================================================

here::i_am("papers/personality_wages/R/run_oster.R")
root <- here::here()
source(file.path(root, "R", "piaac_prepare.R"))
source(file.path(root, "R", "piaac_estimators.R"))
source(file.path(root, "papers", "personality_wages", "R", "article_estimators.R"))

variant <- Sys.getenv("PIAAC_VARIANT", "main")
out_dir <- file.path(root, "papers", "personality_wages", "results_oster")
dir.create(out_dir, showWarnings = FALSE)
# Prepared data of the submission (with the experience, tenure and industry variables):
# the public replication repository; override with OSTER_DATA.
data_root <- Sys.getenv("OSTER_DATA", file.path(dirname(root), "piaac-ncs-wages-mediation", "data"))
ddir <- file.path(data_root, if (variant == "decile") "derived_decile" else "derived")
countries <- utils::read.csv(file.path(ddir, "countries.csv"))$country
if (variant != "decile") countries <- intersect(c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP"), countries)
country_list <- load_country_data(countries, dir = ddir)
names(country_list) <- countries

base_W <- c("age_band", "gender", "born_in_country", "mother_education", "father_education")
W_sets <- list(total = base_W,
               hc = c(base_W, unlist(blocks4[c("education", "cognitive")])),
               direct = c(base_W, unlist(blocks4)))

wvar <- function(x, w) { m <- sum(w * x) / sum(w); sum(w * (x - m)^2) / sum(w) }
wr2  <- function(fit) { w <- stats::weights(fit); y <- stats::model.response(stats::model.frame(fit))
                        1 - sum(w * stats::resid(fit)^2) / (sum(w) * wvar(y, w)) }

# Oster (2019) Proposition 2: delta that makes beta equal to `b` (b = 0 by default)
oster_delta <- function(bo, bt, ro, rt, rm, sy, sx, tx, b = 0) {
  v <- bt - b; g <- bo - bt
  num <- v * (rt - ro) * sy * tx + v * sx * tx * g^2 + 2 * v^2 * tx * g * sx + v^3 * (tx * sx - tx^2)
  den <- (rm - rt) * sy * g * sx + v * (rm - rt) * sy * (sx - tx) + v^2 * tx * g * sx + v^3 * (tx * sx - tx^2)
  num / den
}
# beta* at delta = 1: num - den = 0 is a quadratic in v = beta_t - beta
oster_beta1 <- function(bo, bt, ro, rt, rm, sy, sx, tx) {
  g <- bo - bt
  a <- tx * g * sx
  bq <- (rt - ro) * sy * tx + sx * tx * g^2 - (rm - rt) * sy * (sx - tx)
  cq <- -(rm - rt) * sy * g * sx
  if (abs(a) < 1e-14) v <- -cq / bq else {
    disc <- bq^2 - 4 * a * cq
    if (disc < 0) return(NA_real_)
    roots <- (-bq + c(-1, 1) * sqrt(disc)) / (2 * a)
    v <- roots[which.min(abs(roots))]
  }
  bt - v
}

one_country <- function(d, fe = NULL) {
  # fe: extra controls held in the short and the long regression (country dummies when pooled)
  if (!"literacy" %in% names(d)) d$literacy <- (rowMeans(d[, paste0("PVLIT", 1:10)]) - 250) / 50
  out <- list()
  for (ws in names(W_sets)) {
    dd <- complete_for(d, paste(c(trait_names, W_sets[[ws]]), collapse = " + "), c("log_wage", "SPFWT0"))
    dd$.w <- dd$SPFWT0; w <- dd$.w
    sy <- wvar(dd$log_wage, w)
    Wf <- paste(W_sets[[ws]], collapse = " + ")
    for (tr in trait_names) {
      m <- paste(c(setdiff(trait_names, tr), fe), collapse = " + ")
      fs <- wls(paste("log_wage ~", tr, "+", m), dd)
      fl <- wls(paste("log_wage ~", tr, "+", m, "+", Wf), dd)
      sx <- wvar(stats::resid(wls(paste(tr, "~", m), dd)), w)
      tx <- wvar(stats::resid(wls(paste(tr, "~", m, "+", Wf), dd)), w)
      bo <- unname(stats::coef(fs)[tr]); bt <- unname(stats::coef(fl)[tr])
      ro <- wr2(fs); rt <- wr2(fl)
      for (k in c(1.3, 2)) {
        rm <- min(1, k * rt)
        out[[length(out) + 1]] <- data.frame(
          spec = ws, trait = tr, rmax_mult = k, n = nrow(dd),
          beta_short = bo, beta_long = bt, r2_short = ro, r2_long = rt, rmax = rm,
          delta = oster_delta(bo, bt, ro, rt, rm, sy, sx, tx),
          beta_star = oster_beta1(bo, bt, ro, rt, rm, sy, sx, tx),
          beta_star_approx = bt - (bo - bt) * (rm - rt) / (rt - ro))
      }
    }
  }
  do.call(rbind, out)
}

res <- do.call(rbind, lapply(countries, function(cc) {
  message(cc); r <- one_country(country_list[[cc]]); r$country <- cc; r }))
res$excludes_zero <- sign(res$beta_star) == sign(res$beta_long)
saveRDS(res, file.path(out_dir, if (variant == "decile") "oster_decile.rds" else "oster.rds"))

# Pooled: all countries, country dummies in every regression, weights rescaled so that
# each country counts equally (as the mean of country estimates does)
keep <- unique(c("log_wage", "SPFWT0", trait_names, unlist(lapply(W_sets$direct, function(v) all.vars(stats::as.formula(paste("~", v))))), paste0("PVLIT", 1:10)))
pooled <- do.call(rbind, lapply(countries, function(cc) {
  d <- country_list[[cc]]; d$literacy <- (rowMeans(d[, paste0("PVLIT", 1:10)]) - 250) / 50
  d <- d[, intersect(keep, names(d))]
  for (v in setdiff(keep, names(d))) d[[v]] <- NA
  d$SPFWT0 <- d$SPFWT0 / sum(d$SPFWT0, na.rm = TRUE) * 1000; d$country <- cc
  # wages are in national currencies: demean within country so that R2 is within-country
  d$log_wage <- d$log_wage - sum(d$SPFWT0 * d$log_wage) / sum(d$SPFWT0)
  d[, c(keep, "country")] }))
pooled$country <- factor(pooled$country)
pres <- one_country(pooled, fe = "country")
saveRDS(pres, file.path(out_dir, if (variant == "decile") "oster_decile_pooled.rds" else "oster_pooled.rds"))

# Summary: mean of country estimates (as everywhere in the study); countries whose beta*
# keeps the sign of the mean long-regression estimate; median delta among countries whose
# own estimate has that sign (delta < 0: controls move the estimate away from zero); pooled delta.
s <- do.call(rbind, lapply(split(res, list(res$spec, res$trait, res$rmax_mult), drop = TRUE), function(x) {
  sg <- sign(mean(x$beta_long)); same <- sign(x$beta_long) == sg
  pp <- pres[pres$spec == x$spec[1] & pres$trait == x$trait[1] & pres$rmax_mult == x$rmax_mult[1], ]
  data.frame(spec = x$spec[1], trait = x$trait[1], rmax_mult = x$rmax_mult[1], K = nrow(x),
             beta_short = mean(x$beta_short), beta_long = mean(x$beta_long), beta_star = mean(x$beta_star),
             n_keep_sign = sum(sign(x$beta_star) == sg, na.rm = TRUE), n_same_sign = sum(same),
             median_delta_same = stats::median(x$delta[same]),
             pooled_beta_long = pp$beta_long, pooled_beta_star = pp$beta_star, pooled_delta = pp$delta,
             r2_short = mean(x$r2_short), r2_long = mean(x$r2_long)) }))
s <- s[order(s$rmax_mult, match(s$spec, names(W_sets)), match(s$trait, trait_names)), ]
utils::write.csv(s, file.path(out_dir, if (variant == "decile") "oster_decile_summary.csv" else "oster_summary.csv"), row.names = FALSE)
print(format(s, digits = 3), row.names = FALSE)
