#!/bin/bash
# Render the Russian talk (the IJM manuscript and appendix).
# The deck only reads saved results in papers/personality_wages/results*; it runs no analysis.
#
# If the default R has no knitr (R 4.6 was installed on 23 Nov 2026 without it), the script runs
# R 4.4 through a temporary launcher instead, without changing the R installation.
set -e
cd "$(dirname "$0")"
export LC_ALL=en_US.UTF-8 LANG=en_US.UTF-8

if ! Rscript -e 'quit(status = !requireNamespace("knitr", quietly = TRUE))' >/dev/null 2>&1; then
  R44=/Library/Frameworks/R.framework/Versions/4.4-arm64/Resources
  [ -x "$R44/bin/R" ] || { echo "knitr is missing and R 4.4 is not installed"; exit 1; }
  TMP=$(mktemp -d)
  # R's launcher hard-codes the Current framework; point it at 4.4
  sed "s#^R_HOME_DIR=.*#R_HOME_DIR=$R44#" "$R44/bin/R" > "$TMP/R"; chmod +x "$TMP/R"
  cat > "$TMP/Rscript" <<EOF
#!/bin/bash
case "\$1" in
  --version) exec "$TMP/R" --version ;;
  -e) shift; exec "$TMP/R" --no-echo --no-restore -e "\$1" ;;
  *) f="\$1"; shift; exec "$TMP/R" --no-echo --no-restore --file="\$f" --args "\$@" ;;
esac
EOF
  chmod +x "$TMP/Rscript"
  export QUARTO_R="$TMP/Rscript"
  echo "Using R 4.4 (knitr is not installed for the default R)"
fi

files=("$@"); [ ${#files[@]} -eq 0 ] && files=(jew2_ncs_wages.qmd jew2_appendix.qmd)
for f in "${files[@]}"; do for t in docx pdf; do quarto render "$f" --to "$t"; done; done
