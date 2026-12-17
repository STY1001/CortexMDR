# Cortex MDR
A script to remove Cortex XDR without password or uninstall token

~~*Usefull on the crappy Unowhy Y13 laptop that came with this soft that nobody want*~~

## Requirement

- Admin rights
- PowerShell
- Neutralised Cortex XDR (with SafeMode or WinPE)

## Usage

### Method 1
1. Download the .zip source code
2. Extract-it
3. Boot the target PC in SafeMode or on a WinPE (with PowerShell)
4. Launch `CortexMDR.bat` as Administrator
5. Follow the instructions.
6. Enjoy !

### Method 2
1. Download the `CortexMDR.ps1` script
2. Boot the target PC in SafeMode or on a WinPE (with PowerShell)
3. Open PowerShell as Administrator.
4. Type:

	```powershell
	cd [Folder where the script is present]

    .\CortexMDR.ps1

    # If the Execution Policy block the execution
    Set-ExecutionPolicy -ExecutionPolicy Bypass -Scope Process
	```

5. Follow the instructions.
6. Enjoy !
