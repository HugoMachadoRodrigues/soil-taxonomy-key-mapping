#!/bin/zsh
# Label isolation check (pre-submission review): scenario H rerun on 50 random pedons of each
# chunk with the reference classification removed from the pedon before keying; the orders must
# equal the published H. Writes 04_results/A_key_ceiling/review_runs/label_isolation/.
cd "${0:A:h}"
PKG=${SOILKEY_PKG:-${TMPDIR:-/tmp}/soilKey-pkg/soilKey-0.9.450-glossic}
[ -d $PKG ] || { mkdir -p ${PKG:h} && tar xzf ../package/soilKey-0.9.450-glossic.tar.gz -C ${PKG:h}; }
export SOILKEY_PKG=$PKG
RF=../../04_results/A_key_ceiling/review_runs/label_isolation; mkdir -p $RF
Rscript -e 'set.seed(11); d <- data.table::fread(cmd = "gunzip -c ../../04_results/A_key_ceiling/per_pedon/kssl_scenarios_part_H.csv.gz", select = "pedon_key", colClasses = "character"); writeLines(sample(d$pedon_key, 450), "'$RF'/keys.txt")'
export PEDON_KEYS=$RF/keys.txt
for c in ../../02_data/panels/chunks/c*; do
  n=${c:t}; out=$RF/$n; mkdir -p $out; cp ../../02_data/derived/kssl_climate_regimes.csv $out/
  [ -f $out/kssl_scenarios_part_H_noref.csv ] || nice -n 10 Rscript 02_classify_scenarios.R $c $out 2 H_noref > $out/log.txt 2>&1
done
Rscript -e 'library(data.table); a <- rbindlist(lapply(Sys.glob("'$RF'/c*/kssl_scenarios_part_H_noref.csv"), fread, colClasses = list(character = "pedon_key"))); h <- fread(cmd = "gunzip -c ../../04_results/A_key_ceiling/per_pedon/kssl_scenarios_part_H.csv.gz", colClasses = list(character = "pedon_key")); m <- merge(a[, .(pedon_key, o1 = pred_order, g1 = pred_gg)], h[, .(pedon_key, o0 = pred_order, g0 = pred_gg)], by = "pedon_key"); r <- m[, .(pedons = .N, same_order = sum(o1 == o0), same_gg = sum(g1 == g0, na.rm = TRUE))]; print(r); fwrite(r, "'$RF'/summary.csv")'
