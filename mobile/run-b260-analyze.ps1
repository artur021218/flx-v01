Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile'
$p = Start-Process -FilePath 'C:\Users\artur\flutter\bin\flutter.bat' `
  -ArgumentList 'analyze --no-fatal-infos' `
  -WorkingDirectory 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile' `
  -RedirectStandardOutput 'analyze-b260.log' `
  -RedirectStandardError 'analyze-b260-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'analyze-b260.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)