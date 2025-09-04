# Winutil Wrapper

This repository builds **standalone Windows executables** (`winutil.exe` and `winutil-dev.exe`) that launch the [Chris Titus Tech Winutil](https://github.com/ChrisTitusTech/winutil).  
This was requested by a friend who prefers an EXE over running the command manually.

## What it does
- Generates `.exe` files that download and run the latest Winutil scripts:  
  - `winutil.exe` → stable: `irm "https://christitus.com/win" | iex`  
  - `winutil-dev.exe` → development: `irm "https://christitus.com/windev" | iex`  
- Embeds metadata such as **Title**, **Description**, and **Company** (`ExcuseMi`) into the EXE.  
- Automatically requests administrator privileges via UAC.  
- Places the generated EXEs in the `target/` folder.

## Code Signing and Publisher
- The build script uses a **self-signed certificate** (`ExcuseMi`) to sign the EXEs.  
- **Important:** On new machines, Windows will still display **“Unknown Publisher”** because self-signed certificates are not trusted by default.  
- This is normal and does **not** mean the EXEs are unsafe. They function the same way regardless.

### Making it show as a recognized publisher
- Only a certificate issued by a trusted Certificate Authority (CA) will appear as a verified publisher in Windows SmartScreen or EAC.  
- Self-signed certificates are useful for development and testing, but cannot provide a verified publisher for random users.

## Usage

### Download prebuilt releases
The easiest way is to download `winutil.exe` and `winutil-dev.exe` from the [Releases page](https://github.com/ExcuseMi/winutil-wrapper/releases).

### Build it yourself
If you want to build locally:

```powershell
git clone https://github.com/ExcuseMi/winutil-wrapper.git
cd winutil-wrapper
.\build.ps1
