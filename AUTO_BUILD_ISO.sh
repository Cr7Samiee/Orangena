#!/usr/bin/env bash
set -euo pipefail

VBM="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
BUILDER_IP="172.18.112.1"
BUILDER_PORT="2222"
BUILDER_USER="arch"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║           AUTOMATED ORANGENA ISO BUILD SCRIPT                ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""
echo "This script will:"
echo "  1. Set up SSH access to builder VM (needs password ONCE)"
echo "  2. Transfer repository files"
echo "  3. Build the ISO automatically"
echo "  4. Copy ISO back to your machine"
echo "  5. Test in VirtualBox"
echo ""
echo "You'll only need to:"
echo "  - Provide builder VM password once at the start"
echo "  - Wait 20-30 minutes while it builds"
echo ""
read -p "Ready to start? (y/n): " -n 1 -r
echo
if [[ ! $REPLY =~ ^[Yy]$ ]]; then
    echo "Cancelled."
    exit 0
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "STEP 1: Setting up SSH access"
echo "════════════════════════════════════════════════════════════════"
echo ""

# Check if SSH key exists
if [ ! -f ~/.ssh/id_rsa ]; then
    echo "Generating SSH key..."
    ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""
    echo "✅ SSH key generated"
fi

# Try SSH connection
echo "Testing SSH connection..."
if ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP "echo 'SSH works!'" 2>/dev/null; then
    echo "✅ SSH already configured!"
else
    echo ""
    echo "SSH not set up yet. I'll help you set it up now."
    echo ""
    echo "──────────────────────────────────────────────────────────────"
    echo "Please enter the password for 'arch' user on builder VM"
    echo "You'll need to enter it 2-3 times:"
    echo "  1. To copy SSH key"
    echo "  2. To verify connection"
    echo "──────────────────────────────────────────────────────────────"
    echo ""
    
    # Copy SSH key
    ssh-copy-id -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP
    
    # Verify
    if ssh -o ConnectTimeout=5 -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP "echo 'SSH setup complete!'" 2>/dev/null; then
        echo ""
        echo "✅ SSH configured successfully!"
        echo "   (You won't need to enter password again)"
    else
        echo ""
        echo "❌ SSH setup failed. Please check:"
        echo "   - Builder VM is running"
        echo "   - You entered correct password"
        echo "   - Port 2222 is forwarded correctly"
        exit 1
    fi
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "STEP 2: Checking repository in builder VM"
echo "════════════════════════════════════════════════════════════════"
echo ""

if ssh -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP "[ -d ~/OrangePi ]"; then
    echo "✅ Repository already exists in builder VM"
    
    read -p "Update repository? (y/n): " -n 1 -r
    echo
    if [[ $REPLY =~ ^[Yy]$ ]]; then
        echo "Updating repository..."
        cd /home/samiee
        tar --exclude='*.iso' --exclude='*.iso.sha256' --exclude='*.pkg.tar.zst' -czf /tmp/OrangePi-update.tar.gz OrangePi/
        scp -P $BUILDER_PORT /tmp/OrangePi-update.tar.gz $BUILDER_USER@$BUILDER_IP:~/
        ssh -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP "rm -rf ~/OrangePi && tar xzf OrangePi-update.tar.gz"
        rm /tmp/OrangePi-update.tar.gz
        echo "✅ Repository updated"
    fi
else
    echo "📦 Transferring repository to builder VM..."
    cd /home/samiee
    tar --exclude='*.iso' --exclude='*.iso.sha256' --exclude='*.pkg.tar.zst' -czf /tmp/OrangePi.tar.gz OrangePi/
    echo "   Uploading (~10MB, takes 10-20 seconds)..."
    scp -P $BUILDER_PORT /tmp/OrangePi.tar.gz $BUILDER_USER@$BUILDER_IP:~/
    echo "   Extracting..."
    ssh -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP "tar xzf OrangePi.tar.gz"
    rm /tmp/OrangePi.tar.gz
    echo "✅ Repository transferred"
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "STEP 3: Building Orangena ISO"
echo "════════════════════════════════════════════════════════════════"
echo ""
echo "⏳ Starting build process..."
echo "   This takes 15-25 minutes"
echo "   You'll see lots of output (packages downloading/installing)"
echo ""
echo "☕ Time to get coffee! ☕"
echo ""

# Run build script on remote VM
ssh -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP "cd ~/OrangePi && ./scripts/build-iso.sh" || {
    echo ""
    echo "❌ Build failed!"
    echo ""
    echo "To debug, SSH into builder VM:"
    echo "  ssh -p $BUILDER_PORT $BUILDER_USER@$BUILDER_IP"
    echo "  cd ~/OrangePi"
    echo "  ./scripts/build-iso.sh"
    exit 1
}

echo ""
echo "✅ BUILD COMPLETE!"
echo ""

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "STEP 4: Copying ISO back to host"
echo "════════════════════════════════════════════════════════════════"
echo ""

echo "📥 Downloading ISO (~950MB, takes 1-2 minutes)..."
scp -P $BUILDER_PORT $BUILDER_USER@$BUILDER_IP:~/out/orangena-0.1-x86_64.iso /home/samiee/OrangePi/
scp -P $BUILDER_PORT $BUILDER_USER@$BUILDER_IP:~/out/orangena-0.1-x86_64.iso.sha256 /home/samiee/OrangePi/

echo ""
echo "✅ ISO downloaded!"
ls -lh /home/samiee/OrangePi/orangena-0.1-x86_64.iso

echo ""
echo "🔍 Verifying checksum..."
cd /home/samiee/OrangePi
if sha256sum -c orangena-0.1-x86_64.iso.sha256; then
    echo "✅ Checksum verified!"
else
    echo "⚠️  Checksum mismatch - file may be corrupted"
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "STEP 5: Testing new ISO in VirtualBox"
echo "════════════════════════════════════════════════════════════════"
echo ""

read -p "Test ISO in orangena-test VM now? (y/n): " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]; then
    echo ""
    echo "🔄 Stopping orangena-test VM..."
    "$VBM" controlvm orangena-test poweroff 2>/dev/null || true
    sleep 3
    
    echo "💿 Attaching new ISO..."
    "$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive --medium none
    "$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive \
        --medium "\\\\wsl.localhost\\Ubuntu\\home\\samiee\\OrangePi\\orangena-0.1-x86_64.iso"
    
    echo "🚀 Starting VM..."
    "$VBM" startvm orangena-test
    
    echo ""
    echo "╔══════════════════════════════════════════════════════════════╗"
    echo "║                  ✅ VM STARTED!                              ║"
    echo "╚══════════════════════════════════════════════════════════════╝"
    echo ""
    echo "🎨 Watch the VirtualBox window for:"
    echo ""
    echo "  1️⃣  GRUB Menu with Orangena logo"
    echo "  2️⃣  Plymouth boot splash (animated logo)"
    echo "  3️⃣  SDDM login screen (graphical!)"
    echo "  4️⃣  KDE Plasma desktop"
    echo ""
    echo "🎉 You should see the full Orangena experience!"
else
    echo ""
    echo "ISO ready at: /home/samiee/OrangePi/orangena-0.1-x86_64.iso"
    echo ""
    echo "To test later:"
    echo "  ./scripts/test-iso-in-vm.sh"
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo "✅ ALL DONE!"
echo "════════════════════════════════════════════════════════════════"
echo ""
