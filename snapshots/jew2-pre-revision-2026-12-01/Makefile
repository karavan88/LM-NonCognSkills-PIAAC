# Reproducible workflow for the PIAAC personality projects.
#
#   make data                 prepare the analysis data for every eligible country (02_derived/)
#   make paper                render the default paper on the real data
#   make paper PAPER=<name>   render papers/<name>/manuscript
#   make demo                 render the paper on fake data (checks the code, needs no PIAAC files)
#   make refresh              throw away cached estimates of the paper and render again
#   make new-paper NAME=x     scaffold papers/x from papers/_template
#   make check                confirm R, Quarto and the R packages are available
#
# Estimates are cached in papers/<name>/results/ and rendered documents go to
# papers/<name>/output/.

PAPER ?= personality_wages
CORES ?= 6
MANUSCRIPT := papers/$(PAPER)/manuscript
QUARTO_ARGS ?=

.PHONY: article data paper demo refresh new-paper check clean-results skills-mismatch skills-mismatch-render objective-mismatch objective-mismatch-render job-satisfaction job-satisfaction-render

# Job satisfaction: personality and reference wages (raw import, no 02_derived).
job-satisfaction:
	CORES=$(CORES) sh papers/job_satisfaction/R/run_all.sh

job-satisfaction-render:
	Rscript papers/job_satisfaction/R/07_collect.R
	sh papers/job_satisfaction/R/make_submission.sh

objective-mismatch:
	PIAAC_CORES=$(CORES) Rscript papers/education_occupation_mismatch/R/run.R
	PIAAC_CORES=$(CORES) Rscript papers/education_occupation_mismatch/R/logistic.R
	Rscript papers/education_occupation_mismatch/R/validate.R
	quarto render papers/education_occupation_mismatch/manuscript

objective-mismatch-render:
	quarto render papers/education_occupation_mismatch/manuscript

# This project requires employees without the wage paper's earnings restrictions.
skills-mismatch:
	Rscript papers/skills_mismatch/R/audit.R
	PIAAC_CORES=$(CORES) Rscript papers/skills_mismatch/R/analyse.R
	PIAAC_CORES=$(CORES) Rscript papers/skills_mismatch/R/logistic_check.R
	Rscript papers/skills_mismatch/R/validate.R
	quarto render papers/skills_mismatch/manuscript

skills-mismatch-render:
	quarto render papers/skills_mismatch/manuscript

data:
	Rscript R/01_build_country_data.R

paper: data
	PIAAC_CORES=$(CORES) quarto render $(MANUSCRIPT) $(QUARTO_ARGS)

demo:
	PIAAC_CORES=$(CORES) quarto render $(MANUSCRIPT) -P demo:true -P n_pv:2 -P demo_countries:4 -P sims:100 -P power_sims:20 --output-dir ../output_demo

refresh: clean-results paper

clean-results:
	rm -f papers/$(PAPER)/results/*.rds

new-paper:
	@test -n "$(NAME)" || (echo "usage: make new-paper NAME=my_paper" && exit 1)
	Rscript tools/new_paper.R $(NAME)

check:
	Rscript tools/check_environment.R

.PHONY: childhood-wages childhood-wages-render
childhood-wages:
	Rscript papers/childhood_wage_gaps/R/run.R
	Rscript papers/childhood_wage_gaps/R/validate.R
	quarto render papers/childhood_wage_gaps/manuscript

childhood-wages-render:
	quarto render papers/childhood_wage_gaps/manuscript

# Journal article (Journal of Applied Economics draft), papers/personality_wages.
#   make article-estimates   the article's own estimates (RQ1-RQ4, sensitivity) -> results/art_*.rds
#   make article-validate    cross-checks against survey, metafor, mediation and sensemakr
#   make sample-flow         stage counts for Table 1 from the public-use files -> results/sample_flow.csv
#   make article             render the PDF (primary) and HTML to papers/personality_wages/output/
# `make article` reads cached results only; it also needs the results of `make paper`
# (rv_M0, rv_M1, m1, rob_*). Set PIAAC_REFRESH=1 to recompute cached article estimates.
.PHONY: article-estimates article-validate sample-flow
article-estimates:
	PIAAC_CORES=$(CORES) Rscript papers/personality_wages/R/run_article.R

article-validate:
	Rscript papers/personality_wages/R/validate_article.R

sample-flow:
	Rscript papers/personality_wages/R/sample_flow.R

article:
	cd papers/personality_wages/manuscript && quarto render personality_wages_article.qmd --to pdf && quarto render personality_wages_article.qmd --to html
