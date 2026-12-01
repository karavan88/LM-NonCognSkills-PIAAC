# =============================================================================
# R/piaac_estimators.R
# Shared estimators for the PIAAC personality projects.
#
# Source R/piaac_prepare.R first (it defines trait_names, task_names,
# matched_task and the data-preparation functions).
#
# Assumed columns in a prepared country data set (see prepare_country()):
#   log_wage; EXTR CONS OPEM EMOS AGRE; age_band gender education
#   occupation sector establishment_size
#   influence organisation learning pressure cooperation (+ _z, _c, _d versions)
#   SPFWT0 and the replicate weights SPFWT1..SPFWTnn the country uses
#   PVLIT1..10, PVNUM1..10, PVAPS1..10
#   born_in_country mother_education father_education (with "Not reported")
# Optional, by analysis: occupation2, tenure_years, numeracy_use,
#   EXTR_B ... AGRE_B (second three-item halves), supervisor, team, satisfied.
#
# Every estimator below has the signature fun(d, w) and returns a NAMED NUMERIC
# VECTOR, so that with_uncertainty() can wrap any of them.
# =============================================================================

# Points of the wage distribution: the quartile points (25th, 50th, 75th).
taus <- c(q25 = 0.25, q50 = 0.50, q75 = 0.75)
gap_pair <- c("q75", "q25")                       # "top minus bottom" everywhere
gap_name <- paste(gap_pair, collapse = "-")       # "q75-q25"

# ---- specification blocks ----------------------------------------------------
# M0 contains only characteristics fixed before labour-market entry.
base_rhs <- paste(
  "EXTR + CONS + OPEM + EMOS + AGRE + age_band + gender +",
  "born_in_country + mother_education + father_education"
)
blocks <- list(
  human_capital = c("education", "literacy", "I(literacy^2)"),
  job_sorting   = c("occupation", "sector", "establishment_size"),
  tasks         = task_names
)
rhs_upto <- function(k, base = base_rhs, b = blocks) {
  # k = 0 (M0), 1 (M1: + human capital), 2 (M2: + sorting), 3 (M3: + tasks)
  paste(c(base, unlist(b[seq_len(k)])), collapse = " + ")
}

controls_upto <- function(k) {
  # rhs_upto(k) without the five trait terms (for IV and residualisation).
  sub("^EXTR \\+ CONS \\+ OPEM \\+ EMOS \\+ AGRE \\+ ", "", rhs_upto(k))
}

set_pv <- function(d, i) {
  d$literacy <- (d[[paste0("PVLIT", i)]] - 250) / 50
  d$numeracy <- (d[[paste0("PVNUM", i)]] - 250) / 50
  if (paste0("PVAPS", i) %in% names(d))
    d$aps <- (d[[paste0("PVAPS", i)]] - 250) / 50
  d
}

complete_for <- function(d, rhs, extra = NULL) {
  v <- unique(c(all.vars(as.formula(paste("~", rhs))), extra))
  v <- intersect(v, names(d))
  droplevels(d[stats::complete.cases(d[, v, drop = FALSE]), , drop = FALSE])
}

usable_formula <- function(formula_chr, d) {
  # Factor terms that have a single level in this data set (for example "born
  # in country" among Polish men, or a subgroup defined by the factor itself)
  # are dropped from the formula.
  f <- stats::as.formula(formula_chr)
  vars <- intersect(all.vars(f), names(d))
  single <- vars[vapply(vars, function(v) is.factor(d[[v]]) && nlevels(droplevels(d[[v]])) < 2, logical(1))]
  if (length(single)) {
    tl <- attr(stats::terms(f), "term.labels")
    drop <- vapply(tl, function(t) any(strsplit(t, ":", fixed = TRUE)[[1]] %in% single), logical(1))
    f <- stats::reformulate(tl[!drop], response = deparse(f[[2]]))
  }
  f
}

wls <- function(formula_chr, d) {
  # d must contain the weight column .w
  stats::lm(usable_formula(formula_chr, d), data = d, weights = .w)
}

wrq <- function(formula_chr, d, taus_use = taus, method = "fn") {
  # Weighted conditional quantile regression at several quantiles at once.
  # Returns a matrix: coefficients x quantiles (columns named as in taus_use).
  fit <- quantreg::rq(usable_formula(formula_chr, d), tau = unname(taus_use), data = d,
                      weights = .w, method = method)
  cf <- stats::coef(fit)
  if (!is.matrix(cf)) cf <- matrix(cf, ncol = 1, dimnames = list(names(cf), NULL))
  colnames(cf) <- names(taus_use)
  cf
}

# ---- uncertainty: replicate weights x plausible values -----------------------
replicate_names <- function(d) grep("^SPFWT[1-9][0-9]*$", names(d), value = TRUE)

