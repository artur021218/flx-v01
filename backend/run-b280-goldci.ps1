Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
$p = Start-Process -FilePath 'npm.cmd' `
  -ArgumentList 'run test:gold-path:ci' `
  -RedirectStandardOutput 'ci-b280.log' `
  -RedirectStandardError 'ci-b280-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'ci-b280.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)