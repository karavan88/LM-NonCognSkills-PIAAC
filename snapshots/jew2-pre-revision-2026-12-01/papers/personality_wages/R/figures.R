# =============================================================================
# papers/personality_wages/R/figures.R
# Publication figures for the journal article. Source after
# country_summaries.R. Every function takes cached results and returns a
# ggplot (or patchwork) object; save_figure() writes PDF (vector) and PNG.
#
# Design rules: one ink color for country estimates; blue diamond = mean,
# orange diamond = median; decomposition parts in a validated five-color
# order (cool colors = skill channels, warm = occupational channels, violet = remainder);
# thin marks; recessive grid; the twelve countries in the same alphabetical
# order in every panel. Palettes checked with the dataviz validator
# (adjacent-pair color-vision-deficiency separation and normal-vision floor).
# =============================================================================

library(ggplot2)
library(patchwork)

pal <- list(
  ink = "#1f1e1c", ink2 = "#52514e", muted = "#8a8984", grid = "#e7e6e2",
  zero = "#9c9b96", mean = "#2a78d6", median = "#eb6834",
  parts = c("Education" = "#2a78d6", "Cognitive skills" = "#1baf7a",
            "Experience and tenure" = "#7cc4e8", "Occupation and sector" = "#eda100",
            "Industry" = "#b5651d", "Tasks" = "#e87ba4",
            "Remainder" = "#4a3aa7"),
  gender = c(Men = "#4a3aa7", Women = "#1baf7a"),
  div_lo = "#d03b3b", div_mid = "#f0efec", div_hi = "#2a78d6")

trait_label <- c(EXTR = "Extraversion", CONS = "Conscientiousness",
                 OPEM = "Open-mindedness", EMOS = "Emotional stability",
                 AGRE = "Agreeableness")
task_label <- c(influence = "Influencing", organisation = "Organizing",
                learning = "Learning", pressure = "Time pressure",
                cooperation = "Cooperation")
matched_task_label <- c(EXTR = "Influencing", CONS = "Organizing", OPEM = "Learning",
                        EMOS = "Time pressure", AGRE = "Cooperation")
part_label <- c(education = "Education", cognitive = "Cognitive skills",
                experience = "Experience and tenure", job_sorting = "Occupation and sector",
                industry = "Industry", tasks = "Tasks", direct = "Remainder")
country_label <- c(CHL = "Chile", HRV = "Croatia", CZE = "Czechia", EST = "Estonia",
                   FRA = "France", IRL = "Ireland", ITA = "Italy", LVA = "Latvia",
                   LTU = "Lithuania", NZL = "New Zealand", POL = "Poland", ESP = "Spain",
                   BEL = "Belgium (Fl.)", CAN = "Canada", GBR = "England (UK)", HUN = "Hungary",
                   KOR = "Korea", PRT = "Portugal", SGP = "Singapore")
summary_rows <- c("Mean", "Median")   # a manuscript may set summary_rows <- "Mean" after sourcing
# Legend pieces for the summary rows in use.
sum_cols <- function() c(Mean = pal$mean, Median = pal$median)[summary_rows]
sum_labs <- function(suffix = " (95% CI)") paste0(summary_rows, suffix)
n_sum <- function() length(summary_rows)
lp <- "log points"

theme_paper <- function(base = 9) {
  theme_minimal(base_size = base, base_family = "sans") %+replace% theme(
    text = element_text(colour = pal$ink),
    axis.text = element_text(colour = pal$ink2, size = base - 1),
    axis.title = element_text(colour = pal$ink2, size = base - 0.5),
    panel.grid.major.y = element_blank(), panel.grid.minor = element_blank(),
    panel.grid.major.x = element_line(colour = pal$grid, linewidth = 0.3),
    strip.text = element_text(face = "bold", size = base - 1.4, hjust = 0.5, colour = pal$ink,
                              margin = margin(t = 3, b = 3)),
    strip.clip = "off",
    legend.position = "bottom", legend.title = element_blank(),
    legend.text = element_text(size = base - 1, colour = pal$ink2),
    legend.key.size = unit(9, "pt"),
    plot.title.position = "plot",
    plot.title = element_text(face = "bold", size = base, hjust = 0, margin = margin(b = 4)),
    panel.border = element_rect(colour = "#bdbcb6", fill = NA, linewidth = 0.4),
    panel.background = element_rect(fill = "#fbfbfa", colour = NA),
    strip.background = element_rect(fill = "#ecebe7", colour = "#bdbcb6", linewidth = 0.4),
    panel.spacing.x = unit(10, "pt"), panel.spacing.y = unit(8, "pt"),
    plot.margin = margin(6, 8, 4, 4))
}

# Axis labels with a true minus sign (U+2212) and no trailing zeros.
minus_lab <- function(x) sub("^-", "\u2212", format(x, trim = TRUE, drop0trailing = TRUE))
# Cell labels: one decimal, true minus, and no "-0.0".
num1 <- function(x) { s <- formatC(round(x, 1), format = "f", digits = 1)
  s[s == "-0.0"] <- "0.0"; sub("^-", "\u2212", s) }