with_uncertainty <- function(d, fun, n_pv = 10,
                             method = attr(d, "ve_method"), fay = attr(d, "fay"),
                             reps_on_pv = 1) {
  # fun(d, w) -> named numeric vector.
  # Sampling variance from replicate weights (on the PVs listed in reps_on_pv,
  # the OECD shortcut uses the first PV); imputation variance across all PVs.
  # The replication method (Fay's BRR or a jackknife) and Fay's factor are read
  # from the prepared data; France uses JK2, everyone else Fay with k = 0.3.
  # Subsetting a data frame with `[` drops attributes, so fall back to the
  # design columns that prepare_country() keeps (VEMETHOD, VEFAYFAC).
  if (is.null(method)) method <- if ("VEMETHOD" %in% names(d)) tolower(as.character(d$VEMETHOD[1])) else "fay"
  if (is.null(fay) || !is.finite(fay)) fay <- if ("VEFAYFAC" %in% names(d) && is.finite(d$VEFAYFAC[1])) d$VEFAYFAC[1] else 0.3
  method <- match.arg(method, c("fay", "jk2", "jk1"))
  reps <- replicate_names(d)
  R <- length(reps)
  scale <- switch(method, fay = 1 / (R * (1 - fay)^2), jk2 = 1, jk1 = (R - 1) / R)

  pv_list <- lapply(seq_len(n_pv), function(i) fun(set_pv(d, i), "SPFWT0"))
  by_pv <- matrix(unlist(pv_list), ncol = n_pv,
                  dimnames = list(names(pv_list[[1]]), NULL))
  est <- rowMeans(by_pv)
  B <- if (n_pv > 1) apply(by_pv, 1, stats::var) else rep(0, nrow(by_pv))

  U_list <- lapply(reps_on_pv, function(i) {
    di <- set_pv(d, i)
    rep_est <- matrix(unlist(lapply(reps, function(r) fun(di, r))),
                      nrow = nrow(by_pv))
    scale * rowSums((rep_est - by_pv[, i])^2)
  })
  U <- rowMeans(matrix(unlist(U_list), nrow = nrow(by_pv)))
  V <- U + (1 + 1 / n_pv) * B
  data.frame(term = names(est), estimate = est, se = sqrt(V),
             row.names = NULL, stringsAsFactors = FALSE)
}

point_over_pvs <- function(d, fun, n_pv = 10) {
  # Point estimates only (fast); same averaging as with_uncertainty().
  res <- lapply(seq_len(n_pv), function(i) fun(set_pv(d, i), "SPFWT0"))
  Reduce(`+`, res) / n_pv
}

# ---- RQ1: unconditional quantile (RIF) gradients ------------------------------
wtd_quantile <- function(y, w, p) {
  o <- order(y); y <- y[o]; w <- w[o]
  y[which(cumsum(w) / sum(w) >= p)[1]]
}

rif_quantile <- function(y, w, tau, bw = NULL) {
  # Recentred influence function of the tau-th unconditional quantile
  # (Firpo, Fortin and Lemieux 2009).
  q <- wtd_quantile(y, w, tau)
  if (is.null(bw)) bw <- stats::bw.nrd0(y)
  dens <- stats::density(y, weights = w / sum(w), bw = bw)
  f <- stats::approx(dens$x, dens$y, xout = q)$y
  q + (tau - as.numeric(y <= q)) / f
}

gradient_estimator <- function(rhs, terms = trait_names, bw_mult = 1) {
  # Returns fun(d, w): coefficients at the mean and at unconditional quantiles.
  force(rhs); force(terms)
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w))
    d$.w <- d[[w]]
    out <- stats::coef(wls(paste("log_wage ~", rhs), d))[terms]
    names(out) <- paste("mean", terms, sep = "|")
    for (nm in names(taus)) {
      d$.rif <- rif_quantile(d$log_wage, d$.w, taus[[nm]],
                             bw = bw_mult * stats::bw.nrd0(d$log_wage))
      b <- stats::coef(wls(paste(".rif ~", rhs), d))[terms]
      names(b) <- paste(nm, terms, sep = "|")
      out <- c(out, b)
    }
    gap <- out[paste(gap_pair[1], terms, sep = "|")] - out[paste(gap_pair[2], terms, sep = "|")]
    names(gap) <- paste(gap_name, terms, sep = "|")
    c(out, gap)
  }
}

# Conditional quantile regression: the return to a trait at each point of the
# conditional wage distribution (among workers alike in the controls), and the
# top-minus-bottom difference.
cqr_estimator <- function(rhs, terms = trait_names, taus_use = taus) {
  force(rhs); force(terms)
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- wrq(paste("log_wage ~", rhs), d, taus_use)
    out <- c()
    for (nm in colnames(cf)) out[paste(nm, terms, sep = "|")] <- cf[terms, nm]
    gap <- out[paste(gap_pair[1], terms, sep = "|")] - out[paste(gap_pair[2], terms, sep = "|")]
    names(gap) <- paste(gap_name, terms, sep = "|")
    c(out, gap)
  }
}

# Conditional counterpart of the channel decomposition: the trait coefficient
# at each quantile in the nested sequence M0..M3, and the change M0 - Mk.
cqr_sequential_estimator <- function(base = base_rhs, b = blocks, focal = trait_names, taus_use = taus) {
  function(d, w) {
    d <- complete_for(d, rhs_upto(length(b), base, b), c("log_wage", w)); d$.w <- d[[w]]
    cf <- lapply(0:length(b), function(k) wrq(paste("log_wage ~", rhs_upto(k, base, b)), d, taus_use)[focal, , drop = FALSE])
    out <- c()
    for (k in seq_along(cf)) for (nm in colnames(cf[[k]]))
      out[paste(paste0("M", k - 1), nm, focal, sep = "|")] <- cf[[k]][, nm]
    for (k in 2:length(cf)) for (nm in colnames(cf[[k]]))
      out[paste(paste0("M0-M", k - 1), nm, focal, sep = "|")] <- cf[[1]][, nm] - cf[[k]][, nm]
    out
  }
}

