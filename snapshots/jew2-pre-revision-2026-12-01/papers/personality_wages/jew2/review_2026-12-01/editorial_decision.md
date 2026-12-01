# Editorial decision

## Decision: Major Revision

This is a simulated, field-general assessment of **Where do the returns to non-cognitive skills arise?** with the accepted subtitle **Education, job allocation and wage differences across high-income countries**. Decision date: 1 December 2026; round 1. All five cards disclose `criteria_binding_unavailable`; this decision is not a journal acceptance prediction. The separate [Journal of Education and Work fit advisory](eic_journal_fit_advisory.md) addresses venue positioning outside the scoring contract.

`calibration_status: NOT_CALIBRATED`

## Decision rationale

The manuscript has a defensible descriptive contribution: separating attainment, field of study and adult literacy exposes offsetting components concealed by an aggregate education measure. The reviewers also value the distinct earnings samples, visible country heterogeneity and plural explanations of residual wage differences. These strengths survive the requested revision.

The contract nevertheless selects Major Revision. Methodology identifies repairable gaps in central plausible-value/survey inference and documentation of the field-component transformation. Its D1 block concerns existing estimates and reproducibility, not a demand for a different dataset. EIC, methodology and domain also identify a substantive overreach: the components do not establish what credentials certify or exhaust the causal routes through education. Methodology and DA distinguish order-invariant statistical allocation from causal identification; DA further corroborates the mismatch between the cumulative sensitivity exercise and Table 2’s separate components.

These concerns require coordinated reinterpretation and targeted verification of the existing analysis. A limitations sentence alone would not repair stronger claims in the abstract, hypotheses, contribution and conclusion. No seat identifies a fatal defect, and the DA asserts no Critical issue. Rejection therefore does not follow from the contract; Minor Revision is precluded by the mandatory repairable blocks. Perspective’s local warnings do not conflict with these blocks: that seat explicitly leaves causal identification and credential theory to the designated reviewers.

The revision can preserve the research question and descriptive comparisons. REV-01–02 and REV-08 chiefly replace main-paper claims, with Figure A4 documentation in the appendix. REV-06 requires targeted re-estimation of existing results; REV-07 requires an appendix derivation and a pipeline identity check, with recomputation only if that check exposes an implementation mismatch. REV-13 and REV-16 concern appendix prose alone. Replace overstated or repeated passages, put derivations and inference detail in the appendix, and retain uncertainty. No new longitudinal data, employer linkage, institutional typology or broad new analysis programme is required.

## Contract arithmetic

| Dimension | Eligible assessed seats | Audit verdict |
|---|---|---|
| D1 methodology | R1: block, repairable | block |
| D2 domain | R2: block, repairable | block |
| D3 coherence | R1: block, repairable; DA: block, repairable | block |
| D4 interdisciplinary relevance | R3: warn | warn |
| D5 writing | EIC: warn | warn |
| D6 contribution | EIC: block, repairable | block |

F1=false; F2=true; F3=true; F4=false; F5=true; F0=false. F2 has the highest fired severity (90), selecting Major Revision. F3 uses the contract’s per-dimension eligible-seat rule; D3 has both eligible seats at block. Ineligible `not_assessed` values do not vote.

dimension_verdicts: [D1=block, D2=block, D3=block, D4=warn, D5=warn, D6=block]
fired_conditions: [F2, F3, F5]
da_critical_adjudications: []
editorial_decision=major_revision

## Blocking issues (source order)

| Issue | Evidence | Resolving items |
|---|---|---|
| Causal origins and credential interpretations exceed the decomposition | EIC W1, R1 W3, R2 W1; text: §§6.1–6.2 | REV-01, REV-02; sensitivity scope in REV-08 |
| Central inference does not apply the plausible-value/design treatment used elsewhere | R1 W1; text: §4.1, “All other standard errors follow the PIAAC design.” | REV-06 |
| Field-component adjustment and additive identity are not reconciled | R1 W2; absence: §4.1 equations 2–3 and field transformation | REV-07 |

## Agreement and differences

**[CONSENSUS-3] SC-2 / REV-02:** EIC W1, R1 W3 and R2 W1 agree that attainment plus adult literacy does not identify what credentials certify. R3 is silent on this claim. DA M2 corroborates it without adding a vote.

