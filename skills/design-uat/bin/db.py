#!/usr/bin/env python3
"""Guarded DB access for design UAT on the test env.

  db.py query <database> "<select ...>"   read-only (READ ONLY transaction). Tables are usually
                                         <schema>.<table> with schema = database name.
  db.py login-reset                      deletes device-login rows for TEST numbers on devices our own test numbers used
  db.py login-status                     shows login rows on devices our test numbers used (numbers masked)

Password comes from the macOS Keychain (UAT_DB_KEYCHAIN_SERVICE / UAT_DB_USER). It is never printed.
Any other write is refused: ask the user first and run it by hand.
"""
import os, re, ssl, subprocess, sys

def env(k):
    v = os.environ.get(k)
    if not v: sys.exit(f"missing {k}: source bin/env.sh")
    return v

def conn(db):
    import pg8000.native as pg
    pw = subprocess.check_output(["security", "find-generic-password", "-s", env("UAT_DB_KEYCHAIN_SERVICE"),
                                  "-a", env("UAT_DB_USER"), "-w"]).decode().strip()
    ctx = ssl.create_default_context(); ctx.check_hostname = False; ctx.verify_mode = ssl.CERT_NONE
    return pg.Connection(env("UAT_DB_USER"), host=env("UAT_DB_HOST"), database=db, password=pw, ssl_context=ctx, timeout=15)

def mask(x): return re.sub(r"\d{10}", "<num>", str(x))

def main():
    if len(sys.argv) < 2: sys.exit(__doc__)
    cmd = sys.argv[1]
    if cmd == "query":
        db, sql = sys.argv[2], sys.argv[3]
        if not re.match(r"\s*(select|with|show|explain)\b", sql, re.I) or ";" in sql.strip().rstrip(";"):
            sys.exit("query: single read-only statement only")
        c = conn(db); c.run("BEGIN READ ONLY")
        try:
            rows = c.run(sql); cols = [d["name"] for d in c.columns or []]
            print(" | ".join(cols))
            for r in rows: print(mask(" | ".join(map(str, r))))
        finally: c.run("ROLLBACK")
    elif cmd in ("login-reset", "login-status"):
        # The app's device id is per-app, so it can't be read over adb. Instead, find the device ids
        # that our own test numbers (files in UAT_PHONES_DIR) logged in from, and only touch those.
        prefix = env("UAT_TEST_PREFIX"); d = env("UAT_PHONES_DIR")
        ours = [open(os.path.join(d, f)).read().strip() for f in os.listdir(d) if f.endswith(".txt")]
        ours = [n for n in ours if n.startswith(prefix)]
        if not ours: sys.exit("no test numbers in UAT_PHONES_DIR")
        c = conn(env("UAT_LOGIN_DB"))
        ids = [r[0] for r in c.run("select distinct mobile_unique_id from customer_device_logins where mobile = any(:m)", m=ours)]
        for i in ids:
            rows = c.run("select mobile from customer_device_logins where mobile_unique_id = :i", i=i)
            test = [r[0] for r in rows if str(r[0]).startswith(prefix)]
            print(f"device {i[:4]}…: {len(rows)} numbers, {len(test)} test numbers")
            if cmd == "login-reset" and test:
                c.run("delete from customer_device_logins where mobile_unique_id = :i and mobile like :p", i=i, p=prefix + "%")
                print(f"  cleared {len(test)} test-number rows")
        if not ids: print("none of our test numbers has a login row")
    else:
        sys.exit(__doc__)

if __name__ == "__main__": main()
