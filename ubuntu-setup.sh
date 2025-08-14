#!/bin/bash
# PerplexityOS Ubuntu Setup Script
# Run this on your Ubuntu system to set up the complete build environment

set -e

# Colors for output
RED='\033[0;31m'
GREEN='\033[0;32m'
YELLOW='\033[1;33m'
BLUE='\033[0;34m'
NC='\033[0m'

log() {
    echo -e "${BLUE}[PerplexityOS Setup]${NC} $1"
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

# Check if running on Ubuntu
check_ubuntu() {
    if ! grep -q "Ubuntu" /etc/os-release 2>/dev/null; then
        warn "This script is optimized for Ubuntu. It may work on other Debian-based systems."
        read -p "Continue anyway? [y/N]: " -n 1 -r
        echo
        if [[ ! $REPLY =~ ^[Yy]$ ]]; then
            exit 0
        fi
    fi
}

# Update system packages
update_system() {
    log "Updating system packages..."
    sudo apt update
    sudo apt upgrade -y
    success "System updated"
}

# Install build dependencies
install_dependencies() {
    log "Installing PerplexityOS build dependencies..."
    
    # Core build tools
    sudo apt install -y \
        build-essential \
        git \
        wget \
        curl \
        rsync \
        unzip \
        file \
        bc \
        bison \
        flex \
        libssl-dev \
        libncurses5-dev \
        libncursesw5-dev \
        zlib1g-dev \
        libelf-dev
    
    # Bootloader and filesystem tools
    sudo apt install -y \
        grub-pc-bin \
        grub-efi-amd64-bin \
        grub-common \
        syslinux \
        syslinux-utils \
        parted \
        dosfstools \
        mtools
    
    # QEMU for testing
    sudo apt install -y \
        qemu-system-x86 \
        qemu-utils
    
    # Additional utilities
    sudo apt install -y \
        pv \
        tree \
        htop \
        vim
    
    success "All dependencies installed"
}

# Setup build environment
setup_environment() {
    log "Setting up build environment..."
    
    # Create workspace directory
    WORKSPACE="$HOME/PerplexityOS-Build"
    mkdir -p "$WORKSPACE"
    
    log "Build workspace: $WORKSPACE"
    
    # Set environment variables
    cat >> ~/.bashrc << 'EOF'

# PerplexityOS Build Environment
export PERPLEXITY_WORKSPACE="$HOME/PerplexityOS-Build"
export PATH="$PERPLEXITY_WORKSPACE/buildroot/output/host/bin:$PATH"

# Aliases for PerplexityOS development
alias perp-build="cd $PERPLEXITY_WORKSPACE && ./scripts/build.sh"
alias perp-test="cd $PERPLEXITY_WORKSPACE && ./scripts/test.sh"
alias perp-clean="cd $PERPLEXITY_WORKSPACE && rm -rf build/*"
alias perp-log="cd $PERPLEXITY_WORKSPACE && tail -f build/build.log"

EOF

    success "Environment configured"
    echo "Workspace created at: $WORKSPACE"
}

# Extract PerplexityOS if archive exists
extract_perplexityos() {
    if [ -f "PerplexityOS-complete.tar.gz" ]; then
        log "Found PerplexityOS archive, extracting..."
        
        WORKSPACE="$HOME/PerplexityOS-Build"
        cd "$WORKSPACE"
        tar -xzf "$OLDPWD/PerplexityOS-complete.tar.gz"
        
        # Make scripts executable
        chmod +x scripts/*.sh
        
        success "PerplexityOS project extracted to $WORKSPACE"
        
        # Show next steps
        echo ""
        echo "🚀 Ready to build PerplexityOS!"
        echo "Next steps:"
        echo "  1. cd $WORKSPACE"
        echo "  2. ./scripts/build.sh"
        echo "  3. ./scripts/test.sh"
        echo ""
    else
        log "PerplexityOS archive not found in current directory"
        log "Please copy PerplexityOS-complete.tar.gz to $(pwd) and run this script again"
    fi
}

# Show system information
show_system_info() {
    log "System Information:"
    echo "  OS: $(lsb_release -d | cut -f2)"
    echo "  Kernel: $(uname -r)"
    echo "  CPU cores: $(nproc)"
    echo "  Memory: $(free -h | awk '/^Mem:/ {print $2}')"
    echo "  Disk space: $(df -h . | awk 'NR==2 {print $4}')"
    echo ""
}

# Main setup function
main() {
    log "PerplexityOS Ubuntu Setup"
    log "========================="
    
    show_system_info
    check_ubuntu
    
    # Ask for confirmation
    echo "This script will:"
    echo "  1. Update your Ubuntu system"
    echo "  2. Install build dependencies (~500MB)"
    echo "  3. Set up build environment"
    echo "  4. Extract PerplexityOS project (if archive found)"
    echo ""
    
    read -p "Continue with setup? [y/N]: " -n 1 -r
    echo
    
    if [[ ! $REPLY =~ ^[Yy]$ ]]; then
        log "Setup cancelled"
        exit 0
    fi
    
    update_system
    install_dependencies
    setup_environment
    extract_perplexityos
    
    success "PerplexityOS setup completed!"
    
    echo ""
    echo "🎉 Setup Complete!"
    echo ""
    echo "Next steps:"
    echo "  1. Copy PerplexityOS-complete.tar.gz to this system (if not done already)"
    echo "  2. Run this script again if archive wasn't found"
    echo "  3. Start building: cd ~/PerplexityOS-Build && ./scripts/build.sh"
    echo ""
    echo "Build time estimate: 30-60 minutes depending on your system"
    echo "Result: A bootable PerplexityOS image ready for USB or VM testing"
    echo ""
    
    # Source bashrc to apply changes
    log "Reloading shell environment..."
    echo "Run: source ~/.bashrc"
}

# Show help
if [ "$1" = "--help" ] || [ "$1" = "-h" ]; then
    echo "PerplexityOS Ubuntu Setup Script"
    echo ""
    echo "Usage: $0 [OPTIONS]"
    echo ""
    echo "This script sets up a complete build environment for PerplexityOS on Ubuntu."
    echo "It installs all required dependencies and configures the development environment."
    echo ""
    echo "Requirements:"
    echo "  - Ubuntu 18.04+ (or compatible Debian-based system)"
    echo "  - Internet connection for package downloads"
    echo "  - At least 4GB free disk space"
    echo "  - sudo privileges"
    echo ""
    echo "Options:"
    echo "  --help, -h    Show this help message"
    echo ""
    exit 0
fi

# Run main function
main "$@"