**[CORROBORATED] SC-1 / REV-01:** EIC W1 and R1 W3 support descriptive reframing of alleged origins; R2 and R3 are not counted as agreeing on the specific causal-ordering claim. DA M1 corroborates it. **[CORROBORATED] SC-10 / REV-10:** R1 W6 and R3 W2 reject the blanket conservative-bias conclusion; EIC and R2 are silent.

**[SINGLE-REVIEWER]:** EIC supplies SC-3–SC-5; R1 supplies SC-6–SC-9 and SC-11–SC-12; R2 supplies SC-13; R3 supplies SC-14–SC-16. SC-8 is DA-corroborated by M3; R1 and DA both label it Major. Every other seat’s silence remains silence. The [traceability inventory](synthesis_traceability.md) records exact counts and sources.

**Disagreement:** no explicit non-DA conflict about existence, remedy or severity is recorded. Different dimension scores reflect different eligibility and scope, not a split to be arbitrated. There is no CONSENSUS-4 finding and no DA-Critical adjudication. Confidence is transported disclosure, not a voting weight.

## Required Revisions

| Transport ref | Revision item | Severity | Source | Cost scope | Bounded consequence |
|---|---|---|---|---|---|
| R1 | Define components as conditional associations, not identified origins | major | EIC, R1, DA | section: Abstract; §§1, 2.3, 4.1–4.2, 6–7 | claim_scope_unsupported |
| R2 | Do not infer what qualifications certify from attainment and literacy components | major | EIC, R1, R2, DA | section: Abstract; §§1, 2.3, 6.1 and 7 | claim_scope_unsupported |
| R3 | Repair plausible-value and survey-design inference for the central decomposition | major | R1 | re_analysis: §4.1; Table 2; Appendix Tables A2–A5 | method_reproducibility_unresolved |
| R4 | Document and verify the adjusted field component and additive identity | major | R1 | re_analysis: §4.1 equations 2–3; Table 2; Appendix J/Table A18 | method_reproducibility_unresolved |
| R5 | Bound the mediation-sensitivity claim to its cumulative-model estimand | major | R1, DA | section: §§5.4 and 6.2; Appendix G/Figure A4 | claim_scope_unsupported |

R and S numbers are transport references in immutable source order, not a suggested work sequence. Required items are editorial conditions for addressing this decision; author choices remain separate.

**R1: Define components as conditional associations, not identified origins (REV-01; SC-1)**
- **Problem**: Define components as conditional associations, not identified origins.
- **Source**: EIC W1; R1 W3; DA M1. Severity: major; confidence: 5/5 — editorial assessment of the claimed contribution against the manuscript's own limits.
- **Evidence**: text: §6.1, “What a qualification certifies for these workers is persistence more than tested skill.”
- **Requirement**: Define total/direct/indirect labels as statistical terminology and describe education/jobs shares as allocations under the joint model. Explain that an education-to-job pathway need not be allocated wholly to education; retain order invariance without calling it identification.
- **Acceptance criteria**: Abstract, hypotheses, contribution, discussion and conclusion consistently describe conditional associations; no share is presented as an exhaustive causal origin.
- **Scope and consequence**: `section` — Abstract; §§1, 2.3, 4.1–4.2, 6–7; `claim_scope_unsupported` at that surface.

**R2: Do not infer what qualifications certify from attainment and literacy components (REV-02; SC-2)**
- **Problem**: Do not infer what qualifications certify from attainment and literacy components.
- **Source**: EIC W1; R1 W3; R2 W1; DA M2. Severity: major; confidence: 5/5 — editorial assessment of the claimed contribution against the manuscript's own limits.
- **Evidence**: text: §6.1, “What a qualification certifies for these workers is persistence more than tested skill.”
- **Requirement**: Replace persistence/signalling conclusions with the opposite-signed attainment and assessed-adult-literacy components. State that literacy does not exhaust productive skills, that education in total is an analytical grouping, and that H3a–H3c distinguish components rather than adjudicate credential theories. Retain skill formation, signalling and credential closure as alternatives using existing sources.
- **Acceptance criteria**: The certification claim is removed across headline passages; literacy scope and the limits of theory discrimination are explicit without changing the descriptive result.
- **Scope and consequence**: `section` — Abstract; §§1, 2.3, 6.1 and 7; `claim_scope_unsupported` at that surface.

