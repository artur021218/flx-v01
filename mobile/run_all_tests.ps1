$ErrorActionPreference = "Continue"
Set-Location "D:\flx\v01\mobile"

$allPassed = $true
$testFiles = Get-ChildItem "test\" -Filter "*.dart" | ForEach-Object { $_.FullName }

foreach ($testFile in $testFiles) {
    $relativePath = $testFile.Replace("D:\flx\v01\mobile\", "")
    Write-Host "Running tests in $relativePath..."
    $result = flutter test $relativePath 2>&1
    $exitCode = $LASTEXITCODE
    if ($exitCode -ne 0) {
        Write-Host "FAILED: $relativePath (exit code $exitCode)"
        $result | Out-File -Append -FilePath "D:\flx\v01\mobile\test_results.log" -Encoding utf8
        $allPassed = $false
    } else {
        Write-Host "PASSED: $relativePath"
    }
}

if ($allPassed) {
    Write-Host "ALL TESTS PASSED!"
} else {
    Write-Host "SOME TESTS FAILED!"
}
"ALL TESTS DONE" | Out-File -Append -FilePath "D:\flx\v01\mobile\test_results.log" -Encoding utf8