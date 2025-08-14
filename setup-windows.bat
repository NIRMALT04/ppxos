@echo off
echo PerplexityOS Setup for Windows
echo ================================

echo.
echo Step 1: Checking WSL installation...
wsl --list --verbose

echo.
echo Step 2: Starting Ubuntu-22.04...
echo You'll need to manually run these commands in WSL:
echo.
echo   sudo apt update
echo   sudo apt install -y build-essential git wget curl qemu-system-x86 grub-pc-bin grub-efi-amd64-bin syslinux syslinux-utils parted dosfstools bc bison flex libssl-dev libncurses5-dev unzip
echo   cd /mnt/c/Users/Nirmal/PerplexityOS
echo   ./scripts/build.sh
echo.

echo Opening WSL terminal...
wsl -d Ubuntu-22.04

pause
