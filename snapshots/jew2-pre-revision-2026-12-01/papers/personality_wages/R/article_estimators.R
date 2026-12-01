# =============================================================================
# papers/personality_wages/R/article_estimators.R
# Estimators used only by the journal article (personality_wages_article.qmd).
# Source after R/piaac_prepare.R and R/piaac_estimators.R.
#
# Every estimator has the signature fun(d, w) and returns a named numeric
# vector, so that with_uncertainty() can wrap it (replicate weights x
# plausible values). See R/piaac_estimators.R for the variance formulas.
# =============================================================================

# ---- blocks: education and cognitive skills enter as SEPARATE channels ----------------
blocks4 <- list(
  education   = "education",                          # six ISCED-based categories
  cognitive   = c("literacy", "I(literacy^2)"),       # assessed literacy, 50-point units
  experience  = c("exper", "I(exper^2)", "exper_miss", "tenure", "I(tenure^2)", "tenure_miss"),
  job_sorting = c("occupation", "sector", "establishment_size"),   # occupation and workplace
  industry    = "industry",                                        # ISIC Rev. 4 section
  tasks       = task_names)

base_nog <- sub("gender \\+ ", "", base_rhs)            # baseline without gender (for subsamples)
gap_base <- "gender + age_band + born_in_country + mother_education + father_education"
gap_blocks <- c(list(noncognitive = trait_names), blocks4)

# ---- gender: run any estimator for men and women in the same replicate --------------
# The difference is computed inside each replicate, so its standard error
# reflects the covariance between the two subsamples under the survey design.
by_gender <- function(fun) {
  function(d, w) {
    m <- fun(d[which(d$gender == "Men"), , drop = FALSE], w)
    f <- fun(d[which(d$gender == "Women"), , drop = FALSE], w)
    f <- f[names(m)]
    c(stats::setNames(m, paste0("Men|", names(m))),
      stats::setNames(f, paste0("Women|", names(f))),
      stats::setNames(m - f, paste0("Diff|", names(m))))
  }
}

# Gelbach decomposition of the gender coefficient: how much of the gender wage
# gap is accounted for by differences in non-cognitive skills, education,
# cognitive skills, job sorting, and tasks.
gender_gap_estimator <- function()
  channel_estimator(base = gap_base, b = gap_blocks, focal = "genderWomen", at = "mean")

# ---- complementarity between non-cognitive skills, cognitive skills and education ----
# Interactions of each trait with assessed literacy (within-country SD units)
# and with tertiary education, on top of the full education-and-literacy
# controls. Positive coefficients indicate complements.
skills_complementarity_estimator <- function() {
  inter <- paste(c(paste0(trait_names, ":lit_z"), paste0(trait_names, ":tertiary")), collapse = " + ")
  rhs <- paste(base_rhs, "+ education + literacy + I(literacy^2) +", inter)
  function(d, w) {
    d$lit_z <- wstd(d$literacy, d[[w]])
    d$tertiary <- as.numeric(as.integer(d$education) >= 4)
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
    c(stats::setNames(sapply(trait_names, function(tr) pick_interaction(cf, tr, "lit_z")),
                      paste0(trait_names, "|x_literacy")),
      stats::setNames(sapply(trait_names, function(tr) pick_interaction(cf, tr, "tertiary")),
                      paste0(trait_names, "|x_tertiary")))
  }
}

# ---- yardstick: returns to education and literacy in the same model -----------------
yardstick_estimator <- function() {
  rhs <- paste(base_rhs, "+ education + lit_z")
  function(d, w) {
    d$lit_z <- wstd(d$literacy, d[[w]])
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
    g <- function(nm) if (nm %in% names(cf) && is.finite(cf[[nm]])) cf[[nm]] else 0
    c(literacy_sd = cf[["lit_z"]],
      bachelor_vs_upper = g("educationBachelor") - g("educationUpper secondary"),
      stats::setNames(cf[trait_names], paste0("trait|", trait_names)))
  }
}

