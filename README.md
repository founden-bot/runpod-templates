# RunPod templates that are ready when you open them

Seven public [RunPod](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates) templates for open-source AI apps. Each runs the app's own image, or RunPod's, unchanged. The start commands here take away what usually stands between renting a GPU and using it: an open administrator account, or a ComfyUI without its models.

| Template | What you get | Order page |
|---|---|---|
| **[Open WebUI with Ollama](open-webui)** | A private chat page. Load any open model by its name. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#open-webui) |
| **[Basalt with Qwen4 35B](basalt)** | A fast chat page and API on NVIDIA's RTX 50 and RTX PRO Blackwell cards, behind your own key. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#basalt) |
| **[Qwen3.8 Flash Next](basalt)** | A 125-billion-parameter model on one 32 GB card, with the same chat page, API and key. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#qwen3-8-flash-next-4bit) |
| **[DeepSeek V4.1 Flash](basalt)** | A 763-billion-parameter model on one RTX PRO 6000 and the memory beside it, with the same chat page, API and key. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#deepseek-v4-1-flash-one-card) |
| **[InvokeAI 7](invokeai)** | InvokeAI's canvas and workflows, signed in as you. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#invokeai) |
| **[ComfyUI with Wan 2.2](comfyui-with-models)** | Text to video and image to video, with the models downloaded for you. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#wan-2-2-comfyui) |
| **[ComfyUI with Z-Image Turbo](comfyui-with-models)** | Text to image in 8 steps, with the model downloaded for you. | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#z-image-turbo-comfyui) |

**Your account is made first.** A fresh Open WebUI, and a fresh InvokeAI 7, hand the administrator account to whoever opens the page first. On your own computer that is you. On a rented machine the page has a public address, so it can be anyone. These two templates first run the app where only the container can reach it, make your account, check that it signs in, and only then open the page. If that fails, the page stays closed.

**Your models are there first.** ComfyUI on a rented machine opens with its workflows and without the models. The ComfyUI templates download them, show how far they are, and then open ComfyUI. [Make one for your own models](comfyui-with-models#make-one-for-your-own-models) with three settings.

Plain ComfyUI, vLLM, AI Toolkit, PyTorch and single language models are on [the same page](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates), with today's price of each card.

Some of the links are from our partners. We might earn a commission if you click one.

<!-- q1-2027-rates -->
## Q1 2027 GPU sizing & live RunPod cost check

Before launching a pod, check live VRAM sizing, `$/hr`, `$/1M output tokens`, and Spot vs On-Demand vs Flat Monthly alternatives (including RunPod `$0` egress and scale-to-zero Flex) on [fastgpu.co/calculator](https://fastgpu.co/calculator?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates) or compare live interruptible rates on [fastgpu.co/spot-vs-on-demand](https://fastgpu.co/spot-vs-on-demand?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates).

- **New to RunPod?** Sign up with Google through the template deploy link and load at least $10 to qualify for RunPod's first-deposit bonus credit ($5 to $500 outside Europe; fixed $5 in Europe). [Full terms](https://fastgpu.co/free-gpu-credits/runpod?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates).
<!-- /q1-2027-rates -->

## Use them somewhere else

The Open WebUI and InvokeAI templates are not tied to RunPod, and the ComfyUI ones build on RunPod's public image. Each folder has the start command and a `.json` file with the image, the settings, the port and the disk sizes, so you can make the same template on another cloud, or run it with Docker:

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

**`basalt/start.sh`**
1. Stops with a plain message, before anything is downloaded, when the card is not an RTX 50 or RTX PRO Blackwell one, its driver is too old for Basalt, or the machine is too small for the model (`NEEDS`, in GB of card and memory together).
2. Takes your `API_KEY`, or makes one and keeps it on the volume.
3. Installs Basalt's own release and checks it against the project's checksums.
4. Downloads `MODEL` to the machine's own disk (or `BIG_MODEL`, on a card with 90 GB or more, or on a machine with the memory `BIG_RAM` names), with a progress page on the port meanwhile, and starts Basalt behind the key. The page says how long is left, and when the host is too slow to wait for.

**`invokeai/first_admin.py`** does step 3 for InvokeAI, through InvokeAI's own setup call.

**`comfyui-with-models/start.sh`** downloads the files in `FILES` to the volume, serves a progress page meanwhile, puts the workflows in ComfyUI's list, and hands over to the start script of RunPod's image.

A later start finds the account and the models on the volume and goes straight to the page.

## Something wrong?

[Open an issue](https://github.com/founden-bot/runpod-templates/issues) with the lines of the Pod's log that start with `[setup]`. Leave out your password or key.

Kept by [FastGPU](https://fastgpu.co/?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates), which compares GPU cloud prices. Not made or endorsed by RunPod, or by the Open WebUI, Ollama, InvokeAI, ComfyUI or Basalt projects. MIT licence for the files here; the apps keep their own.

## Q1 2027 Hyperscaler Migration TCO

Comparing 90-day compute and egress moving off AWS, GCP, or Azure onto independent GPU clouds? Use the [FastGPU Q1 2027 GPU Migration TCO Planner](https://fastgpu.co/q1-gpu-migration?utm_source=github&utm_medium=runpod-templates&utm_campaign=q1-2027-migration).

<!-- vram-benchmark-2027 -->
## Jan 2027 Live RunPod GPU Rates & $/GB-VRAM/hr Comparison

Compare live RunPod hourly rates side-by-side against 68 other GPU clouds ([full $/GB-VRAM/hr benchmark](https://github.com/founden-bot/fastgpu-cloud-gpu-prices/tree/main/vram-benchmark) | [Open in Colab](https://colab.research.google.com/github/founden-bot/fastgpu-cloud-gpu-prices/blob/main/notebooks/2027_vram_price_and_h100_a100_4090_picker.ipynb)):

- **H100 PCIe (80 GB):** [$1.99/hr on RunPod](https://fastgpu.co/providers/runpod/h100-pcie?utm_source=github&utm_medium=runpod-templates&utm_campaign=vram-price-2027) ($0.0249/GB-VRAM/hr, lowest live on-demand rate across major clouds)
- **RTX 4090 (24 GB):** [$0.34/hr on RunPod](https://fastgpu.co/providers/runpod/rtx-4090?utm_source=github&utm_medium=runpod-templates&utm_campaign=vram-price-2027) ($0.0142/GB-VRAM/hr, per-second billing, $0 egress on native volumes)
- **RTX 5090 (32 GB):** [$0.69/hr on RunPod](https://fastgpu.co/providers/runpod/rtx-5090?utm_source=github&utm_medium=runpod-templates&utm_campaign=vram-price-2027) ($0.0216/GB-VRAM/hr)
- **A100 80GB:** [$1.39/hr on RunPod](https://fastgpu.co/providers/runpod/a100-80gb?utm_source=github&utm_medium=runpod-templates&utm_campaign=vram-price-2027) ($0.0174/GB-VRAM/hr)
- **H100 SXM (80 GB):** [$2.69/hr on RunPod](https://fastgpu.co/providers/runpod/h100-sxm?utm_source=github&utm_medium=runpod-templates&utm_campaign=vram-price-2027) ($0.0336/GB-VRAM/hr)

New RunPod accounts signing up via Google and funding $10 unlock a $10 starter bonus. Some of the links are from our partners. We might earn a commission if you click one.
<!-- /vram-benchmark-2027 -->
