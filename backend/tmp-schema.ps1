$f = 'D:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend\prisma\schema.prisma'
$c = Get-Content $f
for ($i = 0; $i -lt $c.Length; $i++) {
  if ($c[$i] -match '^model (LearningState|Profile|LearningProfile) ') {
    Write-Output ('==== ' + $c[$i].Trim())
    $j = $i + 1
    while ($j -lt $c.Length -and $c[$j] -notmatch '^\s*\}') {
      Write-Output ('  ' + $c[$j].Trim())
      $j++
    }
    Write-Output '  }'
  }
}