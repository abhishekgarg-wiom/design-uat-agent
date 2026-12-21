#!/bin/bash
# offer.sh list | hide <offer-id> | show <offer-id>   (offer service admin API on the test env)
. "$(dirname "$0")/env.sh"; U="$UAT_OFFER_ADMIN_URL/offer/admin/offers"
case "$1" in
 list) curl -fsS "$U" | python3 -I -c 'import json,sys
d=json.load(sys.stdin); d=d.get("data",d) if isinstance(d,dict) else d
for o in (d if isinstance(d,list) else d.get("content",[])): print(o.get("id"),o.get("name"),o.get("status"),o.get("visibility_type"))';;
 hide|show) V=$([ "$1" = hide ] && echo HIDDEN || echo VISIBLE)
   curl -fsS -X PATCH -H 'Content-Type: application/json' -d "{\"visibility_type\":\"$V\"}" "$U/$2" >/dev/null && echo "$2 -> $V";;
 *) echo "usage: offer.sh list|hide <id>|show <id>";;
esac
