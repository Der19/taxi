# bump_version.ps1
# Script pour incrémenter automatiquement le versionCode dans pubspec.yaml (Windows/PowerShell)

# Chemin vers pubspec.yaml
$pubspecPath = "pubspec.yaml"

# Lire le contenu
$content = Get-Content $pubspecPath

# Trouver la ligne de version
$versionLine = $content | Where-Object { $_ -match "version:" }

if (-not $versionLine) {
    Write-Host "❌ Aucun champ 'version:' trouvé dans pubspec.yaml"
    exit 1
}

# Extraire versionName et versionCode
if ($versionLine -match "version:\s*([\d\.]+)\+(\d+)") {
    $versionName = $matches[1]
    $versionCode = [int]$matches[2]
    $newVersionCode = $versionCode + 1
    $newVersion = "$versionName+$newVersionCode"

    # Remplacer la ligne dans le fichier
    $newContent = $content -replace "version:\s*[\d\.]+\+\d+", "version: $newVersion"
    $newContent | Set-Content $pubspecPath

    Write-Host "✅ Version incrémentée : $newVersion"
} else {
    Write-Host "❌ Format de version incorrect. Exemple attendu : version: 1.0.0+1"
    exit 1
}