save_figure <- function(p, name, dir, width = 6.5, height = 4) {
  dir.create(dir, showWarnings = FALSE, recursive = TRUE)
  ggsave(file.path(dir, paste0(name, ".pdf")), p, width = width, height = height,
         device = grDevices::cairo_pdf)
  ggsave(file.path(dir, paste0(name, ".png")), p, width = width, height = height,
         dpi = 300, device = ragg::agg_png, bg = "white")
  invisible(file.path(dir, paste0(name, ".png")))
}

split3 <- function(term, i) sapply(strsplit(term, "|", fixed = TRUE), `[`, i)

# Rows: the countries present, alphabetically (top to bottom), a gap, then Mean, Median.
row_levels <- function(countries) {
  present <- unname(country_label[intersect(names(country_label), countries)])
  rev(c(sort(present), " ", summary_rows))
}
as_rows <- function(country) {
  lab <- ifelse(country %in% names(country_label), country_label[country], country)
  factor(lab, levels = row_levels(unique(country)))
}
# Significance class of a country estimate: p < .05, p < .10, or neither.
sig_class <- function(est, se) {
  z <- abs(est / se)
  ifelse(z >= stats::qnorm(0.975), "p05", ifelse(z >= stats::qnorm(0.95), "p10", "ns"))
}

prep_forest <- function(tab, scale = 100) {
  tab <- tab[!(tab$country %in% c("Mean", "Median")) | tab$country %in% summary_rows, ]   # unused summary rows out
  tab$row <- as_rows(tab$country)
  tab$kind <- ifelse(tab$country %in% summary_rows, tab$country, "Country")
  tab$clear <- ifelse(tab$kind == "Country", sig_class(tab$estimate, tab$se), NA)
  tab[c("estimate", "lo", "hi")] <- scale * tab[c("estimate", "lo", "hi")]
  tab
}

forest_layers <- function(xlab, point_size = 1.5) {
  list(
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35),
    geom_linerange(aes(xmin = lo, xmax = hi, colour = kind, linewidth = kind)),
    scale_linewidth_manual(values = c(Country = 0.45, Mean = 0.9, Median = 0.9), guide = "none"),
    geom_point(data = function(d) d[d$kind == "Country", ],
               aes(fill = clear), shape = 21, size = point_size, colour = pal$ink, stroke = 0.4),
    geom_point(data = function(d) d[d$kind != "Country", ],
               aes(fill = kind), shape = 23, size = point_size + 0.8, stroke = 0),
    scale_colour_manual(values = c(Country = pal$ink2, sum_cols()), guide = "none"),
    scale_fill_manual(values = c(p05 = pal$ink, p10 = "#a8a7a2", ns = "white", sum_cols()),
                      breaks = c("p05", "p10", "ns", summary_rows),
                      labels = c("Country, p < .05", "Country, p < .10", "Country, n.s.", sum_labs()),
                      drop = FALSE),
    scale_y_discrete(drop = FALSE),
    scale_x_continuous(labels = minus_lab),
    labs(x = xlab, y = NULL),
    guides(fill = guide_legend(nrow = 1, override.aes = list(
      shape = c(21, 21, 21, rep(23, n_sum())), size = c(2.2, 2.2, 2.2, rep(2.6, n_sum())),
      stroke = c(0.4, 0.4, 0.4, rep(0, n_sum())), colour = c(pal$ink, pal$ink, pal$ink, rep(NA, n_sum()))))))
}

# Country circles (jittered) plus mean and median diamonds with intervals, by row.
dots_summary <- function(tab, y, xlab, facet = NULL, scales = "fixed", jitter = 0.12) {
  tab$y <- tab[[y]]
  ctry <- tab[!tab$country %in% c("Mean", "Median"), ]
  summ <- tab[tab$country %in% summary_rows, ]
  p <- ggplot(ctry, aes(100 * estimate, y)) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_point(shape = 21, size = 1.5, fill = "white", colour = pal$ink2, stroke = 0.4,
               position = position_jitter(height = jitter, width = 0, seed = 3)) +
    geom_linerange(data = summ, aes(xmin = 100 * lo, xmax = 100 * hi, colour = country),
                   position = position_dodge2(width = 0.55), linewidth = 0.7) +
    geom_point(data = summ, aes(fill = country), shape = 23, size = 2.4,
               stroke = 0, position = position_dodge2(width = 0.55)) +
    scale_colour_manual(values = sum_cols(), guide = "none") +
    scale_fill_manual(values = sum_cols(), labels = sum_labs(" of countries (95% CI)")) +
    scale_x_continuous(labels = minus_lab) +
    labs(x = xlab, y = NULL) + theme_paper()
  if (!is.null(facet)) p <- p + facet_wrap(stats::as.formula(paste("~", facet)), nrow = 1, scales = scales)
  p
}

