# When Do Personality Traits Pay?

The channels behind personality wage gaps, and whether traits pay more in jobs
that demand them. PIAAC Cycle 2, employees aged 25–54, twelve countries
(Chile, Croatia, Czechia, Estonia, France, Ireland, Italy, Latvia, Lithuania,
New Zealand, Poland, Spain). Design: research proposal revision 3
(3 October 2026), mean regression only.

| Folder | Contents |
|:-------|:---------|
| `manuscript/personality_wages_paper.qmd` | The paper (revision 3). All numbers are computed at render time. |
| `manuscript/personality_wages_article.qmd` | Journal article draft (target: *Journal of Applied Economics*, Taylor & Francis), American English, country-by-country results. `make article` |
| `manuscript/references.bib` | References for the article (verify every entry before submission) |
| `R/country_summaries.R` | Country estimates with 95% CIs; cross-country mean (analytic CI) and median (simulation CI) |
| `R/figures.R` | Publication figures (PDF + 300 dpi PNG in `output/figures/`) |
| `manuscript/_quarto.yml` | Render settings (output goes to `../output`) |
| `proposal/proposal_v3.html` | Revision 3 of the proposal: RQ1 channels, RQ2 complementarity, RQ3 allocation |
| `results/` | Cached estimates (.rds); delete a file, or `make refresh`, to recompute it |
| `output/` | Rendered paper and the results memo |
| `archive/` | The 20 September version (conditional quantiles, country by country) with its results |
| `R/paper_functions.R` | Helpers of the archived version; not used by the revision-3 paper |

All estimators live in the shared `R/piaac_estimators.R` (revision-3 additions
at the end: `mean_gradient_estimator`, `robustness_value_estimator`,
`trimmed`, `with_outcome`). Data come from `02_derived/` via
`load_country_data()`; Israel is prepared there but is not in this paper.

## Workflow

```
make data                 # once, or after changing R/piaac_prepare.R
make demo                 # fake data, checks the code
make paper CORES=6        # real data; reuses results/ when present
make refresh              # recompute every estimate
make paper QUARTO_ARGS="-P reps_on_pv:10"   # final tables (replicate loop on all 10 PVs)
```

## Status, 3 October 2026

- First full estimation done on the real data (n_pv = 10, reps_on_pv = 1).
  Results cached in `results/`; summary in `output/first_results_2026-10-03.md`.
- The first render was made with rmarkdown + pandoc (no Quarto in that
  environment), so cross-references show as `@sec-…`. Run `make paper` once
  locally to get the Quarto version; cached results make it fast.
- Not yet computed: the `mediation` package cross-check and the `multimed`
  appendix (package not available in the first run; they run on `make paper`),
  acquiescence control and invariance tests (need raw Section K items).
- Known approximations: job-cell demand (`_c`, `_d`) is computed once with
  the full-sample weight rather than inside every replicate, so its standard
  errors are slightly too small; split-half (ORIV) halves are reconstructed
  from the published 3- and 6-item z-scores.

## Journal article, 3 October 2026

- Target: *Journal of Applied Economics* (Taylor & Francis, open access).
  Draft in `manuscript/personality_wages_article.qmd`, rendered to
  `output/personality_wages_article.{html,docx}`; figures in `output/figures/`.
- Every number is computed from `results/` at render time; the article does
  not estimate anything.
- Cross-country summaries: mean (headline; keeps the decomposition additive)
  with SE = sqrt(sum se_c^2)/K, and median with a simulation CI (20,000 draws
  of each country estimate from N(est, se^2)). Both treat the 12 countries as fixed.
- Still to do before submission: final run with `reps_on_pv: 10`, job-cell
  demand inside the replicate loop, measurement-invariance tests, author
  details, funding, data-availability link, check references and the
  journal's current author instructions.

## Journal of Organizational Behavior version, 27 October 2026

