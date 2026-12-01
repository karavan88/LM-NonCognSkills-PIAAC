# =============================================================================
# papers/personality_wages/R/paper_functions.R
# Functions that belong to THIS paper only: plain-language reporting helpers
# and the paper-specific estimators (hypothesis contrasts, robustness variants).
# Shared estimators live in R/piaac_estimators.R.
# =============================================================================

# ---- labels ---------------------------------------------------------------------
trait_label <- c(EXTR = "Extraversion", CONS = "Conscientiousness",
                 OPEM = "Open-mindedness", EMOS = "Emotional stability",
                 AGRE = "Agreeableness")
task_label <- c(influence = "influencing", organisation = "self-organising",
                learning = "learning", pressure = "time pressure", cooperation = "cooperation")
part_label <- c(human_capital = "Schooling and skills", job_sorting = "Kind of job",
                tasks = "Tasks done", direct = "Remains within similar jobs")
number_words <- c("one", "two", "three", "four", "five", "six", "seven", "eight", "nine", "ten",
                  "eleven", "twelve", "thirteen", "fourteen", "fifteen", "sixteen", "seventeen",
                  "eighteen", "nineteen", "twenty")
as_words <- function(n) if (n >= 1 && n <= 20) number_words[n] else as.character(n)
list_names <- function(x) {
  x <- sort(unname(x))
  if (length(x) == 1) return(x)
  paste0(paste(x[-length(x)], collapse = ", "), " and ", x[length(x)])
}

# ---- number formatting --------------------------------------------------------------
pct  <- function(b) 100 * expm1(b)                  # log points -> percent
f1   <- function(x, d = 1) { x <- ifelse(abs(round(x, d)) == 0, 0, x); formatC(x, format = "f", digits = d) }
say_pct <- function(b) paste0(f1(abs(pct(b))), "% ", ifelse(b >= 0, "higher", "lower"))
ci_pct  <- function(est, se) paste0(f1(pct(est - 1.96 * se)), "% to ", f1(pct(est + 1.96 * se)), "%")
est_ci  <- function(est, se, scale = 100, d = 1)
  paste0(f1(scale * est, d), " (", f1(scale * (est - 1.96 * se), d), " to ",
         f1(scale * (est + 1.96 * se), d), ")")
clear <- function(est, se) abs(est / se) > 1.96

verdict <- function(est, se, expect = c("positive", "negative", "nonzero"), p = NULL) {
  expect <- match.arg(expect)
  is_clear <- if (is.null(p)) abs(est / se) > 1.96 else p < 0.05
  if (!is_clear && abs(est / se) > 1.96) return("Unclear once we allow for testing several hypotheses at once")
  if (!is_clear) return("Unclear: the data cannot tell")
  ok <- switch(expect, positive = est > 0, negative = est < 0, nonzero = TRUE)
  if (ok) "Supported" else "Contradicted"
}

split_term <- function(df, into) {
  parts <- do.call(rbind, strsplit(df$term, "|", fixed = TRUE))
  colnames(parts) <- into
  cbind(as.data.frame(parts, stringsAsFactors = FALSE), df[, setdiff(names(df), "term")])
}

# ---- paper-specific estimators -----------------------------------------------------------
cqr_contrast_estimator <- function(at = "q50") {
  # Hypothesis group 2: one number per channel hypothesis, from the sequential
  # decomposition at one conditional quantile (the median by default).
  ch <- cqr_channel_estimator(taus_use = taus[at])
  function(d, w) {
    x <- ch(d, w); g <- function(tr, k) x[[paste(at, tr, k, sep = "|")]]
    c(C1 = g("CONS", "human_capital") - max(g("CONS", "job_sorting"), g("CONS", "tasks")),
      C2 = g("OPEM", "human_capital"),
      C3 = g("EXTR", "job_sorting") + g("EXTR", "tasks") - g("EXTR", "human_capital"),
      C4 = abs(g("EMOS", "direct")) -
           abs(g("EMOS", "human_capital") + g("EMOS", "job_sorting") + g("EMOS", "tasks")),
      C5 = g("AGRE", "job_sorting"))
  }
}