# ---- positive control: numeracy x numeracy use under several control sets ------------
pc_variants_estimator <- function() {
  job <- "+ exper + I(exper^2) + exper_miss + tenure + I(tenure^2) + tenure_miss + occupation + industry + sector + establishment_size"
  specs <- list(
    own_full   = list(use = "numeracy_use",   rhs = paste("+ education", job)),
    own_nojob  = list(use = "numeracy_use",   rhs = "+ education"),
    own_none   = list(use = "numeracy_use",   rhs = ""),
    cell_full  = list(use = "numeracy_use_c", rhs = paste("+ education", job)),
    cell_nojob = list(use = "numeracy_use_c", rhs = "+ education"))
  function(d, w) {
    sapply(specs, function(s) {
      rhs <- paste("numeracy * .use +", base_rhs, s$rhs)
      dd <- d; dd$.use <- dd[[s$use]]
      dd <- complete_for(dd, rhs, c("log_wage", w)); dd$.w <- dd[[w]]
      dd$.use <- wstd(dd$.use, dd$.w)
      cf <- stats::coef(wls(paste("log_wage ~", rhs), dd))
      pick_interaction(cf, "numeracy", ".use")
    })
  }
}

# ---- match premium without job controls (sensitivity of RQ2) -------------------------
all_pairs_nojob_estimator <- function(suffix = "_z") {
  tk <- paste0(task_names, suffix)
  rhs <- paste0("(", paste(trait_names, collapse = " + "), ") * (", paste(tk, collapse = " + "), ")",
                " + age_band + gender + born_in_country + mother_education + father_education",
                " + education + literacy + I(literacy^2)")
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
    out <- c()
    for (tr in trait_names) for (k in task_names)
      out[paste(tr, k, sep = ":")] <- pick_interaction(cf, tr, paste0(k, suffix))
    is_match <- names(out) %in% paste(trait_names, matched_task[trait_names], sep = ":")
    c(out, matched_mean = mean(out[is_match]), mismatched_mean = mean(out[!is_match]),
      match_premium = mean(out[is_match]) - mean(out[!is_match]))
  }
}

# ---- co-worker numeracy use (leave-one-out cell mean, full-sample weight) ------------
add_numeracy_use_cell <- function(d, w = "SPFWT0", min_n = 15) {
  m <- rep(NA_real_, nrow(d))
  for (cl in c("job_cell", "occ_sector", "occupation")) {
    fill <- is.na(m)
    m[fill] <- loo_cell_mean(d$numeracy_use, d[[cl]], d[[w]], min_n)[fill]
  }
  d$numeracy_use_c <- m
  d
}

# ---- co-worker demand re-estimated inside every replicate --------------------------------
# The leave-one-out cell means (and their within-country standardization) are
# recomputed with the weight of the current replicate, so that the replicate
# variance includes the sampling error of the demand measures themselves.
with_cell_demand <- function(fun) {
  function(d, w) {
    d <- add_cell_demand(d, cell = c("job_cell", "occ_sector", "occupation"), w = w, suffix = "_c")
    if ("occupation2" %in% names(d) && any(!is.na(d$occupation2)))
      d <- add_cell_demand(d, cell = "occupation2", w = w, suffix = "_d")
    d <- add_numeracy_use_cell(d, w = w)
    fun(d, w)
  }
}

# ---- industry indirect effect split by industry -------------------------------------------------
# The ACME through the industry block is a sum over industries of a_jm * b_m: a_jm is the effect of
# skill j on working in industry m (linear probability, given the baseline), b_m the industry's wage
# premium in the full outcome equation. Premia are measured relative to the employment-weighted
# average job, so each term reads as "share shifted into industry m times its premium"; because the
# a_jm sum to zero over industries, the terms still add up to the industry ACME.
industry_split_estimator <- function(b = blocks4) {
  rhs <- paste(c(base_rhs, unlist(b)), collapse = " + ")
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d)); lev <- levels(d$industry)
    prem <- stats::setNames(c(0, cf[paste0("industry", lev[-1])]), lev); prem[is.na(prem)] <- 0
    share <- tapply(d$.w, d$industry, sum)[lev] / sum(d$.w)
    prem <- prem - sum(share * prem)
    out <- c()
    for (l in lev) {
      d$.y <- as.numeric(d$industry == l)
      a <- stats::coef(wls(paste(".y ~", base_rhs), d))[trait_names]
      out[paste0(trait_names, "|", l, "|contrib")] <- a * prem[[l]]
      out[paste0(trait_names, "|", l, "|sorting")] <- a
      out[paste0("premium|", l)] <- prem[[l]]
      out[paste0("share|", l)] <- share[[l]]
    }
    out
  }
}
