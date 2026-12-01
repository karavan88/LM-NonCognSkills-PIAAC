# R/piaac_legacy_models.R
# Regression specifications from the first research proposal (kept for reference;
# the paper uses R/piaac_estimators.R). Source R/piaac_prepare.R first.
# Source this file to define functions. Calling a fit_* function starts estimation.
# This file returns point estimates and retains all PV-specific fits.
# Final confidence intervals require the country survey design and PV variance.

taus <- c(.25, .50, .75)

m0_model <- log_wage ~ EXTR + CONS + OPEM + EMOS + AGRE + age_band + gender
m1_model <- update(m0_model, . ~ . + education)
m2_model <- update(m1_model, . ~ . + literacy + I(literacy^2))
baseline_model <- update(m2_model,
  . ~ . + occupation + sector + establishment_size)

task_model <- log_wage ~
  EXTR * influence +
  CONS * organisation +
  OPEM * learning +
  EMOS * pressure +
  AGRE * cooperation +
  literacy + I(literacy^2) + age_band + gender + education +
  occupation + sector + establishment_size

cognitive_models <- list(
  literacy=task_model,
  numeracy=update(task_model,
    . ~ . - literacy - I(literacy^2) + numeracy + I(numeracy^2)),
  literacy_and_numeracy=update(task_model,. ~ . + numeracy + I(numeracy^2)),
  literacy_and_adaptive=update(task_model,. ~ . + adaptive + I(adaptive^2)))

competing_tasks_model <- log_wage ~
  (EXTR + CONS + OPEM + EMOS + AGRE) *
    (influence + organisation + learning + pressure + cooperation) +
  (EXTR + CONS + OPEM + EMOS + AGRE):occupation +
  literacy + I(literacy^2) + age_band + gender + education +
  occupation + sector + establishment_size

satisfaction_model <- update(task_model,satisfied ~ .)
team_model <- update(task_model,
  . ~ . - cooperation - AGRE:cooperation + AGRE * team)
team_and_cooperation_model <- update(task_model,. ~ . + AGRE * team)

task_formula_for_scores <- function(score_sets) {
  tasks <- c('influence','organisation','learning','pressure','cooperation')
  parts <- vapply(seq_along(trait_names),function(j) {
    paste0('(',paste(score_sets[[trait_names[j]]],collapse=' + '),') * ',tasks[j])
  },character(1))
  as.formula(paste('log_wage ~',paste(parts,collapse=' + '),
    '+ literacy + I(literacy^2) + age_band + gender + education +',
    'occupation + sector + establishment_size'))
}
long_score_sets <- setNames(as.list(paste0(trait_names,'_6')),trait_names)
long_model <- task_formula_for_scores(long_score_sets)
facet_model <- function(trait) {
  if(!trait %in% trait_names) stop('Unknown personality trait')
  scores <- long_score_sets
  scores[[trait]] <- facet_names[[trait]]
  task_formula_for_scores(scores)
}

# prepare_country() now lives in R/piaac_prepare.R (shared by all papers).

fit_over_pvs <- function(formula, d, engine=c('rq','lm')) {
  engine <- match.arg(engine)
  if (length(unique(d$country)) != 1L) stop('Fit one country at a time')
  uses_pvs <- any(c('literacy','numeracy','adaptive') %in% all.vars(formula))
  draws <- if (uses_pvs) 1:10 else 1L
  fits <- lapply(draws, function(m) {
    # Corresponding literacy and numeracy draws are used together.
    d$literacy <- (d[[paste0('PVLIT', m)]] - 250) / 50
    d$numeracy <- (d[[paste0('PVNUM', m)]] - 250) / 50
    if ('adaptive' %in% all.vars(formula))
      d$adaptive <- (d[[paste0('PVAPS',m)]] -250)/50
    if (engine=='rq') {
      quantreg::rq(formula, data=d, tau=taus, weights=SPFWT0,
                   method='fn', na.action=na.fail)
    } else {
      stats::lm(formula, data=d, weights=SPFWT0, na.action=na.fail)
    }
  })
  by_pv <- lapply(fits, function(f) {
    b <- coef(f)
    if (is.matrix(b)) b else matrix(b,ncol=1,dimnames=list(names(b),'mean'))
  })
  stopifnot(all(vapply(by_pv, function(x)
    identical(dimnames(x), dimnames(by_pv[[1]])), logical(1))))
  average_coefficients <- Reduce('+', by_pv) / length(by_pv)
  colnames(average_coefficients) <- if(engine=='rq') c('q25','q50','q75') else 'mean'
  list(country=unique(d$country), formula=formula, fits=fits,
       coefficients_by_pv=by_pv, coefficients=average_coefficients,
       n=nrow(d), status='Point estimates; survey/PV uncertainty pending')
}

fit_main_sequence <- function(country_data) {
  models <- list(M0=m0_model,M1=m1_model,M2=m2_model,
                 M3=baseline_model,M4=task_model)
  lapply(models, fit_over_pvs, d=country_data)
}

matched_sample <- function(d, fields) {
  absent <- setdiff(fields,names(d))
  if(length(absent)) stop('Missing matching fields: ',paste(absent,collapse=', '))
  keep <- complete.cases(d[fields])
  for (v in fields) if(is.numeric(d[[v]])) keep <- keep & is.finite(d[[v]])
  droplevels(d[keep, , drop=FALSE])
}

allocation_model <- function(task, job_controls=FALSE) {
  if(!task %in% c('influence','organisation','learning','pressure','cooperation'))
    stop('Unknown task')
  f <- update(m2_model,paste(task,'~ .'))
  if(job_controls) f <- update(f,. ~ . + occupation + sector + establishment_size)
  f
}

fit_models <- function(country_data) {
  list(baseline=fit_over_pvs(baseline_model, country_data),
       tasks=fit_over_pvs(task_model, country_data))
}

report_hypothesis <- function(task_fit, interaction) {
  b <- task_fit$coefficients
  # R can print interaction components in either order.
  reverse <- paste(rev(strsplit(interaction, ':', fixed=TRUE)[[1]]), collapse=':')
  row <- intersect(c(interaction, reverse), rownames(b))
  if (length(row)!=1L) stop('Expected one interaction coefficient: ', interaction)
  trait <- intersect(trait_names, strsplit(interaction, ':', fixed=TRUE)[[1]])
  if (length(trait)!=1L) stop('Expected one personality trait in the interaction')
  low_gradient <- as.numeric(b[trait, ] + 0.25*b[row, ])
  high_gradient <- as.numeric(b[trait, ] + 0.75*b[row, ])
  gradient_gap <- 0.5 * as.numeric(b[row, ])
  list(
    country=task_fit$country,
    interaction=interaction,
    by_quantile=data.frame(quantile=c('q25','q50','q75'),
      percent_association_low_task=100*expm1(low_gradient),
      percent_association_high_task=100*expm1(high_gradient),
      log_gradient_gap=gradient_gap),
    q75_minus_q25_log_gap=gradient_gap[3]-gradient_gap[1],
    status='Point contrasts; significance requires joint survey/PV covariance'
  )
}

# After preparing a country and freezing its wage-quality rules:
# results <- fit_models(country_data)
# H1 <- report_hypothesis(results$tasks, 'EXTR:influence')
# H2 <- report_hypothesis(results$tasks, 'CONS:organisation')
# H3 <- report_hypothesis(results$tasks, 'OPEM:learning')
# H4 <- report_hypothesis(results$tasks, 'EMOS:pressure')
# H5 <- report_hypothesis(results$tasks, 'AGRE:cooperation')