cqr_k_estimator <- function(at = "q50") {
  # Revised channel hypotheses (group 3): K1 = within-job part exceeds every
  # channel part (EXTR, CONS, EMOS); K2 = schooling part for OPEM; K3 = within-job
  # part for AGRE (expected negative). From the sequential decomposition at `at`.
  ch <- cqr_channel_estimator(taus_use = taus[at])
  function(d, w) {
    x <- ch(d, w); g <- function(tr, k) x[[paste(at, tr, k, sep = "|")]]
    k1 <- function(tr) g(tr, "direct") - max(g(tr, "human_capital"), g(tr, "job_sorting"), g(tr, "tasks"))
    c(`K1-EXTR` = k1("EXTR"), `K1-CONS` = k1("CONS"), `K1-EMOS` = k1("EMOS"),
      K2 = g("OPEM", "human_capital"), K3 = g("AGRE", "direct"))
  }
}

contrast_estimator <- function() {
  # Hypothesis group 2: one number per channel hypothesis (all at the mean).
  ch <- channel_estimator(at = "mean")
  function(d, w) {
    x <- ch(d, w); g <- function(tr, k) x[[paste("mean", tr, k, sep = "|")]]
    c(C1 = g("CONS", "human_capital") - max(g("CONS", "job_sorting"), g("CONS", "tasks")),
      C2 = g("OPEM", "human_capital"),
      C3 = g("EXTR", "job_sorting") + g("EXTR", "tasks") - g("EXTR", "human_capital"),
      C4 = abs(g("EMOS", "direct")) -
           abs(g("EMOS", "human_capital") + g("EMOS", "job_sorting") + g("EMOS", "tasks")),
      C5 = g("AGRE", "job_sorting"))
  }
}

with_wage <- function(fun, wage = c("nobonus", "direct", "untrimmed")) {
  # Runs an estimator with a different wage definition:
  #   nobonus   log hourly earnings excluding bonuses
  #   direct    only respondents who reported earnings directly (no imputation)
  # `untrimmed` is not a column swap and is handled by rebuilding the data.
  wage <- match.arg(wage)
  function(d, w) {
    if (wage == "nobonus") d$log_wage <- d$log_wage_nobonus
    if (wage == "direct")  d <- d[which(d$wage_reported_directly), , drop = FALSE]
    fun(d, w)
  }
}

# ---- country-by-country presentation ------------------------------------------------------
quantile_label <- c(q25 = "25th", q50 = "50th", q75 = "75th")
quantile_palette <- c("25th" = "#b9c4c9", "50th" = "#58a7aa", "75th" = "#145a63")
part_palette <- c("Schooling and skills" = "#145a63", "Kind of job" = "#58a7aa",
                  "Tasks done" = "#c9a227", "Remains within similar jobs" = "#b9c4c9")

long_terms <- function(results, into) {
  # results: named list (countries) of with_uncertainty() frames -> long frame with
  # the term split into `into`, plus Country and Trait labels where they apply.
  df <- split_term(stack_countries(results), into)
  df$Country <- unname(country_names[df$country])
  if ("trait" %in% into) df$Trait <- factor(trait_label[df$trait], levels = trait_label)
  if ("where" %in% into && any(df$where %in% names(quantile_label)))
    df$Quantile <- factor(quantile_label[df$where], levels = quantile_label)
  df
}

holm_within <- function(df, by = "country") {
  # Holm adjustment across the rows that share `by` (one family per country).
  df$p <- 2 * stats::pnorm(-abs(df$estimate / df$se))
  df$p_adj <- stats::ave(df$p, df[[by]], FUN = function(p) stats::p.adjust(p, "holm"))
  df
}

