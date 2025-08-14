#!/bin/bash
# PerplexityOS USB Creation Script
# Creates a bootable USB drive with PerplexityOS

set -e

PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$PROJECT_ROOT/build"

# Colors
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[PerplexityOS USB]${NC} $1"
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

# Show help
show_help() {
    echo "PerplexityOS USB Creation Script"
    echo ""
    echo "Usage: $0 [OPTIONS] <USB_DEVICE>"
    echo ""
    echo "Arguments:"
    echo "  USB_DEVICE    Path to USB device (e.g., /dev/sdb)"
    echo ""
    echo "Options:"
    echo "  --list        List available USB devices"
    echo "  --help, -h    Show this help message"
    echo ""
    echo "Examples:"
    echo "  $0 --list                 # List USB devices"
    echo "  $0 /dev/sdb               # Create bootable USB on /dev/sdb"
    echo ""
    echo "WARNING: This will completely erase the target USB device!"
    echo "Make sure to backup any important data first."
}

# List USB devices
list_usb_devices() {
    log "Available USB storage devices:"
    echo ""
    
    if command -v lsblk &> /dev/null; then
        lsblk -d -o NAME,SIZE,MODEL,TRAN | grep -E "(usb|USB)" || echo "No USB devices found"
    elif [ -d "/sys/block" ]; then
        for device in /sys/block/sd*; do
            if [ -f "$device/removable" ] && [ "$(cat $device/removable)" = "1" ]; then
                dev_name="/dev/$(basename $device)"
                size=$(cat $device/size)
                size_mb=$((size * 512 / 1024 / 1024))
                echo "  $dev_name - ${size_mb}MB"
            fi
        done
    else
        warn "Unable to automatically detect USB devices."
        echo "Please manually identify your USB device using commands like:"
        echo "  lsblk"
        echo "  fdisk -l"
        echo "  dmesg | tail"
    fi
}

# Check if device is valid USB
check_usb_device() {
    local device="$1"
    
    if [ ! -b "$device" ]; then
        error "Device $device does not exist or is not a block device"
    fi
    
    # Check if it's removable (basic USB check)
    local base_device=$(basename "$device" | sed 's/[0-9]*$//')
    local removable_file="/sys/block/$base_device/removable"
    
    if [ -f "$removable_file" ] && [ "$(cat $removable_file)" != "1" ]; then
        warn "Device $device does not appear to be removable (USB)"
        read -p "Continue anyway? [y/N]: " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 0
        fi
    fi
}

# Check if build files exist
check_build_files() {
    log "Checking for PerplexityOS build files..."
    
    local iso_file="$BUILD_DIR/perplexity-os.iso"
    local kernel_file="$BUILD_DIR/buildroot-*/output/images/bzImage"
    local rootfs_file="$BUILD_DIR/buildroot-*/output/images/rootfs.cpio.gz"
    
    if [ -f "$iso_file" ]; then
        log "Found ISO image: $(basename $iso_file)"
        USE_ISO=true
        return 0
    fi
    
    if ls $kernel_file &> /dev/null && ls $rootfs_file &> /dev/null; then
        log "Found kernel and rootfs files"
        USE_ISO=false
        return 0
    fi
    
    error "No build files found. Please run ./scripts/build.sh first."
}

# Create bootable USB using ISO
create_usb_from_iso() {
    local device="$1"
    local iso_file="$BUILD_DIR/perplexity-os.iso"
    
    log "Creating bootable USB from ISO image..."
    log "This will take a few minutes..."
    
    # Use dd to write ISO to USB
    if command -v pv &> /dev/null; then
        # Use pv for progress bar if available
        pv "$iso_file" | dd of="$device" bs=4M conv=fdatasync
    else
        dd if="$iso_file" of="$device" bs=4M conv=fdatasync status=progress
    fi
    
    sync
    success "ISO written to USB device successfully"
}

# Create bootable USB manually
create_usb_manual() {
    local device="$1"
    
    log "Creating bootable USB manually..."
    
    local buildroot_dir="$BUILD_DIR/buildroot-"*
    local kernel_file="$buildroot_dir/output/images/bzImage"
    local rootfs_file="$buildroot_dir/output/images/rootfs.cpio.gz"
    
    # Create partition table
    log "Creating partition table..."
    parted -s "$device" mklabel msdos
    parted -s "$device" mkpart primary fat32 1MiB 100%
    parted -s "$device" set 1 boot on
    
    # Format partition
    log "Formatting USB partition..."
    mkfs.fat -F32 "${device}1"
    
    # Mount partition
    local mount_point="/tmp/perplexity-usb"
    mkdir -p "$mount_point"
    mount "${device}1" "$mount_point"
    
    # Install SYSLINUX
    log "Installing SYSLINUX bootloader..."
    syslinux --install "${device}1"
    
    # Copy kernel and rootfs
    log "Copying system files..."
    cp "$kernel_file" "$mount_point/bzImage"
    cp "$rootfs_file" "$mount_point/rootfs.cpio.gz"
    
    # Create SYSLINUX configuration
    cat > "$mount_point/syslinux.cfg" << 'EOF'
DEFAULT perplexity
TIMEOUT 10
PROMPT 0

LABEL perplexity
    MENU LABEL PerplexityOS
    KERNEL bzImage
    APPEND initrd=rootfs.cpio.gz console=tty0 root=/dev/ram0 rw quiet splash
EOF

    # Copy MBR
    dd if=/usr/lib/syslinux/mbr/mbr.bin of="$device" bs=440 count=1 conv=notrunc
    
    # Unmount
    umount "$mount_point"
    rmdir "$mount_point"
    
    success "Bootable USB created successfully"
}

# Main USB creation function
create_usb() {
    local device="$1"
    
    warn "WARNING: This will completely erase $device!"
    echo "All data on this device will be lost."
    echo ""
    read -p "Are you sure you want to continue? [y/N]: " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log "Operation cancelled"
        exit 0
    fi
    
    # Unmount device if mounted
    log "Unmounting device partitions..."
    for partition in "${device}"*; do
        if [ "$partition" != "$device" ]; then
            umount "$partition" 2>/dev/null || true
        fi
    done
    
    if [ "$USE_ISO" = true ]; then
        create_usb_from_iso "$device"
    else
        create_usb_manual "$device"
    fi
    
    sync
    success "PerplexityOS USB creation completed!"
    log "You can now boot from this USB device."
}

# Main function
main() {
    # Parse arguments
    case "${1:-}" in
        --list)
            list_usb_devices
            exit 0
            ;;
        --help|-h|"")
            show_help
            exit 0
            ;;
        --*)
            error "Unknown option: $1"
            ;;
        *)
            local device="$1"
            ;;
    esac
    
    log "PerplexityOS USB Creation Tool"
    log "=============================="
    
    # Check for root permissions
    if [ "$EUID" -ne 0 ]; then
        error "This script must be run as root (use sudo)"
    fi
    
    # Check required tools
    local required_tools=("parted" "mkfs.fat" "syslinux" "dd")
    for tool in "${required_tools[@]}"; do
        if ! command -v "$tool" &> /dev/null; then
            error "Required tool '$tool' not found. Please install it first."
        fi
    done
    
    check_build_files
    check_usb_device "$device"
    create_usb "$device"
}

# Run main function
main "$@"
