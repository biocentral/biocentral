## Pinned desktop SDK

Use FVM with the revision in `.fvmrc` (Flutter 3.50 preview). Run `fvm flutter pub get`, `fvm flutter run -d macos` (or linux/windows), and `fvm dart` for Dart commands. The pinned bio_flutter structure viewer requires Flutter GPU and Impeller; the desktop runners enable both.

# Building

Overview how to build biocentral for different platforms locally.

For serious_python, you need to add these environment variables to your run configuration:

```shell
export SERIOUS_PYTHON_APP=$(pwd)/build/app
export SERIOUS_PYTHON_SITE_PACKAGES=$(pwd)/build/site-packages
export SERIOUS_PYTHON_VERSION=3.12
flutter run -d linux

# For IDE config
SERIOUS_PYTHON_APP=/absolute/path/to/biocentral/build/app
SERIOUS_PYTHON_SITE_PACKAGES=/absolute/path/to/biocentral/build/site-packages
SERIOUS_PYTHON_VERSION=3.12
```

Create the launcher icons:

```shell
dart run flutter_launcher_icons
```

## Python Companion

Build python companion via `serious_python` package command before building the flutter app. It copies the
companion code to `build/app` and its packages to `build/site-packages`; the flutter build bundles both into the app.
Run it again after `flutter clean` and whenever `python_companion/` changes. Set the environment variables from above
for both the package command and the flutter build.

```shell
# Windows
dart run serious_python:main package python_companion/ -p Windows -r -r -r python_companion/requirements.txt
# Linux
dart run serious_python:main package python_companion/ -p Linux -r -r -r python_companion/requirements.txt
# macOS
dart run serious_python:main package python_companion/ -p Darwin -r -r -r python_companion/requirements.txt
export SP_NATIVE_SET=$(cat build/.serious_python_spm_key)  # makes Swift Package Manager pick up the packaged files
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