# Check: residualised quantile regression (Borgen, Haupt and Wiborg).
rqr_estimator <- function(trait, rhs) {
  # rhs: the full right-hand side; the trait is residualised on everything else.
  ctrl <- paste(setdiff(attr(stats::terms(stats::as.formula(paste("~", rhs))),
                             "term.labels"), trait), collapse = " + ")
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w))
    d$.w <- d[[w]]
    d$.res <- stats::resid(wls(paste(trait, "~", ctrl), d))
    sapply(names(taus), function(nm)
      stats::coef(quantreg::rq(log_wage ~ .res, tau = taus[[nm]], data = d,
                               weights = .w))[[".res"]])
  }
}

# ---- RQ2: channel decomposition -----------------------------------------------
gelbach_one <- function(d, y, base, b, focal) {
  full_rhs <- paste(c(base, unlist(b)), collapse = " + ")
  m_base <- wls(paste(y, "~", base), d)
  m_full <- wls(paste(y, "~", full_rhs), d)
  X <- stats::model.matrix(m_full)
  beta <- stats::coef(m_full); beta[is.na(beta)] <- 0
  tl <- attr(stats::terms(m_full), "term.labels")
  asg <- attr(X, "assign")
  comp <- sapply(names(b), function(k) {
    cols <- which(asg > 0 & tl[pmax(asg, 1)] %in% b[[k]])
    d$.H <- drop(X[, cols, drop = FALSE] %*% beta[cols])
    stats::coef(wls(paste(".H ~", base), d))[focal]
  })
  comp <- matrix(comp, nrow = length(focal), dimnames = list(focal, names(b)))
  cbind(total = stats::coef(m_base)[focal],
        direct = stats::coef(m_full)[focal], comp)
}

channel_estimator <- function(base = base_rhs, b = blocks, focal = trait_names,
                              at = "mean") {
  # Revision 3: mean only by default. Pass at = c("mean", names(taus)) to add
  # the RIF quantiles of revision 2.
  # Gelbach (2016) decomposition of each trait gradient into block components.
  # total = direct + sum(components) holds exactly, at the mean and for each RIF.
  function(d, w) {
    rhs_full <- paste(c(base, unlist(b)), collapse = " + ")
    d <- complete_for(d, rhs_full, c("log_wage", w)); d$.w <- d[[w]]
    out <- c()
    for (a in at) {
      if (a == "mean") d$.y <- d$log_wage
      else d$.y <- rif_quantile(d$log_wage, d$.w, taus[[a]])
      g <- gelbach_one(d, ".y", base, b, focal)
      v <- as.vector(g)
      names(v) <- paste(a, rep(rownames(g), ncol(g)),
                        rep(colnames(g), each = nrow(g)), sep = "|")
      out <- c(out, v)
    }
    out
  }
}

sequential_estimator <- function(base = base_rhs, b = blocks, focal = trait_names) {
  # Nested sequence M0..M3 on one sample: cumulative joint-block indirect
  # associations (M0 - Mk) at the mean.
  function(d, w) {
    d <- complete_for(d, rhs_upto(length(b), base, b), c("log_wage", w)); d$.w <- d[[w]]
    cf <- sapply(0:length(b), function(k)
      stats::coef(wls(paste("log_wage ~", rhs_upto(k, base, b)), d))[focal])
    colnames(cf) <- paste0("M", 0:length(b))
    cum <- cf[, 1] - cf[, -1, drop = FALSE]
    colnames(cum) <- paste0("via_blocks_1to", seq_len(length(b)))
    g <- cbind(cf, cum)
    v <- as.vector(g)
    names(v) <- paste(rep(rownames(g), ncol(g)), rep(colnames(g), each = nrow(g)), sep = "|")
    v
  }
}

# ---- RQ2: Imai-style mediation on block indices --------------------------------
add_block_index <- function(d, upto, w = "SPFWT0", base = base_rhs, b = blocks,
                            name = "H", only = NULL) {
  # Index = X_block %*% beta_block from the nested model containing blocks
  # 1..upto. With this index as mediator, the indirect association reproduces
  # M0 - M(upto) exactly, and mediate()/medsens() become applicable to a block.
  rhs <- rhs_upto(upto, base, b)
  d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
  m <- wls(paste("log_wage ~", rhs), d)
  X <- stats::model.matrix(m); beta <- stats::coef(m); beta[is.na(beta)] <- 0
  tl <- attr(stats::terms(m), "term.labels"); asg <- attr(X, "assign")
  use <- if (is.null(only)) seq_len(upto) else only   # `only`: one block's index
  cols <- which(asg > 0 & tl[pmax(asg, 1)] %in% unlist(b[use]))
  d[[name]] <- drop(X[, cols, drop = FALSE] %*% beta[cols])
  d
}

