# Aorta

Aorta is a keyboard launcher for Windows, written in Blood. It searches installed applications and files, and evaluates calculator expressions, unit conversions and currency conversions.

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
