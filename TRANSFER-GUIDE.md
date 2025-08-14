# 🚀 PerplexityOS Transfer Guide

## Moving PerplexityOS to Native Ubuntu

This guide helps you transfer the complete PerplexityOS project to your Ubuntu system for optimal building performance.

## 📦 **What You Have:**
- `PerplexityOS-complete.tar.gz` (12KB) - Complete project archive
- `ubuntu-setup.sh` - Automated Ubuntu setup script  
- All source code and build scripts

## 🎯 **Transfer Methods**

### **Method 1: Direct File Copy (Recommended)**

**If Ubuntu is accessible via network/USB:**

1. **Copy files to Ubuntu:**
   ```bash
   # Copy both files to your Ubuntu home directory
   scp PerplexityOS-complete.tar.gz ubuntu-setup.sh user@ubuntu-system:~/
   
   # Or use a USB drive:
   # Copy to USB, then on Ubuntu: cp /media/usb/* ~/
   ```

2. **On Ubuntu, run setup:**
   ```bash
   chmod +x ubuntu-setup.sh
   ./ubuntu-setup.sh
   ```

### **Method 2: Cloud Transfer**

**Upload to cloud service, download on Ubuntu:**

1. **Upload files** (Google Drive, Dropbox, GitHub, etc.)
2. **On Ubuntu, download and run:**
   ```bash
   wget [your-download-link]/PerplexityOS-complete.tar.gz
   wget [your-download-link]/ubuntu-setup.sh
   chmod +x ubuntu-setup.sh
   ./ubuntu-setup.sh
   ```

### **Method 3: Git Repository (for ongoing development)**

**If you want version control:**

1. **Create a git repo and push from Windows:**
   ```bash
   git init
   git add .
   git commit -m "Initial PerplexityOS project"
   git remote add origin [your-repo-url]
   git push -u origin main
   ```

2. **Clone on Ubuntu:**
   ```bash
   git clone [your-repo-url]
   cd PerplexityOS
   chmod +x scripts/*.sh
   chmod +x ubuntu-setup.sh
   ./ubuntu-setup.sh
   ```

## 🛠️ **Ubuntu Setup Process**

The `ubuntu-setup.sh` script will automatically:

1. ✅ **Update Ubuntu system**
2. ✅ **Install all build dependencies** (~500MB):
   - Build tools (gcc, make, git, etc.)
   - Kernel build tools (bc, bison, flex, etc.)
   - Bootloader tools (grub, syslinux)  
   - QEMU for testing
   - Additional utilities

3. ✅ **Set up build environment**:
   - Create `~/PerplexityOS-Build` workspace
   - Configure environment variables
   - Add helpful aliases

4. ✅ **Extract and configure PerplexityOS**:
   - Extract all project files
   - Make scripts executable  
   - Ready to build!

## ⚡ **After Setup - Building PerplexityOS**

Once setup is complete:

```bash
# Navigate to workspace
cd ~/PerplexityOS-Build

# Start the build (30-60 minutes)
./scripts/build.sh

# Test in QEMU
./scripts/test.sh

# Create bootable USB (optional)
sudo ./scripts/create-usb.sh /dev/sdX
```

## 📊 **System Requirements**

**Minimum:**
- Ubuntu 18.04+ (or Debian-based)
- 4GB RAM
- 4GB free disk space
- Internet connection

**Recommended:**
- Ubuntu 20.04+
- 8GB+ RAM  
- 10GB+ free disk space
- Multi-core CPU (faster builds)

## 🚀 **Build Performance Comparison**

| Environment | Boot Build Time | Full Build Time |
|-------------|----------------|-----------------|
| WSL2        | 5-10 minutes   | 60-90 minutes   |
| Native Ubuntu | 2-5 minutes   | 30-60 minutes   |
| Ubuntu VM   | 3-7 minutes    | 45-75 minutes   |

**Native Ubuntu is ~2x faster!** 🏎️

## 🔧 **Helpful Commands After Setup**

The setup script adds these aliases:

```bash
perp-build    # Build PerplexityOS
perp-test     # Test in QEMU  
perp-clean    # Clean build files
perp-log      # View build logs
```

## 📋 **Build Outputs**

After successful build, you'll have:

```
~/PerplexityOS-Build/build/
├── buildroot-2024.02.6/           # Buildroot build system
├── perplexity-os/                 # Bootable image files
├── perplexity-os.iso              # ISO image (if created)
└── build.log                      # Build logs
```

## 🎯 **Quick Start Summary**

1. **Transfer files** to Ubuntu (tar.gz + setup script)
2. **Run setup:** `./ubuntu-setup.sh`  
3. **Build OS:** `cd ~/PerplexityOS-Build && ./scripts/build.sh`
4. **Test:** `./scripts/test.sh`
5. **Deploy:** Boot USB or ISO on target hardware

## 🆘 **Troubleshooting**

**Build fails with dependency errors:**
```bash
# Re-run dependency installation
sudo apt install build-essential git wget qemu-system-x86 grub-pc-bin syslinux parted dosfstools bc bison flex libssl-dev libncurses5-dev
```

**Out of disk space:**
```bash
# Check space
df -h
# Clean up if needed
perp-clean
```

**Permission errors:**
```bash
# Make sure scripts are executable
chmod +x scripts/*.sh
```

## 🎉 **Expected Result**

After ~30-60 minutes, you'll have:
- **PerplexityOS.iso** - Bootable ISO image
- **Kernel + InitramFS** - For USB creation
- **QEMU-tested** system that boots to Perplexity AI in 2-3 seconds

Ready to revolutionize how people interact with AI! 🚀
