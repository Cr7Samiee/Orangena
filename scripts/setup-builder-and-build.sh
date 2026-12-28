#!/usr/bin/env bash
set -euo pipefail

VBM="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"

echo "╔══════════════════════════════════════════════════════════════╗"
echo "║      Orangena Builder VM Setup & ISO Build Helper           ║"
echo "╚══════════════════════════════════════════════════════════════╝"
echo ""

# Check if builder VM is running
echo "1. Checking builder VM status..."
if "$VBM" showvminfo orangena-builder | grep -q "running"; then
    echo "   ✅ Builder VM is running"
else
    echo "   ⚠️  Builder VM is not running. Starting..."
    "$VBM" startvm orangena-builder --type headless
    echo "   Waiting 30 seconds for boot..."
    sleep 30
fi

echo ""
echo "2. Checking SSH connectivity..."
if ssh -o ConnectTimeout=5 -o StrictHostKeyChecking=no -p 2222 arch@172.18.112.1 "echo test" 2>/dev/null; then
    echo "   ✅ SSH is working!"
    HAS_SSH=true
else
    echo "   ❌ SSH not working (needs key setup)"
    HAS_SSH=false
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
echo ""

if [ "$HAS_SSH" = true ]; then
    echo "✅ SSH Access Available!"
    echo ""
    echo "You can now build the ISO. Choose one:"
    echo ""
    echo "A) Automated build (I'll do it for you)"
    echo "B) Manual SSH (I'll show you the commands)"
    echo ""
    read -p "Choice (A/B): " choice
    
    if [[ "$choice" =~ ^[Aa]$ ]]; then
        echo ""
        echo "Starting automated build..."
        echo ""
        
        # Check if repo exists
        if ssh -p 2222 arch@172.18.112.1 "[ -d ~/OrangePi ]"; then
            echo "✅ Repository found in builder VM"
        else
            echo "📦 Copying repository to builder VM..."
            cd /home/samiee
            tar czf /tmp/OrangePi.tar.gz OrangePi/
            scp -P 2222 /tmp/OrangePi.tar.gz arch@172.18.112.1:~/
            ssh -p 2222 arch@172.18.112.1 "tar xzf OrangePi.tar.gz"
            rm /tmp/OrangePi.tar.gz
            echo "✅ Repository copied"
        fi
        
        echo ""
        echo "🏗️  Building ISO (this takes 15-20 minutes)..."
        echo "   You'll see lots of output - this is normal!"
        echo ""
        
        ssh -p 2222 arch@172.18.112.1 "cd OrangePi && ./scripts/build-iso.sh"
        
        echo ""
        echo "📥 Copying ISO back to host..."
        scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso /home/samiee/OrangePi/
        scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso.sha256 /home/samiee/OrangePi/
        
        echo ""
        echo "✅ Build complete!"
        echo "   ISO: /home/samiee/OrangePi/orangena-0.1-x86_64.iso"
        
    else
        echo ""
        echo "Manual commands:"
        echo ""
        echo "  ssh -p 2222 arch@172.18.112.1"
        echo "  cd OrangePi"
        echo "  ./scripts/build-iso.sh"
        echo ""
    fi
else
    echo "❌ SSH Access Required"
    echo ""
    echo "You need to set up SSH access to the builder VM."
    echo ""
    echo "═══ OPTION 1: Use VirtualBox Console (Easiest) ═══"
    echo ""
    echo "1. Open VirtualBox Manager (Windows)"
    echo "2. Double-click 'orangena-builder' to open console"
    echo "3. Login with your credentials"
    echo "4. Run these commands:"
    echo ""
    echo "   cd ~/OrangePi  # or clone repo if not there"
    echo "   ./scripts/build-iso.sh"
    echo ""
    echo "5. When done, copy ISO using:"
    echo "   scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso /home/samiee/OrangePi/"
    echo ""
    echo "═══ OPTION 2: Set Up SSH Key ═══"
    echo ""
    echo "1. Generate SSH key (if you don't have one):"
    echo "   ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N \"\""
    echo ""
    echo "2. Show your public key:"
    echo "   cat ~/.ssh/id_rsa.pub"
    echo ""
    echo "3. In builder VM console, run:"
    echo "   mkdir -p ~/.ssh"
    echo "   nano ~/.ssh/authorized_keys"
    echo "   # Paste your public key, save and exit"
    echo "   chmod 600 ~/.ssh/authorized_keys"
    echo ""
    echo "4. Test SSH:"
    echo "   ssh -p 2222 arch@172.18.112.1"
    echo ""
    echo "5. Run this script again!"
    echo ""
    echo "═══ OPTION 3: I'll Help You ═══"
    echo ""
    echo "Open VirtualBox, access builder console, and tell me what you see."
    echo ""
fi

echo ""
echo "════════════════════════════════════════════════════════════════"
