Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile'
$p = Start-Process -FilePath 'C:\Users\artur\flutter\bin\flutter.bat' `
  -ArgumentList 'test test/ux_020_060_feedback_b70_test.dart test/ux_020_060_recommendation_prepare_test.dart test/ux_020_060_feedback_data_binding_test.dart test/ux_020_060_summary_feedback_test.dart' `
  -WorkingDirectory 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\mobile' `
  -RedirectStandardOutput 'test-b280.log' `
  -RedirectStandardError 'test-b280-err.log' `
  -Passthru -WindowStyle Hidden
Set-Content -Path 'test-b280.pid' -Value $p.Id
Write-Output ("PID=" + $p.Id)