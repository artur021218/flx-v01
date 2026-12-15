$dirs = Get-ChildItem 'C:\Users\artur\AppData\Local\Pub\Cache\hosted\pub.dev' -Directory -Filter 'speech_to_text-*' -ErrorAction SilentlyContinue
foreach ($d in $dirs) {
  $files = Get-ChildItem $d.FullName -Recurse -Filter '*.dart' -ErrorAction SilentlyContinue
  foreach ($f in $files) {
    $hits = Select-String -Path $f.FullName -Pattern 'class SpeechRecognitionResult ' -SimpleMatch -ErrorAction SilentlyContinue
    if ($hits) {
      Write-Output ('== ' + $d.Name + ' :: ' + $f.Name + ' ==')
      $c = Get-Content $f.FullName
      for ($i = 0; $i -lt $c.Length; $i++) {
        if ($c[$i] -match 'class SpeechRecognitionResult ') {
          $end = [Math]::Min($i + 55, $c.Length - 1)
          for ($j = $i; $j -le $end; $j++) { Write-Output ($j.ToString() + ': ' + $c[$j]) }
          break
        }
      }
    }
  }
}