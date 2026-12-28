# Basalt with Qwen4 35B, behind your own key

[Basalt](https://github.com/jesdga95/basalt) runs open language models on NVIDIA's RTX 50 and RTX PRO Blackwell cards, and only on those. The B200 and B300 are Blackwell too, but of a different kind that it does not run on. The project offers no ready-made container image. This template installs its own Linux release, v0.11.0, unchanged and checked against the project's checksums, on NVIDIA's CUDA 13 image.

A rented machine has a public address, so Basalt starts behind an API key. Without the key it answers nothing but its lock screen and whether it is up. The whole start command is in the template for you to read.

## Start

1. Choose an RTX 50 or RTX PRO Blackwell card. The RTX PRO 4000 (24 GB) is enough for the model it starts with. On any other card Basalt cannot run, and the Pod's log says so.
2. Press **Set overrides** on the deploy page and set `API_KEY` to a key of your own, 16 characters or more. Left on `auto`, the template makes one and writes it in the Pod's log at every start.
3. Deploy. In our tests Basalt was ready 1.5 to 3 minutes after renting. Until then port 8080 shows how far the download is.
4. Open **Connect > HTTP Service 8080** and paste the key. The speech bubble at the top right opens the chat.

## Use it from your own app

Base URL `https://<Pod ID>-8080.proxy.runpod.net/v1`, your key as the API key, model `qwen4-35b-a3b`. It speaks both the OpenAI and the Anthropic API, and takes pictures and tools.

## Settings

- `MODEL`: any file made for Basalt, as `maker/repository/file.basalt` on Hugging Face. We also ran `jesdga/Muse-Glimmer-1.5-Basalt/Muse-Glimmer-1.5-30B-NVFP4.basalt` on a 32 GB card, and `jesdga/Qwen4-35B-A3B-Basalt/Qwen4-35B-A3B-MXFP8.basalt`, a more precise build of 62 GB, on an RTX PRO 6000. A file larger than about 70 GB needs a larger container disk.
- `PARALLEL`: how many requests are answered at the same moment. 4 to begin with. With 16, use a `CONTEXT` of 32768.
- `CONTEXT`: how many tokens one conversation can hold. 131072 to begin with.

These three are used the first time a model starts. After that, change them in Basalt itself, with the cogwheel, or in `/workspace/basalt/basalt_config.json`, and restart the Pod.

## Good to know

- The model is on the Pod's own disk, not in `/workspace`. There it was half as fast when we tried it, because `/workspace` can be a network disk. So the model is downloaded again after a stop, and a stopped Pod only pays for a 5 GB volume with your key and settings.
- If the download stays slow, the host has a slow connection. Terminate the Pod and deploy again.

Which card to choose, measured speeds, prices and help: https://fastgpu.co/blog/run-basalt-on-a-cloud-gpu

Kept by FastGPU. Not made or endorsed by the Basalt project.
