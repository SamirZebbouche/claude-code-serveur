# Controle deterministe : aucune donnee personnelle dans les fichiers suivis par git.
# Sortie 1 si un motif interdit est trouve. Les motifs sont generiques (pas de nom en dur).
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
$fichiers = git -C $racine ls-files | Where-Object { $_ -ne 'scripts/check-no-personal.ps1' }
$trouve = 0
foreach ($rel in $fichiers) {
  $chemin = Join-Path $racine $rel
  $n = 0
  foreach ($ligne in Get-Content $chemin -Encoding UTF8) {
    $n++
    foreach ($m in $motifs.GetEnumerator()) {
      if ($ligne -match $m.Value) { Write-Output "${rel}:${n}: $($m.Key)"; $trouve++ }
    }
  }
}
if ($trouve -gt 0) { Write-Output "$trouve occurrence(s) interdite(s)."; exit 1 }
Write-Output "OK : aucune donnee personnelle trouvee dans $(@($fichiers).Count) fichiers."