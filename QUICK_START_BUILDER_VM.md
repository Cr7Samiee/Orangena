# Quick Start: Building Orangena ISO with Plasma Desktop

## Current Status
- ✅ Builder VM is **running**
- ✅ SSH port forwarding configured (port 2222)
- ❌ SSH needs authentication setup
- ❌ Current ISO only shows console (no Plasma UI)

## Goal
Build a full ISO with **Plasma desktop, SDDM login, and Plymouth splash**

---

## Fastest Path: Use VirtualBox Console

Since SSH needs setup, the quickest way is to use the VirtualBox console directly:

### Step 1: Open Builder VM Console

**From Windows:**
1. Open **VirtualBox Manager**
2. Find `orangena-builder` in the list
3. **Double-click** it to open the console window
4. You should see a login prompt

### Step 2: Login to Builder VM

```
Arch Linux 7.3.11-arch1-2 (tty1)
orangena-builder login: arch
Password: [enter your password]
```

If you don't remember the password, we can reset it via the console.

### Step 3: Get Repository Files

**Option A: If repository is already in the VM:**
```bash
cd ~/OrangePi
ls -la
```

**Option B: Clone from GitHub:**
```bash
cd ~
git clone https://github.com/Cr7Samiee/Orangena.git OrangePi
cd OrangePi
```

**Option C: Download from WSL2 via HTTP:**
```bash
# In WSL2 terminal, start a simple HTTP server:
cd /home/samiee/OrangePi
python3 -m http.server 8000

# In builder VM console:
cd ~
wget http://172.18.112.1:8000/scripts/build-iso.sh
# Or download the whole repo as tar
```

**Option D: Use VirtualBox shared folder:**
I can help you set this up via commands.

### Step 4: Build the ISO

```bash
cd ~/OrangePi

# Run the build script
./scripts/build-iso.sh
```

**This will take 15-20 minutes** and will:
1. Build Orangena packages
2. Download all Plasma packages (~500MB)
3. Build the ISO with everything included

You'll see output like:
```
=== 1. Building Orangena packages ===
-> Building desktop/theme
-> Building desktop/sddm
...
=== 4. Building ISO with mkarchiso ===
[Lots of download and build output]
...
=== 5. Generating SHA-256 checksum ===
```

### Step 5: Copy ISO to Host

**From WSL2 terminal** (while builder VM is still running):
```bash
scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso /home/samiee/OrangePi/
```

Or if that fails, use the HTTP server method in reverse:
```bash
# In builder VM console:
cd ~/out
python -m http.server 8080

# In WSL2:
cd /home/samiee/OrangePi
wget http://172.18.112.1:8080/orangena-0.1-x86_64.iso
```

---

## Alternative: Set Up SSH Key (For Future Use)

If you want to use SSH properly:

### Generate and Add SSH Key

```bash
# In WSL2
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""

# Show your public key
cat ~/.ssh/id_rsa.pub
```

### Add to Builder VM via Console

1. Open builder VM console in VirtualBox
2. Login as `arch`
3. Run:
```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys
```
4. Paste your public key (from WSL2 `cat ~/.ssh/id_rsa.pub`)
5. Save and exit (Ctrl+X, Y, Enter)
6. Set permissions:
```bash
chmod 600 ~/.ssh/authorized_keys
```

Now SSH should work:
```bash
ssh -p 2222 arch@172.18.112.1
```

---

## If You Can't Remember Builder VM Password

Reset it via console:

1. In VirtualBox, start builder VM if not running
2. During boot, press **e** in GRUB menu
3. Find the line starting with `linux`
4. Add `init=/bin/bash` to the end
5. Press **Ctrl+X** to boot
6. At the prompt:
```bash
mount -o remount,rw /
passwd arch
# Enter new password twice
reboot -f
```

---

## Simplified: I'll Create a Script to Help

Let me create an automated helper script:

```bash
# From WSL2
cd /home/samiee/OrangePi

# This script will guide you through the process
./scripts/setup-builder-and-build.sh
```

---

## What You'll Get After Full Build

Your new ISO will have:

### 🎨 Boot Experience
1. **GRUB Menu** - Orangena logo, dark theme
2. **Plymouth Splash** - Animated Orangena logo during boot
3. **SDDM Login** - Graphical login screen with Orangena theme
4. **Plasma Desktop** - Full KDE desktop environment

### 📦 Included Software
- Plasma Desktop Environment
- Dolphin (file manager)
- Konsole (terminal)
- System Settings
- Network Manager
- All configured with Orangena branding

---

## Need Help?

Tell me which approach you prefer:

1. **Console Access** - I'll guide you through VirtualBox console
2. **SSH Setup** - I'll help you set up SSH keys
3. **Shared Folder** - I'll help you configure VirtualBox shared folders
4. **Automated Script** - I'll create a helper script

Which would you like?
