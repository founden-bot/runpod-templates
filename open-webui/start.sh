# Open WebUI's own image, unchanged. What this adds: your account is made before the page can be reached (a fresh Open WebUI
# makes whoever signs up first its administrator, and a rented machine has a public address), and Ollama runs beside it, in its
# newest release, with a first model. The releases matter: a new model often needs the Ollama of the same week.
say(){ echo "[setup] $*"; }
export DATA_DIR=/workspace/open-webui OLLAMA_MODELS=/workspace/ollama PORT=8080
export USE_OLLAMA_DOCKER=false OLLAMA_BASE_URL=http://127.0.0.1:11434 WEBUI_SECRET_KEY_FILE=$DATA_DIR/.webui_secret_key
export OLLAMA_KEEP_ALIVE=${OLLAMA_KEEP_ALIVE:--1}   # a model stays on the GPU: loading one again takes a minute or two
export GLOBAL_LOG_LEVEL=${GLOBAL_LOG_LEVEL:-WARNING}   # or the sign-in below is buried under a line for every request
# A model is named as on ollama.com, or by its address on Hugging Face. Ollama loses its way on the short form hf.co.
MODEL=$(printf %s "${MODEL:-muse-glimmer-1.5:30b}" | sed -E 's#(^| )(https?://)?(www\.)?(hf\.co|huggingface\.co)/#\1huggingface.co/#g'); first=${MODEL%% *}; export DEFAULT_MODELS=${DEFAULT_MODELS:-$first}
export WEBUI_BANNERS=${WEBUI_BANNERS:-$(jq -cn --arg m "$first" '[{id:"first-model",type:"info",title:"First start",dismissible:true,timestamp:1,content:("The model "+$m+" is downloading and shows at the top of the chat when it is ready: reload the page after a few minutes. For another model, open that list, type its name from ollama.com, or huggingface.co/maker/repository for a GGUF model there, and choose Pull.")}]')}
umask 077; mkdir -p "$DATA_DIR" "$OLLAMA_MODELS"