# ---- Returns by country --------------------------------------------------------------
fig_returns_by_country <- function(seq_res, spec = "M0",
                                   xlab = "Return per SD of the skill (log points)", title = NULL) {
  tab <- country_and_summary(seq_res, paste0(names(trait_label), "|", spec))
  tab$trait <- factor(trait_label[sub("\\|.*", "", tab$term)], levels = trait_label)
  tab <- prep_forest(tab)
  p <- ggplot(tab, aes(estimate, row)) + forest_layers(xlab) +
    facet_wrap(~trait, nrow = 1) + theme_paper()
  if (!is.null(title)) p <- p + labs(title = title)
  p
}

# ---- Generic: one country forest per trait, for any term pattern ----------------------
# terms: named vector trait -> term. scale multiplies estimates (100 = log points).
fig_forest_traits <- function(res, terms, xlab, scale = 100, free_x = FALSE, title = NULL) {
  tab <- country_and_summary(res, unname(terms))
  tab$trait <- factor(trait_label[names(terms)[match(tab$term, terms)]], levels = trait_label)
  tab <- prep_forest(tab, scale)
  p <- ggplot(tab, aes(estimate, row)) + forest_layers(xlab) +
    facet_wrap(~trait, nrow = 1, scales = if (free_x) "free_x" else "fixed") + theme_paper()
  if (free_x) p <- p + scale_x_continuous(labels = minus_lab, breaks = scales::breaks_pretty(n = 3))
  if (!is.null(title)) p <- p + labs(title = title)
  p
}
trait_terms <- function(fmt) setNames(sprintf(fmt, names(trait_label)), names(trait_label))
stack_panels <- function(..., heights = NULL) {
  patchwork::wrap_plots(list(...), ncol = 1, heights = heights) +
    patchwork::plot_layout(guides = "collect") & theme(legend.position = "bottom")
}

# ---- Returns as blocks are added, mean and median -------------------------------------
# Steps run from top (gross) to bottom (all four blocks), as in a regression table.
spec_label <- c(M0 = "Gross return", M1 = "+ Education", M2 = "+ Cognitive skills",
                M3 = "+ Occupation\nand employer", M4 = "+ Tasks")
fig_sequence <- function(seq_res, unit = "log points", title = NULL) {
  tab <- country_and_summary(seq_res, as.vector(outer(names(trait_label), paste0("|M", 0:4), paste0)))
  tab <- tab[tab$country %in% summary_rows, ]
  tab$trait <- factor(trait_label[sub("\\|.*", "", tab$term)], levels = trait_label)
  tab$step <- match(sub(".*\\|", "", tab$term), names(spec_label))
  tab$y <- 6 - tab$step + if (n_sum() > 1) ifelse(tab$country == "Mean", 0.14, -0.14) else 0
  labs_ <- sum_labs(" of countries (95% CI)")
  ggplot(tab, aes(100 * estimate, y, colour = country, fill = country)) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_path(aes(group = country), linewidth = 0.45, alpha = 0.55) +
    geom_linerange(aes(xmin = 100 * lo, xmax = 100 * hi), linewidth = 0.6) +
    geom_point(shape = 23, size = 2.1, stroke = 0) +
    scale_colour_manual(values = sum_cols(), labels = labs_) +
    scale_fill_manual(values = sum_cols(), labels = labs_) +
    scale_y_continuous(breaks = 5:1, labels = unname(spec_label), expand = expansion(add = 0.45)) +
    scale_x_continuous(labels = minus_lab, breaks = scales::breaks_pretty(n = 4)) +
    facet_wrap(~trait, nrow = 1) +
    labs(x = paste0("Return per SD of the skill (", unit, ")"), y = NULL, title = title) +
    theme_paper() + theme(strip.text = element_text(size = 7.6, face = "bold"),
                          axis.text.y = element_text(lineheight = 0.9))
}

# ---- Decomposition by country ------------------------------------------------------------
fig_channels_by_country <- function(ch, unit = "log points", keep = NULL, mean_label = "Mean", title = NULL, xlab = NULL) {
  terms <- as.vector(outer(paste0("mean|", names(trait_label), "|"), c(names(part_label), "total"), paste0))
  tab <- country_and_summary(ch, terms)
  tab <- tab[tab$country != "Median", ]          # medians do not add up; see the table
  if (!is.null(keep)) tab <- tab[tab$country %in% c(keep, "Mean"), ]
  tab$trait <- factor(trait_label[split3(tab$term, 2)], levels = trait_label)
  tab$part <- split3(tab$term, 3)
  present <- sort(unname(country_label[intersect(names(country_label), tab$country)]))
  tab$row <- factor(ifelse(tab$country == "Mean", mean_label, country_label[tab$country]),
                    levels = rev(c(present, " ", mean_label)))
  bars <- tab[tab$part != "total", ]
  bars$Part <- factor(part_label[bars$part], levels = part_label)
  tot <- tab[tab$part == "total", ]
  ggplot(bars, aes(100 * estimate, row)) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_col(aes(fill = Part), width = 0.72, colour = "white", linewidth = 0.25) +
    geom_point(data = tot, shape = 21, size = 1.7, fill = "white", colour = pal$ink, stroke = 0.6) +
    scale_fill_manual(values = pal$parts) +
    scale_y_discrete(drop = FALSE) +
    scale_x_continuous(labels = minus_lab, breaks = scales::breaks_pretty(n = 4)) +
    facet_wrap(~trait, nrow = 1, scales = "free_x") +
    labs(x = if (is.null(xlab)) paste0("Contribution to the gross return per SD (", unit, "); circle = gross return") else xlab,
         y = NULL, title = title) +
    theme_paper() + guides(fill = guide_legend(nrow = 2, byrow = TRUE))
}

