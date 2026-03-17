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
