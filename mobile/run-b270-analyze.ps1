Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile'
$p = Start-Process -FilePath 'C:\Users\artur\flutter\bin\flutter.bat' `
  -ArgumentList 'analyze --no-fatal-infos' `
  -WorkingDirectory 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile' `
  -RedirectStandardOutput 'analyze-b270.log' `
  -RedirectStandardError 'analyze-b270-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'analyze-b270.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)