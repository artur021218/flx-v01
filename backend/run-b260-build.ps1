Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
$p = Start-Process -FilePath 'npm.cmd' `
  -ArgumentList 'run build' `
  -RedirectStandardOutput 'build-b260.log' `
  -RedirectStandardError 'build-b260-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'build-b260.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)