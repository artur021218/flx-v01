Set-Location 'd:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend'
npx tsc --noEmit --pretty false > tsc-b310.log 2>&1
Write-Output ('TSC_EXIT=' + $LASTEXITCODE)
npm run test:gold-path:ci > gold-b310.log 2>&1
Write-Output ('GOLD_EXIT=' + $LASTEXITCODE)