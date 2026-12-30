# Aorta

Aorta is a keyboard launcher for Windows, written in Blood. It searches installed applications and files, searches the web, and evaluates calculator expressions, unit conversions and currency conversions. The global shortcut can be changed in settings.

## Install

Run in PowerShell:

```powershell
irm https://raw.githubusercontent.com/0xmefju/aorta-app/main/installer/install.ps1 | iex
```

Or in Command Prompt:

```bat
powershell -NoProfile -Command "irm https://raw.githubusercontent.com/0xmefju/aorta-app/main/installer/install.ps1 | iex"
```

The install command installs Aorta per user without admin rights, shows progress, adds Start menu and desktop shortcuts, and opens Aorta when it is done. Running it again updates Aorta. Start at sign-in can be turned on in Settings, and Aorta can be uninstalled from Windows Settings > Apps. `aorta.exe` is not code-signed, so antivirus or SmartScreen may warn.

## Building

The version lives in `package.blood`. From anywhere inside the repository, run:

```sh
blood run installer/build.blood
```

This builds `dist/aorta.exe`.

Blood needs clang on `PATH` or `BLOOD_CC` set, for example in PowerShell:

```powershell
$env:BLOOD_CC = "$env:LOCALAPPDATA\Programs\LLVM\bin\clang.exe"
```

## License

The code is licensed under the MIT License; see [LICENSE](LICENSE).

The bundled Cascadia Mono font is licensed under the SIL Open Font License 1.1; see [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
