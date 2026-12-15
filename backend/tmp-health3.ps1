Start-Sleep -Seconds 6
try {
  $r = Invoke-WebRequest -Uri 'http://localhost:3000/health' -UseBasicParsing -TimeoutSec 8
  Write-Output ('HTTP ' + $r.StatusCode)
  Write-Output $r.Content.Substring(0, [Math]::Min(200, $r.Content.Length))
} catch {
  Write-Output ('ERR ' + $_.Exception.Message)
}
Write-Output ('PID=' + (Get-Content 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend\backend-b260.pid'))