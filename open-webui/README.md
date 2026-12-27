# Open WebUI with Ollama, with your sign-in made before the page opens

The [Open WebUI](https://github.com/open-webui/open-webui) project's own image, unchanged: `ghcr.io/open-webui/open-webui:v0.14.3`. On its first start the Pod also installs the newest release of [Ollama](https://github.com/ollama/ollama), checked against the project's own checksums, so it runs this week's models too.

A fresh Open WebUI makes whoever signs up first its administrator, and a rented machine has a public address. So on its first start this template runs Open WebUI where only the container can reach it, makes your account, and only then opens the page. If the account cannot be made, the page stays closed. Ollama itself never gets a public address. The whole start command is in the template for you to read.

## Start

1. Press **Set overrides** on the deploy page. Set `ADMIN_PASSWORD` to a password of your own, 8 to 64 characters long. Left on `auto`, the template makes one and writes it in the Pod's log at every start. Set `MODEL` if you want another first model: a name from [ollama.com](https://ollama.com/library), or `huggingface.co/maker/repository` for a GGUF model there.
2. Deploy. In our tests the page opened 3 to 6 minutes after renting, and the first model, 19 GB, was ready about 10 minutes later. A restart opens in about half a minute, and loads the model again in about 2.
3. Open **Connect > HTTP Service 8080** and sign in as `admin@localhost`.
4. The model shows at the top of the chat once it is downloaded. The Pod's log says how far it is.

## Good to know

- Any other model: open the list at the top of the chat, type its name and choose **Pull**. No restart needed. The first model stays loaded on the GPU, so it answers at once.
- The model it starts with, Muse Glimmer 1.5 30B, needs a card with 24 GB. It takes just under 20 GB there with a context of 32,768 tokens.
- Lost your password? Open the Pod's web terminal and run `new-password`, or `new-password 'one of your own'`.
- For friends or colleagues, add accounts under **Admin Panel > Users**. Nobody can sign up by themselves.
- Chats, accounts, models and Ollama are in `/workspace` on the volume. They survive a stop and are erased when you terminate the Pod.
- To stay on one Ollama release, set `OLLAMA_VERSION`, for example `v0.40.26`.
- A stopped Pod still bills its volume.

What each model needs and what the cards cost now: https://fastgpu.co/one-click-gpu-setups

Kept by FastGPU. Not made or endorsed by the Open WebUI or Ollama projects.
