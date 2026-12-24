# Install guide: ZV-E10 Open Gate 3:2 (experimental)

> **Read this first**
> - Only for the **original Sony ZV-E10 (Gen 1) on firmware 2.03**. Not for the ZV-E10 II or any other camera.
> - Proven on **one camera** so far. Yours may behave differently.
> - This is an unofficial modification. It can crash the camera, damage a recording, or affect your warranty. You use it at your own risk.
> - Do not use it for paid or one-time work until you have tested it on your own camera.

## What you need

- ZV-E10 (Gen 1), firmware 2.03. Check it in `Setup → Version`. If it is older, update with Sony's official updater first.
- A charged battery, an SD card in the camera, and a USB data cable.
- A Mac, with [`git`](https://git-scm.com) and [`uv`](https://docs.astral.sh/uv/) installed.
- Windows: the original plugin supports it, but this version has not been tested there. You need the `libusbK` driver, explained in the [developer guide](https://github.com/nolan2628/ZVE10-Plugin/blob/main/docs/developer-guide.en.md). Leave out `sudo -H` in the commands below.

Copy everything important off the SD card before you start.

## 1. Get the tools and the plugin

```bash
git clone --depth 1 -b opengate https://github.com/FarhanSml/ZVE10-Plugin.git
```

```bash
cd ZVE10-Plugin && git submodule update --init --depth 1 third_party/camtool third_party/pmca
```

Do not use `--recursive`. It downloads far more than you need and can hang on a dead server.

Put `libzve10plugin-opengate-full-en.so` from the release page into the `ZVE10-Plugin` folder, then check it:

```bash
shasum -a 256 libzve10plugin-opengate-full-en.so
```

The result must be exactly:

```
a1a9e19c18938d2798c2254a8503835294d57e8a5c16895a61ff7a6160d07386
```

If it is different, stop and download the file again.

## 2. Connect the camera

1. On the camera, set `Setup → USB Connection → Mass Storage`.
2. Plug in the USB cable and wait about 30 seconds.

Rules for every command below:

- Run **one command at a time**, from inside the `ZVE10-Plugin` folder.
- The camera may show "Please check the connected device" or switch to Playback. That is normal. Do not unplug while a command is running.
- If the next command cannot find the camera, unplug and replug the USB cable. Do not turn the camera off. Wait 30 seconds and try again.

## 3. Check the camera (read only)

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --check
```

Continue only if the firmware version is `30110_06.2026060501` and both byte checks end in `OK`. If you see `MISMATCH`, **stop**.

## 4. Install

Send the plugin:

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --so libzve10plugin-opengate-full-en.so --stage-tmp
```

Continue only if the last line starts with `[成功]` (success).

If you already use ZVE10-Plugin and its menu opens with C1, skip to step 5. Otherwise, turn on loading at startup:

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --enable-preload
```

Then switch the camera to a normal cold start. This changes one setting in a camera system file. The tool saves a backup in `backups/kemco`. Keep that folder.

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --enable-coldboot
```

## 5. Full restart

1. Turn the camera off with the power switch and wait 15 seconds.
2. Unplug USB.
3. Take the battery out for 10 seconds, put it back, and turn the camera on.
4. Wait about 15 seconds, then press **C1**. The plugin menu should open.

Turning the camera off and on is not enough. Without the battery step, the camera keeps running the old state.

**Menu does not open?** On some cameras the saved memory image has to be dropped once. Reconnect USB, run this, then repeat step 5:

```bash
sudo -H PMCA_ROOT="$PWD/third_party/pmca" uv run --with pyusb --with libusb-package --with pycryptodomex python third_party/camtool/cam.py sh -t 20 "echo 1 > /sys/power/image_drop; echo __CAM_DONE__"
```

## 6. Record in open gate

1. Put the camera in **photo mode**. The plugin refuses to switch while you are in video mode.
2. Press **C1 → Image → Video Sampling & Bitrate → Open Gate 3:2**.
3. Start with the default, 8bit 4:2:0 50M. If that works, try 10bit 4:2:2 100M.
4. Switch to video mode, wait 10 seconds, and record a 5-second test.
5. To go back, return to photo mode and choose **Stock OFF**.

Open Gate turns itself off every time the camera fully restarts. That is on purpose, so a crash cannot repeat on its own.

Only tested with the camera set to **NTSC**. PAL is untested.

## 7. Edit

The file is 1920×1080 pixels with the 3:2 picture squeezed into it. The camera also labels it as 1920×1280, but some editors ignore that label.

In DaVinci Resolve:

1. Set the timeline to **1920 × 1280**.
2. In `Inspector → Transform → Zoom`, unlink X and Y.
3. Keep **X = 1.000** and set **Y = 1.185**.

Round objects should look round.

## If something goes wrong

- **Camera frozen or restarting:** take the battery out for 10 seconds and turn it on again. Open Gate will be off.
- **Still not right:** turn the camera on **without an SD card**. The plugin does not run without a card.
- **Turn the plugin off:** put an empty file named `ZVP_OFF` in the root of the SD card and restart.

## Uninstall

Without a computer: put an empty file named `ZVP_UNINSTALL` in the root of the SD card, turn the camera on once, then delete the file.

If you ran `--enable-coldboot`, put that setting back too:

```bash
sudo -H uv run python tools/probe_zve10_runtime.py --restore-warmboot
```