mark <- function(est, se, expect, p_adj = NULL) {
  # S = supported, C = contradicted, blank = unclear (after adjustment when given)
  v <- mapply(function(e, s, x, p) verdict(e, s, x, if (is.null(p_adj)) NULL else p),
              est, se, expect, if (is.null(p_adj)) rep(NA, length(est)) else p_adj)
  c(Supported = "S", Contradicted = "C")[v] |> (\(m) ifelse(is.na(m), "", m))()
}

cell <- function(est, se, scale = 100, d = 1, mk = NULL)
  paste0(est_ci(est, se, scale, d), if (!is.null(mk)) ifelse(mk == "", "", paste0(" ", mk)) else "")

country_table <- function(df, cellcol = "cell", col = "Trait", levels = trait_label,
                          first = "Country", na = "not available") {
  ctry <- sort(unique(df$Country)); out <- data.frame(ctry, check.names = FALSE); names(out) <- first
  for (lv in levels) {
    sub <- df[df[[col]] == lv, ]; v <- sub[[cellcol]][match(ctry, sub$Country)]
    out[[lv]] <- ifelse(is.na(v), na, v)
  }
  out
}

count_line <- function(df, expect, col = "Trait", levels = trait_label, p_adj = TRUE) {
  # One row of "supported / contradicted (of n countries)" per column level.
  # `expect`: one value for all levels, or one per level (matched by name when the
  # names are the levels, otherwise by position).
  ex <- if (length(expect) == 1) setNames(rep(expect, length(levels)), levels) else expect
  if (is.null(names(ex)) || !all(levels %in% names(ex))) names(ex) <- levels
  vals <- sapply(levels, function(lv) {
    sub <- df[df[[col]] == lv, ]
    cv <- count_verdicts(sub$estimate, sub$se, ex[[lv]], if (p_adj) sub$p_adj else NULL)
    paste0(cv["supported"], " S / ", cv["contradicted"], " C of ", cv["n"])
  })
  setNames(data.frame("Countries: supported / contradicted", t(vals), check.names = FALSE), c("Country", levels))
}

count_words <- function(df, expect, p_adj = TRUE) {
  cv <- count_verdicts(df$estimate, df$se, expect, if (p_adj) df$p_adj else NULL)
  paste0(cv["supported"], " of ", cv["n"], " countries",
         if (cv["contradicted"] > 0) paste0(" (contradicted in ", cv["contradicted"], ")") else "")
}

forest_plot <- function(df, colour = NULL, xlab = NULL, scale = 100, ci = TRUE, facet = "Trait",
                        palette = quantile_palette, dodge = 0.7, ref = NULL, point_size = 1.8) {
  # df: Country, estimate, se, the facet column and optionally a colour column.
  # ref: optional data frame with the facet column and `ref` (a reference value).
  df$Country <- factor(df$Country, levels = rev(sort(unique(df$Country))))
  df$.x <- scale * df$estimate; df$.lo <- scale * (df$estimate - 1.96 * df$se); df$.hi <- scale * (df$estimate + 1.96 * df$se)
  p <- ggplot(df, aes(.x, Country)) + geom_vline(xintercept = 0, colour = "grey60")
  if (!is.null(ref)) p <- p + geom_vline(data = ref, aes(xintercept = scale * ref), linetype = "dashed", colour = "grey45")
  if (is.null(colour)) {
    if (ci) p <- p + geom_linerange(aes(xmin = .lo, xmax = .hi), colour = "#145a63")
    p <- p + geom_point(colour = "#145a63", size = point_size)
  } else {
    pd <- position_dodge(width = dodge)
    if (ci) p <- p + geom_linerange(aes(xmin = .lo, xmax = .hi, colour = .data[[colour]]), position = pd)
    p <- p + geom_point(aes(colour = .data[[colour]]), position = pd, size = point_size) +
      scale_colour_manual(values = palette, name = NULL)
  }
  p + facet_wrap(stats::as.formula(paste("~", facet)), nrow = 1, scales = "free_x") +
    labs(x = xlab, y = NULL) + theme(legend.position = "bottom", panel.spacing.x = unit(1, "lines"))
}

