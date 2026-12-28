# Getting Plasma UI in Orangena ISO - Complete Solution

## The Problem

**Current ISO:** Console login only (black terminal, `orangena-test login:`)  
**What You Want:** Graphical Plasma desktop with SDDM login screen  

## Why No UI?

The ISO we're currently testing was created by **repacking** the original ISO with GRUB fixes. This method can't add:
- ❌ Plymouth (boot splash) - needs to be in initramfs
- ❌ SDDM (graphical login) - needs to be enabled in the filesystem
- ❌ Plasma properly configured - needs systemd services set up

**These require a full rebuild using `mkarchiso`**

---

## The Solution: Build in orangena-builder VM

Your `orangena-builder` VM is **already configured and running**!

### What's Ready:

✅ **Builder VM:** Running with Arch Linux  
✅ **Build Script:** `scripts/build-iso.sh` - ready to use  
✅ **Package List:** Includes Plasma, SDDM, Plymouth  
✅ **Configuration:** All boot branding configured  

### What You Need to Do:

**Access the builder VM and run the build script.**

---

## 🚀 Quickest Way: Use VirtualBox Console

Since SSH needs password/key setup, the fastest way is:

### Step 1: Open Builder Console

1. Open **VirtualBox Manager** on Windows
2. Find `orangena-builder` in the list
3. **Right-click** → **Show** (or double-click)
4. A console window will open

### Step 2: Login

```
Arch Linux login: arch
Password: [your password]
```

> **Don't remember password?** See password reset steps at the end.

### Step 3: Check if Repository Exists

```bash
ls -la ~/OrangePi
```

**If it exists:** Great, skip to Step 4

**If not:** You need to get the repository into the VM. Options:

**A) Clone from GitHub:**
```bash
git clone https://github.com/Cr7Samiee/Orangena.git ~/OrangePi
```

**B) Use HTTP transfer from WSL2:**

In WSL2:
```bash
cd /home/samiee/OrangePi
python3 -m http.server 8000
# Leave this running
```

In Builder VM console:
```bash
cd ~
wget --no-check-certificate http://172.18.112.1:8000/scripts/build-iso.sh -O build-iso.sh
chmod +x build-iso.sh
# Or download whole repo as tar if available
```

### Step 4: Build the ISO

```bash
cd ~/OrangePi
./scripts/build-iso.sh
```

**This will take 15-25 minutes.**

You'll see:
```
=== 1. Building Orangena packages ===
-> Building desktop/theme
-> Building desktop/sddm
...
=== 2. Updating [orangena] repository database ===
...
=== 3. Preparing Archiso profile ===
...
=== 4. Building ISO with mkarchiso ===
[LOTS of output - packages downloading and installing]
...
=== 5. Generating SHA-256 checksum ===
```

**Leave it running.** Don't close the window.

### Step 5: Copy ISO Back

When build finishes, the ISO will be in `~/out/orangena-0.1-x86_64.iso`

**From WSL2 terminal:**
```bash
scp -P 2222 arch@172.18.112.1:~/out/orangena-0.1-x86_64.iso /home/samiee/OrangePi/
```

If SSH doesn't work, use HTTP:

**In Builder VM console:**
```bash
cd ~/out
python -m http.server 8080
# Leave running
```

**In WSL2:**
```bash
wget http://172.18.112.1:8080/orangena-0.1-x86_64.iso -O /home/samiee/OrangePi/orangena-0.1-x86_64.iso
```

### Step 6: Test New ISO

```bash
# In WSL2
VBM="/mnt/c/Program Files/Oracle/VirtualBox/VBoxManage.exe"

# Power off test VM
"$VBM" controlvm orangena-test poweroff
sleep 3

# Attach new ISO
"$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive --medium none
"$VBM" storageattach orangena-test --storagectl SATA --port 1 --device 0 --type dvddrive \
    --medium "\\\\wsl.localhost\\Ubuntu\\home\\samiee\\OrangePi\\orangena-0.1-x86_64.iso"

# Start VM
"$VBM" startvm orangena-test
```

---

## 🎨 What You'll See (Full UI!)

