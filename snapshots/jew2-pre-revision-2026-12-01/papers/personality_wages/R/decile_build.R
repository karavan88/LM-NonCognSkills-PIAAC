# Builds the decile-outcome data (24 countries) into 02_derived_decile/.
# Input: column-reduced public-use files (Korea's Big Five merged by SEQID).
here::i_am("papers/personality_wages/R/decile_build.R")
root <- here::here(); source(file.path(root, "R", "piaac_prepare.R"))
src <- Sys.getenv("PIAAC_DECILE_SRC", file.path(root, "02_derived", "decile_slim"))
out <- file.path(root, "02_derived_decile"); dir.create(out, showWarnings = FALSE)
files <- list.files(src, pattern = "^PRG[A-Z]{3}P2\\.sav$", full.names = TRUE)
# Not usable: no occupation codes (AUT, DEU), no Big Five scores (JPN, USA);
# Israel: earnings unit errors (see the article).
files <- files[!file_country(files) %in% c("AUT", "DEU", "JPN", "USA", "ISR")]
man <- do.call(rbind, lapply(files, function(f) {
  cc <- file_country(f)
  d <- prepare_revised(prepare_country(f, cc, outcome = "decile"))
  saveRDS(d, file.path(out, paste0(cc, ".rds")))
  cat(cc, nrow(d), attr(d, "ve_method"), attr(d, "n_reps"), "\n")
  data.frame(country = cc, name = unname(country_names[cc]), n = nrow(d),
             ve_method = attr(d, "ve_method"), n_reps = attr(d, "n_reps"),
             continuous = cc %in% c("CHL","CZE","ESP","EST","FRA","HRV","IRL","ITA","LTU","LVA","NZL","POL"),
             has_occupation2 = any(!is.na(d$occupation2)), has_tenure = any(is.finite(d$tenure_years)),
             has_long_scales = sum(is.finite(d$EXTR_B)) > 100)
}))
utils::write.csv(man, file.path(out, "countries.csv"), row.names = FALSE)
print(man)
