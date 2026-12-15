$f = 'C:\Users\artur\AppData\Local\Pub\Cache\hosted\pub.dev\speech_to_text-7.4.0\lib\speech_to_text.dart'
$c = Get-Content $f
for ($i = 0; $i -lt $c.Length; $i++) {
  if ($c[$i] -match 'class SpeechRecognitionResult ') {
    $end = [Math]::Min($i + 40, $c.Length - 1)
    for ($j = $i; $j -le $end; $j++) { Write-Output ($j.ToString() + ': ' + $c[$j]) }
    break
  }
}
Write-Output '--- alt ---'
for ($i = 0; $i -lt $c.Length; $i++) {
  if ($c[$i] -match 'class SpeechRecognitionWords ') {
    $end = [Math]::Min($i + 25, $c.Length - 1)
    for ($j = $i; $j -le $end; $j++) { Write-Output ($j.ToString() + ': ' + $c[$j]) }
    break
  }
}