import sys
def edit(s):
    def rep(old, new):
        nonlocal s
        assert s.count(old) == 1, (s.count(old), old[:80]); s = s.replace(old, new)
    # literature: keep Brencic-McGee and Nandi-Nicoletti, drop the two weaker additions
    rep(" @izadi2024 report a similar link between extraversion and work experience in Finnish register data.", "")
    rep(", sorting on tasks with little evidence of task-specific wage returns, whereas @denissen2018 find higher income where personality fits the job.", ", sorting on tasks with little evidence of task-specific wage returns.")
    # shorter disclosure of the reconstructed half
    rep("The public-use files give only the 3-item and 6-item scores, so the second half is reconstructed from them under the assumption of parallel items, and the check is approximate.",
        "The second half is reconstructed from the published 3-item and 6-item scores under parallel items, so the check is approximate.")
    # cell rules go to the appendix note
    rep(" Co-worker cells need at least 15 respondents; broad job cells fall back from occupation × sector × establishment size to occupation × sector and then to occupation;", ";")
    rep("or from the respondent (B).;", "or from the respondent (B);")
    # repeated or organisational-behaviour material
    rep(" Trait activation theory explains how work demands can affect the expression of a trait and its relevance to performance [@tett2003]. Supervisors exercise discretion in evaluating performance and setting pay, including in firms that describe themselves as meritocratic [@castilla2008; @castilla2010]. Workers may also negotiate their compensation [@babcock2003].", "")
    rep("[@spence1973; @bills2003; @rivera2012]", "[@spence1973; @bills2003]")
    rep("Person–job fit research predicts that congruence between a person and the demands of the job is rewarded, but meta-analytic evidence covers satisfaction, commitment and rated performance rather than pay [@kristof2005]. ", "")
    rep(" This is what the personality literature leads one to expect [@poropat2009; @moutafi2004], and it is also a credential effect in the sense of @collins1979: conscientiousness is converted into qualifications more fully than into cognitive skills.", "")
    return s
for fn in sys.argv[1:]:
    src = open(fn, encoding="utf-8").read(); out = edit(src); open(fn, "w", encoding="utf-8").write(out); print("trimmed", fn)
