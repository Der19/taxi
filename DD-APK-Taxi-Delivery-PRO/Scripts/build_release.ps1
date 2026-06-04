# ./bump_version.ps1
# Obtenir le dossier du script actuel
$scriptDir = Split-Path -Parent $MyInvocation.MyCommand.Definition

# Exécuter bump_version.ps1 dans le même dossier
& "$scriptDir\bump_version.ps1"

flutter clean
flutter pub get
flutter build appbundle --release


# powershell -ExecutionPolicy Bypass -File  "C:\Users\LENOVO\Desktop\ddtransfer_test\Scripts\build_release.ps1"