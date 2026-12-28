# Qwen3.8 Flash Next on one graphics card, behind your own key

Qwen3.8 Flash Next has 125 billion parameters and about 6 billion of them work on each word. [Basalt](https://github.com/jesdga95/basalt) keeps the parts it uses most on the card and the rest in the machine's memory, so one 32 GB card is enough. This template installs Basalt's own Linux release, v0.11.0, unchanged and checked against the project's checksums, on NVIDIA's CUDA 13 image, and downloads the model for you.

Basalt runs only on NVIDIA's RTX 50 and RTX PRO Blackwell cards, not on a B200, a B300 or an older card.

A rented machine has a public address, so Basalt starts behind an API key. Without the key it answers nothing but its lock screen and whether it is up. The whole start command is in the template for you to read.

## Start

1. Choose an RTX PRO 4500 or an RTX 5090, and a machine with 60 GB of memory (RAM) or more. With this file they were equally fast. An RTX PRO 6000 gets a fuller file by itself, and wrote more than twice as much when four requests came in together.
2. Press **Set overrides** on the deploy page and set `API_KEY` to a key of your own, 16 characters or more. Left on `auto`, the template makes one and writes it in the Pod's log at every start.
3. Deploy. The model is 98 GB, or 132 GB on an RTX PRO 6000. In our tests it was ready 5 to 6 minutes after renting. Until then port 8080 shows how much is left, and says so when a host is too slow to wait for.
4. Open **Connect > HTTP Service 8080** and paste the key. The speech bubble at the top right opens the chat.

## Use it from your own app

Base URL `https://<Pod ID>-8080.proxy.runpod.net/v1`, your key as the API key, model `qwen3.8-fn`. It speaks both the OpenAI and the Anthropic API, and takes pictures and tools.

## Settings

- `MODEL`: the file for cards under 90 GB. Smaller and larger ones are at [jesdga/Qwen3.8-Flash-Next-Basalt](https://huggingface.co/jesdga/Qwen3.8-Flash-Next-Basalt). The 3-bit `Qwen3.8-FN-UD-IQ3_XXS.basalt` was about a third faster on a 32 GB card. A file over 140 GB needs a larger container disk.
- `BIG_MODEL`: the file used instead on a card with 90 GB or more. Empty it to use `MODEL` there too.
- `PARALLEL`: how many requests are answered at the same moment. 4 to begin with.
- `CONTEXT`: how many tokens one conversation can hold. 131072 to begin with.

These are used the first time a model starts. After that, change them in Basalt itself, with the cogwheel, or in `/workspace/basalt/basalt_config.json`, and restart the Pod.

## Good to know

- The model is on the Pod's own disk, not in `/workspace`, which can be a slow network disk. So it is downloaded again after a stop, and a stopped Pod only pays for a 5 GB volume with your key and settings.
- The model has its own licence, the [Qwen Community License](https://huggingface.co/Qwen/Qwen3.8-Flash-Next/blob/main/LICENSE). Selling access to the model, or an AI assistant for coding or office work, needs a separate licence from Qwen.

Which card to choose, measured speeds and prices: https://fastgpu.co/blog/qwen3-8-flash-next-one-gpu-speed-cost

Kept by FastGPU. Not made or endorsed by the Basalt or Qwen projects.