**R3: Repair plausible-value and survey-design inference for the central decomposition (REV-06; SC-6)**
- **Problem**: Repair plausible-value and survey-design inference for the central decomposition.
- **Source**: R1 W1. Severity: major; confidence: 5/5 — PIAAC variance estimation and generated-regressor inference.
- **Evidence**: text: §4.1, "All other standard errors follow the PIAAC design."
- **Requirement**: Recalculate the existing decomposition separately by literacy plausible value and appropriate replicate weights, repeating index construction and combining component vectors/covariances. Verify propagation of generated-index uncertainty rather than presuming a code error; document country-mean variance and replace affected intervals/stars. Put implementation detail in the appendix.
- **Acceptance criteria**: The algorithm accounts for sampling and plausible-value uncertainty, documents generated-index/component covariance and country averaging, and reproduces updated central estimates and inference; no direction of estimate or interval change is assumed.
- **Scope and consequence**: `re_analysis` — §4.1; Table 2; Appendix Tables A2–A5; `method_reproducibility_unresolved` at that surface.

**R4: Document and verify the adjusted field component and additive identity (REV-07; SC-7)**
- **Problem**: Document and verify the adjusted field component and additive identity.
- **Source**: R1 W2. Severity: major; confidence: 5/5 — linear projection decompositions.
- **Evidence**: absence: §4.1 equations 2–3 and field-of-study paragraph
- **Requirement**: Supply actual field-index and conditioning equations, including any residualisation or reassignment to attainment. Derive and check that components reproduce the same reduced-form coefficient on identical respondents and weights before simulation. Clarify whether A18 is explanatory rather than a Table 2 constituent.
- **Acceptance criteria**: An appendix derivation and numerical identity check reconcile the implemented field transformation with Equation 3; this resolves a documentation gap without asserting estimates currently fail to add up.
- **Scope and consequence**: `re_analysis` — §4.1 equations 2–3; Table 2; Appendix J/Table A18; `method_reproducibility_unresolved` at that surface.

**R5: Bound the mediation-sensitivity claim to its cumulative-model estimand (REV-08; SC-8)**
- **Problem**: Bound the mediation-sensitivity claim to its cumulative-model estimand.
- **Source**: R1 W4; DA M3. Severity: major; confidence: 5/5 — mediation sensitivity estimands.
- **Evidence**: figure: Figure A4, cumulative-block panels and caption, with the immediately preceding Appendix G model description.
- **Requirement**: Identify the Figure A4 treatment, outcome, conditioning set, index construction and country aggregation. Restrict its robustness statement to cumulative mediator-index models and state that it does not validate Table 2’s separate components or opposite signs.
- **Acceptance criteria**: The caption/appendix identify the analysed trait and model, and main-text claims no longer extend the cumulative diagnostic to separate channels; a matching new sensitivity analysis is unnecessary when claims are narrowed.
- **Scope and consequence**: `section` — §§5.4 and 6.2; Appendix G/Figure A4; `claim_scope_unsupported` at that surface.

## Suggested Revisions