sorting_multimed <- function(d, trait, sims = 1000) {
  # Imai and Yamamoto (2013): sorting channel when human capital is a
  # trait-affected confounder of sorting and wages. multimed() needs a 0/1
  # treatment, so the trait is contrasted top versus bottom weighted tercile.
  d <- add_block_index(d, upto = 2, name = "H_hc",   only = "human_capital")
  d <- add_block_index(d, upto = 2, name = "H_sort", only = "job_sorting")
  cut <- c(wtd_quantile(d[[trait]], d$.w, 1/3), wtd_quantile(d[[trait]], d$.w, 2/3))
  d <- d[d[[trait]] <= cut[1] | d[[trait]] >= cut[2], ]
  d$.high <- as.numeric(d[[trait]] >= cut[2])
  covs <- c(setdiff(trait_names, trait), "age_band", "gender", "born_in_country",
            "mother_education", "father_education")
  mediation::multimed(outcome = "log_wage", med.main = "H_sort", med.alt = "H_hc",
                      treat = ".high", covariates = covs, data = d,
                      sims = sims, weight = ".w")
}

channel_mediation <- function(d, trait, mediator = "H", base = base_rhs,
                              contrast = c(-0.5, 0.5), sims = 1000,
                              sensitivity = TRUE) {
  # d must contain .w (add_block_index() creates it).
  m_med <- wls(paste(mediator, "~", base), d)
  m_out <- wls(paste("log_wage ~", base, "+", mediator), d)
  med <- mediation::mediate(m_med, m_out, treat = trait, mediator = mediator,
                            control.value = contrast[1], treat.value = contrast[2],
                            sims = sims)
  sens <- NULL
  if (sensitivity)
    # medsens() carries the model weights through (linear mediator and outcome).
    sens <- mediation::medsens(med, rho.by = 0.05, effect.type = "indirect",
                               sims = sims)
  list(mediate = med, sensitivity = sens)
}

task_channel_mediation <- function(d, trait, task = matched_task[[trait]],
                                   upstream = unlist(blocks[1:2]),
                                   contrast = c(-0.5, 0.5), sims = 1000) {
  # Moderated mediation: trait -> matched task -> wage with a trait x task
  # interaction, conditional on the upstream blocks.
  rhs_m <- paste(c(base_rhs, upstream), collapse = " + ")
  others <- setdiff(task_names, task)
  rhs_y <- paste(c(rhs_m, others, paste0(trait, " * ", task)), collapse = " + ")
  m_med <- wls(paste(task, "~", rhs_m), d)
  m_out <- wls(paste("log_wage ~", rhs_y), d)
  mediation::mediate(m_med, m_out, treat = trait, mediator = task,
                     control.value = contrast[1], treat.value = contrast[2],
                     sims = sims)
}

analytic_task_channel <- function(trait, task = matched_task[[trait]],
                                  upstream = unlist(blocks[1:2]), delta = 1) {
  # Closed form for linear models with a trait x task interaction; suitable for
  # with_uncertainty(). ACME(t) = a * delta * (b + g * t).
  function(d, w) {
    rhs_m <- paste(c(base_rhs, upstream), collapse = " + ")
    rhs_y <- paste(c(rhs_m, setdiff(task_names, task), paste0(trait, " * ", task)),
                   collapse = " + ")
    d <- complete_for(d, rhs_y, c("log_wage", w)); d$.w <- d[[w]]
    a <- stats::coef(wls(paste(task, "~", rhs_m), d))[[trait]]
    cy <- stats::coef(wls(paste("log_wage ~", rhs_y), d))
    b <- cy[[task]]
    g <- cy[[grep(paste0("^(", trait, ":", task, "|", task, ":", trait, ")$"), names(cy))]]
    c(a_path = a, b_path = b, interaction = g,
      acme_low_trait = a * delta * (b + g * (-0.5)),
      acme_high_trait = a * delta * (b + g * 0.5))
  }
}

complementarity_rhs <- function(suffix = "_z", cell_fe = "occupation",
                                all_pairs = FALSE) {
  tk <- paste0(task_names, suffix)
  inter <- if (all_pairs) {
    paste0("(", paste(trait_names, collapse = " + "), ") * (",
           paste(tk, collapse = " + "), ")")
  } else paste(paste0(trait_names, " * ", tk), collapse = " + ")
  paste(c(inter, "age_band + gender + born_in_country + mother_education",
          "father_education + education + literacy + I(literacy^2)",
          "exper + I(exper^2) + exper_miss + tenure + I(tenure^2) + tenure_miss", cell_fe, "industry + sector + establishment_size"), collapse = " + ")
}

pick_interaction <- function(cf, trait, task) {
  nm <- intersect(c(paste0(trait, ":", task), paste0(task, ":", trait)), names(cf))
  cf[[nm]]
}

pairing_estimator <- function(suffix = "_z", cell_fe = "occupation") {
  # H1-H5: matched trait x demand interactions at the mean and RIF quantiles.
  rhs <- complementarity_rhs(suffix, cell_fe)
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    get <- function(y) {
      cf <- stats::coef(wls(paste(y, "~", rhs), d))
      sapply(trait_names, function(tr)
        pick_interaction(cf, tr, paste0(matched_task[[tr]], suffix)))
    }
    out <- setNames(get("log_wage"), paste("mean", trait_names, sep = "|"))
    for (nm in names(taus)) {
      d$.rif <- rif_quantile(d$log_wage, d$.w, taus[[nm]])
      out <- c(out, setNames(get(".rif"), paste(nm, trait_names, sep = "|")))
    }
    out
  }
}

