$base = Join-Path $env:USERPROFILE 'AppData\Local\Pub\Cache\hosted\pub.dev\speech_to_text-7.4.0\lib'
Select-String -Path (Join-Path $base 'speech_to_text.dart') -Pattern 'class SpeechRecognitionResult|class SpeechRecognitionAlternate|final.*confidence|double.*confidence' |
  ForEach-Object { Write-Output ($_.LineNumber.ToString() + ': ' + $_.Line.Trim()) }
Write-Output '--- context class alt ---'
Get-Content (Join-Path $base 'speech_to_text.dart') | Select-Object -Skip 60 -First 40
Write-Output '--- end ---'