Title (28 October 2026): "Where personality pays: Education, job sorting, and
organizational rewards for non-cognitive skills"; the country count stays in the abstract.
`manuscript/job_ncs_wages.qmd` (with author details), `job_ncs_wages_anon.qmd`
(anonymous main document), `job_title_page.qmd` and `job_supplementary.qmd` (pdf).
`job_data_transparency.qmd` is kept but not submitted: JOB requires the table only
when the author's dataset is already in a published or under-review manuscript,
which is not the case (31 October 2026). AI-use statement (Wiley guideline: tool, year, role,
sections, author's role) is in the title-page acknowledgements; COI, data
availability and ethics are entered in the submission system, not in the files.
Exhibit placement (journal administrator, 3 November 2026): all tables and figures
sit after the references under "Tables" and "Figures", one per page, with
"[Figure N about here]" markers in the text. The chunk that builds each exhibit
stays in place (`label: <id>-build`, `include: false`) so inline numbers are unchanged;
`fig()` saves the file and `show_fig()` prints it at the end; tables are assigned
(`tbl_channels`, `tbl_compl`) and printed at the end. Every supplementary table
S1–S9 is cited in the main text.
Same estimates as the JEW version; introduction, Background opening, Discussion
and Conclusion reframed for an OB readership; the term "non-cognitive skills" is
kept. Render each with `LC_ALL=en_US.UTF-8 quarto render <file> --to docx` from `manuscript/` (a C locale writes minus signs as <U+2212>); the
docx lands in `manuscript/` (the files are not in `_quarto.yml`), move it to
`output/submission_job/`. JOB: APA 7, no word limit, abstract ≤ 200 words, five
keywords, double-blind, separate title page with running title (< 40 characters),
data transparency table only if another manuscript on the same data is published or under review.

## Industrial Relations version, 9 November 2026

JOB desk-rejected the paper (early November 2026). New target: *Industrial Relations:
A Journal of Economy and Society* (Wiley/IRLE Berkeley). Title: "Returns to
non-cognitive skills: Do they arise through education, job sorting, or work tasks?"
(93 characters; the guidelines' 2 × 33-character rule is not enforced on
published titles of this length). Files: `manuscript/irel_ncs_wages.qmd` (author
details, not uploaded), `irel_ncs_wages_anon.qmd` (anonymous main document),
`irel_title_page.qmd`, `irel_supplementary.qmd`; rendered into
`output/submission_irel/`. Changes from the JOB version, following the journal's
guidelines: abstract under 100 words (95); 7 keywords printed after the abstract
(Practitioner Points dropped, 9 Nov 2026: they duplicated the policy paragraph); Chicago author-date references (no `csl:` line, pandoc's
default); the AI-use statement is a paragraph at the end of Empirical approach (the
guidelines want it in Methods); table notes start with the source, then significance
marks, then notes; the "Implications for management" subsection (591 words, HR voice)
is replaced by "Implications for skills and pay-setting policy" (3 points: credentials
carry information about non-cognitive skills, no wage gain from soft-skill matching,
most of 3 returns are set within jobs); introduction, Background, Figure 7 caption and
Conclusion lose the organizational-behavior framing; the roadmap paragraph is gone
and sections are numbered. Tables and figures sit in the body where they are
discussed, each on its own page (`{{< pagebreak >}}` before and after; the chunk
saves and prints the exhibit; `irel_*.pre-inline.qmd` hold the after-references
layout). Title page: title, author, affiliation, mailing address, email,
acknowledgements (no phone number, by the author's choice).
Total length 8,900 words with references, tables and captions (limit 8,000–10,000).
Data availability statement goes in the submission system; the journal expects code
sharing, so a public code repository is worth preparing.

Round 2 (9 November 2026, evening): Table 1 (descriptive statistics by country) and
Table 4 (sorting regressions, landscape page via raw `openxml` section breaks) moved from
the supplement into the text, and the 25-interaction heatmap became Figure 6; the JOB-era
section "Qualifications, job allocation and pay" and its Figure 7 were dropped. Medians are
gone from every figure, table and sentence (`summary_rows <- "Mean"` after sourcing
`R/figures.R`, whose legends now follow `summary_rows`; figures of this version go to
`output/figures_irel/`). Exhibit titles now say what the output is (decomposition vs
mediation sensitivity, interaction estimates, sorting). The supplement is now the Appendix
(`irel_supplementary.qmd`, rendered to `output/submission_irel/irel_appendix.pdf`): Tables
A1–A7 and Figures A1–A2 in the order the main text cites them (A1 sample construction;
A2–A5 country-level estimates; A6–A7 job-demand interactions and alternative occupation
blocks; Figures A1–A2 robustness), every item cited in the text. Main document 9,363 words
with everything. Sources before this round: `irel_*.pre-round2.qmd`, `R/figures.R.pre-median`.

Round 3 (9 November 2026, late): Gelbach only. Figure 3 (ρ* mediation sensitivity) and every
mediation sentence are gone from abstract, introduction, methods, results, summary and
limitations; the components are described as conditional associations and the text says
why no causal reading is made. Section 4 now states the estimator (weighted least squares
with the survey weight, baseline equation shown), the Gelbach identity, the decile outcome
as a linear model in percentile points (and why: additivity), the inference (80 Fay
replicate weights, factor 0.3, jackknife in France, 10 plausible values, Rubin's rule), the
Cinelli–Hazlett check (Appendix Figure A2), and a software paragraph (R, `lm`, own code,
ggplot2, AER; `AER` added to `write_bib`). Figures renumbered 1–6 (6 figures, 4 tables).
Main document 9,236 words. Sources before this round: `irel_*.pre-round3.qmd`.
`R/piaac_estimators.R` still holds the ρ* and mediation-package code (used by the
validation script and the JOB files); nothing was deleted there.

Comparison version (9 November 2026, night): `manuscript/irel_ncs_wages_mediation.qmd` is the
same anonymous main document in a CAUSAL MEDIATION framing, built by
`irel_mediation.py` from the Gelbach-only file for the author to compare. Differences:
abstract, introduction, RQ1 and Section 4 in mediation terms (linear structural equation
model of Imai, Keele and Yamamoto 2010; several mediators, Imai and Yamamoto 2013;
indirect effects = Σ a·b per block, direct effect = β in the full equation; the estimates
coincide with Gelbach 2016 and are validated against the `mediation` package, Tingley et al.
2014); an Identification paragraph stating that sequential ignorability cannot be secured
with cross-sectional PIAAC data; Figure 3 (ρ* sensitivity) is back with its paragraph;
"remainder" → "direct effect", "component" → "indirect effect", "gross return" → "total
effect" in text, captions, Table 2 labels and the Figure 2 legend (`part_label` and
`pal$parts` overridden in the setup; `fig_channels_by_country()` gained an `xlab`
argument); a "reduced causal design" paragraph opens the Limitations. Figures of this
version go to `output/figures_irel_med/`. Rendered to
`output/submission_irel/compare/version_B_mediation.docx` (10,160 words, 160 over the
limit if chosen) next to `version_A_gelbach.docx` (9,236 words). The appendix is shared
and still says "Gelbach decomposition" in Tables A3, A5 and A7; it would need relabeling
if version B is chosen. New reference `imai2013` in `references.bib`.

Mediation-package run (9–10 November 2026): `R/run_mediation.R` is an ALTERNATIVE
estimator for the channel results, left beside the main pipeline (nothing replaced).
For each country it builds the block indices H_k = X_k β_k from the full weighted wage
equation and calls `mediation::mediate()` with each skill as treatment and each H_k as
mediator (outcome equation with all 4 indices); a second call with the single index of
all blocks gives the total and direct effects. Literacy and numeracy enter as the MEAN
of the 10 plausible values (`MED_PV=1` for PV1); weights are the final survey weight;
intervals are mediate's quasi-Bayesian draws (`MED_SIMS`, default 1,000), not the
replicate-weight variance. `medsens()` ρ* for the cumulative indices is saved as a check.
Output: `results_mediation/art_channels.rds` (same shape as `results/art_channels.rds`),
`art_channels_full.rds` (with intervals and p), `med_rho_check.rds`, `run_info.rds`,
`compare_with_gelbach.csv`; `PIAAC_VARIANT=decile` writes `results_mediation_decile/`
(the decile data folder `02_derived_decile/` is rebuilt first with `R/decile_build.R` from
`02_derived/decile_slim/`). `irel_ncs_wages_mediation.qmd` reads these results for
Figure 2 and Table 2 when present (`use_mediate`) and says so in Methods and the table notes.
Status 10 November 2026: all mediate() runs are done (main 12 countries 42 min; decile 19
countries 86 min; MED_BLOCKS sup 38 min, occ2 and broadA 29 min each; 1,000 draws, mean of
the 10 PVs). Point estimates agree with the Gelbach results up to the plausible-value
averaging (largest difference 0.28% for the cognitive-skill effect, offset in the direct
effect; cross-country means move by ≤ 0.15); mediate's quasi-Bayesian SEs are smaller
(median ratio 0.80) because they ignore the survey design; medsens ρ* matches the closed
form within 0.02. Version B (`irel_ncs_wages_mediation.qmd`) now takes every mediation
quantity from these results, including Figure 1 total effects, Panel C and Figure 2b (decile)
and the robustness sentence; units are % (100 × coefficient); no Gelbach anywhere. Its
appendix is `irel_appendix_mediation.qmd` (Tables A2/A4 reduced to total and direct effect,
A3/A5/A7 from mediate). Rendered: `output/submission_irel/compare/version_B_mediation.docx`
(10,200 words, 200 over the limit) and `version_B_appendix.pdf` (9 pages). Version A files
are unchanged.

DECISION 10 November 2026: version B (causal mediation, mediate() results) is the submission.
`output/submission_irel/` now holds `irel_main_document_anonymous.docx` and
`irel_manuscript_with_author_details.docx` rendered from `manuscript/irel_ncs_wages_mediation.qmd`
and `irel_ncs_wages_mediation_author.qmd`, `irel_appendix.pdf` from `irel_appendix_mediation.qmd`,
and the unchanged `irel_title_page.docx`. The Gelbach set is archived in
`output/submission_irel/archive_gelbach/` (sources `irel_ncs_wages*.qmd`, `irel_supplementary.qmd`
untouched). Light trims (~170 words of repetition) were applied before the final render;
`irel_ncs_wages_mediation.pre-final.qmd` is the untrimmed source. The code to publish with the
paper: `R/run_mediation.R` (all mediation estimates), `R/run_article.R` (the other regressions),
`R/decile_build.R`, the shared `R/` estimators and the two `irel_*mediation*.qmd` sources.

ROUND 4, 10 November 2026 (user's 9 points, decided with the user). Source: `manuscript/irel_ncs_wages_mediation.qmd`
(backup `.pre-round4.qmd`), author copy regenerated, title page edited.
- Empirical approach: baseline named a Mincer-type wage equation (Mincer 1974); ACME/ADE vocabulary;
  the Identification, Sensitivity, Earnings deciles and Inference paragraphs replaced by a numbered
  "Threats to identification" list (measurement error with the split-half IV and AER; outcome measured as
  deciles; unobserved confounding with medsens and robustness values; reverse causality); Software and
  AI paragraphs removed; closing paragraph on literate statistical computing (Knuth 1984, Quarto, R, mediation).
- AI statement now ONLY on the title page (`irel_title_page.qmd`) and in the author copy; the anonymous
  main document has none (user's decision; the journal guideline asked for Methods).
- Table 2 in mediate's layout: rows ACME by block, ADE, total effect, proportion mediated; columns the 5
  skills; 95% intervals in brackets; Panel A log wages (12), Panel B deciles (19). Country counts dropped.
- rho* and the surviving shares now come from `mediation::medsens()` (user's decision), not the closed form:
  `R/run_mediation.R` saves `results_mediation/art_rho.rds` (rho*, no SE) and `med_sens_grid.rds` (ACME
  under each rho); `fig_channel_sensitivity(rho, sens = )` in `R/figures.R`; `median_ci()` tolerates NA SEs.
- Discussion 6.1 + 6.2 merged ("Findings and interpretation"); Robustness ends with a judgement paragraph.
- Word-style count of the anonymous docx: 9,391 (was 9,481). Previous files: `output/submission_irel/archive_pre_round4/`.
- Public repository: `/Users/karavan88/Documents/GitHub/piaac-ncs-wages-mediation` (mediation-only, rebuilt from
  these sources with scratchpad `build_repo.py`; all WLS and mediation results verified identical to this project).
