$root = 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile\lib'
Get-ChildItem -Path $root -Recurse -Include *.dart |
  Select-String -Pattern 'startWebRecognition|stopWebRecognition|\.transcribe\(|SpeechToTextService|speechToTextService' |
  ForEach-Object { Write-Output ($_.Path.Replace($root, '') + ':' + $_.LineNumber + '  ' + $_.Line.Trim()) }