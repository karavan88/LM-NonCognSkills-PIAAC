# Field of study and the direct effect of open-mindedness, 1 December 2026

Script: `R/run_field.R`. Field of study of the highest qualification (B2_Q04a, 16 areas, plus
"no field recorded") is added to the full wage equation (5 skills, baseline controls, all 6 blocks).
Replicate weights × 10 plausible values; mean of country estimates.

| Open-mindedness | Direct effect | With field of study | Part through field |
|---|---|---|---|
| 12 countries, % per SD | −0.58 (p = 0.08) | −0.26 (p = 0.43) | −0.32 (p < 0.001), 55% |
| 18 countries, percentile points | −0.39 (p = 0.01) | −0.23 (p = 0.15) | −0.16 (p < 0.001), 42% |

The direct effects of the other 4 traits barely change (emotional stability: +0.13, p = 0.04).
Open-minded workers more often studied humanities and arts (+2.3 percentage points per SD) and
social sciences (+0.5), fields that pay less, and less often business (−1.7) and engineering (−1.0).
Korea has no raw file, so the decile sample has 18 countries. The direct effect here (−0.58) is from
the wage equation with every mediator entered individually; the mediation estimate (−0.71) uses
block indices.
Files: `field.rds`, `field_summary.csv`, and `_decile`.
