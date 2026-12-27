# Z-Image Turbo in ComfyUI, model included

Text to image in 8 steps, on a card with 24 GB of memory. The Pod downloads the model by itself and then opens ComfyUI with its workflow ready.

## Before you start it

Set `COMFYUI_PASSWORD` and `FILEBROWSER_PASSWORD` to passwords of your own, 12 characters or more each. With a shorter one ComfyUI, or its file manager, does not start. ComfyUI asks for the first when it opens. Any user name works.

## When it runs

1. Open port 8188. A page shows how far the download is: 21 GB, a minute or two on most machines.
2. The same page turns into ComfyUI. Sign in with your password.
3. Open **Workflows** in the left bar and pick `image_z_image_turbo`.
4. Write your prompt and press **Run**.

## Which card

We timed it on rented cards. What an image takes and costs on each: https://fastgpu.co/ai-image-cost

## What is inside

- RunPod's own ComfyUI image, `runpod/comfyui:4.2.1-comfyuiv0.48.0-cuda13.2`, unchanged.
- Z-Image Turbo from `Comfy-Org/z_image_turbo` on Hugging Face, on your volume in `/workspace/models`. It stays there when you stop the Pod, and a stopped Pod still pays for its volume.
- ComfyUI on 8188, FileBrowser on 8080, JupyterLab on 8888. FileBrowser's user name is `admin`.

Z-Image Turbo has the Apache 2.0 licence. Made by FastGPU. The start command, and how to make a setup like this for other models: https://github.com/founden-bot/runpod-templates/tree/main/comfyui-with-models