| Transport ref | Revision item | Severity | Source | Cost scope | Bounded consequence |
|---|---|---|---|---|---|
| S1 | Distinguish country means from universal national patterns | minor | EIC | sentence: §6.1 and Appendix Table A2 | interpretive_ambiguity_remains |
| S2 | Repair identification cross-references | minor | EIC | sentence: §§1, 6.1 and 6.2 | reader_traceability_reduced |
| S3 | Release word space by removing repeated results | minor | EIC | section: §§1, 6 and 7 | editorial_conformance_unmet |
| S4 | Label auxiliary robustness specifications accurately | minor | R1 | section: §5.4; Tables A7–A8 and A12; Figure A1 | interpretive_ambiguity_remains |
| S5 | Restrict the split-half correction to the evidence and assumptions supplied | minor | R1, R3 | section: §§4.2, 5.4 and 6.2; Appendix Figure A1 | claim_scope_unsupported |
| S6 | Interpret interaction checks as auxiliary descriptive evidence | minor | R1 | section: §5.4 and Table A14 | interpretive_ambiguity_remains |
| S7 | Qualify and document pooled coefficient-stability sensitivity | minor | R1 | section: §5.4; Table A13 | method_reproducibility_unresolved |
| S8 | Rename supplementary education groups to match their membership | minor | R2 | sentence: Appendix K; Tables A19–A20 | interpretive_ambiguity_remains |
| S9 | Define broad personality traits without assuming proficiency or productivity | minor | R3 | sentence: §1 opening paragraph and §3 | interpretive_ambiguity_remains |
| S10 | Limit task-sorting generalisation to the replicated patterns | minor | R3 | sentence: §5.2; Appendix Tables A16–A17 | claim_scope_unsupported |
| S11 | Keep tenure comparisons agnostic about selection versus prior change | minor | R3 | sentence: Appendix I before Table A17 | claim_scope_unsupported |

**S1: Distinguish country means from universal national patterns (REV-03; SC-3)**
Describe the ordering as an average of country estimates and acknowledge varying signs and rankings; define the comparison as harmonised description, without attributing differences to institutions.
- Source: EIC W2; severity: minor; confidence: 5/5 — comparison of the claim with displayed country estimates.
- Evidence: text: §6.1, “a common instrument shows that the order holds across countries.”
- Check: The sentence no longer asserts that the ordering holds in every country.
- Obligation: `should_fix`; scope: `sentence` — §6.1 and Appendix Table A2; consequence: `interpretive_ambiguity_remains`.

**S2: Repair identification cross-references (REV-04; SC-4)**
Replace incorrect references to Section 4.3 with the actual identification section, preferably through generated cross-references.
- Source: EIC W3; severity: minor; confidence: 5/5 — direct section-number check.
- Evidence: text: §6.2, “The estimates are causal only under the assumptions of Section 4.3”.
- Check: Every identification reference resolves to §4.2 in the rendered manuscript.
- Obligation: `should_fix`; scope: `sentence` — §§1, 6.1 and 6.2; consequence: `reader_traceability_reduced`.

**S3: Release word space by removing repeated results (REV-05; SC-5)**
Keep detailed estimates in §5/Table 2, shorten the introduction preview and replace discussion/conclusion recaps with bounded implications. Preserve uncertainty and sensitivity qualifications; recount main text and abstract under the existing convention.
- Source: EIC W4; severity: minor; confidence: 5/5 — comparison of the introduction, results, discussion and conclusion.
- Evidence: text: §7, “The total returns range from 3.9% per SD for emotional stability to −0.7% for agreeableness.”
- Check: The revised main-paper count stays at or below 8,000 and abstract at or below 198 words, with uncertainty retained; proposed cuts are verified rather than assumed.
- Obligation: `should_fix`; scope: `section` — §§1, 6 and 7; consequence: `editorial_conformance_unmet`.

**S4: Label auxiliary robustness specifications accurately (REV-09; SC-9)**
Identify six- versus seven-block models, six versus seven education categories, and Figure A1’s adjusted regression estimand. Correct the A8 note and describe the extraversion reallocation under supervision. Update an existing check only if retaining a robustness claim for the final seven-block specification.
- Source: R1 W5; severity: minor; confidence: 5/5 — comparison of stated specifications and reported cells.
- Evidence: table: Table A7, six-block model note and occupation/sector rows; Table A8, six-block note; Table A12, education categories and six-block note.
- Check: Each auxiliary result is tied to its actual specification; no general claim masks the occupation/sector change from 0.30 to 0.76 or treats auxiliary results as tests of every central component.
- Obligation: `should_fix`; scope: `section` — §5.4; Tables A7–A8 and A12; Figure A1; consequence: `interpretive_ambiguity_remains`.

