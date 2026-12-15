$base = Join-Path $env:LOCALAPPDATA 'Pub\Cache\hosted\pub.dev'
if (-not (Test-Path $base)) { $base = Join-Path $env:USERPROFILE 'AppData\Local\Pub\Cache\hosted\pub.dev' }
Get-ChildItem -Path $base -Directory -Filter 'speech_to_text-*' -ErrorAction SilentlyContinue |
  ForEach-Object {
    Write-Output ('== ' + $_.Name + ' ==')
    $f = Join-Path $_.FullName 'lib\speech_to_text.dart'
    if (Test-Path $f) {
      Select-String -Path $f -Pattern 'class SpeechRecognitionResult|confidence' | ForEach-Object {
        Write-Output ('  ' + $_.LineNumber.ToString() + ': ' + $_.Line.Trim())
      }
    }
  }