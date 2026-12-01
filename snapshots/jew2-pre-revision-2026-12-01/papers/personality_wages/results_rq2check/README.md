# RQ2 check: do the returns differ by education? 30 November 2026

Script: `R/run_rq2_check.R`. Data: the submission data in `piaac-ncs-wages-mediation/data/`.
Weighted least squares; replicate weights × 10 plausible values. All models hold the
other 4 traits, the baseline controls, the 6 education categories and literacy (+ literacy²).
"Mean" is the mean of the country estimates, as in the paper; "RE" is the random-effects pool.
Log wages: % per SD. Deciles: percentile points per SD (the CSV is in hundredths of a decile,
so divide its numbers by 10).

Files: `rq2.rds`, `rq2_summary.csv` (12 countries, log wages); `rq2_decile.rds`,
`rq2_summary_decile.csv` (19 countries, deciles).

## Trait × tertiary, without the trait × literacy terms (spec B)

| Trait | 12 countries, log wages: mean (p) | RE (p) | positive | 19 countries, deciles: mean (p) | positive |
|---|---|---|---|---|---|
| Conscientiousness | +1.39 (0.046) | +1.67 (0.07) | 9/12 | +0.69 (0.049) | 14/19 |
| Openness | −1.23 (0.10) | −1.72 (0.04) | 6/12 | −1.24 (< 0.001) | 4/19 |
| Emotional stability | +0.84 (0.27) | +0.85 (0.35) | 6/12 | −0.39 (0.28) | 9/19 |
| Extraversion | −0.59 (0.41) | −0.44 (0.52) | 6/12 | −0.45 (0.17) | 8/19 |
| Agreeableness | −0.08 (0.92) | −0.18 (0.82) | 6/12 | +0.35 (0.30) | 10/19 |

With the literacy interactions in the same model (spec A, the specification in the paper),
conscientiousness × tertiary is +0.89 (p = 0.27) and openness × tertiary −1.14 (p = 0.16) in
12 countries: the two sets of interactions share variance. Dropping literacy as a control
(spec C) changes little.

## Return at 3 levels of education (spec F, one model, % per SD, 12 countries)

| Trait | Lower secondary or less | Secondary | Tertiary | Tertiary − secondary (p) |
|---|---|---|---|---|
| Conscientiousness | −0.65 | 1.48 | 2.36 | +0.88 (0.24) |
| Openness | −1.25 | 0.35 | −0.94 | −1.29 (0.10; RE 0.02) |
| Emotional stability | 2.62 | 2.17 | 2.89 | +0.72 (0.37) |
| Extraversion | 4.82 | 3.27 | 3.10 | −0.18 (0.82) |
| Agreeableness | −1.70 | −0.88 | −1.27 | −0.38 (0.63) |

Deciles, 19 countries: conscientiousness −0.32, 0.67, 1.17 percentile points; openness 0.45,
0.17, −0.98 (tertiary − secondary −1.15, p = 0.002). The lowest group is small in some
countries (58–82 workers in POL, IRL, HRV, CZE), so its estimates are imprecise (SE about 1.3).

## Trait × literacy, without the tertiary terms (spec E)

Conscientiousness +0.88 (p = 0.03; RE p = 0.003; deciles +0.58, p = 0.002); openness −0.44
(p = 0.25; RE −0.72, p = 0.03); the other traits are close to 0.

## Reading

- Two traits differ by education, and the same two in both samples: openness pays less for
  graduates and conscientiousness pays more as education and literacy rise. Extraversion,
  emotional stability and agreeableness pay about the same at every level.
- The OLS gradients have the same sign as the forest gradients (+2.04 and −1.79) and are
  about two thirds as large.
- The earlier weak OLS result came mostly from putting the literacy and tertiary interactions
  in one model.
- The p-values in the 12-country sample are modest (0.02–0.10), and 5 traits are tested.
  Openness in the decile sample is the strongest result.

## By educational track (script `R/run_rq2_track.R`)

Track from B2_Q01 (national ISCED 2011 with orientation): general = ISCED 0-2 and general
ISCED 3-4; vocational = vocational ISCED 3-4 and all short-cycle tertiary (ISCED 5);
tertiary = bachelor or higher. B2_Q01 is suppressed in Estonia and France (and in Canada and
England in the decile sample); there is no raw file for Korea. One model per country, the trait
interacted with vocational and tertiary; controls: baseline, track, 6 education categories,
literacy and literacy². Files: `rq2_track.rds`, `rq2_track_summary.csv` (10 countries, log
wages); `rq2_track_decile.rds`, `rq2_track_summary_decile.csv` (14 countries, deciles).

