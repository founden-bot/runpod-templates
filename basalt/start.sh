# Basalt's own Linux release, unchanged, on NVIDIA's CUDA image. What this adds: the project's checksums are checked, the
# server only starts behind a key (a rented machine has a public address), and port 8080 shows how far the model is until then.
#
#   MODEL     <Hugging Face maker>/<repository>/<file>.basalt
#   BIG_MODEL a fuller file of the same model, used instead of MODEL on a card with 90 GB or more; empty for none
#   BIG_RAM   how many GB of memory (RAM) the machine must have too before BIG_MODEL is used; 0 when the card alone is enough
#   NEEDS     how many GB the card and the memory must have together to hold MODEL; 0 leaves it to you
#   API_KEY   a key of your own, 16 characters or more, or auto: one is made and written in this log at every start
#   CONTEXT   tokens one conversation can hold        PARALLEL   requests answered at the same moment
say(){ echo "[setup] $*"; }
stop(){ say "$*"; sleep infinity; }   # a machine that restarted over and over would hide the reason
version=${BASALT_VERSION:-v0.11.0} uv=0.14.0
uv_sum=5ef099434875a9c9178db4c6d058b829f9b0619aaf9258ee38dec848acc216b9
app=/opt/basalt home=/workspace/basalt
# The model goes on the machine's own disk, never on /workspace: that can be a network disk, where Basalt's small reads took 2,042
# microseconds instead of 43 when we measured both, and answers came at half the speed. It is downloaded again after a stop.
models=/opt/models
MODEL=${MODEL:-jesdga/Qwen4-35B-A3B-Basalt/Qwen4-35B-A3B-NVFP4.basalt}
vram=$(nvidia-smi --query-gpu=memory.total --format=csv,noheader,nounits 2>/dev/null | head -n 1)
ram=$(cat /sys/fs/cgroup/memory.max /sys/fs/cgroup/memory/memory.limit_in_bytes 2>/dev/null | head -n 1)
case $ram in ''|*[!0-9]*) ram=$(awk '/MemTotal/{printf "%.0f", $2 * 1024}' /proc/meminfo);; esac   # no limit of its own: all of the computer's
[ -n "$BIG_MODEL" ] && [ "${vram:-0}" -ge 90000 ] 2>/dev/null && [ $((ram / 1000000000)) -ge "${BIG_RAM:-0}" ] && MODEL=$BIG_MODEL
export MODEL CONTEXT=${CONTEXT:-131072} PARALLEL=${PARALLEL:-4} home models

