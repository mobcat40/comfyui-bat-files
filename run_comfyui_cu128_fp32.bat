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