omnibus_estimator <- function(suffix = "_z", cell_fe = "occupation") {
  # Mean of the 5 matched interactions minus mean of the 20 mismatched ones.
  rhs <- complementarity_rhs(suffix, cell_fe, all_pairs = TRUE)
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
    M <- sapply(task_names, function(tk) sapply(trait_names, function(tr)
      pick_interaction(cf, tr, paste0(tk, suffix))))
    matched <- M[cbind(trait_names, matched_task[trait_names])]
    mism <- M[!outer(trait_names, task_names, function(a, b) matched_task[a] == b)]
    c(matched_mean = mean(matched), mismatched_mean = mean(mism),
      match_premium = mean(matched) - mean(mism))
  }
}

positive_control_estimator <- function(use = "numeracy_use") {
  # Known complementarity: assessed numeracy x numeracy use at work.
  rhs <- paste("numeracy *", use, "+", base_rhs,
               "+ education + occupation + sector + establishment_size")
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    d[[use]] <- wstd(d[[use]], d$.w)
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
    c(numeracy_x_use = pick_interaction(cf, "numeracy", use))
  }
}

# ---- RQ4: allocation and the tenure falsification test --------------------------
allocation_estimator <- function(job_controls = FALSE, tenure = FALSE, suffix = "") {
  # suffix = ""   : the worker's own task report (0-1 index) is the outcome
  # suffix = "_c" : demand of the job cell (what co-workers report, z-score)
  function(d, w) {
    out <- c()
    for (tr in trait_names) {
      tk <- paste0(matched_task[[tr]], suffix)
      rhs <- paste(base_rhs, "+ education + literacy + I(literacy^2)")
      if (job_controls) rhs <- paste(rhs, "+ occupation + industry + sector + establishment_size")
      if (tenure) rhs <- paste(rhs, "+", paste0(tr, ":tenure_years"), "+ tenure_years")
      dd <- complete_for(d, rhs, c(tk, w)); dd$.w <- dd[[w]]
      cf <- stats::coef(wls(paste(tk, "~", rhs), dd))
      out[paste(tr, "alloc", sep = "|")] <- cf[[tr]]
      if (tenure) out[paste(tr, "x_tenure", sep = "|")] <-
        pick_interaction(cf, tr, "tenure_years")
    }
    out
  }
}

# ---- measurement ------------------------------------------------------------------
acquiescence_index <- function(items, keyed_true) {
  # items: data frame of RAW (unreversed) 1-5 responses; keyed_true: logical per
  # column. With balanced keying the mean raw agreement estimates acquiescence.
  pos <- rowMeans(items[, keyed_true, drop = FALSE], na.rm = TRUE)
  neg <- rowMeans(items[, !keyed_true, drop = FALSE], na.rm = TRUE)
  (pos + neg) / 2 - 3
}

oriv_estimator <- function(controls_rhs, a = trait_names,
                           b = paste0(trait_names, "_B"), demand_suffix = NULL) {
  # Obviously-related IV (Gillen, Snowberg and Yariv 2019): each three-item half
  # instruments the other; stacked, with replicate weights providing inference.
  # With demand_suffix (e.g. "_d"), the matched trait x demand interactions are
  # instrumented by (other half) x demand; demand itself is taken as error-free.
  function(d, w) {
    dem <- if (is.null(demand_suffix)) NULL else paste0(matched_task[trait_names], demand_suffix)
    d <- complete_for(d, controls_rhs, c("log_wage", a, b, dem, w))
    mk <- function(x, z, id) {
      s <- d; s[paste0(trait_names, "_x")] <- d[x]; s[paste0(trait_names, "_z")] <- d[z]
      s$.rep <- id; s
    }
    s <- rbind(mk(a, b, 0), mk(b, a, 1)); s$.w <- s[[w]]
    x_terms <- paste0(trait_names, "_x"); z_terms <- paste0(trait_names, "_z")
    if (!is.null(dem)) {
      x_terms <- c(x_terms, dem, paste0(trait_names, "_x:", dem))
      z_terms <- c(z_terms, dem, paste0(trait_names, "_z:", dem))
    }
    f <- stats::as.formula(paste(
      "log_wage ~", paste(x_terms, collapse = " + "), "+ .rep +", controls_rhs,
      "|", paste(z_terms, collapse = " + "), "+ .rep +", controls_rhs))
    cf <- stats::coef(AER::ivreg(f, data = s, weights = .w))
    out <- setNames(cf[paste0(trait_names, "_x")], trait_names)
    if (!is.null(dem))
      out <- c(out, setNames(cf[paste0(trait_names, "_x:", dem)],
                             paste0(trait_names, ":", dem)))
    out
  }
}

