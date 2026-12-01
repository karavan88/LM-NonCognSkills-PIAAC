# Oster (2019) coefficient-stability bounds, 30 November 2026

Run after the Education Economics desk decision, which asked for Oster bounds instead of
the robustness values of Figure 3(b). Script: `R/run_oster.R` (reads the submission data in
`piaac-ncs-wages-mediation/data/`; nothing in the main pipeline changed).

Short regression: log wage on the trait and the other 4 traits. Long regression: adds W.
delta = how strongly unobservables would have to be related to the trait, relative to W, to
make the return 0 (delta < 0: W moves the estimate away from zero). beta* = return at delta = 1.
Pooled: 12 countries, country dummies, wages demeaned within country, equal country weights.

Files: `oster.rds` (country × trait × spec × R_max), `oster_pooled.rds`, `oster_summary.csv`,
and the same with `_decile` for the 19-country decile sample.

## 12 countries, log wages, R_max = 1.3 R̃ (Oster's rule); % per SD

| W | Trait | β̃ (mean) | β* (mean) | countries keeping sign | pooled δ |
|---|---|---|---|---|---|
| Baseline (Figure 1) | Extraversion | 2.90 | 2.98 | 11/12 | −85 |
| | Conscientiousness | 2.11 | 2.41 | 8/12 | −5.1 |
| | Openness | 2.05 | 1.52 | 8/12 | 4.7 |
| | Emotional stability | 3.93 | 2.81 | 11/12 | 3.3 |
| | Agreeableness | −0.76 | −0.14 | 7/12 | 2.0 |
| + education, literacy | Extraversion | 3.43 | 3.68 | 12/12 | −17 |
| | Conscientiousness | 1.93 | 2.08 | 11/12 | −8.7 |
| | Emotional stability | 2.36 | 0.84 | 8/12 | 1.7 |
| | Agreeableness | −1.17 | −0.80 | 9/12 | 4.7 |
| All 6 blocks (direct) | Extraversion | 2.15 | 1.92 | 11/12 | 8.2 |
| | Conscientiousness | 1.10 | 0.94 | 11/12 | 18 |
| | Emotional stability | 2.31 | 0.74 | 9/12 | 1.6 |
| | Agreeableness | −0.76 | −0.23 | 6/12 | 1.3 |

With R_max = 2 R̃ the pooled δ for the baseline returns is: extraversion −27, conscientiousness
−1.6, openness 1.5, emotional stability 1.1, agreeableness 0.6. For the direct effects:
extraversion 2.5, conscientiousness 5.5, emotional stability 0.47, agreeableness 0.40.
Openness net of education is about 0 and turns more negative under the bounds.
The 19-country decile sample gives the same pattern.

Caveats: point estimates only (no replicate-weight SEs); literacy is the mean of the 10 PVs.
Oster's framework assumes W is determined before the trait affects wages. That holds for the
baseline controls but not for education, occupation or industry, so the "hc" and "direct" rows
check how stable the coefficients are, not how strong a causal claim the mediation can make.
