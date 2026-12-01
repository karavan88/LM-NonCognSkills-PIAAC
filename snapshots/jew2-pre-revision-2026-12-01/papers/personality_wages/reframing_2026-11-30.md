# Reframing after the Education Economics desk rejection

30 November 2026. Supersedes `rescoping_plan_2026-11-30.md` where they differ. Nothing in the
manuscript has changed. The reframing comes first; the cut to 8,000 words comes after.

Target: Journal of Education and Work, or International Journal of Manpower. Both allow
8,000 words, counting tables and references.

## 1. Aim and research questions

**Aim.** Estimate the returns to non-cognitive skills in PIAAC Cycle 2 and show where they arise.

- **RQ1.** How much of the wage return to each Big Five trait runs through education, cognitive
  skills, experience, and jobs, and how much is direct?
- **RQ2.** Do non-cognitive skills make cognitive skills pay more?

Link between the two: cognitive skills appear in both, as a channel in RQ1 and as a complement
in RQ2.

## 2. Contribution against Hanushek et al. (2015)

- Hanushek, Schwerdt, Wiederhold and Woessmann (2015; OECD WP 101) regress log wages on numeracy,
  then add schooling, occupation and industry one at a time and read the change in the
  coefficient as a channel. Adding schooling lowers the numeracy return by 43%. Within
  occupations it is 9.6%, and within industries 15.0%.
- They state that a causal interpretation remains to be established, and they name
  non-cognitive skills as a likely omitted variable.
- This paper has 3 advantages:
  - it measures the Big Five directly;
  - it treats education, occupation and the other characteristics as mediators, not controls,
    which avoids conditioning on outcomes of the trait (bad controls);
  - it decomposes the return in one step, independent of the order in which controls enter,
    with an interval for each channel.
- Hanushek et al. (2015) is in `references.bib` but not cited in the Education Economics version.

## 3. Rule for choosing mediators (short, explicit sentences)

A characteristic is a mediator if 3 conditions hold:
- personality can affect it;
- it affects wages;
- it is determined after personality has largely formed.

Education, cognitive skills, experience and tenure, occupation and sector, industry, and tasks
meet all three. Age, gender, migrant background and parental education fail the first, so they
are controls. Each block then gets one sentence on why personality affects it, with a citation.

## 4. Quantities reported

- **RQ1:** the total return per SD (the headline); the direct part as a % of the total; and the
  indirect part through each block as a % of the total.
- **RQ2:** trait × joint cognitive index (the mean of literacy and numeracy, standardized within
  country), with and without education controls. Headline: the return to cognitive skills is
  about 10–12% larger for a worker 1 SD more conscientious. That ratio holds in both samples
  and both control sets (`results_rq2check/README.md`).
  - The other 4 traits do not complement cognitive skills.
  - Openness is at most a weak substitute.
  - This contrasts with Deming (2017) and Weinberger (2014), who find social skills complement
    maths skills in the US. Verify both before citing.

## 5. Identification, in economists' terms (replaces "Methodological threats")

| Bias | Here | Response |
|---|---|---|
| Omitted variables | Early ability or family background drives both personality and wages | Pre-personality controls; Oster δ > 1 for all 5 total returns (appendix table, 1 sentence in the text) |
| Bad controls | Controlling for education or occupation removes part of the return | Treat them as mediators |
| Endogenous mediators | Unobservables drive both the mediator and wages, e.g. family connections behind both education and pay | Sequential ignorability; ρ\* sensitivity (appendix figure, 1 sentence in the text) |
| Reverse causality | Work shapes reported personality | Traits are fairly stable in working age (Cobb-Clark and Schurer 2012) |
| Measurement error | Short scales bias estimates toward zero | Split-half correction raises the estimates, so the baseline is conservative |

Oster and medsens test different arrows:
- **Oster:** a hidden factor behind both the trait and wages, which would bias the total return.
- **medsens:** a hidden factor behind both a mediator and wages, which would bias the split
  between channels.

## 6. What stays and what goes

**Main text**
- Figure 1: total returns.
- Figure 2: decomposition, with the direct part as a % of the total.
- New Figure 3: RQ2 interactions with the joint index.
- A compact sample table.
- The identification section and a short robustness paragraph.

**Appendix**
- medsens figure (the current Figure 3) and the Oster table.
- Country tables.
- Literacy and numeracy separately, and the quadrant test for RQ2.
- Task sorting (the current RQ3).
- The industry split.
- Robustness details.

**Out of the paper, or the appendix at most**
- The returns by tertiary attainment (generalized random forests, current Table 3 and Figure 4).
- The education-track analysis.
- Table 2, which repeats Figure 2.

## 7. Open decisions

1. **Industry as a mediator block.** Lean: keep it. Removing it changes the direct effects and
   means re-running everything, and Hanushek et al. also treat industry as a channel.
2. **Job demands and the match premium** (old RQ2b, Figure 5, a null result). Lean: appendix,
   1 sentence in the text.
3. **Robustness check for RQ2:** add education × cognitive interactions as controls, to show
   that conscientiousness × cognitive skill is not education × cognitive skill in disguise.
   About 10 minutes of computing.
4. **Title**, e.g. "Where do the returns to non-cognitive skills arise? Mediation and
   complementarity in PIAAC Cycle 2". Draft only.
5. **Journal:** Journal of Education and Work or International Journal of Manpower. This affects
   tone and literature more than structure.

## 8. Next steps

1. Settle the open decisions.
2. Write a one-page outline with word budgets per section and the final exhibit list.
3. Rewrite the introduction, background and identification sections around sections 1–5.
4. Then cut to 8,000 words.
