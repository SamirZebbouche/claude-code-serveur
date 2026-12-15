# Fabrique dist/claude-code-serveur-<version>.zip avec le contenu de src/ (la racine du plug-in).
$ErrorActionPreference = 'Stop'
$depot = Split-Path -Parent $PSScriptRoot
$racine = Join-Path $depot 'src'
$version = (Get-Content (Join-Path $racine '.claude-plugin/plugin.json') -Raw | ConvertFrom-Json).version
$dist = Join-Path $depot 'dist'
New-Item -ItemType Directory -Path $dist -Force | Out-Null
$zip = Join-Path $dist "claude-code-serveur-$version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::Open($zip, 'Create')
try {
  $fichiers = Get-ChildItem $racine -Recurse -File -Force
  foreach ($f in $fichiers) {
    $nom = $f.FullName.Substring($racine.Length).TrimStart('\','/').Replace('\','/')
    [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $f.FullName, $nom)
  }
} finally { $archive.Dispose() }
Write-Output "OK : $zip"