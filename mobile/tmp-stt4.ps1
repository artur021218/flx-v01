$f = 'C:\Users\artur\AppData\Local\Pub\Cache\hosted\pub.dev\speech_to_text-7.4.0\lib\speech_to_text.dart'
$c = Get-Content $f
Write-Output '--- SpeechRecognitionResult class ---'
$i = 0
foreach ($line in $c) {
  $i++
  if ($line -match 'class SpeechRecognitionResult') {
    $c[($i)..([Math]::Min($i + 30, $c.Length - 1))] | ForEach-Object { Write-Output $_ }
    break
  }
}