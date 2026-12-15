# Controle deterministe : aucune donnee personnelle dans les fichiers suivis par git.
# Sortie 1 si un motif interdit est trouve. Les motifs sont generiques (pas de nom en dur).
# Poste local : si une liste de mots interdits existe (variable DENYLIST, sinon DENYLIST.txt a cote du depot),
# chaque ligne est un mot entier cherche sans tenir compte de la casse (RTE ne frappe pas ouvertes). Absente (CI) : seuls les motifs generiques tournent.
$ErrorActionPreference = 'Stop'
$racine = Split-Path -Parent $PSScriptRoot
$motifs = [ordered]@{
  'chemin de profil Windows'  = '(?i)[A-Z]:\\Users\\(?!<|%|\$)[^\\\s"'']+'
  'chemin de profil Linux/Mac' = '(?:/home/|/Users/)(?!<)[A-Za-z0-9._-]+'
  'adresse e-mail'            = '[A-Za-z0-9._%+-]+@[A-Za-z0-9.-]+\.[A-Za-z]{2,}'
  'jeton GitHub'              = '\bgh[pousr]_[A-Za-z0-9]{20,}'
  'cle API Anthropic'         = '\bsk-ant-[A-Za-z0-9_-]{10,}'
  'cle privee'                = '-----BEGIN [A-Z ]*PRIVATE KEY-----'
  'adresse IPv4'              = '\b(?:\d{1,3}\.){3}\d{1,3}\b'
}
$denylist = if ($env:DENYLIST) { $env:DENYLIST } else { Join-Path (Split-Path -Parent $racine) 'DENYLIST.txt' }
$mots = @()
if (Test-Path $denylist) {
  $mots = @(Get-Content $denylist -Encoding UTF8 | ForEach-Object { $_.Trim() } | Where-Object { $_ -ne '' -and -not $_.StartsWith('#') })
  Write-Output "Liste de mots interdits lue : $($mots.Count) mot(s)."
} else {
  Write-Output "Pas de liste de mots interdits ici : controle des noms ignore (motifs generiques seulement)."
}
$fichiers = git -C $racine ls-files | Where-Object { $_ -ne 'scripts/check-no-personal.ps1' }
$trouve = 0
foreach ($rel in $fichiers) {
  $chemin = Join-Path $racine $rel
  $n = 0
  foreach ($ligne in Get-Content $chemin -Encoding UTF8) {
    $n++
    foreach ($mot in $mots) {
      if ($ligne -match ("(?i)(?<![\p{L}\p{N}])" + [regex]::Escape($mot) + "(?![\p{L}\p{N}])")) { Write-Output "${rel}:${n}: mot de la liste interdite"; $trouve++ }
    }
    foreach ($m in $motifs.GetEnumerator()) {
      if ($ligne -match $m.Value) { Write-Output "${rel}:${n}: $($m.Key)"; $trouve++ }
    }
  }
}
if ($trouve -gt 0) { Write-Output "$trouve occurrence(s) interdite(s)."; exit 1 }
Write-Output "OK : aucune donnee personnelle trouvee dans $(@($fichiers).Count) fichiers."