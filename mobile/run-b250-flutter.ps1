Set-Location 'd:\apps\app_lang\anotacoes\MPV\MPV-0.1\mobile'
$p = Start-Process -FilePath 'flutter.bat' `
  -ArgumentList 'run -d web-server --web-port 8080 --web-hostname localhost' `
  -RedirectStandardOutput 'flutter-b250.log' `
  -RedirectStandardError 'flutter-b250-err.log' `
  -PassThru -WindowStyle Hidden
Set-Content -Path 'flutter-b250.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)