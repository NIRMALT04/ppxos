#!/bin/bash
# PerplexityOS Build Script
# Creates a minimal bootable Linux system with Chromium kiosk mode

set -e

# Configuration
PROJECT_ROOT="$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)"
BUILD_DIR="$PROJECT_ROOT/build"
BUILDROOT_VERSION="2024.02.6"
BUILDROOT_URL="https://buildroot.org/downloads/buildroot-${BUILDROOT_VERSION}.tar.gz"

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m' # No Color

log() {
    echo -e "${BLUE}[PerplexityOS]${NC} $1"
}

error() {
    echo -e "${RED}[ERROR]${NC} $1"
    exit 1
}

success() {
    echo -e "${GREEN}[SUCCESS]${NC} $1"
}

warn() {
    echo -e "${YELLOW}[WARNING]${NC} $1"
}

# Check dependencies
check_dependencies() {
    log "Checking build dependencies..."
    
    local deps=("wget" "tar" "make" "gcc" "g++" "patch" "gzip" "bzip2" "perl" "unzip" "rsync" "file" "bc")
    
    for dep in "${deps[@]}"; do
        if ! command -v "$dep" &> /dev/null; then
            error "Required dependency '$dep' not found. Please install it first."
        fi
    done
    
    success "All dependencies found"
}

# Download and setup Buildroot
setup_buildroot() {
    log "Setting up Buildroot..."
    
    mkdir -p "$BUILD_DIR"
    cd "$BUILD_DIR"
    
    if [ ! -f "buildroot-${BUILDROOT_VERSION}.tar.gz" ]; then
        log "Downloading Buildroot ${BUILDROOT_VERSION}..."
        wget "$BUILDROOT_URL" || error "Failed to download Buildroot"
    fi
    
    if [ ! -d "buildroot-${BUILDROOT_VERSION}" ]; then
        log "Extracting Buildroot..."
        tar -xzf "buildroot-${BUILDROOT_VERSION}.tar.gz" || error "Failed to extract Buildroot"
    fi
    
    cd "buildroot-${BUILDROOT_VERSION}"
    success "Buildroot setup complete"
}

# Configure Buildroot for PerplexityOS
configure_buildroot() {
    log "Configuring Buildroot for PerplexityOS..."
    
    # Copy our custom configuration
    cp "$PROJECT_ROOT/configs/perplexity_defconfig" "configs/" || error "Failed to copy defconfig"
    
    # Apply configuration
    make perplexity_defconfig || error "Failed to apply configuration"
    
    success "Buildroot configured"
}

# Build the OS
build_os() {
    log "Building PerplexityOS (this may take 30-60 minutes)..."
    
    # Build with all CPU cores
    make -j$(nproc) || error "Build failed"
    
    success "PerplexityOS build complete!"
}

# Create bootable image
create_image() {
    log "Creating bootable image..."
    
    local output_dir="$BUILD_DIR/perplexity-os"
    mkdir -p "$output_dir"
    
    # Copy built files
    cp output/images/bzImage "$output_dir/"
    cp output/images/rootfs.cpio.gz "$output_dir/"
    
    # Create GRUB configuration
    cat > "$output_dir/grub.cfg" << 'EOF'
set timeout=0
set default=0

menuentry "PerplexityOS" {
    linux /bzImage quiet splash
    initrd /rootfs.cpio.gz
}
EOF

    # Create ISO image using grub-mkrescue if available
    if command -v grub-mkrescue &> /dev/null; then
        log "Creating ISO image..."
        mkdir -p "$output_dir/boot/grub"
        cp output/images/bzImage "$output_dir/boot/"
        cp output/images/rootfs.cpio.gz "$output_dir/boot/"
        cp "$output_dir/grub.cfg" "$output_dir/boot/grub/"
        
        grub-mkrescue -o "$BUILD_DIR/perplexity-os.iso" "$output_dir"
        success "ISO created: $BUILD_DIR/perplexity-os.iso"
    fi
    
    success "Bootable image created in $output_dir"
}

# Main build process
main() {
    log "Starting PerplexityOS build process..."
    
    check_dependencies
    setup_buildroot
    configure_buildroot
    build_os
    create_image
    
    success "PerplexityOS build completed successfully!"
    log "Next steps:"
    log "  1. Test with: ./scripts/test.sh"
    log "  2. Create USB: ./scripts/create-usb.sh"
    log "  3. Boot on real hardware!"
}

# Run main function
main "$@"
