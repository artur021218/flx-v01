Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
$p = Start-Process -FilePath 'node' `
  -ArgumentList 'dist/src/main.js' `
  -RedirectStandardOutput 'backend-b290.log' `
  -RedirectStandardError 'backend-b290-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'backend-b290.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)