### 1. GRUB Bootloader
- Orangena logo (white orbital O)
- Dark charcoal background (#1A1A1E)
- Orange accents
- Menu: "Orangena Live ISO"

### 2. Plymouth Boot Splash
- Centered white orbital O logo
- Animated spinner
- Clean boot (no kernel spam)
- Takes ~5-10 seconds

### 3. SDDM Login Screen
- **Graphical login!**
- Orangena theme
- White orbital O logo
- Username/password fields
- Looks professional

### 4. KDE Plasma Desktop
- **Full graphical desktop!**
- Orangena wallpaper
- Themed panels/dock
- System widgets
- Dolphin, Konsole, System Settings
- All Orangena-branded

---

## Password Reset (If Needed)

If you can't login to builder VM:

1. In VirtualBox console, **reboot** the VM (or start it)
2. When GRUB menu appears, press **e**
3. Find the line starting with `linux`
4. Go to the end of that line, add: `init=/bin/bash`
5. Press **Ctrl+X** to boot
6. At the `#` prompt:
```bash
mount -o remount,rw /
passwd arch
# Enter new password twice
sync
reboot -f
```

---

## Alternative: Set Up SSH for Future

If you want to use SSH instead of console:

### Generate SSH Key (in WSL2)

```bash
# If you don't have one
ssh-keygen -t rsa -b 4096 -f ~/.ssh/id_rsa -N ""

# Show your public key
cat ~/.ssh/id_rsa.pub
# Copy the entire output
```

### Add Key to Builder VM

In builder VM console:
```bash
mkdir -p ~/.ssh
chmod 700 ~/.ssh
nano ~/.ssh/authorized_keys
```

Paste your public key, then:
- Press **Ctrl+X**
- Press **Y**
- Press **Enter**

```bash
chmod 600 ~/.ssh/authorized_keys
```

### Test SSH

```bash
# From WSL2
ssh -p 2222 arch@172.18.112.1
# Should login without password
```

---

## Expected Build Output

```
=== 1. Building Orangena packages ===
-> Building desktop/theme
==> Making package: orangena-theme 0.1-1 (...)
-> Building desktop/sddm
==> Making package: orangena-sddm 0.1-1 (...)
[... more packages ...]

=== 2. Updating [orangena] repository database ===
==> Creating updated database file '/home/arch/repo/orangena/orangena.db.tar.gz'

=== 3. Preparing Archiso profile ===
[Copies files and configurations]

=== 4. Building ISO with mkarchiso ===
[mkarchiso] INFO: Validating packages...
[mkarchiso] INFO: Installing packages...
:: Retrieving packages...
 downloading plasma-desktop...
 downloading sddm...
 downloading plymouth...
[... hundreds of packages ...]

[mkarchiso] INFO: Creating SquashFS image...
[mkarchiso] INFO: Creating ISO image...
ISO image produced: 487,942 sectors

=== 5. Generating SHA-256 checksum ===
[checksum output]

[Final ISO info]
-rw-r--r-- 1 arch arch 950M Dec 27 xx:xx orangena-0.1-x86_64.iso
```

---

## Troubleshooting

### "No space left on device"
```bash
df -h
# Check if /home has at least 10GB free
# Clean up old build:
rm -rf ~/archiso-work ~/out/*
```

### "PKGBUILD not found"
```bash
# Repository not properly copied
# Re-clone or re-transfer
```

### Build stops with package errors
```bash
# Network issue or package not available
# Check internet: ping archlinux.org
# Retry build
```

---

## Summary

**Current situation:**
- ✅ Boot paths fixed
- ✅ ISO boots to console
- ❌ No graphical UI

**What you need to do:**
1. Open `orangena-builder` console in VirtualBox
2. Login as `arch`
3. Run `cd ~/OrangePi && ./scripts/build-iso.sh`
4. Wait 15-25 minutes
5. Copy ISO back to host
6. Test in `orangena-test` VM
7. **See full Plasma desktop! 🎉**

---

**Ready to build?** Open VirtualBox and access the orangena-builder console!

Let me know when you've started the build or if you run into any issues.