# Sequential channel decomposition at each conditional quantile: the change in
# the focal coefficient when each block is added in its natural order. The
# parts add up exactly: total (M0) = human_capital + job_sorting + tasks +
# direct (M3). The order of the blocks matters and is part of the definition.
cqr_channel_estimator <- function(base = base_rhs, b = blocks, focal = trait_names, taus_use = taus) {
  function(d, w) {
    d <- complete_for(d, rhs_upto(length(b), base, b), c("log_wage", w)); d$.w <- d[[w]]
    cf <- lapply(0:length(b), function(k) wrq(paste("log_wage ~", rhs_upto(k, base, b)), d, taus_use)[focal, , drop = FALSE])
    out <- c()
    for (nm in colnames(cf[[1]])) {
      out[paste(nm, focal, "total", sep = "|")] <- cf[[1]][, nm]
      for (k in seq_along(b)) out[paste(nm, focal, names(b)[k], sep = "|")] <- cf[[k]][, nm] - cf[[k + 1]][, nm]
      out[paste(nm, focal, "direct", sep = "|")] <- cf[[length(b) + 1]][, nm]
    }
    out
  }
}

# Positive control at conditional quantiles: numeracy x numeracy use at work.
cqr_positive_control_estimator <- function(use = "numeracy_use", taus_use = taus) {
  rhs <- paste("numeracy *", use, "+", base_rhs, "+ education + occupation + sector + establishment_size")
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    d[[use]] <- wstd(d[[use]], d$.w)
    cf <- wrq(paste("log_wage ~", rhs), d, taus_use)
    out <- c()
    for (nm in colnames(cf)) out[paste(nm, "numeracy_x_use", sep = "|")] <- pick_interaction(cf[, nm], "numeracy", use)
    out
  }
}

# Conditional quantile version of the complementarity test: all 25 trait x
# demand interactions at each quantile, with the match premium at each quantile.
cqr_pairs_estimator <- function(suffix = "_z", cell_fe = "occupation", taus_use = taus) {
  rhs <- complementarity_rhs(suffix, cell_fe, all_pairs = TRUE)
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- wrq(paste("log_wage ~", rhs), d, taus_use)
    out <- c()
    for (nm in colnames(cf)) {
      v <- cf[, nm]
      ints <- c()
      for (tr in trait_names) for (tk in task_names)
        ints[paste(tr, tk, sep = ":")] <- pick_interaction(v, tr, paste0(tk, suffix))
      is_match <- names(ints) %in% paste(trait_names, matched_task[trait_names], sep = ":")
      out[paste(nm, names(ints), sep = "|")] <- ints
      out[paste(nm, "matched_mean", sep = "|")] <- mean(ints[is_match])
      out[paste(nm, "mismatched_mean", sep = "|")] <- mean(ints[!is_match])
      out[paste(nm, "match_premium", sep = "|")] <- mean(ints[is_match]) - mean(ints[!is_match])
    }
    for (t in c(paste(trait_names, matched_task[trait_names], sep = ":"), "match_premium"))
      out[paste(gap_name, t, sep = "|")] <- out[paste(gap_pair[1], t, sep = "|")] - out[paste(gap_pair[2], t, sep = "|")]
    out
  }
}

# ---- country-by-country reporting ------------------------------------------------------
stack_countries <- function(results) {
  # results: named list (countries) of with_uncertainty() data frames -> one long frame
  do.call(rbind, lapply(names(results), function(cc)
    cbind(country = cc, results[[cc]], row.names = NULL)))
}

count_verdicts <- function(est, se, expect = c("positive", "negative", "nonzero"), p = NULL) {
  # How many countries support, contradict, or cannot tell. p (adjusted) optional.
  expect <- match.arg(expect)
  clear <- if (is.null(p)) abs(est / se) > 1.96 else p < 0.05
  right <- switch(expect, positive = est > 0, negative = est < 0, nonzero = TRUE)
  c(supported = sum(clear & right), contradicted = sum(clear & !right), unclear = sum(!clear), n = length(est))
}

# ---- pooling across countries --------------------------------------------------------
pool_countries <- function(est, se, labels = names(est)) {
  # DerSimonian-Laird random effects; the pooled estimate is the primary result.
  k <- length(est); v <- se^2; wi <- 1 / v
  fixed <- sum(wi * est) / sum(wi)
  Q <- sum(wi * (est - fixed)^2)
  tau2 <- max(0, (Q - (k - 1)) / (sum(wi) - sum(wi^2) / sum(wi)))
  ws <- 1 / (v + tau2)
  mu <- sum(ws * est) / sum(ws); se_mu <- sqrt(1 / sum(ws))
  list(pooled = mu, se = se_mu, z = mu / se_mu,
       ci = mu + c(-1, 1) * stats::qnorm(0.975) * se_mu,
       prediction = mu + c(-1, 1) * stats::qt(0.975, max(k - 2, 1)) * sqrt(tau2 + se_mu^2),
       tau2 = tau2, I2 = max(0, (Q - (k - 1)) / Q), Q = Q, k = k)
}

