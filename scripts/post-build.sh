#!/bin/bash
# PerplexityOS Post-Build Script
# Final configuration and setup

set -e

TARGET_DIR="$1"

if [ -z "$TARGET_DIR" ]; then
    echo "ERROR: TARGET_DIR not provided"
    exit 1
fi

echo "Configuring PerplexityOS in $TARGET_DIR"

# Make startup script executable
chmod +x "$TARGET_DIR/usr/bin/perplexity-start.sh"

# Enable the kiosk service
ln -sf /etc/systemd/system/perplexity-kiosk.service \
       "$TARGET_DIR/etc/systemd/system/graphical.target.wants/perplexity-kiosk.service"

# Create symlinks for systemd targets
mkdir -p "$TARGET_DIR/etc/systemd/system/graphical.target.wants"

# Set default systemd target to graphical
ln -sf /lib/systemd/system/graphical.target \
       "$TARGET_DIR/etc/systemd/system/default.target"

# Configure automatic network connection
cat > "$TARGET_DIR/etc/systemd/network/20-ethernet.network" << 'EOF'
[Match]
Name=e*

[Network]
DHCP=yes
IPForward=kernel

[DHCP]
UseDNS=yes
UseHostname=no
EOF

# Configure DNS resolution
cat > "$TARGET_DIR/etc/systemd/resolved.conf" << 'EOF'
[Resolve]
DNS=8.8.8.8 1.1.1.1
FallbackDNS=8.8.4.4 1.0.0.1
Domains=~.
EOF

# Disable unnecessary services to speed up boot
services_to_disable=(
    "systemd-networkd-wait-online.service"
    "NetworkManager-wait-online.service"
    "plymouth-quit-wait.service"
    "plymouth-start.service"
)

for service in "${services_to_disable[@]}"; do
    if [ -f "$TARGET_DIR/lib/systemd/system/$service" ]; then
        ln -sf /dev/null "$TARGET_DIR/etc/systemd/system/$service"
        echo "Disabled $service"
    fi
done

# Create a simple boot splash
mkdir -p "$TARGET_DIR/etc/systemd/system/getty@tty1.service.d"
cat > "$TARGET_DIR/etc/systemd/system/getty@tty1.service.d/override.conf" << 'EOF'
[Service]
ExecStart=
ExecStart=-/sbin/agetty --noclear --skip-login --login-program /bin/bash --login-options "-c 'echo Starting PerplexityOS...; sleep 2'" %I $TERM
EOF

# Set kernel parameters for faster boot
cat > "$TARGET_DIR/etc/sysctl.d/99-perplexity.conf" << 'EOF'
# PerplexityOS optimizations
kernel.printk = 3 3 3 3
vm.swappiness = 1
net.ipv6.conf.all.disable_ipv6 = 1
net.ipv6.conf.default.disable_ipv6 = 1
EOF

# Configure minimal fstab
cat > "$TARGET_DIR/etc/fstab" << 'EOF'
# PerplexityOS minimal filesystem table
tmpfs /tmp tmpfs defaults,noatime,mode=1777 0 0
tmpfs /var/log tmpfs defaults,noatime,mode=0755 0 0
tmpfs /var/cache tmpfs defaults,noatime,mode=0755 0 0
EOF

# Create version info
cat > "$TARGET_DIR/etc/perplexity-release" << 'EOF'
PERPLEXITY_OS_VERSION=1.0.0
PERPLEXITY_OS_BUILD_DATE=$(date)
PERPLEXITY_OS_CODENAME="Neural"
EOF

# Add hostname
echo "perplexity-os" > "$TARGET_DIR/etc/hostname"

echo "PerplexityOS post-build configuration completed successfully!"
