# Journal of Education and Work version (second; the October draft is ../manuscript/jew_ncs_wages.qmd)

Started 30 November 2026 after the Education Economics desk rejection. Frame and decisions:
`../reframing_2026-11-30.md`.

- `jew2_ncs_wages.qmd`: manuscript (with author details); 3 research questions (see the status below).
- `jew2_appendix.qmd`: appendix, Tables A1–A20 and Figures A1–A5 (Tables A3 and A5 on landscape pages).
- `./render.sh` renders both to docx and pdf (falls back to R 4.4 if knitr is missing).
  `./render.sh jew2_ncs_wages.qmd` renders one file.
- The files only read saved results: `../results*`, `../results_mediation*`, `../results_oster`
  (R/run_oster.R) and `../results_rq2check` (R/run_compl_cog.R, R/run_compl_cog_check.R) and `../results_field` (R/run_field.R).
- Figures are written to `../output/figures_jew2/`.

Status, 1 December (evening): restructured around 3 research questions. RQ1: how large are the
returns. RQ2: where they arise (education, jobs, direct), from the 7-block mediation
(`../results_mediation_field*`; group sums from `R/run_mediation_groups.R`). RQ3: which part of
education carries them (level attained, field chosen, cognitive skills acquired; hypotheses
H3a-H3c). The interaction results (returns by level of education and by cognitive skills) are no
longer research questions: they are in the appendix (Sections H and K) as a check of the model's
assumption that returns do not vary with the mediators, because they are significant in few
single countries and sensitive to leaving out 2 countries.
Target journal (author, 1 December): Journal of Education and Work. Guidelines pasted by the
author: unstructured abstract of 200 words, 3-5 keywords, 8,000 words including tables, captions
and references; format-free submission. Section 6.2 (implications) was dropped at the author's
request. Still needed from the author: a biographical note (up to 200 words). The folder was
renamed from ijm/ to jew2/ on 1 December. The title is a working title.
Backups: `*.before_prose.qmd`, `*.before_7blocks.qmd`, `*.before_3rq.qmd`.
