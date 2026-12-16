# Attributes needed to classify soils with Soil Taxonomy from soil property maps: frozen source databases

Companion record of the archive "Attributes needed to classify soils with Soil Taxonomy from soil property maps: code, derived data and results". It holds the two USDA-NRCS source databases exactly as they were used in the article "Attributes needed to classify soils with Soil Taxonomy from soil property maps in the conterminous United States". Both databases are updated online over time, so later releases may give slightly different results.

Version 1.0, 2 December 2026.

## Files

| File | Contents | Size unpacked |
|---|---|---|
| `ncss_labdata.gpkg.gz` (1.95 GB) | National Cooperative Soil Survey soil characterization database (KSSL), GeoPackage release dated 13 January 2023, from the NCSS Lab Data Mart, <https://ncsslabdatamart.sc.egov.usda.gov/> | 5.46 GB |
| `NASIS_Morphological_09142021.sqlite.gz` (0.15 GB) | National Soil Information System (NASIS) pedon morphology, SQLite snapshot of 14 September 2021: the "Companion Pedon (Morphological) Data" of the same NCSS Lab Data Mart page | 0.59 GB |
| `SHA256_uncompressed.txt` | SHA-256 of the two files after unpacking | |
| `SHA256_compressed.txt` | SHA-256 of the two `.gz` files | |

The files are unchanged; they were only compressed with gzip. They hold what NRCS itself publishes in these downloads, including pedon coordinates and, in the NASIS file, the names of the soil scientists who described the pedons. To unpack and check:

```
gunzip -k ncss_labdata.gpkg.gz NASIS_Morphological_09142021.sqlite.gz
shasum -a 256 -c SHA256_uncompressed.txt
```

## Use with the code archive

Put the two unpacked files in one folder and set the environment variable `KSSL_RAW` to that folder. `03_code/A_key_ceiling/01_build_panel.R` of the code archive then rebuilds the pedon panel, and `02_classify_scenarios.R` keys it again under every scenario. See the README of the code archive.

## Licence

Both databases are works of the US Department of Agriculture, Natural Resources Conservation Service, and are in the public domain in the United States. They are deposited here under CC0 1.0 to make that explicit. The data were produced by the Soil Survey Staff, who are the creators of this record; the depositor is listed as data curator. Please cite them as:

- Soil Survey Staff: National Cooperative Soil Survey Soil Characterization Database, USDA Natural Resources Conservation Service, NCSS Lab Data Mart, GeoPackage file of 13 January 2023.
- Soil Survey Staff: National Soil Information System (NASIS) pedon morphology, snapshot of 14 September 2021, USDA Natural Resources Conservation Service.
