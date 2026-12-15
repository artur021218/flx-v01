Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
$p = Start-Process -FilePath 'npx.cmd' `
  -ArgumentList 'tsc --noEmit --pretty false' `
  -RedirectStandardOutput 'tsc-b260b.log' `
  -RedirectStandardError 'tsc-b260b-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'tsc-b260b.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)