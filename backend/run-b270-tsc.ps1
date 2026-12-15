Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
$p = Start-Process -FilePath 'npx.cmd' `
  -ArgumentList 'tsc --noEmit --pretty false' `
  -RedirectStandardOutput 'tsc-b270.log' `
  -RedirectStandardError 'tsc-b270-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'tsc-b270.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)