import json, os, secrets, subprocess, sys, time, urllib.request
from urllib.error import HTTPError

API = "http://127.0.0.1:%s/api/v1/auth/" % os.environ.get("INVOKEAI_PORT", "9090")


def say(*lines):
    print("=" * 64, *lines, "=" * 64, sep="\n", flush=True)


def ask(path, body=None):
    data = json.dumps(body).encode() if body else None
    request = urllib.request.Request(API + path, data, {"Content-Type": "application/json"})
    return json.load(urllib.request.urlopen(request, timeout=20))


# An installation that already has an administrator needs nothing from us.
listed = subprocess.run(["invoke-userlist", "--json"], capture_output=True, text=True)
if listed.returncode == 0 and any(u["is_admin"] and u["id"] != "system" for u in json.loads(listed.stdout)):
    say("InvokeAI: sign in with the account already on this volume.")
    sys.exit()

# Otherwise start InvokeAI where only this container can reach it, make the account, and stop it again.
print("[setup] First start: making your administrator account before InvokeAI is reachable.", flush=True)
server = subprocess.Popen(["invokeai-web"], env={**os.environ, "INVOKEAI_HOST": "127.0.0.1"})
try:
    for _ in range(600):
        if server.poll() is not None:
            sys.exit("[setup] InvokeAI stopped while starting: the lines above say why.")
        try:
            state = ask("status")
            break
        except OSError:
            time.sleep(1)
    if state["setup_required"]:
        name = os.environ.get("ADMIN_USERNAME") or "admin"
        given = os.environ.get("ADMIN_PASSWORD", "auto")
        made = "Aa1-" + secrets.token_urlsafe(12)
        if given not in ("", "auto") and len(given) < 8:
            print("[setup] ADMIN_PASSWORD is shorter than 8 characters, so a longer one was made.", flush=True)
            given = "auto"
        for password in [made] if given in ("", "auto") else [given, made]:
            try:
                ask("setup", {"username": name, "password": password})
            except HTTPError as error:
                print("[setup] ADMIN_PASSWORD was not accepted:", json.load(error).get("detail"), flush=True)
                continue
            shown = made if password == made else "the one you set in ADMIN_PASSWORD"
            say("InvokeAI administrator account is ready.", "  username: " + name, "  password: " + shown)
            break
    if ask("status")["setup_required"]:
        sys.exit("[setup] No account could be made, so InvokeAI stays closed: anyone could claim it.")
finally:
    server.terminate()
    server.wait()
