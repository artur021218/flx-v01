Set-Location 'D:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile'
$p = Start-Process -FilePath 'C:\Users\artur\flutter\bin\flutter.bat' `
  -ArgumentList 'run -d web-server --web-port 8080 --web-hostname localhost' `
  -WorkingDirectory 'D:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile' `
  -RedirectStandardOutput 'D:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile\flutter-b250.log' `
  -RedirectStandardError 'D:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile\flutter-b250-err.log' `
  -PassThru -WindowStyle Hidden
Set-Content -Path 'D:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile\flutter-b250.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)