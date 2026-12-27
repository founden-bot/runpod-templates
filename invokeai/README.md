# InvokeAI 7, with your sign-in made before the page opens

The [InvokeAI](https://github.com/invoke-ai/InvokeAI) project's own image, unchanged: `ghcr.io/invoke-ai/invokeai:v7.0.1-cuda`.

A fresh InvokeAI gives its administrator account to whoever opens it first, and a rented machine has a public address. So on its first start this template runs InvokeAI where only the container can reach it, makes your account, and only then opens the page. If the account cannot be made, InvokeAI stays closed. The whole start command is in the template for you to read.

## Start

1. Press **Set overrides** on the deploy page and set `ADMIN_PASSWORD` to a password of your own, at least 8 characters long. Left on `auto`, the template makes one and writes it in the Pod's log.
2. Deploy. The first start downloads the image, which took 9 to 11 minutes on the machines we tried. A restart takes about half a minute.
3. Open **Connect > HTTP Service 9090** and sign in as `admin`.
4. InvokeAI's home page offers a starter bundle of models. Install it and generate.

## Good to know

- Models, pictures and accounts are in `/workspace/invokeai` on the volume. They survive a stop and are erased when you terminate the Pod.
- Needs an RTX 20 series card or newer and a CUDA 13.0 driver; the template only accepts machines that have one. 24 GB (RTX 3090, RTX 4090) runs nearly every model InvokeAI lists.
- The Z-Image and FLUX.1 bundles contain a file that Hugging Face gives only to signed-in users: add your Hugging Face token in InvokeAI's Model Manager first. The recommended SDXL bundle needs none.
- New password: open the Pod's web terminal and run `echo 'New-password-1' | gosu ubuntu invoke-usermod --user admin --password-stdin`.
- A stopped Pod still bills its volume.

Measured pictures per card, prices and help: https://fastgpu.co/blog/run-invokeai-on-a-cloud-gpu

Kept by FastGPU. Not made or endorsed by the InvokeAI project.
