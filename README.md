# RunPod templates that open on your own sign-in

Two public [RunPod](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates) templates for open-source AI apps. Each runs the project's own image, unchanged. The start command here adds one thing: **your administrator account is made before anyone else can open the page.**

A fresh Open WebUI, and a fresh InvokeAI 7, hand the administrator account to whoever opens the page first. On your own computer that is you. On a rented machine the page has a public address, so it can be anyone. These templates first run the app where only the container can reach it, make your account, check that it signs in, and only then open the page. If that fails, the page stays closed.

| Template | What you get | Order page |
|---|---|---|
| **[Open WebUI with Ollama](open-webui)** | A private chat page. Load any open model by its name. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#open-webui) |
| **[InvokeAI 7](invokeai)** | InvokeAI's canvas and workflows, signed in as you. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#invokeai) |

Setups for ComfyUI, vLLM, AI Toolkit, PyTorch and single models are on [the same page](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates), with today's price of each card.

Some of the links are from our partners. We might earn a commission if you click one.

## Use them somewhere else

Nothing here is tied to RunPod. Each folder has the start command and a `template.json` with the image, the settings, the port and the disk sizes, so you can make the same template on another cloud, or run it with Docker:

```bash
docker run --gpus all -p 8080:8080 -v openwebui:/workspace \
  -e MODEL=muse-glimmer-1.5:30b -e ADMIN_PASSWORD='a password of your own' \
  ghcr.io/open-webui/open-webui:v0.14.3 bash -c "$(cat open-webui/start.sh)"
```

## What the start commands do

**`open-webui/start.sh`**
1. Installs Ollama's newest release on the volume and checks it against the `sha256sum.txt` of that release. Ollama listens inside the machine only.
2. Downloads `MODEL` in the background, trying again when a download breaks off.
3. On the first start, runs Open WebUI on `127.0.0.1`, makes the administrator, signs in with it to be sure, and stops it again.
4. Opens the page. Nobody else can sign up.

**`invokeai/first_admin.py`** does step 3 for InvokeAI, through InvokeAI's own setup call.

A later start finds the account on the volume and goes straight to the page.

## Something wrong?

[Open an issue](https://github.com/founden-bot/runpod-templates/issues) with the lines of the Pod's log that start with `[setup]`. Leave out your password.

Kept by [FastGPU](https://fastgpu.co/?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates), which compares GPU cloud prices. Not made or endorsed by RunPod, or by the Open WebUI, Ollama or InvokeAI projects. MIT licence for the files here; the apps keep their own.
