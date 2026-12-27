# ComfyUI with its models already there

A rented ComfyUI usually opens with red boxes: the workflow is there and the models are not. This start command downloads them first, shows how far it is on the page where ComfyUI will be, and then starts [RunPod's own ComfyUI image](https://hub.docker.com/r/runpod/comfyui), unchanged.

| Template | What you get | Order page |
|---|---|---|
| **[Wan 2.2 14B](wan-2-2.md)** | Text to video and image to video, 69 GB of models | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#wan-2-2-comfyui) |
| **[Z-Image Turbo](z-image-turbo.md)** | Text to image in 8 steps, 21 GB of models | [Start on the cheapest free card](https://fastgpu.co/one-click-gpu-setups?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates#z-image-turbo-comfyui) |

Both need a card with 24 GB of memory. What a clip or a picture takes and costs on each card, timed: [video](https://fastgpu.co/ai-video-cost?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates), [images](https://fastgpu.co/ai-image-cost?utm_source=github&utm_medium=readme&utm_campaign=runpod-templates).

## Make one for your own models

Copy one of the two `.json` files here into a template of your own and change three settings:

- **`FILES`**: one file per line, as `<folder in models/> <Hugging Face repository> <path in it> <size in bytes>`. The size is how the script knows that a download is complete. Hugging Face shows it on the file's page, under "Size of remote file".
- **`WORKFLOWS`**: the names of [ComfyUI's ready-made workflows](https://github.com/Comfy-Org/workflow_templates) to put in the Workflows list, without `.json`.
- **`NAME`**: what the progress page calls it.

Give the volume room for all of the files and about 40 GB more, since ComfyUI itself and your pictures live there too. For a model that Hugging Face only gives to people who are signed in, add your token as `HF_TOKEN`.

## Good to know

- `COMFYUI_PASSWORD` and `FILEBROWSER_PASSWORD` need 12 characters or more. RunPod's image does not start ComfyUI with a shorter one.
- Set the container's entrypoint to `bash -c`, as the `.json` files do. RunPod's image has an entrypoint of its own that ignores the start command, and ComfyUI would open without your models.
- The models are on the volume, in `/workspace/models`. A Pod you stop and start again does not download them twice.
- A download that breaks off is tried six times. If a file still does not come, ComfyUI starts without it, and the log says which one.
