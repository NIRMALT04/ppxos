#!/bin/bash
# PerplexityOS Test Script
# Runs PerplexityOS in QEMU for testing

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$PROJECT_ROOT/build"

# Colors
BLUE='\033[0;34m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[PerplexityOS Test]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check if QEMU is installed
check_qemu() {
    log "Checking for QEMU..."
    
    if ! command -v qemu-system-x86_64 &> /dev/null; then
        echo "ERROR: qemu-system-x86_64 not found."
        echo "Please install QEMU:"
        echo "  Ubuntu/Debian: sudo apt install qemu-system-x86"
        echo "  Fedora/RHEL:   sudo dnf install qemu-system-x86"
        echo "  Arch:          sudo pacman -S qemu"
        echo "  macOS:         brew install qemu"
        exit 1
    fi
    
    success "QEMU found"
}

# Check if build files exist
check_build() {
    log "Checking for build files..."
    
    local kernel_file="$BUILD_DIR/buildroot-*/output/images/bzImage"
    local rootfs_file="$BUILD_DIR/buildroot-*/output/images/rootfs.cpio.gz"
    
    if ! ls $kernel_file &> /dev/null; then
        echo "ERROR: Kernel image not found. Run ./scripts/build.sh first."
        exit 1
    fi
    
    if ! ls $rootfs_file &> /dev/null; then
        echo "ERROR: Root filesystem not found. Run ./scripts/build.sh first."
        exit 1
    fi
    
    success "Build files found"
}

# Run PerplexityOS in QEMU
run_qemu() {
    log "Starting PerplexityOS in QEMU..."
    
    local buildroot_dir="$BUILD_DIR/buildroot-"*
    local kernel_file="$buildroot_dir/output/images/bzImage"
    local rootfs_file="$buildroot_dir/output/images/rootfs.cpio.gz"
    
    # QEMU configuration
    local memory="2048"  # 2GB RAM
    local cores="2"      # 2 CPU cores
    
    log "Configuration:"
    log "  Memory: ${memory}MB"
    log "  CPU cores: $cores"
    log "  Kernel: $(basename $kernel_file)"
    log "  RootFS: $(basename $rootfs_file)"
    log ""
    log "Starting QEMU..."
    log "Note: To exit QEMU, press Ctrl+A then X"
    
    # Start QEMU with graphics
    qemu-system-x86_64 \
        -machine type=pc,accel=kvm:tcg \
        -cpu host \
        -smp $cores \
        -m $memory \
        -kernel "$kernel_file" \
        -initrd "$rootfs_file" \
        -append "console=tty0 console=ttyS0,115200 root=/dev/ram0 rw quiet splash" \
        -netdev user,id=net0 \
        -device e1000,netdev=net0 \
        -vga std \
        -display gtk,gl=on \
        -audio pa,model=hda \
        -no-reboot \
        -serial stdio
}

# Run with ISO if available
run_qemu_iso() {
    local iso_file="$BUILD_DIR/perplexity-os.iso"
    
    if [ -f "$iso_file" ]; then
        log "Found ISO image, booting from ISO..."
        
        qemu-system-x86_64 \
            -machine type=pc,accel=kvm:tcg \
            -cpu host \
            -smp 2 \
            -m 2048 \
            -cdrom "$iso_file" \
            -boot d \
            -netdev user,id=net0 \
            -device e1000,netdev=net0 \
            -vga std \
            -display gtk,gl=on \
            -audio pa,model=hda \
            -no-reboot
    else
        run_qemu
    fi
}

# Main function
main() {
    log "PerplexityOS QEMU Test Environment"
    log "=================================="
    
    check_qemu
    check_build
    
    # Choose boot method
    if [ "$1" = "--iso" ]; then
        run_qemu_iso
    else
        run_qemu
    fi
}

# Show help
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
    echo "PerplexityOS Test Script"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "Options:"
    echo "  --iso         Boot from ISO image (if available)"
    echo "  --help, -h    Show this help message"
    echo ""
    echo "Controls in QEMU:"
    echo "  Ctrl+A, X     Exit QEMU"
    echo "  Ctrl+A, C     Switch to QEMU monitor"
    echo ""
    exit 0
fi

# Run main function
main "$@"
