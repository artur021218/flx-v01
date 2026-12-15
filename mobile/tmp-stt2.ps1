$base = Join-Path $env:USERPROFILE 'AppData\Local\Pub\Cache\hosted\pub.dev\speech_to_text-7.4.0\lib'
$f = Join-Path $base 'speech_to_text.dart'
Write-Output ('FILE: ' + $f)
Select-String -Path $f -Pattern 'class SpeechRecognitionResult|double\? confidence|final.*confidence|SpeechRecognitionResult\(' -Context 2,2 |
  ForEach-Object { Write-Output ('-- ' + $_.LineNumber.ToString()); $_.Context.PreContext + $_.Line + $_.Context.PostContext | ForEach-Object { Write-Output ('   ' + $_) } }