# ---- Robustness values ------------------------------------------------------------------
fig_robustness_values <- function(rv) {
  bench <- country_and_summary(rv, c("bench_wage", paste0("bench_trait|", names(trait_label))))
  bm <- bench[bench$country == "Mean", ]
  b_max <- 100 * max(bm$estimate[bm$term == "bench_wage"], bm$estimate[grepl("bench_trait", bm$term)])
  terms <- setNames(paste0("rv|", names(trait_label)), names(trait_label))
  tab <- country_and_summary(rv, unname(terms))
  tab$trait <- factor(trait_label[names(terms)[match(tab$term, terms)]], levels = trait_label)
  tab <- prep_forest(tab); tab$clear[tab$kind == "Country"] <- "ns"   # a robustness value is not a test
  ggplot(tab, aes(estimate, row)) +
    annotate("rect", xmin = 0, xmax = b_max, ymin = -Inf, ymax = Inf, fill = "#e4e3de") +
    forest_layers("Robustness value (% of residual variance in both log wages and the skill)") +
    scale_fill_manual(values = c(ns = "white", sum_cols()), breaks = c("ns", summary_rows),
                      labels = c("Country (95% CI)", sum_labs())) +
    guides(fill = guide_legend(nrow = 1, override.aes = list(
      shape = c(21, rep(23, n_sum())), size = c(2.2, rep(2.6, n_sum())),
      stroke = c(0.4, rep(0, n_sum())), colour = c(pal$ink, rep(NA, n_sum()))))) +
    scale_x_continuous(limits = c(0, NA), oob = scales::oob_squish, expand = expansion(mult = c(0, 0.05)),
                       labels = minus_lab, breaks = scales::breaks_pretty(n = 3)) +
    facet_wrap(~trait, nrow = 1) + theme_paper()
}

# ---- Complementarity with cognitive skills and education ------------------------------------
fig_skills_complementarity <- function(sc, scale = 100, unit = "log points") {
  stack_panels(
    fig_forest_traits(sc, trait_terms("%s|x_literacy"), NULL, scale, free_x = TRUE,
                      title = "a. Non-cognitive skill \u00d7 literacy (per SD of literacy)"),
    fig_forest_traits(sc, trait_terms("%s|x_tertiary"),
                      paste0("Change in the return per SD of the skill (", unit, ")"), scale, free_x = TRUE,
                      title = "b. Non-cognitive skill \u00d7 tertiary education"))
}

# ---- Complementarity with job demands ---------------------------------------------------------
fig_interaction_heatmap <- function(res, title, lim = NULL, unit = "log points") {
  terms <- as.vector(outer(names(trait_label), names(task_label), paste, sep = ":"))
  tab <- country_and_summary(res, terms)
  tab <- tab[tab$country == "Mean", ]
  tab$trait <- factor(trait_label[sub(":.*", "", tab$term)], levels = rev(trait_label))
  tab$task <- factor(task_label[sub(".*:", "", tab$term)], levels = task_label)
  tab$matched <- match(sub(":.*", "", tab$term), names(trait_label)) ==
                 match(sub(".*:", "", tab$term), names(task_label))
  if (is.null(lim)) lim <- max(abs(100 * tab$estimate)) * 1.05
  ggplot(tab, aes(task, trait)) +
    geom_tile(aes(fill = 100 * estimate), colour = "white", linewidth = 1) +
    geom_tile(data = tab[tab$matched, ], fill = NA, colour = pal$ink, linewidth = 0.6,
              width = 0.94, height = 0.94) +
    geom_text(aes(label = paste0(num1(100 * estimate), ifelse(lo > 0 | hi < 0, "*", ""))),
              size = 2.6, colour = pal$ink) +
    scale_fill_gradient2(low = pal$div_lo, mid = pal$div_mid, high = pal$div_hi,
                         midpoint = 0, limits = c(-lim, lim), labels = minus_lab,
                         name = paste0("Change in the return\nper SD of demand\n(", unit, ")")) +
    scale_x_discrete(position = "top") +
    labs(x = NULL, y = NULL, title = title) +
    theme_paper() + theme(panel.grid = element_blank(), legend.position = "right",
                          legend.title = element_text(size = 7, colour = pal$ink2),
                          legend.key.height = unit(16, "pt"),
                          axis.text.x.top = element_text(margin = margin(b = 2)))
}