Return per SD by track, 10 countries, log wages (%); mean of countries (p):

| Trait | General | Vocational | Tertiary | Voc − gen | Ter − gen | Ter − voc |
|---|---|---|---|---|---|---|
| Conscientiousness | 0.16 | 2.67 | 2.49 | +2.51 (0.04) | +2.33 (0.045) | −0.18 (0.85) |
| Openness | −0.21 | −0.23 | −1.19 | −0.02 (0.98) | −0.98 (0.38) | −0.95 (0.33) |
| Emotional stability | 2.05 | 2.97 | 3.37 | +0.92 (0.45) | +1.32 (0.26) | +0.40 (0.69) |
| Extraversion | 4.17 | 2.76 | 3.38 | −1.41 (0.20) | −0.79 (0.49) | +0.62 (0.50) |
| Agreeableness | −2.32 | −1.07 | −0.76 | +1.24 (0.27) | +1.56 (0.17) | +0.32 (0.74) |

14 countries, deciles (percentile points): conscientiousness −0.33, 1.34, 0.93 (voc − gen
+1.67, p = 0.015; ter − gen +1.25, p = 0.047); openness 0.58, −0.15, −0.73 (ter − gen −1.30,
p = 0.019; ter − voc −0.58, p = 0.24). The two samples share 10 countries.

Reading: conscientiousness pays only for workers with a qualification, vocational or tertiary,
and not for those with general secondary education or less. The tertiary yes/no split hid this
because it grouped vocational graduates with general-track workers. The openness gradient is
weaker with this grouping: significant only for tertiary vs general in the decile sample.

## Complementarity with cognitive skills (script `R/run_compl_cog.R`)

Measures: literacy, numeracy, and a joint index (mean of the two, standardized within country,
recomputed for each plausible value). Controls: other traits and baseline ("no edu"), plus the 6
education categories ("edu"). Files: `compl_cog.rds`, `compl_cog_summary.csv`, and `_decile`.

Test 1, trait × cognitive skill (both in SD), % per SD (deciles: percentile points); mean of
countries (p), countries positive:

| | Literacy | Numeracy | Joint index | Return to the index |
|---|---|---|---|---|
| Conscientiousness, 12 countries, no edu | +1.34 (0.002), 11/12 | +1.64 (< 0.001), 11/12 | +1.56 (< 0.001), 11/12 | 14.7 |
| Conscientiousness, 12 countries, edu | +0.88 (0.03), 10/12 | +1.15 (0.003), 10/12 | +1.08 (0.006), 10/12 | 9.4 |
| Conscientiousness, 19 countries, no edu | +0.85 (< 0.001), 16/19 | +0.96 (< 0.001), 16/19 | +0.95 (< 0.001), 16/19 | 9.2 |
| Conscientiousness, 19 countries, edu | +0.58 (0.002), 14/19 | +0.66 (< 0.001), 13/19 | +0.66 (< 0.001), 12/19 | 5.6 |

Relative to the return to the joint index, the conscientiousness interaction is 10–12% in all
four rows: the return to cognitive skills is about one tenth larger for a worker 1 SD more
conscientious. Extraversion, agreeableness and emotional stability: interactions close to 0 in
every specification. Openness: small and negative (−0.3 to −0.4), p between 0.03 and 0.5
depending on the specification.

Test 3, quadrants (high = above the country median): the "high on both" premium for
conscientiousness is positive (+1.0 to +1.9%, 7–9 of 12 countries) but not significant
(p 0.2–0.5); splitting at the median discards most of the variation. In the decile sample the
"high on both" premium is negative for openness (about −1.4 percentile points, RE p 0.01–0.05).

Caution: with both the trait × literacy and trait × tertiary terms in one model (spec A), the
conscientiousness × literacy term is +0.68 (p = 0.14) in 12 countries and +0.49 percentile
points (p = 0.018) in 19 countries. Education and cognitive skills overlap, so the two
complementarities are hard to separate in the smaller sample.

## Robustness of RQ2 to education × cognitive interactions (script `R/run_compl_cog_check.R`)

Conscientiousness × joint index, controls as "edu" plus:
- education × index: +1.05 (p = 0.008; RE p = 0.001), 10/12; deciles +0.62 percentile points (p < 0.001).
- education × index and all 5 trait × tertiary terms: +0.85 (p = 0.052; RE p = 0.018), 10/12;
  deciles +0.53 (p = 0.009).
