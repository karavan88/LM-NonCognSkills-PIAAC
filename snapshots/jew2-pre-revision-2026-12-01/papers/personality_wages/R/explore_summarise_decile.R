repo <- "/Users/karavan88/Documents/GitHub/piaac-ncs-wages-mediation"; setwd(repo)
suppressMessages({source("R/piaac_prepare.R"); source("R/estimators.R"); source("R/country_summaries.R")})
res <- readRDS("/Users/karavan88/Documents/GitHub/NonCognSkillsPIIAC/papers/personality_wages/results_internal/explore_industry_institutions_decile.rds")
res <- lapply(res, function(r) lapply(r, function(d) { if (!is.null(d$estimate)) { k <- !grepl("^share|sorting$", d$term); d$estimate[k] <- d$estimate[k] / 10; d$se[k] <- d$se[k] / 10 }; d }))
m <- function(r, term) { x <- country_and_summary(r, term); x <- x[x$country == "Mean", ]; sprintf("%6.2f [%5.2f,%5.2f] +%d/-%d", 100*x$estimate, 100*x$lo, 100*x$hi, x$n_pos, x$n_neg) }
tn <- trait_names
cat("\n=== DIRECT EFFECT by sector (mean of 19 countries, percentile points)\n"); for (t in tn) cat(sprintf("%s  public %s | private %s | diff %s\n", t, m(res$sector, paste0("public|",t,"|direct")), m(res$sector, paste0("private|",t,"|direct")), m(res$sector, paste0("diff|",t,"|direct"))))
cat("\n=== TOTAL EFFECT by sector\n"); for (t in tn) cat(sprintf("%s  public %s | private %s | diff %s\n", t, m(res$sector, paste0("public|",t,"|total")), m(res$sector, paste0("private|",t,"|total")), m(res$sector, paste0("diff|",t,"|total"))))
cat("\n=== INDUSTRY ACME by sector\n"); for (t in tn) cat(sprintf("%s  public %s | private %s | diff %s\n", t, m(res$sector, paste0("public|",t,"|industry")), m(res$sector, paste0("private|",t,"|industry")), m(res$sector, paste0("diff|",t,"|industry"))))
cat("\n=== DIRECT EFFECT by establishment size (large = 50+, small = under 50)\n"); for (t in tn) cat(sprintf("%s  large %s | small %s | diff %s\n", t, m(res$size, paste0("large|",t,"|direct")), m(res$size, paste0("small|",t,"|direct")), m(res$size, paste0("diff|",t,"|direct"))))
cat("\n=== INDUSTRY ACME under variants\n")
for (t in tn) cat(sprintf("%s  main %s | no sector in model %s | without education industry %s\n", t, m(res$main, paste0("all|",t,"|industry")), m(res$nosector, paste0("all|",t,"|industry")), m(res$no_educ_industry, paste0("all|",t,"|industry"))))
cat("\n=== INDUSTRY ACME, countries with 2-digit occupations\n")
for (t in tn) cat(sprintf("%s  broad occ %s | 2-digit %s | broad, no teachers %s | 2-digit, no teachers %s\n", t, m(res$A_broad, paste0("all|",t,"|industry")), m(res$A_occ2, paste0("all|",t,"|industry")), m(res$A_broad_noteach, paste0("all|",t,"|industry")), m(res$A_occ2_noteach, paste0("all|",t,"|industry"))))
cat("\n=== OCCUPATION-AND-SECTOR ACME, countries with 2-digit occupations: broad vs 2-digit\n")
for (t in tn) cat(sprintf("%s  broad %s | 2-digit %s\n", t, m(res$A_broad, paste0("all|",t,"|job_sorting")), m(res$A_occ2, paste0("all|",t,"|job_sorting"))))
ind <- res$split
cat("\n=== EDUCATION-INDUSTRY term by country (contribution, %)\n")
for (t in c("OPEM","AGRE")) { x <- country_and_summary(ind, paste0(t, "|P|contrib")); c_ <- x[!x$country %in% c("Mean","Median"), ]; cat(t, ": negative in", sum(c_$estimate < 0), "of", nrow(c_), "; interval below zero in", sum(c_$hi < 0), "; ", paste(sprintf("%s %.2f", c_$country, 100*c_$estimate), collapse = ", "), "\n") }
x <- country_and_summary(ind, "premium|P"); c_ <- x[!x$country %in% c("Mean","Median"), ]; cat("Education industry wage differential by country (%):", paste(sprintf("%s %.0f", c_$country, 100*c_$estimate), collapse = ", "), "\n")
