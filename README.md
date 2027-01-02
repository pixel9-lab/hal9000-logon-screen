# HAL 9000 logon screen — 2001: A Space Odyssey

SDDM greeter theme: the monochrome SDDM theme restyled for *2001: A Space
Odyssey* — the HAL 9000 monitoring-loop footage plays behind a minimal
interface: a pulsing status dot ("HAL 9000 · ALL SYSTEMS NOMINAL"), a hairline
password field raised into the upper third with a return-symbol (⏎) submit —
no placeholder, no hint line; on a wrong password HAL's refusal appears
briefly. Password-only login,
hand-drawn Gruvbox-family icons, and the three square buttons (power / reboot /
session) stacked vertically in the bottom-left corner.

![logon screen](screenshots/logonscreen.png)

## What's inside

- `sddm-themes/monochrome/` — the complete theme: `Main.qml` (background video
  layer via `MediaPlayer`, status line), `Components/LoginPanel.qml`
  (password-only login, refusal beat, return-symbol submit,
  bottom-left button stack, text-only Switch User bottom-right),
  `Components/PasswordField.qml` (hairline underline field, bare — no
  placeholder), `icons/*.svg` (Gruvbox-style glyphs), `theme.conf`,
  `metadata.desktop`.
- `sddm-config/hal-video-sw-decode.conf` — systemd drop-in forcing software
  FFmpeg decode in SDDM.
- `scripts/hal9000-login-fix.sh` — installs the drop-in
  (`sudo bash scripts/hal9000-login-fix.sh`).
- `fonts/` — IBM Plex Mono (all weights + italics, SIL Open Font License —
  `fonts/OFL.txt`). The theme's `theme.conf` sets `Font="IBM Plex Mono"`; the
  greeter runs as the `sddm` user and cannot see per-user font dirs, so the
  fonts must be installed system-wide: `sudo bash scripts/install-fonts.sh`
  (idempotent; copies to `/usr/share/fonts/truetype/ibm-plex-mono` +
  `fc-cache`).
- `screenshots/logonscreen.png`

## Requirements

- `hal9000.mp4` — **not included; the video is entirely yours to choose.**
  The theme loops whatever file sits at that path, so use any video you
  like: the HAL 9000 footage from *2001*, some other movie's computer
  screens, your own render — anything. Put it at
  `/usr/share/sddm/themes/monochrome/hal9000.mp4`.

  Spec for best results: MP4 container, H.264 (`yuv420p`), video only (no
  audio track), 1920×1080. Any resolution or aspect ratio works — the
  output is aspect-cropped to fill the screen. Convert anything with:

  ```sh
  ffmpeg -i YOUR_VIDEO -an -c:v libx264 -crf 18 -preset slow \
         -pix_fmt yuv420p -vf scale=1920:1080 -movflags +faststart hal9000.mp4
  ```

## Install

1. `sudo cp -r sddm-themes/monochrome /usr/share/sddm/themes/`
2. Place `hal9000.mp4` in the theme directory.
3. Set `Current=monochrome` under `[Theme]` in `/etc/sddm.conf` (or a drop-in
   under `/etc/sddm.conf.d/`).
4. `sudo bash scripts/install-fonts.sh` (IBM Plex Mono — the theme's font)
5. `sudo bash scripts/hal9000-login-fix.sh` (software-decode drop-in)
6. `sudo systemctl restart sddm` (or reboot).

## Layout notes

- The prompt block is raised into the upper third of the screen (field center
  ≈ 33% of screen height), under a dark veil gradient that keeps the text
  readable over bright footage.
- Password-only hairline field: thin underline, bare (no placeholder), return
  symbol (⏎) to the right (no reveal/eye icon).
- Status dot top-left: pulsing red dot + `HAL 9000 · ALL SYSTEMS NOMINAL`.
- No static hint line. On a wrong password the refusal
  `I'm afraid I can't do that` appears under the field for 3 seconds.
- Password-only login; the username field is collapsed and revealed by the
  text-only **Switch User** button (bottom-right).
- Three square buttons stacked in the bottom-left corner, top to bottom:
  **power → reboot → session gear**. The session popup opens rightward so it
  stays on screen.
- Sleep button removed.

## Why the software-decode drop-in

Qt 6.12's FFmpeg backend tries CUDA/NVDEC hardware decode first. When VRAM is
occupied (e.g. by a local AI stack), `cuvidCreateDecoder` fails with
`CUDA_ERROR_OUT_OF_MEMORY` and the greeter aborts — the login screen never
appears. `QT_FFMPEG_DECODING_HW_DEVICE_TYPES=,` disables all hardware backends;
software decode is trivial CPU load for 1080p.

## Qt 6.12 note: the greeter's phantom virtual keyboard

On Qt 6.12 the X11 (xcb) greeter can show Qt's on-screen virtual keyboard in
a corner, ignoring `QT_IM_MODULE` entirely: the xcb platform dlopens
`libQt6VirtualKeyboard` directly right after init and builds the VK UI from
the `QtQuick.VirtualKeyboard` QML module. Renaming the input-context plugin
alone is not enough — both doors must be closed.

Surgical fix (root; no package removal — Plasma hard-requires the VK QML
module's capabilities, so `zypper rm` / `apt remove` cascades into removing
Plasma itself):

```sh
# openSUSE / Fedora layout — locate both dirs on other distros
# (`rpm -ql qt6-virtualkeyboard*` / `dpkg -L`)
sudo mv /usr/lib64/qt6/plugins/platforminputcontexts/libqtvirtualkeyboardplugin.so \
        /usr/lib64/qt6/plugins/platforminputcontexts/libqtvirtualkeyboardplugin.so.disabled
sudo mv /usr/lib64/qt6/qml/QtQuick/VirtualKeyboard \
        /usr/lib64/qt6/qml/QtQuick/VirtualKeyboard.disabled
```

Revert = the two `mv`s in reverse. A package update restores the renamed
files — re-apply if the VK returns. The lock screen's own keyboard (KWin's
native one) is unaffected; physical keyboard input is unaffected (XKB).

## Known issue

If you arrive here via the KDE lock screen's Switch User button, the handoff
can fail with an SDDM socket error (pre-existing, SDDM-level, independent of
this theme). The greeter itself works — type the password and log in directly.

---

Fan-made theme for personal use. *2001: A Space Odyssey* (1968) is a product
of its rights holders; no film material is included in this repository.