**S5: Restrict the split-half correction to the evidence and assumptions supplied (REV-10; SC-10)**
Replace blanket conservative-bias language with the seven-country adjusted-extraversion finding under parallel-item assumptions. State reconstruction, scaling, cross-half error independence and exclusion assumptions in the appendix; retain uncertainty for other traits, decomposition products and interactions.
- Source: R1 W6; R3 W2; severity: minor; confidence: 4/5 — errors-in-variables interpretation, without item-level validation.
- Evidence: text: §5.4, "The main estimates, and still more the interactions, are therefore conservative."
- Check: No passage claims that all estimates are lower bounds; the specific correction and its assumptions are reproducible and its scope is explicit.
- Obligation: `should_fix`; scope: `section` — §§4.2, 5.4 and 6.2; Appendix Figure A1; consequence: `claim_scope_unsupported`.

**S6: Interpret interaction checks as auxiliary descriptive evidence (REV-11; SC-11)**
Call Table A14 an exploratory auxiliary specification, identifying its omitted field/job blocks and joint literacy–numeracy index. Retain the additive decomposition as a descriptive approximation, without treating nonsignificance as constancy or projection components as identified average causal effects.
- Source: R1 W7; severity: minor; confidence: 4/5 — linear projection interpretation under omitted interactions.
- Evidence: table: Table A14, model-definition note and conscientiousness interaction rows, Panels A and B.
- Check: The main text distinguishes exploratory heterogeneity checks from the complete mediation model and does not infer a causal averaging property.
- Obligation: `should_fix`; scope: `section` — §5.4 and Table A14; consequence: `interpretive_ambiguity_remains`.

**S7: Qualify and document pooled coefficient-stability sensitivity (REV-12; SC-12)**
Name the pooled country-demeaned sensitivity estimand and proportional-selection assumption, replace pass/fail language with conditional results, and report short/long R-squared and the bounded maximum in the appendix. Preserve the reported sensitivity of agreeableness to the alternative bound.
- Source: R1 W8; severity: minor; confidence: 4/5 — selection-sensitivity estimands.
- Evidence: table: Table A13, pooled-sample delta note and country-specific sign-retention column.
- Check: Readers can reproduce the sensitivity inputs and distinguish pooled conditional evidence from country-mean claims; negative delta is not treated as excluding all confounding.
- Obligation: `should_fix`; scope: `section` — §5.4; Table A13; consequence: `method_reproducibility_unresolved`.

**S8: Rename supplementary education groups to match their membership (REV-13; SC-13)**
Use labels such as vocational/professional below bachelor and bachelor or above, retaining constituent categories. Do not frame the contrast as purely vocational versus general schooling; leave the main seven-category model intact.
- Source: R2 W2; severity: minor; confidence: 5/5 — the inconsistency is explicit in the manuscript's own category definition.
- Evidence: text: Appendix §K, “secondary vocational education (vocational upper secondary, post-secondary non-tertiary and professional tertiary programmes)”
- Check: Appendix prose and table labels consistently reflect post-secondary/professional tertiary membership and the bachelor threshold.
- Obligation: `should_fix`; scope: `sentence` — Appendix K; Tables A19–A20; consequence: `interpretive_ambiguity_remains`.

**S9: Define broad personality traits without assuming proficiency or productivity (REV-14; SC-14)**
Define non-cognitive skills here as Big Five personality traits measured as broad dispositions rather than task proficiency. Present malleability as a literature proposition, not a finding of the adult wage observations.
- Source: R3 W1; severity: minor; confidence: 5/5 — personality measurement and construct interpretation.
- Evidence: text: §1, opening paragraph, "because they raise productivity in school and at work"
- Check: The opening definition does not make productivity or trainability intrinsic measured properties of all five domains.
- Obligation: `should_fix`; scope: `sentence` — §1 opening paragraph and §3; consequence: `interpretive_ambiguity_remains`.

**S10: Limit task-sorting generalisation to the replicated patterns (REV-15; SC-15)**
Name extraversion/influencing and open-mindedness/learning as the replicated patterns; avoid a statement covering all five matches. Briefly distinguish sorting from the absence of a clear positive match premium in A16 without claiming complementarity is absent.
- Source: R3 W3; severity: minor; confidence: 5/5 — occupational task and personality interpretation.
- Evidence: text: §5.2, tasks paragraph, "Workers perform the tasks associated with their traits."
- Check: The text preserves the two supported examples and does not generalise over the emotional-stability sign change or insignificant agreeableness/cooperation job-cell association.
- Obligation: `should_fix`; scope: `sentence` — §5.2; Appendix Tables A16–A17; consequence: `claim_scope_unsupported`.

