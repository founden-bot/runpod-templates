# Wan 2.2 14B in ComfyUI, models included

Text to video and image to video, on a card with 24 GB of memory or more. The Pod downloads the models by itself and then opens ComfyUI with both workflows ready.

## Before you start it

Set `COMFYUI_PASSWORD` and `FILEBROWSER_PASSWORD` to passwords of your own, 12 characters or more each. With a shorter one ComfyUI, or its file manager, does not start. ComfyUI asks for the first when it opens. Any user name works.

## When it runs

1. Open port 8188. A page shows how far the download is: 69 GB, a few minutes on most machines.
2. The same page turns into ComfyUI. Sign in with your password.
3. Open **Workflows** in the left bar and pick `video_wan2_2_14B_t2v` (text to video) or `video_wan2_2_14B_i2v` (image to video).
4. Write your prompt and press **Run**.

Both workflows can make a clip in 4 steps (quick, for trying prompts) or 20 steps (for the final version). The switch is in the workflow.

## Which card

We timed Wan 2.2 on rented cards. What one clip takes and costs on each: https://fastgpu.co/ai-video-cost/wan-2-2

## What is inside

- RunPod's own ComfyUI image, `runpod/comfyui:4.2.1-comfyuiv0.48.0-cuda13.2`, unchanged.
- The 8-bit Wan 2.2 14B files from `Comfy-Org/Wan-2.2` on Hugging Face, on your volume in `/workspace/models`. They stay there when you stop the Pod, and a stopped Pod still pays for its volume.
- ComfyUI on 8188, FileBrowser on 8080, JupyterLab on 8888. FileBrowser's user name is `admin`.

Wan 2.2 has the Apache 2.0 licence. Made by FastGPU. The start command, and how to make a setup like this for other models: https://github.com/founden-bot/runpod-templates/tree/main/comfyui-with-models
