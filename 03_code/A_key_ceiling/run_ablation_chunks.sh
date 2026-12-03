#!/bin/zsh
# Ablation of section 3.3: Z12 without one group of attributes at a time, on every
# chunk, resumable; then merge. A pedon whose input the removal does not change keeps the
# published Z12 result (checked identical to a full run on 60 pedons). Uses the pinned package with the glossic fix, so the
# runs match the published Z12 (per_pedon) without a separate glossic pass.
cd "${0:A:h}"
PKG=${SOILKEY_PKG:-${TMPDIR:-/tmp}/soilKey-pkg/soilKey-0.9.450-glossic}
[ -d $PKG ] || { mkdir -p ${PKG:h} && tar xzf ../package/soilKey-0.9.450-glossic.tar.gz -C ${PKG:h}; }
export SOILKEY_PKG=$PKG
export ABLATION_BASE=../../04_results/A_key_ceiling/per_pedon/kssl_scenarios_part_Z12.csv.gz  # unchanged pedons keep this result
export SC=Z12_no_bscol,Z12_no_struct,Z12_no_films,Z12_no_na,Z12_no_desg,Z12_no_zlab,Z12_no_dryest
CH=../../02_data/panels/chunks; RF=../../04_results/A_key_ceiling/ablation
for c in $CH/c*; do
  n=${c:t}; out=$RF/chunks/$n; mkdir -p $out
  [ -f $out/kssl_scenarios_part_Z12_no_dryest.csv ] && continue
  cp ../../02_data/derived/kssl_climate_regimes.csv $out/
  Rscript 02_classify_scenarios.R $c $out 4 $SC > $RF/ablation_classify_$n.log 2>&1 || echo "chunk $n failed" >> $RF/ablation_errors.log
  echo "chunk $n done $(date)" >> $RF/ablation_progress.log
done
Rscript -e 'library(data.table); for (s in strsplit(Sys.getenv("SC"), ",")[[1]]) { f <- Sys.glob(sprintf("../../04_results/A_key_ceiling/ablation/chunks/c*/kssl_scenarios_part_%s.csv", s)); if (length(f) == 9) fwrite(rbindlist(lapply(f, fread, colClasses = list(character = "pedon_key"))), sprintf("../../04_results/A_key_ceiling/ablation/kssl_scenarios_part_%s.csv.gz", s)) }' > $RF/ablation_merge.log 2>&1
echo "exit $? $(date)" > $RF/ablation_done.flag