**S11: Keep tenure comparisons agnostic about selection versus prior change (REV-16; SC-16)**
State that the cross-sectional tenure pattern is compatible with selection into current jobs but cannot distinguish selection from prior personality change.
- Source: R3 W4; severity: minor; confidence: 4/5 — longitudinal personality and occupational selection interpretation.
- Evidence: text: Appendix §I, before Table A17, "more consistent with selection into jobs"
- Check: The tenure interpretation does not treat an insignificant interaction as ruling out adaptation or prior educational/job influences.
- Obligation: `should_fix`; scope: `sentence` — Appendix I before Table A17; consequence: `claim_scope_unsupported`.

## Revision boundaries and delivery

The [immutable roadmap](revision_roadmap.json) contains 16 source-ordered items: 5 must-fix and 11 should-fix. It binds the exact review-base and manifest hashes, transports every finding’s severity, anchor and confidence, and preserves corroborating metadata. Its block targets refer to the read-only review evidence; they grant no authority to alter the QMD. No author triage, schedule, work ranking or acceptance probability is inferred.

The supplied count is 7,993 words and the abstract 198. Use substitutions and delete repeated results before adding essential qualifications; do not remove uncertainty to fit the ceiling. The separate fit advisory proposes budgets of approximately 7,908 words with the optional linkage or 7,848 without it; these are planning estimates, not verified revised counts. The accepted subtitle is a production synchronisation, not an unresolved substantive objection.

Respond to each required and suggested item using the revision-response template, giving changes or reasoned disagreement and updated locations. A revised version needs re-review. No journal-supplied deadline was provided. The ten bounded Cochran-Q arithmetic receipts report compatibility at printed precision; they neither establish an arithmetic mismatch nor certify the remaining analyses or underlying code.

## Full reviewer reports

[EIC](eic_phase2.md) · [Methodology](methodology_phase2.md) · [Domain](domain_phase2.md) · [Perspective](perspective_phase2.md) · [Devil’s Advocate](da_phase2.md). Individual overall recommendations and report-level confidence scores were not supplied by the sprint grammar; the dimension judgments and per-finding confidence remain authoritative.

The [machine report adapter](report.json) preserves criterion judgments and the provenance carrier. Its [adapter note](report_adapter_note.md) records the general Schema 6/DA coverage-receipt mismatch; full Schema 6 conformance is not claimed.

## Review Panel Provenance (#540/#740)

- Typed artifact: [panel_provenance.json](panel_provenance.json)
- Artifact SHA-256: `49c21db05ed9d184adb34d17594619bb66b2908d9b2e164562377fa0fe0d4698`
- Panel ID: `jew2-2026-12-01-round1`
- Normalized manifest SHA-256: `390f12ced6af93f4aeaa7d1e01d94f8774a3484f4ead66efb44dfe733acc69d1`
- Execution topology SHA-256: `8895570c8806c0bde409128d54e4d4356c4c5c7115a8043ce7bdf44ece19cc58`
- Fresh-context scope: `within_panel_attempt_only`; this does not compare retries or prior rounds.

| Seat | Role | Actor | Context | Peer outputs visible | Model family | Provider | Human reviewer |
|---|---|---|---|---|---|---|---|
| EIC | eic | model | /root/eic | false | unknown | unknown | none (model actor) |
| R1 | methodology | model | /root/methodology | false | unknown | unknown | none (model actor) |
| R2 | domain | model | /root/domain | false | unknown | unknown | none (model actor) |
| R3 | perspective | model | /root/perspective | false | unknown | unknown | none (model actor) |
| DA | da | model | /root/da | false | unknown | unknown | none (model actor) |

| Provenance axis | Status |
|---|---|
| blind_to_peer_outputs | true |
| fresh_context | true |
| human_distinct | false |
| model_family_distinct | unknown |
| provider_distinct | unknown |
| role_separated | true |

Binary independence claim: not computed from personas or role diversity.

Model-family provenance is incomplete; cross-family separation is unknown, so correlated-error risk cannot be ruled out.

## Attachment: Suggested-Reference Check (advisory, #1001)