Literacy and numeracy separately give the same pattern (numeracy slightly stronger). The other
traits stay close to 0. The complementarity is not an education × cognitive interaction in disguise.

## By level of education (script `R/run_rq2_level.R`), 1 December 2026

Three levels, defined in every country:
- general secondary or below: lower secondary or less, and upper secondary with no vocational field;
- secondary vocational: upper secondary with a field of study, post-secondary non-tertiary, and
  tertiary professional (ISCED 5B);
- higher education: bachelor or above.
Upper-secondary graduates count as vocational if they name a field of study (B2_Q04a = 1-15).
Against the official orientation code (B2_Q01, released in 15 of 19 countries) this rule agrees
for 97-99% of upper-secondary graduates (Italy 89%, Korea 93%), so it also classifies Estonia,
France, Canada and England, where the code is suppressed.
Controls: baseline, level, 6 education categories, literacy and literacy².
Files: `rq2_level.rds`, `rq2_level_summary.csv`, and `_decile`.

Return per SD, 12 countries, log wages (%); mean of countries:

| Trait | General secondary or below | Secondary vocational | Higher education | Voc − general (p) | Higher − general (p) |
|---|---|---|---|---|---|
| Conscientiousness | −0.21 | 2.08 | 2.34 | +2.29 (0.026) | +2.55 (0.008) |
| Extraversion | 4.85 | 2.46 | 3.47 | −2.39 (0.010) | −1.37 (0.16) |
| Emotional stability | 1.63 | 3.06 | 3.32 | +1.43 (0.17) | +1.69 (0.09) |
| Open-mindedness | −0.31 | −0.07 | −1.37 | +0.25 (0.79) | −1.06 (0.27) |
| Agreeableness | −1.69 | −1.17 | −0.90 | +0.52 (0.60) | +0.79 (0.41) |

19 countries, deciles (percentile points): conscientiousness −0.04, 1.13, 1.12 (voc − general
+1.17, p = 0.03; higher − general +1.16, p = 0.017); extraversion 2.98, 1.91, 2.15 (voc − general
−1.07, p = 0.024; higher − general −0.83, p = 0.06); open-mindedness 0.15, −0.46, −1.00 (higher −
general −1.14, p = 0.01).
Smallest groups: 126 (general, Croatia) and 148 (vocational, Portugal).
This version supersedes the "track" section above (10 countries) and an interim version that
used the 6 categories alone, in which vocational secondary could not be separated.

## Do jobs account for the differences across levels? (script `R/run_rq2_level_jobs.R`), 1 December 2026

The level model re-estimated with job characteristics added, on the same respondents:
base; occ = + occupation and sector, industry; task = + the 5 task indices; full = + experience
and tenure. Files: `rq2_level_jobs.rds`, `rq2_level_jobs_summary.csv`, and `_decile`.

| Difference from general secondary or below | base | occ | task | full |
|---|---|---|---|---|
| Conscientiousness, vocational, 12 countries (%) | +2.29 (0.026) | +2.37 (0.011) | +2.26 (0.013) | +2.27 (0.012) |
| Conscientiousness, higher, 12 countries | +2.55 (0.008) | +2.49 (0.003) | +2.26 (0.006) | +2.15 (0.009) |
| Conscientiousness, vocational, 19 countries (pp) | +1.17 (0.030) | +1.20 (0.016) | +1.16 (0.017) | +1.20 (0.013) |
| Conscientiousness, higher, 19 countries | +1.16 (0.017) | +1.03 (0.020) | +0.93 (0.030) | +0.88 (0.041) |
| Extraversion, vocational, 12 countries (%) | −2.39 (0.010) | −1.52 (0.093) | −1.57 (0.079) | −1.58 (0.074) |
| Extraversion, vocational, 19 countries (pp) | −1.07 (0.024) | −0.69 (0.133) | −0.63 (0.163) | −0.64 (0.151) |

Reading: the conscientiousness difference does not change when occupation, industry, tasks and
experience are held fixed, so it is not a difference in the kind of job. About 35-40% of the
extraversion difference goes when occupation and industry are held fixed, and the rest is no
longer significant: part of it reflects the jobs that workers without a qualification hold.
The extraversion return at the general level falls from 4.85% to 3.14% with occupation, industry
and tasks held fixed (2.98 to 1.76 percentile points in the decile sample).
