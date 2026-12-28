# Building Orangena ISO with Plasma Desktop

## Current Situation

❌ **Current ISO:** Console login only (no graphical UI)  
✅ **What we need:** Full Plasma desktop with SDDM login and Plymouth splash

## Why Console Only?

The ISOs we created by repacking don't include:
- Plymouth in the initramfs (requires `mkinitcpio`)
- SDDM properly enabled in the filesystem
- All the Plasma packages properly installed

**Solution:** Build fresh ISO using `mkarchiso` in the `orangena-builder` VM.

---

## Prerequisites

Your `packages.x86_64` already includes:
- ✅ `plasma-desktop` - KDE Plasma desktop
- ✅ `sddm` - Display manager (login screen)
- ✅ `plymouth` - Boot splash
- ✅ All KDE apps (Dolphin, Konsole, etc.)

---

## Step-by-Step: Build Full ISO

### Step 1: Access Builder VM

The `orangena-builder` VM needs SSH access. Let's check and fix:

```bash
# Check if builder VM is running
VBM="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
"$VBM" showvminfo orangena-builder | grep "State:"

# If powered off, start it
"$VBM" startvm orangena-builder --type headless

# Wait 30 seconds for boot
sleep 30
```

### Step 2: Set Up SSH Access

The VM has SSH forwarding on port 2222. We need to add your SSH key:

**Option A: Use password (if you know it)**
```bash
ssh -p 2222 arch@172.18.112.1
# Enter password
```

**Option B: Add SSH key**
```bash
# Generate key if you don't have one
[ -f ~/.ssh/id_rsa.pub ] || ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""

# Copy key to builder (you'll need VM password once)
ssh-copy-id -p 2222 arch@172.18.112.1
```

**Option C: Access via VirtualBox console**
```powershell
# From Windows, open VirtualBox Manager
# Double-click orangena-builder to open console
# Login at console: username: arch
```

### Step 3: Transfer Repository to Builder VM

**Option A: Git clone (if repo is pushed)**
```bash
ssh -p 2222 arch@172.18.112.1
git clone https://github.com/Cr7Samiee/Orangena.git ~/OrangePi
cd ~/OrangePi
```

**Option B: SCP from WSL2**
```bash
# From WSL2
cd /home/samiee
tar czf OrangePi.tar.gz OrangePi/
scp -P 2222 OrangePi.tar.gz arch@172.18.112.1:~/

# Then in builder VM
ssh -p 2222 arch@172.18.112.1
tar xzf OrangePi.tar.gz
cd OrangePi
```

**Option C: Shared folder (simpler)**
```bash
# From Windows PowerShell
VBoxManage sharedfolder add orangena-builder --name "OrangePi" --hostpath "\\wsl.localhost\Ubuntu\home\samiee\OrangePi" --automount

# In builder VM
mkdir -p ~/OrangePi
sudo mount -t vboxsf OrangePi ~/OrangePi
```

### Step 4: Build ISO in Builder VM

```bash
# SSH into builder
ssh -p 2222 arch@172.18.112.1

# Navigate to repository
cd ~/OrangePi

# Run build script
./scripts/build-iso.sh
```

This will:
1. Build all Orangena packages (theme, SDDM, plasmoids, apps)
2. Create local repository
3. Prepare Archiso profile with:
   - All packages including Plasma
   - Plymouth configured
   - SDDM enabled
   - GRUB theme
   - All configuration files
4. Run `mkarchiso` (takes 15-20 minutes)
5. Generate ISO with checksum

### Step 5: Copy ISO Back to Host

```bash
# From WSL2
scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso /home/samiee/OrangePi/
scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso.sha256 /home/samiee/OrangePi/

# Verify checksum
cd /home/samiee/OrangePi
sha256sum -c orangena-0.1-x86_64.iso.sha256
```

### Step 6: Test New ISO

```bash
# Attach to test VM
VBM="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
"$VBM" controlvm orangena-test poweroff
sleep 3

"$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive --medium none
"$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive \
    --medium "\\\\wsl.localhost\\Ubuntu\\home\\samiee\\OrangePi\\orangena-0.1-x86_64.iso"

# Start VM
"$VBM" startvm orangena-test
```

---

## What You'll See (After Full Build)

### 1. GRUB Menu
- Orangena logo (white orbital O)
- Dark charcoal background
- Menu: "Orangena Live ISO"

### 2. Plymouth Boot Splash
- White orbital O centered
- Animated spinner
- Clean boot (no kernel messages)

### 3. SDDM Login Screen
- Orangena themed
- White orbital O logo
- Login prompt

### 4. KDE Plasma Desktop
- Orangena theme applied
- Desktop widgets
- Dock/panel
- Wallpaper

---

## Alternative: Quick Fix for Testing

If you can't access the builder VM right now, we can try one more thing - build in WSL2 with archiso tools:

```bash
# Install archiso in WSL2
sudo pacman -S archiso

# Build from WSL2
cd /home/samiee/OrangePi
sudo ./scripts/build-iso.sh
```

**Warning:** This builds in Ubuntu/WSL2 instead of pure Arch, may have issues.

---

## Troubleshooting

### Can't SSH to Builder VM

**Check SSH service:**
```bash
# Via VirtualBox console
sudo systemctl status sshd
sudo systemctl start sshd
sudo systemctl enable sshd
```

**Check port forwarding:**
```bash
VBM="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"
"$VBM" showvminfo orangena-builder | grep "NIC 1 Rule"
```

Should show:
```
NIC 1 Rule(1): name = ssh-wsl, protocol = tcp, host ip = 172.18.112.1, host port = 2222, guest ip = , guest port = 22
```

### Build Fails

**Check disk space:**
```bash
df -h /home
# Need at least 10GB free
```

**Check packages exist:**
```bash
ls -la ~/OrangePi/desktop/theme/
ls -la ~/OrangePi/desktop/sddm/
# Should have PKGBUILD files
```

### ISO Too Large

If ISO > 2GB:
- Check if cache is included
- Remove unnecessary packages from `packages.x86_64`

---

## Expected Timeline

| Step | Time | What's Happening |
|------|------|------------------|
| 1. Access builder VM | 2-5 min | SSH setup or console access |
| 2. Transfer files | 3-10 min | Copy repository |
| 3. Build packages | 2-3 min | makepkg for 7 packages |
| 4. Build ISO | 15-20 min | mkarchiso downloads & builds |
| 5. Transfer ISO | 2-3 min | Copy back to host |
| 6. Test | 2-5 min | Attach and boot |
| **Total** | **25-45 min** | Full rebuild |

---

## Next Steps

**Choose your approach:**

### Option A: Proper Build (Recommended)
1. Access `orangena-builder` VM (console or SSH)
2. Copy repository
3. Run `./scripts/build-iso.sh`
4. Test new ISO

### Option B: Quick WSL2 Build (May have issues)
1. Install archiso in WSL2
2. Build directly
3. Test

### Option C: I'll Guide You Through Builder VM Setup
Let me know if you need help with:
- Starting the builder VM
- Setting up SSH
- Transferring files
- Running the build

---

Which option would you like to try?
