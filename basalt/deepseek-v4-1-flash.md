# DeepSeek V4.1 Flash on one graphics card, behind your own key

DeepSeek V4.1 Flash has 763 billion parameters, and as published it fills two B300 cards. [Basalt](https://github.com/jesdga95/basalt) keeps the parts it uses most on one card, others in the machine's memory and the model's large word table on the disk. With a smaller build of the model, one RTX PRO 6000 is enough. This template installs Basalt's own Linux release, v0.11.0, unchanged and checked against the project's checksums, on NVIDIA's CUDA 13 image, and downloads the model for you.

Basalt runs only on NVIDIA's RTX 50 and RTX PRO Blackwell cards, not on a B200, a B300 or an older card. This model needs an RTX PRO 6000: a smaller card stops with a message before anything is downloaded.

A rented machine has a public address, so Basalt starts behind an API key. Without the key it answers nothing but its lock screen and whether it is up. The whole start command is in the template for you to read.

## Start

1. Choose an RTX PRO 6000. With 180 GB of memory (RAM) or more it takes the most exact file, of 402 GB. With less it takes one of 334 GB.
2. Press **Set overrides** on the deploy page and set `API_KEY` to a key of your own, 16 characters or more. Left on `auto`, the template makes one and writes it in the Pod's log at every start.
3. Deploy, and look at port 8080 after a minute: it says how long the download has to go. In our test the whole start took 3 minutes. Two other machines would have needed more than an hour, at the same price. When the page says the host is slow, terminate it and choose another region.
4. Open **Connect > HTTP Service 8080** and paste the key. The speech bubble at the top right opens the chat.

## Use it from your own app

Base URL `https://<Pod ID>-8080.proxy.runpod.net/v1`, your key as the API key, model `deepseek-v4.1-flash-1214`. It speaks both the OpenAI and the Anthropic API, and takes pictures and tools.

## Settings

- `BIG_MODEL`: the file for a machine with a 96 GB card and at least `BIG_RAM` GB of memory. Empty it to use `MODEL` there too, which was about half as fast again in our test and strays a little further from DeepSeek's own answers.
- `MODEL`: the file for every other machine. All four sizes are at [florian862-art/DeepSeek-V4.1-Flash-1214-STQ-Basalt](https://huggingface.co/florian862-art/DeepSeek-V4.1-Flash-1214-STQ-Basalt).
- `NEEDS`: how many GB the card and the memory must have together, so that a machine that is too small stops at once.
- `PARALLEL`: how many requests are answered at the same moment. 4 to begin with.
- `CONTEXT`: how many tokens one conversation can hold. 131072 to begin with.

These are used the first time a model starts. After that, change them in Basalt itself, with the cogwheel, or in `/workspace/basalt/basalt_config.json`, and restart the Pod.

## Good to know

- The model is on the Pod's own disk, not in `/workspace`, which can be a slow network disk. So it is downloaded again after a stop, and a stopped Pod only pays for a 5 GB volume with your key and settings.
- DeepSeek published the model under the MIT licence. The smaller builds were made by florian862-art, under the same licence.

Measured speeds and prices: https://fastgpu.co/blog/deepseek-v4-1-flash-one-gpu-speed-cost

Kept by FastGPU. Not made or endorsed by the Basalt or DeepSeek projects, or by the maker of the builds.