fig_premium_by_country <- function(mp, pc, unit = "log points", title = NULL, ncountries = NULL) {
  lab <- c(A = "Match premium:\njob-cell demand,\n2-digit occupation",
           C = "Match premium:\njob-cell demand,\nbroad job cell",
           B = "Match premium:\nown report",
           PCc = "Numeracy × use:\njob-cell demand",
           PCo = "Numeracy × use:\nown report")
  tabs <- lapply(names(mp), function(s) {
    t <- country_and_summary(mp[[s]], "match_premium"); t$spec <- lab[[s]]; t })
  t1 <- country_and_summary(pc, "cell_full"); t1$spec <- lab[["PCc"]]
  t2 <- country_and_summary(pc, "own_full");  t2$spec <- lab[["PCo"]]
  tab <- prep_forest(do.call(rbind, c(tabs, list(t1, t2))))
  tab$spec <- factor(tab$spec, levels = lab)
  ggplot(tab, aes(estimate, row)) +
    forest_layers(paste0("Interaction (", unit, " per SD of skill per SD of demand)")) +
    facet_wrap(~spec, nrow = 1) + labs(title = title) + theme_paper() +
    theme(strip.text = element_text(size = 7, face = "bold", lineheight = 0.9))
}

# ---- Allocation -------------------------------------------------------------------------------
fig_allocation <- function(alloc_own, alloc_cell) {
  m <- setNames(paste0(names(trait_label), "|alloc"), names(trait_label))
  stack_panels(
    fig_forest_traits(alloc_own, m, NULL, 100, free_x = TRUE,
                      title = "a. Own report of the matched task (0\u20131 index \u00d7 100)"),
    fig_forest_traits(alloc_cell, m, "Difference in the matched task per SD of the skill", 100, free_x = TRUE,
                      title = "b. Job-cell demand for the matched task (SD \u00d7 100)")) &
    theme(strip.text = element_text(size = 7.4, face = "bold"))
}

# ---- Gender ------------------------------------------------------------------------------------
fig_gender_channels <- function(g, xlab = "Log points per SD of the skill (mean of twelve countries)", title = NULL) {
  parts <- c(total = "Gross return", education = "Education", cognitive = "Cognitive skills",
             job_sorting = "Occupation\nand employer", tasks = "Tasks", direct = "Remainder")
  terms <- as.vector(outer(c("Men|mean|", "Women|mean|", "Diff|mean|"),
                           as.vector(outer(paste0(names(trait_label), "|"), names(parts), paste0)), paste0))
  tab <- country_and_summary(g, terms)
  tab <- tab[tab$country == "Mean", ]
  tab$group <- split3(tab$term, 1)
  tab$trait <- factor(trait_label[split3(tab$term, 3)], levels = trait_label)
  tab$part <- factor(parts[split3(tab$term, 4)], levels = rev(parts))
  pts <- tab[tab$group != "Diff", ]
  dif <- tab[tab$group == "Diff" & sig_class(tab$estimate, tab$se) != "ns", ]
  dif$mark <- ifelse(sig_class(dif$estimate, dif$se) == "p05", "*", "\u2020")
  if (nrow(dif)) dif$x <- sapply(seq_len(nrow(dif)), function(i)
    max(100 * pts$hi[pts$trait == dif$trait[i] & pts$part == dif$part[i]]) + 0.06 * diff(range(100 * c(pts$lo, pts$hi)))/2)
  ggplot(pts, aes(100 * estimate, part, colour = group)) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_linerange(aes(xmin = 100 * lo, xmax = 100 * hi), position = position_dodge(0.6), linewidth = 0.55) +
    geom_point(aes(fill = group), shape = 21, colour = "white", size = 1.9, stroke = 0.3,
               position = position_dodge(0.6)) +
    geom_text(data = dif, aes(x = x, y = part, label = mark), colour = pal$ink,
              size = 3.4, vjust = 0.75, inherit.aes = FALSE) +
    scale_colour_manual(values = pal$gender, guide = "none") +
    scale_fill_manual(values = pal$gender, labels = c("Men (95% CI)", "Women (95% CI)")) +
    scale_x_continuous(labels = minus_lab, breaks = scales::breaks_pretty(n = 4)) +
    facet_wrap(~trait, nrow = 1) +
    labs(x = xlab, y = NULL, title = title) +
    theme_paper() + theme(strip.text = element_text(size = 7.6, face = "bold"),
                          axis.text.y = element_text(lineheight = 0.9))
}

# ---- Robustness of the returns net of education and cognitive skills -------------------------
fig_robustness_checks <- function(checks, unit = "log points") {
  rows <- do.call(rbind, lapply(names(checks), function(lab) {
    t <- country_and_summary(checks[[lab]], paste0("mean|", names(trait_label)))
    t <- t[t$country == "Mean", ]; t$check <- lab; t }))
  rows$trait <- factor(trait_label[sub(".*\\|", "", rows$term)], levels = trait_label)
  rows$check <- factor(rows$check, levels = rev(names(checks)))
  rows$main <- rows$check == names(checks)[1]
  ggplot(rows, aes(100 * estimate, check)) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_vline(data = rows[rows$main, ], aes(xintercept = 100 * estimate),
               colour = pal$mean, linewidth = 0.35, linetype = "22") +
    geom_linerange(aes(xmin = 100 * lo, xmax = 100 * hi), colour = pal$ink2, linewidth = 0.45) +
    geom_point(aes(fill = main), shape = 21, size = 1.8, colour = pal$ink, stroke = 0.4) +
    scale_fill_manual(values = c(`TRUE` = pal$mean, `FALSE` = "white"), guide = "none") +
    facet_wrap(~trait, nrow = 1, scales = "free_x") +
    scale_x_continuous(breaks = scales::breaks_pretty(n = 3), labels = minus_lab) +
    labs(x = paste0("Return per SD net of education and cognitive skills (mean of countries, ", unit, ")"),
         y = NULL) + theme_paper() + theme(strip.text = element_text(size = 7.3, face = "bold"))
}

