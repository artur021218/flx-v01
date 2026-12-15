$ErrorActionPreference = 'Continue'
$email = 'b260-http-check@test.flylang.dev'
$loginBody = @{ email = $email; password = 'B260Check2026!'; birthday = '2000-01-15'; gender = 'female' } | ConvertTo-Json
try {
  $reg = Invoke-RestMethod -Uri 'http://localhost:3000/auth/register' -Method POST -ContentType 'application/json' -Body $loginBody -TimeoutSec 15
  Write-Output ('REGISTER_OK')
} catch {
  Write-Output ('REGISTER_NOTE ' + $_.Exception.Message)
}
$login = Invoke-RestMethod -Uri 'http://localhost:3000/auth/login' -Method POST -ContentType 'application/json' -Body $loginBody -TimeoutSec 15
$token = $login.accessToken
Write-Output ('LOGIN_OK token_len=' + $token.Length)
$headers = @{ Authorization = 'Bearer ' + $token }
foreach ($path in @('/progress', '/goals/current', '/achievements', '/activities', '/recommendation/current')) {
  try {
    $r = Invoke-WebRequest -Uri ('http://localhost:3000' + $path) -Headers $headers -UseBasicParsing -TimeoutSec 15
    Write-Output ($path + ' -> HTTP ' + $r.StatusCode)
  } catch {
    $code = ''
    if ($_.Exception.Response) { $code = [int]$_.Exception.Response.StatusCode }
    Write-Output ($path + ' -> ERR ' + $code)
  }
}