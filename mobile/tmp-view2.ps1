$f = 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile\test\home_functional_test.dart'
$c = Get-Content $f
for ($i = 102; $i -lt [Math]::Min(185, $c.Length); $i++) {
  Write-Output (($i + 1).ToString() + ': ' + $c[$i])
}