#!/bin/zsh
# Runs added after the pre-submission review (December 2026), on every chunk,
# resumable; then merge. See the header of 02_classify_scenarios.R:
#   S150, S150c, T150p   S as the SOLUS product holds it (to 150 cm; contacts; point depths)
#   H_nodiag, Z12_diag   the NASIS diagnostic features switched off in H and on in Z12
#   Z12_no_col, Z12_no_bs, Z12_no_desgfilms   further ablation contrasts
# Pedons whose input a contrast does not change keep the published result.
cd "${0:A:h}"
PKG=${SOILKEY_PKG:-${TMPDIR:-/tmp}/soilKey-pkg/soilKey-0.9.450-glossic}
[ -d $PKG ] || { mkdir -p ${PKG:h} && tar xzf ../package/soilKey-0.9.450-glossic.tar.gz -C ${PKG:h}; }
export SOILKEY_PKG=$PKG
PP=$PWD/../../04_results/A_key_ceiling/per_pedon
export ABLATION_BASE=$PP/kssl_scenarios_part_Z12.csv.gz DIAG_BASE_H=$PP/kssl_scenarios_part_H.csv.gz DIAG_BASE_Z12=$PP/kssl_scenarios_part_Z12.csv.gz
export SC=S150,S150c,T150p,H_nodiag,Z12_diag,Z12_no_col,Z12_no_bs,Z12_no_desgfilms
CORES=${CORES:-4}
CH=../../02_data/panels/chunks; RF=../../04_results/A_key_ceiling/review_runs
mkdir -p $RF
for c in $CH/c*; do
  n=${c:t}; out=$RF/chunks/$n; mkdir -p $out
  [ -f $out/kssl_scenarios_part_Z12_no_desgfilms.csv ] && continue
  cp ../../02_data/derived/kssl_climate_regimes.csv $out/
  nice -n 10 Rscript 02_classify_scenarios.R $c $out $CORES $SC > $RF/classify_$n.log 2>&1 || echo "chunk $n failed" >> $RF/errors.log
  echo "chunk $n done $(date)" >> $RF/progress.log
done
Rscript -e 'library(data.table); for (s in strsplit(Sys.getenv("SC"), ",")[[1]]) { f <- Sys.glob(sprintf("../../04_results/A_key_ceiling/review_runs/chunks/c*/kssl_scenarios_part_%s.csv", s)); if (length(f) == 9) fwrite(rbindlist(lapply(f, fread, colClasses = list(character = "pedon_key"))), sprintf("../../04_results/A_key_ceiling/review_runs/kssl_scenarios_part_%s.csv.gz", s)) }' > $RF/merge.log 2>&1
echo "exit $? $(date)" > $RF/done.flag
