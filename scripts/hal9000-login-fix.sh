#!/usr/bin/env bash
# hal9000-login-fix.sh — make the SDDM greeter software-decode the 2001 login video.
#
# WHY: Qt 6.12's FFmpeg backend tries CUDA/NVDEC hardware decode by default.
# When VRAM is occupied (e.g. by the local AI stack), cuvidCreateDecoder fails
# with CUDA_ERROR_OUT_OF_MEMORY and the greeter aborts (SIGABRT) — the login
# screen never appears. Setting QT_FFMPEG_DECODING_HW_DEVICE_TYPES to an empty
# list (",") disables ALL hardware decode backends -> software decode, which is
# trivial CPU load for a 1080p clip.
# Docs: https://doc.qt.io/qt-6/advanced-ffmpeg-configuration.html
#
# Verified 2026-12-31 in test mode: without the var the greeter core-dumps
# under GPU load; with it, the greeter survives and the video plays (visually
# confirmed against frames extracted from hal9000.mp4).
set -euo pipefail

if [ "$(id -u)" -ne 0 ]; then
  echo "Run me with sudo:  sudo $0" >&2
  exit 1
fi

D=/etc/systemd/system/sddm.service.d
F="$D/hal-video-sw-decode.conf"

mkdir -p "$D"
cat > "$F" <<'EOF'
# 2001 login screen (hal9000.mp4 in the monochrome SDDM theme):
# force software video decode in the greeter. An empty FFmpeg hw-decode
# backend list => no CUDA/NVDEC attempts => no CUDA_ERROR_OUT_OF_MEMORY
# abort when VRAM is occupied by other workloads.
# Note: user sessions launched by sddm inherit this too, so Qt-multimedia
# apps in the session also decode in software (harmless for 1080p content).
[Service]
Environment=QT_FFMPEG_DECODING_HW_DEVICE_TYPES=,
EOF

systemctl daemon-reload

echo "Installed: $F"
echo
echo "systemd's parsed view of sddm.service environment:"
systemctl show sddm -p Environment
echo
echo "The fix takes effect the next time sddm starts:"
echo "  - automatically at the next reboot, or"
echo "  - immediately via:  systemctl restart sddm"
echo "    WARNING: restarting sddm while logged in may terminate your"
echo "    current graphical session. Reboot is the safe path."