dumbbell_plot <- function(df, from = "M0", to = "M3", facet_rows = NULL, xlab = NULL, scale = 100,
                          labels = c("Total gap (M0)", "Within-job gap (M3)")) {
  # df: Country, Trait, model, estimate (and optionally a row facet column).
  a <- df[df$model == from, ]; b <- df[df$model == to, ]
  key <- c("Country", "Trait", facet_rows)
  m <- merge(a, b, by = key, suffixes = c(".from", ".to"))
  m$Country <- factor(m$Country, levels = rev(sort(unique(m$Country))))
  pts <- rbind(data.frame(m[key], x = scale * m$estimate.from, what = labels[1]),
               data.frame(m[key], x = scale * m$estimate.to, what = labels[2]))
  pts$what <- factor(pts$what, levels = labels)
  p <- ggplot(m, aes(y = Country)) + geom_vline(xintercept = 0, colour = "grey60") +
    geom_segment(aes(x = scale * estimate.from, xend = scale * estimate.to, yend = Country), colour = "grey55") +
    geom_point(data = pts, aes(x = x, y = Country, shape = what, colour = what), size = 2) +
    scale_shape_manual(values = c(1, 16), name = NULL) +
    scale_colour_manual(values = c("#58a7aa", "#145a63"), name = NULL) +
    labs(x = xlab, y = NULL) + theme(legend.position = "bottom")
  f <- if (is.null(facet_rows)) facet_wrap(~Trait, nrow = 1, scales = "free_x")
       else facet_grid(stats::as.formula(paste(facet_rows, "~ Trait")), scales = "free_x")
  p + f
}

channel_bars <- function(df, facet_rows = NULL, xlab = "Parts of the wage gap per step (% points)", scale = 100) {
  # df: Country, Trait, part (human_capital, job_sorting, tasks, direct, total), estimate
  parts <- df[df$part != "total", ]; tot <- df[df$part == "total", ]
  parts$Part <- factor(part_label[parts$part], levels = part_label)
  lev <- rev(sort(unique(df$Country))); parts$Country <- factor(parts$Country, levels = lev); tot$Country <- factor(tot$Country, levels = lev)
  p <- ggplot(parts, aes(x = scale * estimate, y = Country, fill = Part)) +
    geom_col(width = 0.7) + geom_vline(xintercept = 0, colour = "grey30") +
    geom_point(data = tot, aes(x = scale * estimate, y = Country), inherit.aes = FALSE, size = 1.6) +
    scale_fill_manual(values = part_palette, name = NULL) +
    labs(x = xlab, y = NULL) + theme(legend.position = "bottom")
  f <- if (is.null(facet_rows)) facet_wrap(~Trait, nrow = 1, scales = "free_x")
       else facet_grid(stats::as.formula(paste(facet_rows, "~ Trait")), scales = "free_x")
  p + f
}

stars <- function(est, se) { p <- 2 * stats::pnorm(-abs(est / se)); ifelse(p < 0.01, "**", ifelse(p < 0.05, "*", "")) }

sign_line <- function(df, expect, col = "Trait", levels = trait_label, label = "Countries with the expected sign (any size)") {
  # One row counting countries whose point estimate has the expected sign.
  ex <- if (length(expect) == 1) setNames(rep(expect, length(levels)), levels) else expect
  if (is.null(names(ex)) || !all(levels %in% names(ex))) names(ex) <- levels
  vals <- sapply(levels, function(lv) {
    sub <- df[df[[col]] == lv, ]
    ok <- if (ex[[lv]] == "positive") sub$estimate > 0 else if (ex[[lv]] == "negative") sub$estimate < 0 else rep(TRUE, nrow(sub))
    paste0(sum(ok), " of ", nrow(sub))
  })
  setNames(data.frame(label, t(vals), check.names = FALSE), c("Country", levels))
}
