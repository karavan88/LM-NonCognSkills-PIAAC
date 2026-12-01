# Schema 6 adapter limitation

`report.json` follows the documented Schema 6 field layout in `shared/handoff_schemas.md`; it is not claimed to pass a complete closed Schema 6 validator. The closed roadmap and provenance carrier are separately validated.

The sprint DA report supplies findings only and no typed strengths or empty-strength Coverage Receipt. Its `strengths` is empty and no receipt has been fabricated; this is a known mismatch with the general Schema 6 current-report coverage requirement. All five original cards remain authoritative. The package-level `consensus: CONSENSUS-3` names SC-2 only, not a panel-wide recommendation or a vote-based decision. Original dimension scores are copied unchanged; criterion sources identify the exact contract/dimension. Evidence arrays point to that seat’s findings, while precise per-dimension attribution remains in its source report.
