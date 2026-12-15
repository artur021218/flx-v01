Start-Sleep -Seconds 8
$base = 'http://localhost:3000'
$email = 'b290-audit@test.flylang.dev'
$pass = 'AuditB2902026!'

try {
  $regBody = @{ email = $email; password = $pass; firstName = 'Audit'; lastName = 'B290'; birthday = '2000-01-15'; gender = 'female' } | ConvertTo-Json
  try {
    Invoke-RestMethod -Uri ($base + '/auth/register') -Method POST -ContentType 'application/json' -Body $regBody -TimeoutSec 15 | Out-Null
  } catch { }

  $loginBody = @{ email = $email; password = $pass } | ConvertTo-Json
  $login = Invoke-RestMethod -Uri ($base + '/auth/login') -Method POST -ContentType 'application/json' -Body $loginBody -TimeoutSec 15
  $headers = @{ Authorization = 'Bearer ' + $login.accessToken }

  foreach ($path in @('/progress', '/goals/current', '/achievements')) {
    try {
      $r = Invoke-WebRequest -Uri ($base + $path) -Headers $headers -UseBasicParsing -TimeoutSec 15
      Write-Output ('==== ' + $path + ' -> HTTP ' + $r.StatusCode)
      Write-Output $r.Content
    } catch {
      $code = ''
      if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
      Write-Output ($path + ' -> ERR ' + $code + ' ' + $_.Exception.Message)
    }
    Write-Output ''
  }
} catch {
  Write-Output ('FATAL ' + $_.Exception.Message)
}