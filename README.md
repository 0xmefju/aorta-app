# Aorta

Aorta is a keyboard launcher for Windows, written in Blood. It searches installed applications and files, searches the web, and evaluates calculator expressions, unit conversions and currency conversions. The global shortcut can be changed in settings.

## Install

Download `AortaSetup.exe` from https://github.com/0xmefju/aorta-app/releases/latest, or run in PowerShell:

```powershell
irm https://raw.githubusercontent.com/0xmefju/aorta-app/main/installer/install.ps1 | iex
```

Or in Command Prompt:

```bat
powershell -NoProfile -Command "irm https://raw.githubusercontent.com/0xmefju/aorta-app/main/installer/install.ps1 | iex"
```

Aorta installs per user without admin rights. The install command starts Aorta when it is done. The installer is not code-signed, so SmartScreen may warn.

## Building

The version lives in `package.blood`. From anywhere inside the repository, run:

```sh
blood run installer/build.blood
```

This builds `dist/aorta.exe` and `dist/AortaSetup.exe`.

Blood needs clang on `PATH` or `BLOOD_CC` set, for example in PowerShell:

```powershell
$env:BLOOD_CC = "$env:LOCALAPPDATA\Programs\LLVM\bin\clang.exe"
```

The installer step needs Inno Setup 6 (`ISCC.exe`). Set `ISCC` to its path if it is not in the usual per-user or Program Files location.

## License

The code is licensed under the MIT License; see [LICENSE](LICENSE).

The bundled Cascadia Mono font is licensed under the SIL Open Font License 1.1; see [assets/fonts/OFL.txt](assets/fonts/OFL.txt).