# ---- Causal mediation sensitivity of the channels (Imai, Keele and Yamamoto 2010) ---------
# rho* of the cumulative channel through blocks 1..k, by country (panel a), and the share of
# that channel surviving a hidden factor that induces an error correlation rho (panel b).
channel_label <- c(blocks_1to1 = "Education", blocks_1to2 = "+ Cognitive\nskills",
                   blocks_1to3 = "+ Experience\nand tenure", blocks_1to4 = "+ Occupation\nand sector",
                   blocks_1to5 = "+ Industry", blocks_1to6 = "+ Tasks")
fig_channel_sensitivity <- function(rho, rho_grid = seq(0, 0.4, by = 0.01), sens = NULL) {
  # rho: rho* by country. sens (optional): named list (countries) of medsens() grids with columns
  # blocks, rho, acme; panel b then shows the ACME under each rho as a share of the ACME at rho = 0.
  # Without sens, panel b uses the closed form for linear models. rho* without standard errors
  # (medsens) is drawn without intervals.
  terms <- paste0("rho_star|", names(channel_label))
  tab <- country_and_summary(rho, terms)
  has_ci <- any(is.finite(tab$se))
  med <- !is.null(sens)
  tab$channel <- factor(channel_label[sub("rho_star\\|", "", tab$term)], levels = channel_label)
  tab <- prep_forest(tab, scale = 1); tab$clear[tab$kind == "Country"] <- "ns"   # rho* is not a test
  pa <- ggplot(tab, aes(estimate, row)) +
    geom_vline(xintercept = c(0.1, 0.2, 0.3), colour = "#bdbcb6", linewidth = 0.3, linetype = "22") +
    forest_layers(if (med) "rho*: error correlation at which the indirect effect through these blocks is zero"
                  else "rho*: error correlation at which the channel through these blocks vanishes") +
    scale_fill_manual(values = c(ns = "white", sum_cols()), breaks = c("ns", summary_rows),
                      labels = if (has_ci) c("Country (95% CI)", sum_labs()) else c("Country", sum_labs(" of countries"))) +
    guides(fill = guide_legend(nrow = 1, override.aes = list(
      shape = c(21, rep(23, n_sum())), size = c(2.2, rep(2.6, n_sum())),
      stroke = c(0.4, rep(0, n_sum())), colour = c(pal$ink, rep(NA, n_sum()))))) +
    scale_x_continuous(limits = c(0, 1), breaks = c(0, 0.5, 1), labels = minus_lab,
                       expand = expansion(mult = c(0, 0.02))) +
    facet_wrap(~channel, nrow = 1) + theme_paper() + theme(strip.text = element_text(size = 6.6, face = "bold", lineheight = 0.9)) +
    labs(title = if (med) "a. How strong a hidden factor would erase the indirect effect"
                 else "a. How strong a hidden factor would erase the channel")
  ctry <- tab[tab$kind == "Country", ]
  grid <- if (med) do.call(rbind, lapply(seq_along(channel_label), function(k) {
    sh <- sapply(sens, function(g) { g <- g[g$blocks == k, ]
      stats::approx(g$rho, g$acme / g$acme[which.min(abs(g$rho))], xout = rho_grid)$y })
    data.frame(channel = factor(channel_label[[k]], levels = channel_label), rho = rho_grid,
               mean = rowMeans(sh), lo = apply(sh, 1, min), hi = apply(sh, 1, max))
  })) else do.call(rbind, lapply(split(ctry, ctry$channel), function(d) {
    sh <- sapply(d$estimate, function(r) channel_shrink(r, rho_grid))
    data.frame(channel = d$channel[1], rho = rho_grid, mean = rowMeans(sh),
               lo = apply(sh, 1, min), hi = apply(sh, 1, max))
  }))
  cols <- setNames(unname(pal$parts[seq_along(channel_label)]), levels(tab$channel))
  leg <- gsub("\n", " ", channel_label)
  pb <- ggplot(grid, aes(rho, 100 * mean, colour = channel, fill = channel)) +
    geom_hline(yintercept = 100, colour = pal$zero, linewidth = 0.35) +
    geom_vline(xintercept = c(0.1, 0.2, 0.3), colour = "#bdbcb6", linewidth = 0.3, linetype = "22") +
    geom_ribbon(aes(ymin = 100 * lo, ymax = 100 * hi), alpha = 0.12, colour = NA) +
    geom_line(linewidth = 0.7) +
    scale_colour_manual(values = cols, labels = unname(leg)) +
    scale_fill_manual(values = cols, labels = unname(leg)) +
    scale_x_continuous(breaks = seq(0, 0.4, 0.1), labels = minus_lab, expand = expansion(mult = c(0, 0.02))) +
    coord_cartesian(ylim = c(0, 100)) +
    labs(x = "Correlation induced by hidden factors (rho)",
         y = if (med) "Share of the indirect effect that remains (%)" else "Share of the channel that survives (%)",
         title = if (med) "b. How much of the indirect effect remains under a hidden factor"
                 else "b. How much of the channel survives a hidden factor") +
    theme_paper() + theme(panel.grid.major.y = element_line(colour = pal$grid, linewidth = 0.3),
                          plot.title.position = "panel", legend.position = c(0.98, 0.96),
                          legend.justification = c(1, 1), legend.direction = "horizontal",
                          legend.background = element_rect(fill = "#fbfbfa", colour = NA)) +
    guides(colour = guide_legend(nrow = 2, byrow = TRUE), fill = "none")
  patchwork::wrap_plots(list(pa, pb), ncol = 1, heights = c(1.15, 1)) +
    patchwork::plot_layout(guides = "collect") &
    theme(legend.position = "bottom", legend.box = "vertical", legend.spacing.y = unit(0, "pt"))
}