# ---- design-based power simulation -----------------------------------------------------
power_interaction <- function(d, trait, demand, delta, rhs, reliability = 1,
                              n_sim = 500, alpha = 0.05, w = "SPFWT0") {
  # Plants an interaction of size delta (log points per SD trait x SD demand) on
  # the fitted wage structure of the real design, attenuates the observed trait
  # to the stated reliability, and returns the rejection rate (model-based SE;
  # divide n_sim results by the design effect when interpreting).
  d <- complete_for(set_pv(d, 1), rhs, c("log_wage", w)); d$.w <- d[[w]]
  fit <- wls(paste("log_wage ~", rhs), d)
  mu <- stats::fitted(fit)
  s <- sqrt(sum(d$.w * stats::resid(fit)^2) / sum(d$.w))   # weighted residual SD
  true_t <- d[[trait]]
  term <- intersect(c(paste0(trait, ":", demand), paste0(demand, ":", trait)),
                    names(stats::coef(fit)))
  base_int <- stats::coef(fit)[[term]]
  mean(replicate(n_sim, {
    d$log_wage <- mu + (delta - base_int) * true_t * d[[demand]] +
      stats::rnorm(nrow(d), 0, s)
    if (reliability < 1)
      d[[trait]] <- sqrt(reliability) * true_t +
        stats::rnorm(nrow(d), 0, sqrt(1 - reliability) * stats::sd(true_t))
    p <- summary(wls(paste("log_wage ~", rhs), d))$coefficients[term, 4]
    d[[trait]] <- true_t
    p < alpha
  }))
}

# ---- reporting -------------------------------------------------------------------------
pick <- function(res, pattern) res[grepl(pattern, res$term), , drop = FALSE]

channel_table <- function(res, trait, stat = "mean") {
  # Rows: total, direct, and one row per channel; share = component / total.
  r <- pick(res, paste0("^", stat, "\\|", trait, "\\|"))
  r$component <- sub(".*\\|", "", r$term)
  r$share <- r$estimate / r$estimate[r$component == "total"]
  r[, c("component", "estimate", "se", "share")]
}

run_countries <- function(country_list, fun, cores = getOption("piaac.cores", 1L), ...) {
  # Applies with_uncertainty() to every prepared country data set, one country
  # per core when cores > 1 (forking; fine on macOS and Linux from Rscript).
  worker <- function(cc) with_uncertainty(country_list[[cc]], fun, ...)
  cores <- min(as.integer(cores), length(country_list))
  out <- if (cores > 1L) parallel::mclapply(names(country_list), worker, mc.cores = cores,
                                             mc.preschedule = FALSE)
         else lapply(names(country_list), worker)
  bad <- vapply(out, inherits, logical(1), "try-error")
  if (any(bad)) stop("Estimation failed in: ", paste(names(country_list)[bad], collapse = ", "),
                     "\n", out[[which(bad)[1]]])
  setNames(out, names(country_list))
}

pool_terms <- function(results) {
  # results: named list (countries) of with_uncertainty() data frames.
  terms <- Reduce(intersect, lapply(results, function(r) r$term))
  do.call(rbind, lapply(terms, function(tm) {
    est <- sapply(results, function(r) r$estimate[r$term == tm])
    se  <- sapply(results, function(r) r$se[r$term == tm])
    p <- pool_countries(est, se)
    data.frame(term = tm, pooled = p$pooled, se = p$se,
               p = 2 * stats::pnorm(-abs(p$z)), tau2 = p$tau2, I2 = p$I2,
               pred_low = p$prediction[1], pred_high = p$prediction[2], k = p$k)
  }))
}

# ---- additions for the paper (revision 3) ---------------------------------------------------
all_pairs_estimator <- function(suffix = "_z", cell_fe = "occupation") {
  # All 25 trait x demand interactions plus the match-premium contrast.
  rhs <- complementarity_rhs(suffix, cell_fe, all_pairs = TRUE)
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
    out <- c()
    for (tr in trait_names) for (tk in task_names)
      out[paste(tr, tk, sep = ":")] <- pick_interaction(cf, tr, paste0(tk, suffix))
    is_match <- names(out) %in% paste(trait_names, matched_task[trait_names], sep = ":")
    c(out, matched_mean = mean(out[is_match]), mismatched_mean = mean(out[!is_match]),
      match_premium = mean(out[is_match]) - mean(out[!is_match]))
  }
}

moderation_estimator <- function(outcome, trait, moderator, rhs = rhs_upto(3), quantile = NULL) {
  # Generic "does the link between a trait and an outcome change with a
  # moderator?" model. If the moderator is the z-version of a task already in
  # rhs, the raw task is dropped to avoid entering the same variable twice.
  # quantile = a named tau (e.g. taus["q50"]) fits a conditional quantile
  # regression instead of a mean regression.
  tl <- attr(stats::terms(stats::as.formula(paste("~", rhs))), "term.labels")
  tl <- setdiff(tl, sub("_(z|c|d)$", "", moderator))
  rhs2 <- paste(c(tl, moderator, paste0(trait, ":", moderator)), collapse = " + ")
  function(d, w) {
    d <- complete_for(d, rhs2, c(outcome, w)); d$.w <- d[[w]]
    cf <- if (is.null(quantile)) stats::coef(wls(paste(outcome, "~", rhs2), d))
          else wrq(paste(outcome, "~", rhs2), d, quantile)[, 1]
    c(trait_main = cf[[trait]], interaction = pick_interaction(cf, trait, moderator))
  }
}

