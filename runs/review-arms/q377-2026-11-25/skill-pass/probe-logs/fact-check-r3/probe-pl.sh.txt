set -euo pipefail; source "$1/scripts/lib/board-collect.sh"; source "$1/scripts/lib/board-answer.sh"
REG="$2/reg-pl"; printf '# c\n\n/x/alpha/\n  /y/alpha  \n/z/beta\n/x/gamma\n' > "$REG"
for PROJ in alpha /x/alpha/ /x/alpha beta gamma nope; do project_line; echo "PROJ=$PROJ P=[$P] M=$M"; done
