#!/bin/zsh
# Upload of the two Zenodo records through the REST API (https://developers.zenodo.org).
#   ./zenodo_upload.sh create raw    new draft of the source-database record: files, metadata, reserved DOI
#   ./zenodo_upload.sh reserve main  new draft with metadata and reserved DOI, no files yet
#   ./zenodo_upload.sh create main   new draft of the code-and-results record (after build_zenodo.py)
#   ./zenodo_upload.sh files main    upload missing or changed files to an existing draft
#   ./zenodo_upload.sh meta raw      (re)apply the metadata of zenodo_metadata.json
#   ./zenodo_upload.sh show raw      print the draft's state and reserved DOI (ID=<id> rebuilds a lost state file)
#   ./zenodo_upload.sh publish raw   publish the draft (irreversible: a published record cannot be deleted)
#   ./zenodo_upload.sh newversion main  new-version draft of a published record: old files removed, metadata and a
#                                     new reserved DOI set (the previous state is kept as .zenodo_<record>_prev.json)
# Drafts stay private until published. The personal access token (scopes deposit:write and
# deposit:actions) is read from ~/.zenodo_token and never printed. State: .zenodo_<record>.json.
# ZENODO_URL=https://sandbox.zenodo.org to try everything on the sandbox first.
set -e
cd "${0:A:h}"
API=${ZENODO_URL:-https://zenodo.org}/api
cmd=$1; rec=$2
[[ $rec == raw || $rec == main ]] || { echo "record must be raw or main"; exit 1; }
[ -s ~/.zenodo_token ] || { echo "no token in ~/.zenodo_token"; exit 1; }
HF=$(mktemp); chmod 600 $HF; trap "rm -f $HF" EXIT
print -r -- "Authorization: Bearer $(tr -d '[:space:]' < ~/.zenodo_token)" > $HF
ST=.zenodo_$rec.json
if [[ $rec == raw ]]; then
  DIR=raw_data_record; META=raw_data_record/zenodo_metadata.json
  FILES=(ncss_labdata.gpkg.gz NASIS_Morphological_09142021.sqlite.gz README.md SHA256_compressed.txt SHA256_uncompressed.txt)
else
  DIR=.; META=zenodo_metadata.json
  ZIP=$(python3 -c 'import re;print(re.search(r"^NAME = \"(.+)\"", open("build_zenodo.py").read(), re.M).group(1))')
  FILES=($ZIP.zip $ZIP.zip.sha256 README.md LICENSE LICENSE-data.md CITATION.cff)
fi
j() { python3 -c 'import json,sys
d=json.load(open(sys.argv[1]))
for k in sys.argv[2:]: d=d[k]
print(d)' "$@"; }

upload_files() {
  local bucket=$(j $ST links bucket) id=$(j $ST id)
  # files already in the draft with the same size are kept (FORCE=1 re-uploads)
  local have=$(curl -sf -H @$HF "$API/deposit/depositions/$id/files" | python3 -c "import json,sys; print(' '.join(f\"{f['filename']}:{f['filesize']}\" for f in json.load(sys.stdin)))")
  for f in $FILES; do
    if [[ " $have " == *" $f:$(stat -f %z $DIR/$f) "* && -z $FORCE ]]; then echo "already uploaded: $f"; continue; fi
    echo "uploading $f ($(du -h $DIR/$f | cut -f1))"
    code=$(curl -s --retry 3 -H @$HF -H "Content-Type: application/octet-stream" --upload-file $DIR/$f \
             -o /tmp/zenodo_up_$$.json -w "%{http_code}" "$bucket/$f") || true
    if [[ $code != 2* ]]; then echo "  failed: HTTP $code"; head -c 500 /tmp/zenodo_up_$$.json; echo; exit 1; fi
    python3 -c "import json; d=json.load(open('/tmp/zenodo_up_$$.json')); print('  ok', d['key'], d['size'], d['checksum'])"
  done
  rm -f /tmp/zenodo_up_$$.json
}

set_meta() {
  python3 -c 'import json,sys; m=json.load(open(sys.argv[1])); m["metadata"]["prereserve_doi"]=True; print(json.dumps(m))' $META > /tmp/zenodo_meta_$$.json
  local code=$(curl -s -X PUT -H @$HF -H "Content-Type: application/json" --data @/tmp/zenodo_meta_$$.json \
    -o /tmp/zenodo_m_$$.json -w "%{http_code}" "$API/deposit/depositions/$(j $ST id)")
  rm -f /tmp/zenodo_meta_$$.json
  if [[ $code != 2* ]]; then echo "metadata failed: HTTP $code"; head -c 800 /tmp/zenodo_m_$$.json; echo; exit 1; fi
  mv /tmp/zenodo_m_$$.json $ST
  echo "draft $(j $ST id): metadata set, reserved DOI $(j $ST metadata prereserve_doi doi)"
}

case $cmd in
  create)
    [ -f $ST ] && { echo "$ST exists: a draft was already made (use files/show)"; exit 1; }
    curl -sf -X POST -H @$HF -H "Content-Type: application/json" -d '{}' "$API/deposit/depositions" > $ST
    upload_files; set_meta;;
  reserve)   # draft and reserved DOI only; files later with "files"
    [ -f $ST ] && { echo "$ST exists"; exit 1; }
    curl -sf -X POST -H @$HF -H "Content-Type: application/json" -d '{}' "$API/deposit/depositions" > $ST
    set_meta;;
  files) upload_files;;
  meta) set_meta;;
  show)
    local sid=${ID:-$(j $ST id)}
    curl -sf -H @$HF "$API/deposit/depositions/$sid" > /tmp/zenodo_s_$$.json || { echo "show failed for draft $sid"; rm -f /tmp/zenodo_s_$$.json; exit 1; }
    mv /tmp/zenodo_s_$$.json $ST
    echo "id $(j $ST id), state $(j $ST state), submitted $(j $ST submitted), DOI $(j $ST metadata prereserve_doi doi)"
    curl -sf -H @$HF "$API/deposit/depositions/$(j $ST id)/files" | python3 -c "import json,sys; [print(' ', f['filename'], f['filesize'], f['checksum']) for f in json.load(sys.stdin)]";;
  newversion)
    curl -sf -X POST -H @$HF "$API/deposit/depositions/$(j $ST id)/actions/newversion" > /tmp/zenodo_n_$$.json || { echo "newversion failed"; exit 1; }
    local draft=$(j /tmp/zenodo_n_$$.json links latest_draft); rm -f /tmp/zenodo_n_$$.json
    curl -sf -H @$HF "$draft" > /tmp/zenodo_d_$$.json || { echo "reading the new draft failed"; exit 1; }
    cp $ST ${ST:r}_prev.json; mv /tmp/zenodo_d_$$.json $ST
    for fid in $(curl -sf -H @$HF "$API/deposit/depositions/$(j $ST id)/files" | python3 -c "import json,sys; print(' '.join(f['id'] for f in json.load(sys.stdin)))"); do
      curl -sf --retry 3 -X DELETE -H @$HF "$API/deposit/depositions/$(j $ST id)/files/$fid" && echo "removed old file $fid" || echo "could not remove old file $fid"; done
    # a removal can fail silently on the first try (v1.3 kept the v1.2 zip): check that the draft is empty
    left=$(curl -sf -H @$HF "$API/deposit/depositions/$(j $ST id)/files" | python3 -c "import json,sys; print(' '.join(f['filename'] for f in json.load(sys.stdin)))")
    [[ -z $left ]] || { echo "old files still in the draft: $left (remove them before uploading)"; exit 1; }
    set_meta;;
  publish)
    curl -sf -X POST -H @$HF "$API/deposit/depositions/$(j $ST id)/actions/publish" > /tmp/zenodo_p_$$.json || { echo "publish failed"; exit 1; }
    mv /tmp/zenodo_p_$$.json $ST
    echo "published: $(j $ST links html) DOI $(j $ST doi)";;
  *) echo "commands: create, files, show, publish"; exit 1;;
esac
