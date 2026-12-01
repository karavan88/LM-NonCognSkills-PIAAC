# Mediation with 7 blocks: education level and field of study separate, 1 December 2026

Script: `R/run_mediation_field.R` (a copy of the submission's mediation script with 2 changes).
Results: `results_mediation_field/` (12 countries, log wages) and `results_mediation_field_decile/`
(19 countries, earnings deciles). Same file layout as `results_mediation/`.

Blocks: education level (7 categories: the 6 PIAAC categories with upper secondary split into
general and vocational), field of study (16 fields, plus none recorded), cognitive skills,
experience and tenure, occupation and sector, industry, tasks.
The field index is centred within each level of education, so the field block compares fields
among workers at the same level; "no field recorded" is tied to the level and would otherwise
move part of the level effect into the field block.

Mean of countries per SD of the skill (12 countries in %, 19 countries in percentile points):

| Component | EXTR | CONS | OPEM | EMOS | AGRE |
|---|---|---|---|---|---|
| Total, 12 | 2.90 | 2.10 | 2.00 | 3.89 | −0.73 |
| Education level | 0.09 | 0.28 | 1.08 | 0.49 | 0.21 |
| Field of study | 0.00 | 0.12 | −0.28 | 0.13 | −0.01 |
| Cognitive skills | −0.39 | −0.20 | 0.55 | 0.46 | 0.09 |
| Experience and tenure | 0.18 | 0.32 | −0.33 | 0.15 | −0.04 |
| Occupation and sector | 0.30 | 0.39 | 0.93 | 0.43 | 0.08 |
| Industry | 0.00 | 0.07 | −0.18 | 0.09 | −0.15 |
| Tasks | 0.64 | 0.09 | 0.67 | −0.04 | −0.08 |
| Direct | 2.10 | 1.02 | −0.40 (p = 0.12) | 2.17 | −0.78 |
| Total, 19 | 1.86 | 1.23 | 1.16 | 2.34 | −0.25 |
| Education level | −0.01 | 0.21 | 0.71 | 0.37 | 0.14 |
| Field of study | 0.00 | 0.07 | −0.14 | 0.08 | −0.01 |
| Cognitive skills | −0.22 | −0.08 | 0.33 | 0.27 | 0.00 |
| Experience and tenure | 0.15 | 0.20 | −0.20 | 0.07 | −0.02 |
| Occupation and sector | 0.23 | 0.21 | 0.53 | 0.36 | 0.05 |
| Industry | 0.02 | 0.05 | −0.13 | 0.05 | −0.09 |
| Tasks | 0.46 | 0.07 | 0.42 | −0.07 | −0.02 |
| Direct | 1.25 | 0.48 | −0.34 (p = 0.006) | 1.20 | −0.29 |

Open-mindedness through field: −0.28 [−0.36, −0.19], negative in 11 of 12 countries; −0.14
[−0.17, −0.10], negative in 16 of 19. Run times: 73 and 150 minutes on a busy machine (7 cores).
The manuscript in `ijm/` still reads the 6-block results in `results_mediation/`.
