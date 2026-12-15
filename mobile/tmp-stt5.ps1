$f = 'C:\Users\artur\AppData\Local\Pub\Cache\hosted\pub.dev\speech_to_text-7.4.0\lib\speech_to_text.dart'
$c = Get-Content $f
for ($i = 0; $i -lt $c.Length; $i++) {
  if ($c[$i] -match 'SpeechRecognitionResult\(') {
    $start = [Math]::Max(0, $i - 8)
    $end = [Math]::Min($i + 25, $c.Length - 1)
    for ($j = $start; $j -le $end; $j++) { Write-Output ($j.ToString() + ': ' + $c[$j]) }
    Write-Output '===='
  }
}