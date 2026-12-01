# Rescoping plan after the Education Economics desk rejection

**Superseded in part by `reframing_2026-11-30.md` (the author kept the RQs, reframed; Oster goes to the appendix; RQ2 is now complementarity with cognitive skills).**

30 November 2026. Draft for discussion. Nothing in the manuscript has changed yet.

## 1. What the editor said and what each point changes

| Editor's point | What it means | Response in the new version |
|---|---|---|
| The topic fits, and Figure 1 is "an interesting start" | The returns to the Big Five in Cycle 2 are worth publishing | Keep Figure 1 as the opening fact |
| Returns in earlier PIAAC waves were studied by Anghel and Balart (2017) | The paper must say what Cycle 2 adds | Position against Anghel and Balart: Cycle 1 offered proxies built from background items; Cycle 2 is the first wave with a Big Five instrument (BFI-2-XS) |
| The mediation is hard to interpret because of endogeneity | Education, occupation and industry are choices; a 6-block causal decomposition will not convince economists | The decomposition leaves the core of the paper; an appendix keeps it, described as a descriptive accounting |
| Figure 3(b) does not convince; economists use Oster (2019) | Replace the robustness values and ρ\* with δ and β\* | Done (`results_oster/`): see section 3 |
| It is unclear what the research question is; see Woessmann | One question, set out and motivated at the start, with the analysis built around it | Section 2 |

## 2. The research question

**Recommended:** *Do non-cognitive skills pay more or less for workers with a tertiary degree?*

This study already has the answer, and the answer depends on the trait (generalized random forests, 12 countries, % per SD, net of the other traits, literacy, education and the baseline controls):

| Trait | No tertiary degree | Tertiary graduates | Difference |
|---|---|---|---|
| Conscientiousness | 1.51 | 3.55 | **+2.04** (p = 0.01) |
| Openness | 1.13 | −0.66 | **−1.79** (p = 0.02); lower among graduates in 15 of 19 countries |
| Emotional stability | 2.39 | 3.75 | +1.36 (p = 0.09) |
| Extraversion | 4.17 | 3.39 | −0.77 (n.s.) |
| Agreeableness | −1.17 | −1.58 | −0.41 (n.s.) |

Conscientiousness complements a degree and openness substitutes for one.

**Risk to check first.** The simple OLS version in `results/art_skills_compl.rds` points the same way, but it is weaker and not significant on the mean of 12 countries: trait × tertiary is +0.89 for conscientiousness (z = 1.1; negative in 3 of 12 countries) and −1.14 for openness (z = −1.4; negative in 7 of 12). That model also includes the 5 trait × literacy interactions, which share variance with the tertiary interactions. Before committing to the question we need to:
- re-estimate it without the literacy interactions;
- pool the 12 countries (country × control interactions) for power;
- use the 19-country decile sample, where the openness gradient holds in 15 of 19 countries.

If the gradient holds only in the forests, the question still works, but the headline must be framed as a heterogeneity result from the forests, with OLS as a weaker check, and an economics referee will push on that. That gives the paper one question with a sharp, two-sided answer, and it sits squarely within education economics: the return to education depends on the personality of the person who acquires it, and the return to personality depends on education.

Why this question rather than the alternatives:

- **"How large are the returns to the Big Five in Cycle 2?"** This is an update of Anghel and Balart (2017) with a better instrument. It is publishable, but thin, and an editor would ask what we learn beyond a new wave.
- **"Through which channels do the returns arise?"** This is the current paper, and it is exactly what the editor rejected.
- **The complementarity question** uses the result that replicates best: 2 earnings measures, 19 countries, and both the forest and the interaction estimators. It also needs the fewest causal assumptions, because a slope difference between graduates and non-graduates involves no mediator.

### Mechanism: why openness pays less for graduates

A secondary section, still descriptive, answers the obvious follow-up question with results we already have:

1. **The return to openness runs through education itself.** Education and literacy account for 81% of it, so among people with the same degree, little is left to pay for.
2. **Open graduates sort into the education industry, which pays comparable workers less**, mainly in public employment. The study shows that the industry component of the openness return depends on how the education industry pays in each country. The test is whether the graduate gradient shrinks when industry is controlled for, or when education-industry workers are excluded (`art_effects_occ2_noteach`, `art_industry_split` are partly there).
3. **Personality accounts for only 3% of the tertiary premium, and literacy for 17%.** The degree premium is not a disguised personality premium. One paragraph is enough.

## 3. Oster bounds (computed 30 November)

12 countries, R_max = 1.3 R̃, pooled δ (full table in `results_oster/README.md`):

- **Figure 1 returns:** every trait passes δ > 1. For extraversion (δ = −85) and conscientiousness (δ = −5), the controls push the estimate away from zero. Openness 4.7, emotional stability 3.3, agreeableness 2.0.
- **R_max = 2 R̃:** extraversion and conscientiousness still pass. Openness (1.5) and emotional stability (1.1) pass narrowly, and agreeableness (0.6) fails.
- **Net of education and literacy:** extraversion and conscientiousness are robust. Emotional stability passes only at the standard bound.

