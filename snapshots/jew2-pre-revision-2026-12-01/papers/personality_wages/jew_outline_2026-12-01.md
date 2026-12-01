# Outline of the education version (Journal of Education and Work)

1 December 2026. Sketch for discussion. Nothing is written yet; all analyses listed are already run
unless marked. Limit: 8,000 words including tables, captions and references.

## Working title

Which personality traits does education turn into pay? Evidence from 19 high-income countries

## One-sentence story

Schools reward curiosity and diligence, and the labour market pays for them through qualifications;
sociability and emotional stability are paid on the job.

## Research questions

- **RQ1.** How much of the wage return to each Big Five trait runs through education (level and
  field of study) and cognitive skills, and how much is paid among workers with the same education
  and jobs?
- **RQ2.** Does the return to a trait depend on the education a worker has: the level (general secondary
  or below, secondary vocational, higher education) and cognitive skills?

## Sections and word budgets (about 7,700 in total)

| Section | Words | Content |
|---|---|---|
| Abstract | 200 | Unstructured; check the journal's limit |
| 1. Introduction | 650 | Personality predicts pay; what part does education play? The 2 questions, the answers with numbers, 3 contributions |
| 2. Education, personality and pay | 900 | Skill formation (traits raise attainment); credentials vs tested skills (credentialism, signalling); field of study; why vocational and academic tracks may differ; RQ1 and RQ2 |
| 3. Data and method | 900 | PIAAC Cycle 2, sample, Big Five; education level, track and field; mediation in plain words (total = through education + through skills + through jobs + direct); what the estimates can and cannot show (1 paragraph, details in the appendix) |
| 4. Results | 2,400 | 4.1 Returns to the 5 traits. 4.2 Education as a channel: open-mindedness 81% through education and skills; conscientiousness through credentials, not tested skills. 4.3 Field of study and the open-mindedness penalty. 4.4 Education as a condition: tracks, and complementarity with cognitive skills. 4.5 Traits that bypass education: extraversion, emotional stability, agreeableness |
| 5. Discussion | 900 | What qualifications certify; implications for vocational education, field choice and skills-first hiring; limitations (reverse causality on the education channel first) |
| 6. Conclusion | 150 | |
| Tables (3) and captions | 700 | |
| References (about 40) | 900 | |

## Exhibits

- **Table 1.** Sample by country (compact).
- **Figure 1.** Total returns by country.
- **Figure 2.** Decomposition, with the 4 job blocks shown as one "jobs" component.
- **Table 2.** Components as shares of the total return.
- **Figure 3.** Fields of study: association with open-mindedness against the field's pay. New
  figure from saved results.
- **Table 3.** Returns by track (general, vocational, tertiary) and the interaction with the
  cognitive index.

**Appendix:** country tables; occupation, industry and tasks in detail; the education-industry
penalty; Oster bounds; mediation sensitivity; measurement error; job demands; task sorting.

## Evidence in hand

| Finding | Estimate | Sample |
|---|---|---|
| Open-mindedness through education and cognitive skills | 81% of the return | 12 countries; same pattern in 19 |
| Conscientiousness: education channel positive, cognitive channel negative | +0.26% and −0.22% per SD | 12 countries |
| Field of study and the open-mindedness direct effect | −0.58 → −0.26%; field accounts for 55% (42% in deciles) | 12 and 18 countries |
| Conscientiousness return by track | general 0.2%, vocational 2.7%, tertiary 2.5% (differences p ≈ 0.04) | 10 countries; deciles 14 |
| Conscientiousness × cognitive index | +1.08 (p < 0.01), about one-tenth of the return to cognitive skills | 12 and 19 countries |
| Direct share for extraversion and emotional stability | 73% and 59% | 12 countries |

## Decisions (author, 1 December)

1. **Field of study enters the mediation.** It runs as its own block next to the level of
   education (`R/run_mediation_field.R`), because level and field can have opposite signs.
2. **Education has 3 levels, in every country:** general secondary or below; secondary vocational
   (vocational upper secondary, post-secondary non-tertiary and tertiary professional); higher
   education (bachelor or above). Vocational upper secondary is identified by a named field of
   study, which agrees with the official orientation code for 97-99% of graduates where that code
   is released (`R/run_rq2_level.R`).
3. **All countries are presented everywhere.**
4. **Framing stays in the economics of education:** returns to skills, positioned against
   Hanushek et al. (2015). A few sentences on credentials and signalling link the paper to the
   journal; no strong reframing.
5. **Author guidelines:** the author will paste them.
