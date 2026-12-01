# Exploratory checks after the simulated review (14 Nov 2026). NOT part of the manuscript or the public repo.
# Linear mediation effects (same point estimates as mediate) with design-based SEs, for subsamples and block variants.
repo <- "/Users/karavan88/Documents/GitHub/piaac-ncs-wages-mediation"
setwd(repo); here::i_am("R/04_mediation.R")
source("R/piaac_prepare.R"); source("R/estimators.R"); source("R/country_summaries.R")
options(piaac.cores = 4)
out_dir <- "/Users/karavan88/Documents/GitHub/NonCognSkillsPIIAC/papers/personality_wages/results_internal"

effects <- function(d, w, b) {
  rhs <- paste(c(base_rhs, unlist(b)), collapse = " + ")
  d <- complete_for(d, rhs, c("log_wage", w)); d$.w <- d[[w]]
  m <- wls(paste("log_wage ~", rhs), d); X <- model.matrix(m); beta <- coef(m); beta[is.na(beta)] <- 0
  tl <- attr(terms(m), "term.labels"); asg <- attr(X, "assign")
  out <- c(setNames(coef(wls(paste("log_wage ~", base_rhs), d))[trait_names], paste0(trait_names, "|total")),
           setNames(beta[trait_names], paste0(trait_names, "|direct")))
  for (k in names(b)) { cols <- which(asg > 0 & tl[pmax(asg, 1)] %in% b[[k]])
    d$.H <- drop(X[, cols, drop = FALSE] %*% beta[cols])
    out <- c(out, setNames(coef(wls(paste(".H ~", base_rhs), d))[trait_names], paste0(trait_names, "|", k))) }
  out
}
# groups: named list of functions d -> logical; returns each group's effects and the difference (first minus second)
by_group <- function(groups, b = blocks4) function(d, w) {
  r <- lapply(groups, function(g) effects(d[which(g(d)), , drop = FALSE], w, b))
  o <- unlist(lapply(names(r), function(n) setNames(r[[n]], paste0(n, "|", names(r[[n]])))))
  if (length(r) == 2) o <- c(o, setNames(r[[1]] - r[[2]], paste0("diff|", names(r[[1]]))))
  o
}
ddir <- file.path(repo, "data", "derived_decile"); dc <- utils::read.csv(file.path(ddir, "countries.csv"))$country
cl <- load_country_data(dc, dir = ddir); main_countries <- dc
rc <- function(fun, countries = main_countries) run_countries(cl[countries], fun, n_pv = 10, reps_on_pv = 1)
A <- names(which(sapply(cl, function(d) any(!is.na(d$occupation2)))))
res <- list()
t0 <- Sys.time()
# 1. institutions: public vs private sector, small vs large establishments
res$sector <- rc(by_group(list(public = function(d) d$sector == "Public", private = function(d) d$sector == "Private")))
res$size <- rc(by_group(list(large = function(d) as.integer(d$establishment_size) >= 3, small = function(d) as.integer(d$establishment_size) <= 2)))
# 2. industry: without the sector indicator in the job block; 2-digit occupations; without teaching professionals
all_d <- list(all = function(d) rep(TRUE, nrow(d)))
b_nosec <- blocks4; b_nosec$job_sorting <- c("occupation", "establishment_size")
b_occ2 <- blocks4; b_occ2$job_sorting <- c("occupation2", "sector", "establishment_size")
res$main <- rc(by_group(all_d))
res$nosector <- rc(by_group(all_d, b_nosec))
res$A_broad <- rc(by_group(all_d), A)
res$A_occ2 <- rc(by_group(all_d, b_occ2), A)
noteach <- list(all = function(d) is.na(d$occupation2) | d$occupation2 != "23")
res$A_broad_noteach <- rc(by_group(noteach), A)
res$A_occ2_noteach <- rc(by_group(noteach, b_occ2), A)
# without the education industry (ISIC P), all 12 countries
res$no_educ_industry <- rc(by_group(list(all = function(d) d$industry != "P")))
res$split <- rc(industry_split_estimator())
saveRDS(res, file.path(out_dir, "explore_industry_institutions_decile.rds"))
cat("minutes:", round(as.numeric(difftime(Sys.time(), t0, units = "mins")), 1), "\n")
# sample sizes
n <- t(sapply(cl, function(d) c(public = sum(d$sector == "Public"), private = sum(d$sector == "Private"), small = sum(as.integer(d$establishment_size) <= 2), large = sum(as.integer(d$establishment_size) >= 3), educ_ind = sum(d$industry == "P"), teachers = sum(d$occupation2 == "23", na.rm = TRUE))))
print(n); saveRDS(n, file.path(out_dir, "explore_group_sizes_decile.rds"))