Consequence for the new paper: the two traits at the centre of the complementarity story differ. Conscientiousness has the most robust return, so the "complement" half rests on solid ground. Openness has no return left after education is controlled for, which is itself the "substitute" half. The Oster table goes into the returns section, and the robustness values and ρ\* go.

## 4. New structure (target about 8,000 words)

1. **Introduction**
   - Hook: Figure 1, the first cross-country Big Five returns with a real instrument.
   - The question.
   - The answer, with the numbers: +2.0 and −1.8.
   - Contribution, against Anghel and Balart (2017), Hanushek et al. (2015), Heckman, Stixrud and Urzua (2006) and the skills-beget-skills literature.
   - The Oster result in one sentence.
2. **Background and hypotheses:** complementarity and substitution between personality and education. Why conscientiousness should complement a degree (self-productivity, Cunha and Heckman). Why openness might substitute for one (it is rewarded through the credential itself).
3. **Data:** PIAAC Cycle 2, 12 countries with log wages and 19 with deciles; the BFI-2-XS.
4. **Returns to the Big Five:** Figure 1 and the Oster table (Table 2).
5. **Main result: the gradient by tertiary attainment.**
   - OLS trait × tertiary interactions, pooled and by country, as the headline estimator (economists read these more easily).
   - The forests as a check that the gradient is not driven by functional form.
   - Country counts, and Oster on the interaction term.
6. **Why openness pays less for graduates:** the education channel, sorting into the education industry, public employment.
7. **Robustness:** deciles in 19 countries, literacy instead of education, measurement error (ORIV), trimming, gender.
8. **Discussion and conclusion:** what this means for skill policy and for estimating returns to education.

**Appendix:** the 6-block decomposition (as accounting, not causal), job-demand interactions and the match premium, task sorting (the current RQ3), and the country tables.

**Cut from the main text:** RQ1 as a question, the mediation figure and table, Figure 3 (medsens), RQ2b (job demands), RQ3 (task sorting). RQ2b and RQ3 could become a separate short paper on sorting by personality into tasks.

## 5. New analyses needed

| # | Analysis | Status | Effort |
|---|---|---|---|
| 1 | Oster δ and β\* for the returns | Done | — |
| 2 | Replicate-weight SEs for β\* | Not started | about 1 hour of computing (80 replicates × 12 countries) |
| 3 | OLS trait × tertiary interactions, by country and pooled, with replicate weights and plausible values; with and without the literacy interactions | Exists with the literacy interactions (`art_skills_compl`): weaker than the forests (see the risk in section 2). **Do first: it decides the question** | small |
| 4 | Oster bounds on the interaction coefficients | New | small, extends `run_oster.R` |
| 5 | Graduate gradient with and without industry, occupation and public sector controls; excluding the education industry | Partly in `art_industry_split`, `art_effects_occ2_noteach` | medium |
| 6 | Gradient by field of study, if PIAAC Cycle 2 releases it | Check the codebook | medium; would answer "teachers or something else?" |

## 6. Literature to add (each verified before it is cited)

- Anghel and Balart (2017), *SERIEs* 8(4): 417–473: returns to non-cognitive skills in PIAAC Cycle 1.
- Oster (2019), *JBES* 37(2): 187–204.
- Woessmann and coauthors on cross-country returns to skills, as a model for the framing (Hanushek et al. 2015 is already cited; add Hanushek et al. 2017 on returns over the life cycle if relevant).
- Papers on complementarity between non-cognitive skills and education in wages: candidates to check include Lindqvist and Vestman (2011) and Edin et al. (2022).

## 7. Target journals

1. *Economics of Education Review*: the best fit for a question about returns to education and skills. No strict word limit.
2. *Labour Economics*.
3. *Journal of Human Capital*.

The Industrial Relations version (built around the mediation) faces the same objection. Decide whether to pause it or rebuild it from the same new core.

## 8. Decisions for the author

1. Accept the complementarity question, or prefer another.
2. Whether to lead with the 12-country log-wage sample (current) or the 19-country decile sample. Recommended: 12 as the main sample, with 19 for replication, as now.
3. Whether the mechanism section stays in the main text or moves to the appendix.
4. Target journal, which sets the length and style.
5. What happens to the Industrial Relations version.

## 9. Order of work

1. Run analysis 3 (the OLS gradient without literacy interactions, pooled and in 19 countries). It decides whether the complementarity question carries the paper.
2. Settle the question and the journal (decisions 1 and 4).
3. Run analyses 2, 4 and 5 (a few hours).
4. A one-page outline with every exhibit listed, for approval.
5. Draft the introduction first, then the results sections.
6. Self-review and a simulated referee pass before submission.
