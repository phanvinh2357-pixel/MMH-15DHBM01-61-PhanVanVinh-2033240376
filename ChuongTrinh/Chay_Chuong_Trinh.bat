@echo off
chcp 65001 >nul
set "PYTHONIOENCODING=utf-8"
title CHUONG TRINH MO PHONG VA KIEM THU HKDF (RFC 5869) - NHOM 61
cd /d "%~dp0"

set "PYTHON_EXE=python"
if exist "venv\Scripts\python.exe" (
    set "PYTHON_EXE=venv\Scripts\python.exe"
)

"%PYTHON_EXE%" 02_Program\main.py
pause