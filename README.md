# PerplexityOS 🚀

A zero-noise, instant-boot operating environment that directly opens the Perplexity AI page.

## Overview

PerplexityOS is a minimal, single-purpose operating system that:
- Boots directly from BIOS in 2-3 seconds
- Bypasses traditional desktop OS overhead
- Auto-loads a minimal web engine with exclusive access to https://www.perplexity.ai
- Provides a distraction-free, secure AI interaction environment

## Architecture

```
BIOS/UEFI → Bootloader → Minimal Linux Kernel → Init Script → Chromium Kiosk → Perplexity.ai
```

## Features

✅ **Ultra-Fast Boot**: 2-3 second boot times on SSDs
✅ **Zero Distractions**: No desktop, no apps, just AI
✅ **Plug-and-Play**: Bootable USB for any device
✅ **High Security**: Read-only, no downloads, no persistence
✅ **Educational Ready**: Perfect for schools, libraries, public kiosks

## Directory Structure

```
PerplexityOS/
├── bootloader/          # Custom bootloader configuration
├── kernel/              # Minimal Linux kernel config
├── rootfs/              # Root filesystem structure
├── scripts/             # Build and automation scripts
├── configs/             # System configuration files
└── build/               # Build output directory
```

## Build Requirements

- Linux development environment (WSL2 on Windows)
- GCC cross-compiler toolchain
- Buildroot or custom build system
- QEMU for testing

## Quick Start

```bash
./scripts/build.sh      # Build the OS image
./scripts/test.sh       # Test in QEMU
./scripts/create-usb.sh # Create bootable USB
```

## Target Hardware

- x86_64 systems with UEFI/BIOS boot
- Minimum 1GB RAM
- Any storage device (optimized for SSD)
- Network connectivity (Ethernet/WiFi)