# ---- Where each premium is produced: components grouped by decision stage ------------------
# The management reading of the decomposition: education + cognitive skills are set before
# entry, occupation/employer + tasks by allocation, the remainder within the job.
stage_label <- c(pre = "Before entry: certification and hiring screens (education + cognitive skills)",
                 alloc = "Allocation: occupation, employer and tasks",
                 within = "Within the job: appraisal, pay setting, negotiation (remainder)")
fig_premium_stages <- function(ch) {
  rows <- do.call(rbind, lapply(names(ch), function(cc) {
    d <- ch[[cc]]
    est <- function(tr, p) d$estimate[d$term == paste0("mean|", tr, "|", p)]
    do.call(rbind, lapply(names(trait_label), function(tr) data.frame(
      country = cc, trait = trait_label[[tr]], stage = names(stage_label),
      estimate = 100 * c(est(tr, "education") + est(tr, "cognitive"),
                         est(tr, "job_sorting") + est(tr, "tasks"), est(tr, "direct")),
      total = 100 * est(tr, "total"))))
  }))
  key <- paste(rows$trait, rows$stage)
  agg <- data.frame(trait = sapply(split(rows$trait, key), `[`, 1),
                    stage = sapply(split(rows$stage, key), `[`, 1),
                    estimate = tapply(rows$estimate, key, mean),
                    lo = tapply(rows$estimate, key, min), hi = tapply(rows$estimate, key, max),
                    total = tapply(rows$total, key, mean))
  agg$trait <- factor(agg$trait, levels = rev(unname(trait_label)))
  agg$stage <- factor(stage_label[agg$stage], levels = stage_label)
  tot <- unique(agg[c("trait", "total")])
  ggplot(agg, aes(estimate, trait, fill = stage)) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_col(position = position_dodge(width = 0.78), width = 0.72, colour = "white", linewidth = 0.25) +
    geom_linerange(aes(xmin = lo, xmax = hi, group = stage), position = position_dodge(width = 0.78),
                   colour = pal$ink2, linewidth = 0.4) +
    geom_point(data = tot, aes(total, trait), inherit.aes = FALSE, shape = 21, size = 2.1,
               fill = "white", colour = pal$ink, stroke = 0.6) +
    scale_fill_manual(values = c("#2a78d6", "#eda100", "#4a3aa7")) +
    scale_x_continuous(labels = minus_lab, breaks = scales::breaks_pretty(n = 6)) +
    labs(x = "Log points per SD of the skill (bar: mean of twelve countries; line: country range; circle: gross return)",
         y = NULL) +
    theme_paper() + theme(legend.text = element_text(size = 7.5)) + guides(fill = guide_legend(ncol = 1))
}

# ---- Industry indirect effect split by industry (appendix) ---------------------------------------------
industry_label <- c(A = "Agriculture", B = "Mining", C = "Manufacturing", D = "Electricity, gas", E = "Water, waste",
  F = "Construction", G = "Wholesale, retail", H = "Transport, storage", I = "Accommodation, food",
  J = "Information, communication", K = "Finance, insurance", L = "Real estate", M = "Professional, scientific",
  N = "Administrative support", O = "Public administration", P = "Education", Q = "Health, social work",
  R = "Arts, recreation", S = "Other services", T = "Households as employers", U = "Extraterritorial",
  "Not reported" = "Not reported")
