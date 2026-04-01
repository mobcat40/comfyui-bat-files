# ComfyUI Installation Plan

## Overview

Deploy a new ComfyUI instance that mirrors the `D:\ComfyUI-dev` layout. The plan asks the user for an install path, then builds everything from scratch.

---

## Step 0 — Ask the User

Ask for the target install path (e.g. `C:\ComfyUI`). All subsequent paths are relative to this **base folder**.

---

## Step 1 — Create Folder Structure

```
<base>\
├── comfyui\          ← git clone goes here
├── venv\             ← Python venv lives here (sibling to comfyui)
├── logs\             ← created by tee.py on first run, but create it now
```

```bash
mkdir -p "<base>"
mkdir -p "<base>/logs"
```

---

## Step 2 — Git Clone ComfyUI

```bash
cd "<base>"
git clone https://github.com/comfyanonymous/ComfyUI.git comfyui
```

---

## Step 3 — Create Python venv

Use Python 3.11 (matching the dev setup). The venv sits at `<base>\venv`, NOT inside comfyui.

```bash
cd "<base>"
python -m venv venv
```

> If the system `python` is not 3.11, locate the correct interpreter first (e.g. `py -3.11 -m venv venv`).

---

## Step 4 — Install ComfyUI pip Dependencies

```bash
"<base>/venv/Scripts/pip.exe" install -r "<base>/comfyui/requirements.txt"
```

This installs all ComfyUI dependencies including: comfyui-frontend-package, torchsde, numpy, einops, transformers, tokenizers, sentencepiece, safetensors, aiohttp, yarl, pyyaml, Pillow, scipy, tqdm, psutil, alembic, SQLAlchemy, filelock, av, comfy-kitchen, comfy-aimdo, requests, simpleeval, blake3, kornia, spandrel, pydantic, pydantic-settings, PyOpenGL, glfw. This will also pull stable torch — we overwrite it next.

---

## Step 5 — Install PyTorch Nightlies (CUDA 13.0)

```bash
"<base>/venv/Scripts/pip.exe" install --pre torch torchvision torchaudio --index-url https://download.pytorch.org/whl/nightly/cu130
```

This overwrites stable torch with the latest nightly builds with CUDA 13.0 support (matching `2.12.0.dev+cu130`). Done **after** requirements.txt so nightlies are never downgraded.

---

## Step 6 — Create `tee.py`

Write `<base>\tee.py` with the following content:

```python
import sys
import os
from datetime import datetime

# Create logs folder if it doesn't exist
os.makedirs('logs', exist_ok=True)

# Generate timestamped filename
timestamp = datetime.now().strftime('%Y%m%d_%H%M%S')
archive_log = f'logs/comfyui_{timestamp}.log'

with open('comfyui.log', 'w', encoding='utf-8', errors='replace') as f, \
     open(archive_log, 'w', encoding='utf-8', errors='replace') as archive:
    for line in sys.stdin:
        sys.stdout.write(line)
        sys.stdout.flush()
        # Handle surrogate characters from Windows console
        clean_line = line.encode('utf-8', errors='replace').decode('utf-8')
        f.write(clean_line)
        f.flush()
        archive.write(clean_line)
        archive.flush()
```

---

## Step 7 — Create `run_comfyui_fast.bat`

Write `<base>\run_comfyui_fast.bat`:

```bat
@echo off
cd /d "%~dp0"
REM Optimized for maximum GPU utilization - no SageAttention
set TORCH_SHOW_CPP_STACKTRACES=1
set TORCH_DISABLE_ADDR2LINE=1
set FOR_DISABLE_CONSOLE_CTRL_HANDLER=1
set MKL_THREADING_LAYER=GNU
set CUDA_DEVICE_ORDER=PCI_BUS_ID
venv\Scripts\python.exe -u comfyui\main.py --auto-launch 2>&1 | venv\Scripts\python.exe tee.py
exit
```

---

## Step 8 — Create `run_comfyui_fp32.bat`

Write `<base>\run_comfyui_fp32.bat`:

```bat
@echo off
cd /d "%~dp0"
set CUDA_LAUNCH_BLOCKING=1
set TORCH_SHOW_CPP_STACKTRACES=1
set TORCH_CUDNN_V8_API_DISABLED=1
set CUBLAS_WORKSPACE_CONFIG=:4096:8
set CUDA_MODULE_LOADING=LAZY
set PYTORCH_NO_CUDA_MEMORY_CACHING=1
venv\Scripts\python.exe -u comfyui\main.py --auto-launch --disable-cuda-malloc --disable-pinned-memory --force-fp32 --fp32-vae --fp32-text-enc 2>&1 | venv\Scripts\python.exe tee.py
exit
```

---

## Step 9 — Create Shortcuts (.lnk files)

Create 4 Windows shortcuts in `<base>\` using PowerShell's WScript.Shell COM object:

| Shortcut Name | Target Path |
|---|---|
| `models.lnk` | `<base>\comfyui\models\checkpoints` |
| `output.lnk` | `<base>\comfyui\output` |
| `user.lnk` | `<base>\comfyui\user` |
| `workflows.lnk` | `<base>\comfyui\user\default\workflows` |

PowerShell command pattern for each:

```powershell
$sh = New-Object -ComObject WScript.Shell
$lnk = $sh.CreateShortcut('<base>\models.lnk')
$lnk.TargetPath = '<base>\comfyui\models\checkpoints'
$lnk.Save()
```

> Note: Some target folders (like `user\default\workflows`) may not exist until ComfyUI runs for the first time. The shortcuts will still work once the folders are created on first launch.

---

## Step 10 — Verify

1. Confirm venv Python version: `<base>\venv\Scripts\python.exe --version` → should be 3.11.x
2. Confirm torch is nightly CUDA 13.0: `<base>\venv\Scripts\python.exe -c "import torch; print(torch.__version__)"` → should show `2.12.0.dev*+cu130`
3. Confirm comfyui git remote: `git -C <base>\comfyui remote -v` → `https://github.com/comfyanonymous/ComfyUI.git`
4. Optionally do a dry-run launch to verify everything loads

---

## Final Layout

```
<base>\
├── comfyui\                  ← git clone of ComfyUI
│   ├── main.py
│   ├── models\
│   ├── custom_nodes\
│   ├── user\
│   ├── output\
│   └── ...
├── venv\                     ← Python 3.11 venv with all deps
├── logs\                     ← timestamped log archives
├── comfyui.log               ← current session log (created on first run)
├── tee.py                    ← log splitter
├── run_comfyui_fast.bat      ← GPU-optimized launcher
├── run_comfyui_fp32.bat      ← FP32 debug/stability launcher
├── models.lnk                → comfyui\models\checkpoints
├── output.lnk                → comfyui\output
├── user.lnk                  → comfyui\user
└── workflows.lnk             → comfyui\user\default\workflows
```