Suggested-reference check (script output, not a reviewer finding; #1001)
Seats read: R2, R3 (partial).

| Seat | # | Reference | Result |
|---|---|---|---|
| R2 | 1 | Bills, D. B. (2003) "Credentials, Signals, and Screens: Explaining the Relationship Between Schooling and Job Assignment" doi:10.3102/00346543073004441 | Not checked: an index that could settle it did not answer |
| R2 | 2 | OECD (2024) "Do Adults Have the Skills They Need to Thrive in a Changing World? Survey of Adult Skills 2023" | Not checked: an index that could settle it did not answer |
| R3 | 1 | Soto, C. J. et al. (2017) "Short and extra-short forms of the Big Five Inventory–2: The BFI-2-S and BFI-2-XS" doi:10.1016/j.jrp.2017.02.004 | Not checked: an index that could settle it did not answer |
| R3 | 2 | Gillen, B. et al. (2019) "Experimenting with Measurement Error: Techniques with Applications to the Caltech Cohort Study" doi:10.1086/701681 | Not checked: an index that could settle it did not answer |

"Found" means an index holds a record with this DOI or arXiv ID and title, or with this title. It does not show that the work supports the recommendation, or that the authors and year are right.

## Attachment: Reviewer Claim Check (advisory, #1002)

Input transport disclosure: the audit agent loaded the exact generated prompt through local read tools, then judged it without additional sources. This adapts the strict tool-free invocation; it does not change the decision or roadmap.

## Attachment: Reviewer Claim Check (advisory, #1002)

The judge answered 21 of 21 findings from 5 reviewers: it marked 0 as contradicted, and 7 cannot be checked from the manuscript alone.

The author decides what to do with each row. This check does not change the decision, the consensus counts, or the Revision Roadmap. The judge is the session model; as this judge, the #1002 contrast test passed Claude Opus 5.5 and Claude Fable 5.1 (gpt-6-astra and Gemini 4 Argon passed it in part one, through other transports); other models are untested.

## Attachment: Acronym Check (advisory, #849)

### Acronym check (advisory; no reply needed)
Coverage: body (partial)
Not in this input: English abstract, Chinese abstract.
Not checked:
- Body, line 749: PIAAC (the initials before its parentheses do not spell it)

| Scope | Line | Rule | Acronym | Uses |
|---|---|---|---|---|
| Body | 110 | Not defined | RQ1 | 1 |
| Body | 150 | Not defined | RQ2 | 1 |
| Body | 184 | Not defined | RQ3 | 2 |
| Body | 222 | Not defined | ISIC | 4 |
| Body | 729 | Not defined | AI | 1 |
| Body | 749 | Not defined | OECD | 8 |
| Body | 776 | Not defined | SERIE | 1 |
| Body | 780 | Not defined | NJ | 2 |
| Body | 878 | Not defined | LABOUR | 1 |
| Body | 924 | Not defined | BFI | 2 |
| Body | 924 | Not defined | XS | 1 |
| Body | 1375 | Not defined | ISCO | 2 |
| Body | 1407 | Not defined | IV | 1 |
| Body | 1652 | Not defined | POL | 4 |
| Body | 1653 | Not defined | IRL | 4 |
| Body | 1653 | Not defined | LTU | 4 |
| Body | 1654 | Not defined | ESP | 4 |
| Body | 1655 | Not defined | CZE | 4 |
| Body | 1656 | Not defined | ITA | 4 |
| Body | 1659 | Not defined | LVA | 4 |
| Body | 1660 | Not defined | CHL | 4 |
| Body | 1661 | Not defined | EST | 4 |
| Body | 1661 | Not defined | FRA | 4 |
| Body | 1662 | Not defined | HRV | 4 |
| Body | 1664 | Not defined | NZL | 4 |
| Body | 1687 | Not defined | PRT | 2 |
| Body | 1690 | Not defined | KOR | 2 |
| Body | 1692 | Not defined | SGP | 2 |
| Body | 1693 | Not defined | BEL | 2 |
| Body | 1694 | Not defined | CAN | 2 |
| Body | 1694 | Not defined | HUN | 2 |
| Body | 1698 | Not defined | GBR | 2 |
| Body | 2102 | Not defined | ICT | 1 |
