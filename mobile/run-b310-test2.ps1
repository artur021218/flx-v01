Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile'
$p = Start-Process -FilePath 'C:\Users\artur\flutter\bin\flutter.bat' `
  -ArgumentList 'test test/progress_provider_test.dart test/home_functional_test.dart' `
  -WorkingDirectory 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile' `
  -RedirectStandardOutput 'test2-b310.log' `
  -RedirectStandardError 'test2-b310-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'test2-b310.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)