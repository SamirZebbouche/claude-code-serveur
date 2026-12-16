# Fabrique dist/claude-code-serveur-<version>.zip avec le contenu de src/ (la racine du plug-in) et le fichier LICENSE.
# La version ne s'écrit pas dans src/.claude-plugin/plugin.json : elle vient du dernier tag v* du dépôt
# (ordre des versions), ou du paramètre -Version, et elle est injectée dans le plugin.json du zip.
# Le zip prend les fichiers tels qu'ils sont sur le disque : pour publier un tag, la CI se place d'abord sur ce tag.
param([string]$Version)
$ErrorActionPreference = 'Stop'
$depot = Split-Path -Parent $PSScriptRoot
$racine = Join-Path $depot 'src'
$manifeste = '.claude-plugin/plugin.json'

if (-not $Version) {
  $tag = @(git -C $depot tag --list 'v*' --sort=-v:refname)[0]
  if (-not $tag) { throw 'Aucun tag v* : poser le tag de la version (git tag v<version>) ou passer -Version.' }
  $Version = $tag.Substring(1)
}
if ($Version -notmatch '^\d+\.\d+\.\d+$') { throw "Version invalide : '$Version' (attendu : X.Y.Z)." }

$json = Get-Content (Join-Path $racine $manifeste) -Raw -Encoding UTF8
if (($json | ConvertFrom-Json).PSObject.Properties.Name -contains 'version') {
  throw "$manifeste ne doit pas porter de version : elle vient du tag v*."
}
$avecVersion = [regex]::Replace($json, '("name"\s*:\s*"[^"]*",)', "`$1`n  `"version`": `"$Version`",", 1)
if (($avecVersion | ConvertFrom-Json).version -ne $Version) { throw "Version non injectée dans $manifeste." }

# L'application refuse un plug-in dont une description de skill contient < ou > (lus comme des balises XML).
$fautifs = Get-ChildItem (Join-Path $racine 'skills') -Recurse -Filter SKILL.md |
  Select-String -Pattern '^description:.*[<>]'
if ($fautifs) {
  $fautifs | ForEach-Object { Write-Output "ERREUR : $($_.Path):$($_.LineNumber) : la description contient < ou >." }
  throw 'Description de skill refusée par l''application : retirer les < et >.'
}

$dist = Join-Path $depot 'dist'
New-Item -ItemType Directory -Path $dist -Force | Out-Null
$zip = Join-Path $dist "claude-code-serveur-$Version.zip"
if (Test-Path $zip) { Remove-Item $zip -Force }
Add-Type -AssemblyName System.IO.Compression, System.IO.Compression.FileSystem
$archive = [System.IO.Compression.ZipFile]::Open($zip, 'Create')
try {
  foreach ($f in Get-ChildItem $racine -Recurse -File -Force) {
    $nom = $f.FullName.Substring($racine.Length).TrimStart('\','/').Replace('\','/')
    if ($nom -eq $manifeste) { continue }
    [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, $f.FullName, $nom)
  }
  [void][System.IO.Compression.ZipFileExtensions]::CreateEntryFromFile($archive, (Join-Path $depot 'LICENSE'), 'LICENSE')
  $entree = $archive.CreateEntry($manifeste)
  $flux = New-Object System.IO.StreamWriter($entree.Open(), (New-Object System.Text.UTF8Encoding($false)))
  try { $flux.Write($avecVersion) } finally { $flux.Dispose() }
} finally { $archive.Dispose() }
Write-Output "OK : $zip (version $Version)"
