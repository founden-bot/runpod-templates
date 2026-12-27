# Opens ComfyUI with its models already on the machine. While they download, port 8188 shows how far they are.
#
#   FILES      one file per line: <folder in models/> <Hugging Face repository> <path in it> <size in bytes>
#   WORKFLOWS  the ready-made ComfyUI workflows to put in the Workflows list, by file name without .json
#   NAME       what the progress page calls this setup
#   INFO_URL   optional: a page about it, linked under the progress bar
#
# COMFYUI_PASSWORD and FILEBROWSER_PASSWORD belong to RunPod's own image: 12 characters or more, or they do not start.
cat > /tmp/setup.py <<'PY'
import http.server, json, os, shutil, subprocess, threading, time

MODELS = "/workspace/models"
PARTS = "/workspace/.download"  # half-finished files, on the same disk so that moving one is instant
NAME = os.environ["NAME"]
INFO_URL = os.environ.get("INFO_URL", "")
FILES = [(folder, repo, path, int(size)) for folder, repo, path, size in (line.split() for line in os.environ["FILES"].strip().splitlines())]
TOTAL = sum(f[3] for f in FILES)
failed = []

def target(f):
    return f"{MODELS}/{f[0]}/{f[2].split('/')[-1]}"

def here(f):
    """The whole file is on the volume: a stopped machine that starts again downloads nothing."""
    return os.path.exists(target(f)) and os.path.getsize(target(f)) == f[3]

started, on_volume = time.time(), sum(f[3] for f in FILES if here(f))

def downloaded():
    size = sum(f[3] for f in FILES if here(f))
    for folder, _, names in os.walk(PARTS):
        for name in names:
            try:
                size += os.stat(os.path.join(folder, name)).st_blocks * 512  # what is written, not what is reserved
            except OSError:
                pass
    return min(size, TOTAL)

def fetch(f):
    os.makedirs(os.path.dirname(target(f)), exist_ok=True)
    part = f"{PARTS}/{FILES.index(f)}"
    for attempt in range(1, 7):
        run = subprocess.run(["hf", "download", f[1], f[2], "--local-dir", part], capture_output=True, text=True)
        got = f"{part}/{f[2]}"
        if os.path.exists(got) and os.path.getsize(got) == f[3]:
            os.replace(got, target(f))
            shutil.rmtree(part, ignore_errors=True)
            print("[setup] ready:", target(f), flush=True)
            return
        print(f"[setup] try {attempt} of 6 failed: {f[2]}", run.stderr[-300:], flush=True)
        time.sleep(5 * attempt)
    failed.append(f[2])

def status():
    size = downloaded()
    speed = (size - on_volume) / max(1, time.time() - started)
    left = (TOTAL - size) / speed if speed > 1e6 else 0
    wait = "" if not left else f"{round(left / 60)} minutes" if left > 90 else f"{max(1, round(left / 5) * 5)} seconds"
    return {"pct": round(100 * size / TOTAL), "have": round(size / 1e9), "total": round(TOTAL / 1e9), "left": wait,
            "done": all(map(here, FILES)), "failed": ", ".join(failed)}

INFO = f'<p>What a clip or an image costs on each GPU, measured: <a href="{INFO_URL}">{INFO_URL.split("//")[-1]}</a></p>' if INFO_URL else ""
PAGE = """<!doctype html><meta charset="utf-8"><meta name="viewport" content="width=device-width"><title>@NAME: starting</title>
<style>body{font:16px/1.55 system-ui;max-width:34rem;margin:16vh auto;padding:0 1.25rem;color:#1b2340}progress{width:100%;height:12px;accent-color:#2684ff}a{color:#1668dc}
@media(prefers-color-scheme:dark){body{background:#111;color:#eee}a{color:#7db1ff}}</style>
<h1>@NAME is starting</h1><p id="t">Downloading the models.</p><progress id="b" max="100"></progress>
<p>This page turns into ComfyUI when the models are here. ComfyUI then asks for a password: any user name, and the COMFYUI_PASSWORD in this Pod's environment variables at RunPod.</p>@INFO
<script>
async function look() {
  try {
    const r = await fetch('/setup-status', { cache: 'no-store' });
    if (r.status == 401 || r.headers.get('www-authenticate')) return location.reload();
    if (!r.ok) t.textContent = 'Starting ComfyUI, about half a minute.';
    else {
      const s = await r.json();
      b.value = s.pct;
      t.textContent = s.done ? 'The models are here. Starting ComfyUI, about half a minute.'
        : s.failed ? 'Did not download: ' + s.failed + '. The log of the Pod says why.'
        : s.have + ' of ' + s.total + ' GB downloaded' + (s.left ? ', about ' + s.left + ' left.' : '.');
    }
  } catch (e) {}
  setTimeout(look, 3000);
}
look();
</script>""".replace("@NAME", NAME).replace("@INFO", INFO)

class Progress(http.server.BaseHTTPRequestHandler):
    def do_GET(self):
        asked = self.path == "/setup-status"
        body = (json.dumps(status()) if asked else PAGE).encode()
        self.send_response(200)
        self.send_header("content-type", "application/json" if asked else "text/html")
        self.send_header("cache-control", "no-store")
        self.end_headers()
        self.wfile.write(body)

    def log_message(self, *args):
        pass

page = http.server.ThreadingHTTPServer(("0.0.0.0", 8188), Progress)
threading.Thread(target=page.serve_forever, daemon=True).start()
print(f"[setup] {NAME}: {TOTAL / 1e9:.0f} GB of models, {on_volume / 1e9:.0f} GB already on the volume", flush=True)

queue = [f for f in FILES if not here(f)]
def work():
    while queue:
        fetch(queue.pop(0))
workers = [threading.Thread(target=work) for _ in range(3)]
for w in workers: w.start()
for w in workers: w.join()
shutil.rmtree(PARTS, ignore_errors=True)

# Tell ComfyUI where the models are, through the arguments file RunPod's image reads.
folders = sorted({f[0] for f in FILES})
os.makedirs(MODELS, exist_ok=True)
with open(f"{MODELS}/paths.yaml", "w") as out:
    out.write("models:\n base_path: /workspace/models\n" + "".join(f" {d}: {d}\n" for d in folders))
ARGS = "/workspace/runpod-slim/comfyui_args.txt"
os.makedirs(os.path.dirname(ARGS), exist_ok=True)
if not os.path.exists(ARGS) or "extra-model-paths-config" not in open(ARGS).read():
    with open(ARGS, "a") as out:
        out.write("\n--extra-model-paths-config /workspace/models/paths.yaml\n")
print(f"[setup] models ready after {time.time() - started:.0f}s", flush=True)
time.sleep(4)  # long enough for an open page to read that they are here
page.shutdown()
PY
python3 -I /tmp/setup.py || echo '[setup] the model download stopped early; ComfyUI starts without the missing files'

# The workflows, once RunPod's start script has put ComfyUI on the volume. One you changed stays as you left it.
(
  comfy=/workspace/runpod-slim/ComfyUI
  until [ -f $comfy/main.py ]; do sleep 1; done
  mkdir -p $comfy/user/default/workflows
  for w in $WORKFLOWS; do
    cp -n /usr/local/lib/python3*/dist-packages/comfyui_workflow_templates_json/templates/$w.json $comfy/user/default/workflows/
  done
) &
exec /start.sh
