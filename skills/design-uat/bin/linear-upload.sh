#!/bin/bash
# linear-upload.sh <file> <uploadRequest.url> : PUT a file to the signed URL from Linear's prepare_file_upload.
# Sends the signed headers exactly. Prints the HTTP status (expect 200). Do it within 60 s of preparing.
F="$1"; U="$2"; N=$(basename "$F"); S=$(stat -f%z "$F")
curl -s -o /dev/null -w '%{http_code}\n' -X PUT --data-binary @"$F" -H "content-type: image/png" \
  -H "cache-control: public, max-age=31536000" -H "x-goog-content-length-range: $S,$S" \
  -H "Content-Disposition: attachment; filename=\"$N\"" "$U"
