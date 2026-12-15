Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile'
$p = Start-Process -FilePath 'C:\Users\artur\flutter\bin\flutter.bat' `
  -ArgumentList 'test test/goals_provider_test.dart test/progress_provider_test.dart test/home_functional_test.dart' `
  -WorkingDirectory 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile' `
  -RedirectStandardOutput 'test-b320.log' `
  -RedirectStandardError 'test-b320-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'test-b320.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)