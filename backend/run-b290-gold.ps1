Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
$p = Start-Process -FilePath 'npm.cmd' `
  -ArgumentList 'run test:gold-path:ci' `
  -RedirectStandardOutput 'gold-b290.log' `
  -RedirectStandardError 'gold-b290-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'gold-b290.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)