rho_star_estimator <- function(base = base_rhs, b = blocks) {
  # Sensitivity of each cumulative channel (Imai, Keele and Yamamoto 2010):
  # in linear models the indirect association is zero when the correlation rho
  # between the errors of the mediator and outcome equations equals the
  # correlation between the residuals of (mediator ~ base) and (wage ~ base).
  # All five traits are in `base`, so the value is channel-specific and is the
  # same for every trait.
  function(d, w) {
    out <- c()
    for (k in seq_along(b)) {
      dk <- add_block_index(d, upto = k, w = w, base = base, b = b)
      e_m <- stats::resid(wls(paste("H ~", base), dk))
      e_y <- stats::resid(wls(paste("log_wage ~", base), dk))
      out[paste0("rho_star|blocks_1to", k)] <-
        stats::cov.wt(cbind(e_m, e_y), wt = dk$.w / sum(dk$.w), cor = TRUE)$cor[1, 2]
    }
    out
  }
}

channel_shrink <- function(rho_star, rho) {
  # Share of a channel that survives if hidden factors create a correlation
  # `rho` between the channel and wages (1 = unchanged, 0 = gone, < 0 = reversed).
  1 - (rho / rho_star) * sqrt((1 - rho_star^2) / (1 - rho^2))
}


average_terms <- function(results) {
  # The "average country": simple mean of the country estimates, each country
  # counting the same (the convention of OECD averages). Because every term
  # gets the same country weights, identities survive averaging: parts still
  # add up to the total, and q75 - q25 is still the difference of the two
  # averages. se treats country samples as independent. I2 and the min-max
  # range describe how much countries differ.
  terms <- Reduce(intersect, lapply(results, function(r) r$term))
  do.call(rbind, lapply(terms, function(tm) {
    est <- sapply(results, function(r) r$estimate[r$term == tm])
    se  <- sapply(results, function(r) r$se[r$term == tm])
    k <- length(est); m <- mean(est); s <- sqrt(sum(se^2)) / k
    wi <- 1 / se^2; Q <- sum(wi * (est - sum(wi * est) / sum(wi))^2)
    data.frame(term = tm, pooled = m, se = s, p = 2 * stats::pnorm(-abs(m / s)),
               I2 = if (is.finite(Q) && Q > 0) max(0, (Q - (k - 1)) / Q) else 0,
               min = min(est), max = max(est), k = k)
  }))
}


# ---- additions for revision 3 (mean regression only), 3 October 2026 -----------------------
mean_gradient_estimator <- function(rhs, focal = trait_names) {
  # Weighted mean regression of log wages; returns "mean|TRAIT" coefficients.
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    cf <- stats::coef(wls(paste("log_wage ~", rhs), d))
    setNames(cf[focal], paste("mean", focal, sep = "|"))
  }
}

wrss <- function(fit) sum(stats::weights(fit) * stats::resid(fit)^2)

robustness_value_estimator <- function(rhs, focal = trait_names,
                                       bench = c("mother_education", "father_education")) {
  # Cinelli and Hazlett (2020). For each trait: partial R2 of the trait in the
  # wage equation, f2 = R2 / (1 - R2), RV = (sqrt(f2^2 + 4 f2) - f2) / 2.
  # Benchmarks: partial R2 of parental education (jointly) in the wage
  # equation and in each trait's equation on the remaining covariates.
  # Everything is a ratio of weighted residual sums of squares, so it runs
  # under the replicate weights like any other estimator.
  function(d, w) {
    d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
    tl <- attr(stats::terms(stats::as.formula(paste("~", rhs))), "term.labels")
    full <- wls(paste("log_wage ~", rhs), d); rss_full <- wrss(full)
    out <- c()
    for (tr in focal) {
      r_no <- wrss(wls(paste("log_wage ~", paste(setdiff(tl, tr), collapse = " + ")), d))
      r2 <- (r_no - rss_full) / r_no; f2 <- r2 / (1 - r2)
      out[paste0("rv|", tr)] <- 0.5 * (sqrt(f2^2 + 4 * f2) - f2)
      out[paste0("r2_wage|", tr)] <- r2
      t_full <- wrss(wls(paste(tr, "~", paste(setdiff(tl, tr), collapse = " + ")), d))
      t_no   <- wrss(wls(paste(tr, "~", paste(setdiff(tl, c(tr, bench)), collapse = " + ")), d))
      out[paste0("bench_trait|", tr)] <- (t_no - t_full) / t_no
    }
    r_nob <- wrss(wls(paste("log_wage ~", paste(setdiff(tl, bench), collapse = " + ")), d))
    out["bench_wage"] <- (r_nob - rss_full) / r_nob
    out
  }
}

trimmed <- function(fun, p = 0.01) {
  # Wraps an estimator: drops the weighted bottom and top p of log wages inside
  # every replicate, so the cut-offs are re-estimated with each weight.
  function(d, w) {
    lo <- weighted_quantile(d$log_wage, d[[w]], p)
    hi <- weighted_quantile(d$log_wage, d[[w]], 1 - p)
    fun(d[d$log_wage >= lo & d$log_wage <= hi, , drop = FALSE], w)
  }
}

with_outcome <- function(fun, outcome) {
  # Wraps an estimator so that `outcome` (e.g. "log_wage_nobonus") replaces log_wage.
  function(d, w) { d$log_wage <- d[[outcome]]; fun(d, w) }
}