card=$(nvidia-smi --query-gpu=name,compute_cap,driver_version --format=csv,noheader 2>/dev/null | head -n 1)
say "this machine: ${card:-no NVIDIA card}, $((ram / 1000000000)) GB of memory"
case $card in *", 12."*) ;; *) stop "Basalt runs only on the RTX 50 and RTX PRO Blackwell cards, not on a B200, a B300 or an older card. Terminate this Pod and choose one of those.";; esac
driver=${card##*, }; [ "${driver%%.*}" -ge 580 ] 2>/dev/null || stop "Basalt needs NVIDIA driver 580 or newer, and this host has $driver. Terminate this Pod and deploy again, choosing CUDA 13 under the filters."

all=$((${vram:-0} / 954 + ram / 1000000000))
[ "$all" -ge "${NEEDS:-0}" ] || stop "This model needs $NEEDS GB on the card and in memory together, and this machine has $all. Terminate this Pod and choose a machine with more."

umask 077; mkdir -p "$home" "$models"; key=$home/api-key
given=${API_KEY:-auto}; unset API_KEY
if [ "$given" != auto ] && [ ${#given} -ge 16 ]; then printf '%s\n' "$given" >"$key"
elif [ "$given" != auto ]; then say "API_KEY has to be 16 characters or more, so another one was made"; fi
[ -s "$key" ] || { head -c 64 /dev/urandom | base64 | tr -dc 'A-Za-z0-9' | head -c 32; echo; } >"$key"

say "installing Basalt $version"
export DEBIAN_FRONTEND=noninteractive
packages(){ apt-get update -qq && apt-get install -y -qq --no-install-recommends ca-certificates curl python3 libavcodec60 libavformat60 libavutil58 libswscale7; }
for try in 1 2 3; do packages >/tmp/apt.log 2>&1 && break; sleep 5; done
command -v python3 >/dev/null && command -v curl >/dev/null || { tail -n 5 /tmp/apt.log; stop "Ubuntu's packages could not be installed: restart the Pod to try again"; }

install(){
  set -e; umask 022; cd /tmp
  curl -fsSL --retry 5 -o uv.tgz "https://github.com/astral-sh/uv/releases/download/$uv/uv-x86_64-unknown-linux-gnu.tar.gz"
  echo "$uv_sum  uv.tgz" | sha256sum -c --quiet -; tar xzf uv.tgz --strip-components=1 -C /usr/local/bin
  file=basalt-$version-linux-x64.tar.gz
  curl -fsSL --retry 5 -O "https://github.com/jesdga95/basalt/releases/download/$version/$file"
  sum=$(curl -fsSL --retry 5 "https://api.github.com/repos/jesdga95/basalt/releases/tags/$version" | python3 -Ic 'import json,sys; print(next(a["digest"] for a in json.load(sys.stdin)["assets"] if a["name"]==sys.argv[1]).split(":")[1])' "$file")
  echo "$sum  $file" | sha256sum -c --quiet -
  mkdir -p $app; tar xzf "$file" --strip-components=1 -C $app; cd $app
  UV_PYTHON=/usr/bin/python3 UV_PYTHON_DOWNLOADS=never uv sync --frozen -q
}
(sleep 150; [ -e /tmp/installed ] || say "still installing: this host has a slow connection, so terminating it and renting another is quicker") &
[ -x $app/.venv/bin/python ] || (install) || stop "Basalt $version could not be installed, the lines above say why: restart the Pod to try again"
touch /tmp/installed

cat >/tmp/fetch.py <<'PY'
import http.server, json, os, re, subprocess, threading, time, urllib.request
maker, repo, name = os.environ["MODEL"].strip("/").split("/", 2)
models, home = os.environ["models"], os.environ["home"]
pack, folder = f"{models}/{name}", f"{models}/.cache"
api = f"https://huggingface.co/api/models/{maker}/{repo}/tree/main?recursive=true"
total = next((f["size"] for f in json.load(urllib.request.urlopen(api, timeout=60)) if f["path"] == name), 0)
if not total:
    raise SystemExit(f"[setup] there is no {name} in huggingface.co/{maker}/{repo}: check MODEL")
def here():
    return os.path.exists(pack) and os.path.getsize(pack) == total
def got():
    if here(): return total
    size = 0
    for where, _, names in os.walk(models):
        size += sum(os.stat(f"{where}/{n}").st_blocks * 512 for n in names if n.endswith(".incomplete") and os.path.exists(f"{where}/{n}"))
    return min(size, total)
seen = []
def line():
    seen.append((time.time(), got())); (t0, had), (t1, has) = seen[max(0, len(seen) - 30)], seen[-1]
    text, speed = f"{has / 1e9:.0f} of {total / 1e9:.0f} GB downloaded", (has - had) / max(t1 - t0, 1)
    left = (total - has) / speed / 60 if speed > 0 else 0
    if t1 - seen[0][0] < 30 or not left: return text
    text += f", about {left:.0f} minute{'' if round(left) == 1 else 's'} to go" if left > 0.9 else ", less than a minute to go"
    # Hosts differ thirtyfold: of the first fifteen we rented, three needed more than an hour for what the others did in minutes.
    return text + (f". This host has a slow connection ({speed / 1e6:.0f} MB a second): terminating it and renting another is quicker" if left > 25 else "")
class Page(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        body = f"""<!doctype html><meta charset=utf-8><meta name=viewport content="width=device-width"><meta http-equiv=refresh content=5><title>Basalt is starting</title>
<style>body{{font:16px/1.55 system-ui;max-width:34rem;margin:16vh auto;padding:0 1.25rem;color:#1b2340}}progress{{width:100%;height:12px}}@media(prefers-color-scheme:dark){{body{{background:#111;color:#eee}}}}</style>
<h1>Basalt is starting</h1><p>{name}: {line()}.</p><progress max={total} value={got()}></progress>
<p>This page turns into Basalt when the model is here. It then asks for your API key: the one you set in API_KEY, or the one written in this Pod's log.</p>""".encode()
        self.send_response(200); self.send_header("content-type", "text/html"); self.send_header("cache-control", "no-store"); self.end_headers(); self.wfile.write(body)
    def log_message(self, *args): pass
page = http.server.ThreadingHTTPServer(("0.0.0.0", 8080), Page)
threading.Thread(target=page.serve_forever, daemon=True).start()
began = time.time()
for attempt in range(6):
    if here(): break
    run = subprocess.Popen(["uv", "tool", "run", "-q", "--from", "huggingface-hub", "hf", "download", f"{maker}/{repo}", name, "--local-dir", models], stdout=subprocess.DEVNULL, stderr=open("/tmp/hf.log", "w"))
    while run.poll() is None:
        print("[setup]", line(), flush=True); time.sleep(10)
    if not here(): print("[setup] the download stopped, trying again:", open("/tmp/hf.log").read()[-300:], flush=True); time.sleep(5)
if not here(): raise SystemExit("[setup] the model did not download: restart the Pod, it goes on where it stopped")
print(f"[setup] {name} is here after {time.time() - began:.0f} seconds", flush=True)
# What the download left in the computer's memory goes, so that Basalt finds that memory free for the model.
file = os.open(pack, os.O_RDONLY); os.fdatasync(file); os.posix_fadvise(file, 0, 0, os.POSIX_FADV_DONTNEED); os.close(file)

# The settings Basalt's own guides use. Yours stay as you change them, until MODEL names another file.
config = f"{home}/basalt_config.json"
if not os.path.exists(config) or name not in open(config).read():
    kv = "fp16" if "GLM" in name else "fp8" if re.search("DeepSeek|Hy4|ERNIE|Gemma", name) else "int8"
    entry = {"model": pack, "alias": re.split(r"[-_](?:NVFP4|MXFP|UD|Q\d|STQ)", name.removesuffix(".basalt"))[0].lower(), "gpu": 0, "kv": kv, "max-context": int(os.environ["CONTEXT"])}
    if not re.search("GLM|ERNIE|Mistral", name): entry["max-running"] = int(os.environ["PARALLEL"])
    if not re.search("GLM|ERNIE|Gemma-4-12B|Mistral", name): entry["vision"] = "dynamic"
    json.dump({"version": 2, "models": [entry], "server": {"port": 8080}}, open(config, "w"), indent=2)
page.shutdown(); page.server_close()
PY
python3 -I /tmp/fetch.py || stop "Basalt is not started"

host=${RUNPOD_POD_ID:+$RUNPOD_POD_ID-8080.proxy.runpod.net}   # Basalt answers only to the names it is told; elsewhere than RunPod, to any
(
  until curl -sf http://127.0.0.1:8080/health | grep -Eq '"loaded": ?true'; do sleep 2; done
  printf '%s\n' "================================================================" "Basalt is ready. Open Connect > HTTP Service 8080 and paste this key:" "  $(cat "$key")" \
    "For your own app: base URL https://${host:-<this machine>}/v1, the same key." "================================================================"
) &
# As the project's own container does: the server runs as a user without rights on the rest of the machine.
chown -R 1000:1000 "$home" "$models" 2>/dev/null; user="setpriv --reuid=1000 --regid=1000 --clear-groups"
$user test -r "$key" -a -w "$home/basalt_config.json" -a -r "$models" || { say "this volume does not let that user in, so the server runs as root"; user=; }
export HOME=$home PATH=$app/bin:$PATH PYTHONDONTWRITEBYTECODE=1 PYTHONUNBUFFERED=1
exec $user $app/bin/basalt serve --config "$home/basalt_config.json" --host 0.0.0.0 --api-key-file "$key" --allowed-host "${host:-*}"
