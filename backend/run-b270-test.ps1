Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
$p = Start-Process -FilePath 'npm.cmd' `
  -ArgumentList 'run test:gold-path' `
  -RedirectStandardOutput 'test-b270.log' `
  -RedirectStandardError 'test-b270-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'test-b270.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)