fig_industry_split <- function(split, ch, unit = "%") {
  # split: named list (countries) of industry_split_estimator() results. Rows: industries ordered by their
  # wage premium (mean of countries), with the premium in the label; panels: the 5 skills; marks: mean of
  # countries with 95% interval. The bottom row is the ACME through the industry block from mediate (ch), with
  # its own interval; the industry terms add up to it up to the plausible-value averaging.
  secs <- setdiff(names(industry_label), "Not reported")
  prem <- country_and_summary(split, paste0("premium|", secs)); prem <- prem[prem$country == "Mean", ]
  prem$sec <- sub("premium\\|", "", prem$term); prem <- prem[order(prem$estimate), ]
  pr <- round(100 * prem$estimate); pr[pr == 0] <- 0
  lab <- setNames(sprintf("%s (%s%%)", industry_label[prem$sec], ifelse(pr > 0, paste0("+", pr), sub("^-", "\u2212", pr))), prem$sec)
  terms <- as.vector(outer(names(trait_label), secs, function(t, s) paste0(t, "|", s, "|contrib")))
  tab <- country_and_summary(split, terms); tab <- tab[tab$country == "Mean", ]
  tab$trait <- factor(trait_label[sub("\\|.*", "", tab$term)], levels = trait_label)
  tab$sec <- sub("^[A-Z]+\\|(.*)\\|contrib$", "\\1", tab$term)
  tot <- country_and_summary(ch, paste0("mean|", names(trait_label), "|industry")); tot <- tot[tot$country == "Mean", ]
  tot$trait <- factor(trait_label[sub("mean\\|(\\w+)\\|.*", "\\1", tot$term)], levels = trait_label)
  lvl <- c("Indirect effect through industry (mediate)", " ", rev(unname(lab)))
  tab$row <- factor(lab[tab$sec], levels = rev(lvl)); tot$row <- factor("Indirect effect through industry (mediate)", levels = rev(lvl))
  ggplot(tab, aes(100 * estimate, row)) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_linerange(aes(xmin = 100 * lo, xmax = 100 * hi), colour = pal$ink2, linewidth = 0.4) +
    geom_point(shape = 21, size = 1.5, fill = "white", colour = pal$ink, stroke = 0.4) +
    geom_linerange(data = tot, aes(xmin = 100 * lo, xmax = 100 * hi), colour = pal$mean, linewidth = 0.8) +
    geom_point(data = tot, shape = 23, size = 2.3, fill = pal$mean, colour = pal$mean, stroke = 0) +
    scale_y_discrete(drop = FALSE) +
    scale_x_continuous(labels = minus_lab, breaks = scales::breaks_pretty(n = 3)) +
    facet_wrap(~trait, nrow = 1) +
    labs(x = paste0("Contribution to the indirect effect through industry, per SD of the skill (", unit, ")"), y = NULL) +
    theme_paper() + theme(axis.text.y = element_text(size = 6.8), strip.text = element_text(size = 7.2, face = "bold"))
}

fig_education_pay <- function(split, split_d, traits = c("OPEM", "AGRE")) {
  # Each country's education term of the indirect effect through industry (the skill's effect on working in
  # education times the wage differential of education) against that wage differential, with 95% intervals.
  # split, split_d: industry_split_estimator() results for log wages and for the earnings decile
  # (the latter already in percentile points / 100).
  one <- function(s, sample) do.call(rbind, lapply(traits, function(tr) {
    y <- country_long(s, paste0(tr, "|P|contrib")); x <- country_long(s, "premium|P")
    data.frame(panel = paste0(trait_label[[tr]], "\n", sample), country = y$country, x = 100 * x$estimate[match(y$country, x$country)],
               y = 100 * y$estimate, lo = 100 * y$lo, hi = 100 * y$hi) }))
  tab <- rbind(one(split, sprintf("Log hourly wages, %d countries (%%)", length(split))),
               one(split_d, sprintf("Earnings decile, %d countries (percentile points)", length(split_d))))
  lv <- unique(tab$panel); tab$panel <- factor(paste0(letters[match(tab$panel, lv)], ". ", tab$panel), levels = paste0(letters[seq_along(lv)], ". ", lv))
  ggplot(tab, aes(x, y)) +
    geom_hline(yintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_vline(xintercept = 0, colour = pal$zero, linewidth = 0.35) +
    geom_linerange(aes(ymin = lo, ymax = hi), colour = pal$ink2, linewidth = 0.3, alpha = 0.55) +
    geom_point(shape = 21, size = 1.5, fill = pal$mean, colour = pal$mean, stroke = 0.3) +
    ggrepel::geom_text_repel(aes(label = country), size = 1.9, colour = pal$ink, seed = 1, max.overlaps = Inf,
                             segment.size = 0.15, segment.colour = pal$muted, box.padding = 0.15, point.padding = 0.1, min.segment.length = 0.2) +
    scale_x_continuous(labels = minus_lab) + scale_y_continuous(labels = minus_lab) +
    facet_wrap(~panel, nrow = 2, scales = "free") +
    labs(x = "Wage differential of the education industry against the average job of comparable workers",
         y = "Education term of the indirect effect\nthrough industry, per SD of the skill") +
    theme_paper() + theme(strip.text = element_text(size = 6.8, face = "bold"))
}
