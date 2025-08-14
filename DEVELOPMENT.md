# PerplexityOS Development Guide

## 🎯 Project Overview

PerplexityOS is a specialized, minimal Linux distribution designed to boot directly to the Perplexity AI interface with maximum speed and minimum distractions.

## 📁 Project Structure

```
PerplexityOS/
├── README.md              # Project overview and features
├── DEVELOPMENT.md          # This development guide
├── bootloader/             # Bootloader configurations
├── kernel/                 # Linux kernel configuration
│   └── linux.fragment     # Kernel config optimizations
├── rootfs/                 # Root filesystem overlay
│   ├── etc/systemd/system/ # SystemD service configurations
│   └── usr/bin/            # Custom startup scripts
├── scripts/                # Build and deployment scripts
│   ├── build.sh           # Main build script (uses Buildroot)
│   ├── test.sh            # QEMU testing script
│   ├── create-usb.sh      # USB creation script
│   └── post-build.sh      # Post-build configuration
├── configs/                # System configuration files
│   ├── perplexity_defconfig # Buildroot configuration
│   └── busybox.fragment   # BusyBox minimal config
└── build/                  # Build output directory
```

## 🏗️ Architecture

### Boot Flow
```
BIOS/UEFI → Bootloader → Linux Kernel → SystemD → X11 → Chromium (Kiosk) → Perplexity.ai
```

### Key Components

1. **Minimal Linux Kernel**
   - Optimized for fast boot
   - Essential drivers only
   - No debugging symbols

2. **SystemD Init**
   - Custom service for kiosk mode
   - Network configuration
   - Optimized boot targets

3. **X11 Server**
   - Minimal Xorg configuration
   - VESA fallback driver
   - Automatic display detection

4. **Chromium Browser**
   - Full kiosk mode
   - Single-site access (Perplexity.ai)
   - Hardware acceleration
   - No user data persistence

## 🛠️ Development Environment Setup

### Prerequisites (Windows with WSL2)

1. **Install WSL2 with Ubuntu**:
   ```powershell
   wsl --install -d Ubuntu-22.04
   ```

2. **Install build dependencies** (in WSL2):
   ```bash
   sudo apt update
   sudo apt install -y \
     build-essential git wget curl \
     qemu-system-x86 \
     grub-pc-bin grub-efi-amd64-bin \
     syslinux syslinux-utils \
     parted dosfstools \
     bc bison flex libssl-dev \
     libncurses5-dev unzip
   ```

### Building PerplexityOS

1. **Clone and setup**:
   ```bash
   cd /mnt/c/Users/Nirmal/PerplexityOS
   ```

2. **Build the OS** (takes 30-60 minutes):
   ```bash
   ./scripts/build.sh
   ```

3. **Test in QEMU**:
   ```bash
   ./scripts/test.sh
   ```

4. **Create bootable USB** (requires sudo):
   ```bash
   sudo ./scripts/create-usb.sh /dev/sdX
   ```

## 📋 Build Process Details

### 1. Buildroot Setup
- Downloads and configures Buildroot 2024.02.6
- Applies custom defconfig for minimal system
- Cross-compiles entire Linux system

### 2. Kernel Configuration
- Uses x86_64 defconfig as base
- Applies performance optimizations
- Includes essential drivers only
- Disables debugging and unnecessary features

### 3. Root Filesystem
- Creates minimal root filesystem
- Installs SystemD services
- Configures network and graphics
- Sets up kiosk startup script

### 4. Bootable Image Creation
- Generates bootable ISO (if grub-mkrescue available)
- Creates kernel + initramfs images
- Configures bootloader

## 🧪 Testing and Debugging

### QEMU Testing
```bash
# Basic test
./scripts/test.sh

# Test with ISO (if available)
./scripts/test.sh --iso
```

### Boot Parameters
Default kernel parameters for debugging:
```
console=tty0 console=ttyS0,115200 root=/dev/ram0 rw quiet splash
```

For debugging, remove `quiet splash` and add:
```
debug loglevel=7
```

### Common Issues

1. **Network not working in VM**:
   - Check QEMU network configuration
   - Verify DHCP client is running

2. **X11 fails to start**:
   - Check graphics drivers in kernel config
   - Verify Xorg configuration
   - Test with VESA fallback driver

3. **Chromium crashes**:
   - Check available memory (minimum 1GB)
   - Verify SSL certificates are present
   - Check Chrome flags in startup script

## 🎨 Customization

### Changing Target URL
Edit `rootfs/usr/bin/perplexity-start.sh`:
```bash
# Change this line:
--app=https://www.perplexity.ai
# To your desired URL:
--app=https://your-custom-site.com
```

### Boot Optimization
- Modify kernel config in `kernel/linux.fragment`
- Adjust SystemD services in `scripts/post-build.sh`
- Optimize Chromium flags in startup script

### Adding Hardware Support
- Add drivers to kernel configuration
- Include firmware in rootfs overlay
- Update network configuration

## 📈 Performance Targets

- **Boot time**: 2-3 seconds on SSD
- **Memory usage**: < 512MB at idle
- **Storage size**: < 200MB total system
- **Network ready**: < 5 seconds
- **Browser ready**: < 8 seconds total

## 🔒 Security Features

- **Read-only filesystem**: Prevents modifications
- **No user data persistence**: Clean boot every time
- **Single-site access**: Chromium restricted to target URL
- **Minimal attack surface**: Essential components only
- **No SSH/remote access**: Local operation only

## 🚀 Deployment Options

### USB Drive
- Plug-and-play bootable USB
- Works on any x86_64 system
- Perfect for demonstrations

### Network Boot (PXE)
- Centralized deployment
- Ideal for classroom/lab environments
- Requires PXE server setup

### Embedded Systems
- Can be adapted for single-board computers
- Minimal hardware requirements
- Suitable for kiosk deployments

## 📝 Contributing

1. **Fork the repository**
2. **Create feature branch**
3. **Test thoroughly** (especially boot times)
4. **Submit pull request**

### Code Style
- Use consistent bash scripting practices
- Comment configuration files thoroughly
- Follow SystemD service conventions
- Maintain minimal system principle

## 🔮 Future Enhancements

### Planned Features
- [ ] Multi-language support
- [ ] Touch screen optimization
- [ ] WiFi configuration UI
- [ ] Automatic updates
- [ ] Hardware detection improvements
- [ ] ARM64 architecture support

### Advanced Features
- [ ] Encrypted storage option
- [ ] Multi-site kiosk mode
- [ ] Remote management
- [ ] Usage analytics
- [ ] Custom branding support

## 📞 Support

For issues and questions:
1. Check the troubleshooting section
2. Review build logs in `build/` directory
3. Test in QEMU first
4. Create detailed issue reports

Remember: PerplexityOS is designed to be minimal and fast. Every addition should be justified by the core mission of providing instant access to Perplexity AI.
