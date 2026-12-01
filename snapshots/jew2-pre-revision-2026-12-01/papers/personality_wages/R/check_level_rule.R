# =============================================================================
# papers/personality_wages/R/check_level_rule.R
# Validation of the rule that classifies upper-secondary graduates as vocational when they
# name a field of study (B2_Q04a = 1-15), 1 December 2026. Compared with the official
# orientation of the programme (B2_Q01), in the countries that release it.
# Output: results_rq2check/level_validation.csv (one row per country; employees aged 25-54
# with upper secondary education, unweighted).
#   Rscript papers/personality_wages/R/check_level_rule.R
# =============================================================================
here::i_am("papers/personality_wages/R/check_level_rule.R")
root <- here::here()
cs <- c("CHL", "HRV", "CZE", "EST", "FRA", "IRL", "ITA", "LVA", "LTU", "NZL", "POL", "ESP", "BEL", "CAN", "GBR", "HUN", "KOR", "PRT", "SGP")
rawf <- function(cc) { f <- c(file.path(root, "01_data", sprintf("PRG%sP2.sav", cc)),
  file.path(root, "01_data", sprintf("prg%sp2_sav", tolower(cc)), sprintf("PRG%sP2.sav", cc))); f[file.exists(f)][1] }
out <- do.call(rbind, lapply(cs, function(cc) {
  d <- haven::read_sav(rawf(cc), col_select = c("B2_Q01", "B2_Q04a", "EDCAT6_TC1", "AGEG10LFS"))
  d <- d[d$AGEG10LFS %in% 2:4 & d$EDCAT6_TC1 %in% 2, ]
  q <- as.numeric(d$B2_Q01); f <- as.numeric(d$B2_Q04a)
  ori <- ifelse(q %in% c(5, 8, 10, 12), "voc", ifelse(q %in% c(6, 9, 11, 13), "gen", NA))
  rule <- f %in% 1:15; ok <- !is.na(ori)
  data.frame(country = cc, n_upper_secondary = nrow(d), orientation_released = any(ok),
             share_vocational_rule = mean(rule), share_vocational_official = if (any(ok)) mean(ori[ok] == "voc") else NA,
             agreement = if (any(ok)) mean(rule[ok] == (ori[ok] == "voc")) else NA)
}))
utils::write.csv(out, file.path(root, "papers", "personality_wages", "results_rq2check", "level_validation.csv"), row.names = FALSE)
print(out, digits = 3)