# Ollama answers only inside the machine: Open WebUI is the one door, behind your sign-in.
home=/workspace/ollama-app
install(){
  want=${OLLAMA_VERSION:-$(curl -fsSLI -m 20 -o /dev/null -w '%{url_effective}' https://github.com/ollama/ollama/releases/latest | sed -n 's#.*/tag/##p')}
  if [ -n "$want" ] && [ ! -x "$home/$want/bin/ollama" ]; then
    say "installing Ollama $want"; rm -rf "$home/new"; mkdir -p "$home/new"
    from=https://github.com/ollama/ollama/releases/download/$want file=ollama-linux-amd64.tar.zst
    (cd "$home/new" && curl -fsSL --retry 5 -O "$from/$file" && curl -fsSL --retry 5 "$from/sha256sum.txt" | grep "/$file\$" | sha256sum -c --quiet - && tar --zstd -xf $file && rm $file) \
      && find "$home" -mindepth 1 -maxdepth 1 ! -name new -exec rm -rf {} + && mv "$home/new" "$home/$want" || say "Ollama $want could not be installed"
  fi
  now=$(ls -d "$home"/v*/bin/ollama 2>/dev/null | tail -n 1); [ -n "$now" ] && ln -sf "$now" /usr/local/bin/ollama
}
load(){   # the first model answers a word here, so your first message does not wait: loading and the first answer take minutes
  [ "$1" = "$first" ] || return 0
  jq -cn --arg m "$1" '{model:$m,prompt:"Hello",stream:false,options:{num_predict:32}}' | curl -sf -m 900 -d @- http://127.0.0.1:11434/api/generate >/dev/null && say "$1 is ready to chat"
}
far(){ tr '\r' '\n' </tmp/pull.log | grep -aoE '[0-9.]+ [KMG]?B/ *[0-9.]+ [KMG]?B +[0-9.]+ [KMG]?B/s +[0-9hms]+|verifying' | tail -n 1 | sed -E 's/ +/ /g; s/ ([0-9hms]+)$/, \1 left/; s/verifying/checking the download, a minute or two/' | grep . || echo "starting"; }
fetch(){
  until install; do sleep 15; done
  OLLAMA_HOST=127.0.0.1:11434 ollama serve >/tmp/ollama.log 2>&1 &
  until ollama list >/dev/null 2>&1; do sleep 1; done
  for m in $MODEL; do
    ollama show "$m" >/dev/null 2>&1 && { say "$m is on this volume already and loads onto the GPU now"; load "$m"; continue; }
    for try in 1 2 3 4 5; do
      say "downloading $m"; ollama pull "$m" >/tmp/pull.log 2>&1 & p=$!
      while kill -0 $p 2>/dev/null; do sleep 10; say "$m: $(far)"; done
      wait $p && { say "$m is downloaded and loads onto the GPU now"; load "$m"; break; }
      say "$m did not download, try $try of 5: $(tr '\r' '\n' </tmp/pull.log | tail -n 1)"; sleep 5
    done
  done
}
fetch &

cd /app/backend
new=$DATA_DIR/.first-password   # exists only until the account is seen to work, so an interrupted first start can finish
made=$DATA_DIR/.made-password   # the one this step made, shown again on every start: the log of the first start is gone by then
admin(){ python -c 'import sqlite3,sys; print(*(sqlite3.connect(sys.argv[1]).execute("select email from user where role=\"admin\" order by created_at limit 1").fetchone() or ()))' "$DATA_DIR/webui.db" 2>/dev/null; }
welcome(){ printf '%s\n' "================================================================" "Open WebUI is opening. Sign in with:" "  email:    $1" "  password: $2" "================================================================"; }
printf '%s\n' '#!/usr/local/bin/python' "import bcrypt, os, secrets, sqlite3, sys" "data = '$DATA_DIR'" \
  "password = sys.argv[1] if len(sys.argv) > 1 else secrets.token_urlsafe(12)" \
  "if not 8 <= len(password.encode()) <= 64: sys.exit('A password has to be 8 to 64 characters.')" \
  "db = sqlite3.connect(data + '/webui.db', timeout=30)" \
  "who = db.execute(\"select id, email from user where role='admin' order by created_at limit 1\").fetchone()" \
  "db.execute('update auth set password=? where id=?', (bcrypt.hashpw(password.encode(), bcrypt.gensalt()).decode(), who[0])); db.commit()" \
  "os.path.exists(data + '/.made-password') and os.remove(data + '/.made-password')" \
  "print('Sign in as', who[1], 'with', password)" >/usr/local/bin/new-password; chmod 700 /usr/local/bin/new-password
if [ -z "$(admin)" ] || [ -s "$new" ]; then
  say "first start: making your administrator account before the page can be reached"
  export WEBUI_ADMIN_EMAIL=${ADMIN_EMAIL:-admin@localhost}
  if [ ! -s "$new" ]; then
    given=${ADMIN_PASSWORD:-auto}; rm -f "$made"
    if [ "$given" = auto ] || [ ${#given} -lt 8 ] || [ ${#given} -gt 64 ]; then
      [ "$given" = auto ] || say "ADMIN_PASSWORD has to be 8 to 64 characters, so another one was made"
      given=$(python -c 'import secrets; print(secrets.token_urlsafe(12))'); printf %s "$given" >"$made"
    fi
    printf %s "$given" >"$new"
  fi
  export WEBUI_ADMIN_PASSWORD="$(cat "$new")"
  HOST=127.0.0.1 bash start.sh >/tmp/first.log 2>&1 & server=$!
  for i in $(seq 1 600); do curl -sf http://127.0.0.1:$PORT/health >/dev/null && break; kill -0 $server 2>/dev/null || break; sleep 1; done
  role=$(jq -cn '{email:env.WEBUI_ADMIN_EMAIL,password:env.WEBUI_ADMIN_PASSWORD}' | curl -s -H 'Content-Type: application/json' -d @- http://127.0.0.1:$PORT/api/v1/auths/signin | jq -r '.role // empty' 2>/dev/null)
  kill $server 2>/dev/null; wait $server 2>/dev/null
  if [ "$role" != admin ]; then
    tail -n 40 /tmp/first.log; say "no administrator account could be made, so the page stays closed: anyone could claim it"; sleep 60; exit 1
  fi
  rm -f "$new"
  welcome "$WEBUI_ADMIN_EMAIL" "$(cat "$made" 2>/dev/null || echo "the one you set in ADMIN_PASSWORD")"
else
  welcome "$(admin)" "$(cat "$made" 2>/dev/null || echo "the one you chose. Lost it? Run new-password in the web terminal")"
fi
unset ADMIN_PASSWORD WEBUI_ADMIN_PASSWORD WEBUI_ADMIN_EMAIL
exec bash start.sh
