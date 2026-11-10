## Pinned desktop SDK

Use FVM with the revision in `.fvmrc` (Flutter 3.50 preview). Run `fvm flutter pub get`, `fvm flutter run -d macos` (or linux/windows), and `fvm dart` for Dart commands. The pinned bio_flutter structure viewer requires Flutter GPU and Impeller; the desktop runners enable both.

# Building

Overview how to build biocentral for different platforms locally.

For serious_python, you need to add this environment variable to your run configuration:

```shell
export SERIOUS_PYTHON_APP=$(pwd)/build/app
flutter run -d linux

# For IDE config
SERIOUS_PYTHON_APP=/absolute/path/to/biocentral/build/app
```

Create the launcher icons:

```shell
dart run flutter_launcher_icons
```

## Python Companion

Build python companion via `serious_python` package command before building the flutter app:

```shell
export SERIOUS_PYTHON_APP=$(pwd)/build/app
# Windows
dart run serious_python:main package --python-version 3.12 --asset assets/python_companion.zip python_companion/ -p Windows -r -r -r python_companion/requirements.txt
# Linux
dart run serious_python:main package --python-version 3.12 --asset assets/python_companion.zip python_companion/ -p Linux -r -r -r python_companion/requirements.txt
# macOS
dart run serious_python:main package --python-version 3.12 --asset assets/python_companion.zip python_companion/ -p Darwin -r -r -r python_companion/requirements.txt
# Web
dart run serious_python:main package --python-version 3.12 --asset assets/python_companion.zip python_companion/ -p Emscripten -r -r -r python_companion/requirements.txt

cp -r python_companion/ assets/
rm -rf assets/python_companion/{.idea,__pypackages__,venv,.venv}
```

## Linux

```shell
# Create release build
flutter build linux --release
```

### AppImage

```shell
# Download AppImageKit: https://github.com/AppImage/AppImageKit/releases
# Change file mode
chmod +x appimagetool-x86_64.AppImage

# Copy release to AppDir directory
cp -r build/linux/x64/release/bundle/ releases/current/biocentral.AppDir

# Create AppRun file
#!/bin/sh
cd "$(dirname "$0")"
exec ./biocentral

# Change file mode
chmod +x AppRun

# Create .desktop file https://wiki.ubuntuusers.de/.desktop-Dateien/
[Desktop Entry]
Version=1.0
Type=Application
Terminal=false
Name=Biocentral
Comment=Biomedical data, from lab to paper.
Exec=biocentral %u
Icon=biocentral_logo
Categories=Science;

# Copy logo to dir
cp assets/biocentral_logo/biocentral_logo.png releases/current/biocentral.AppDir/

# Bundling to AppImage
./appimagetool-x86_64.AppImage biocentral.AppDir/ biocentral_vX.X.X.AppImage
```

## Web

```shell
flutter build web
```

## Windows

```shell
# Create release build (.exe)
flutter build windows --release
```
