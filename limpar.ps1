# limpar.ps1 - Limpeza cirúrgica de processos Dart órfãos (runners de teste/build travados)
#
# QUANDO RODAR: apenas quando perceber o sistema "arrastando" (ex.: teste/build demorando
# muito mais que o normal, RAM alta, ou o erro de espiral de lentidao). Ver condicao no
# rodape deste arquivo.
#
# SEGURANCA: mata APENAS 'dartaotruntime' e 'dartvm' (sempre orfaos de sessao de teste morta).
# NAO mata processos 'dart' (que podem ser o Dart Analysis Server do VS Code).

$ErrorActionPreference = 'SilentlyContinue'

# 1) Relatorio do que existe antes de matar
$vms = @(Get-Process | Where-Object { $_.ProcessName -in @('dartvm', 'dartaotruntime') })
$dart = @(Get-Process | Where-Object { $_.ProcessName -eq 'dart' })

Write-Host "== Antes =="
Write-Host "  dartvm/dartaotruntime (orfaos de teste): $($vms.Count)"
Write-Host "  dart (inclui Analysis Server do VS Code): $($dart.Count)  [NAO mexeremos nesses]"

if ($vms.Count -eq 0) {
    Write-Host "Nenhum orfao de teste encontrado. Nada a limpar. OK."
} else {
    # 2) Mostrar o que sera morto
    $vms | Select-Object Id, ProcessName, @{N='CPU';E={[math]::Round($_.CPU,1)}}, @{N='MemMB';E={[math]::Round($_.WorkingSet64/1MB)}} | Format-Table -AutoSize

    # 3) Como o VS Code Analysis Server NAO esta entre esses, nao derrubamos a analise.
    Stop-Process -Id $vms.Id -Force
    Start-Sleep -Seconds 2

    # 4) Confirmacao
    $restantes = @(Get-Process | Where-Object { $_.ProcessName -in @('dartvm', 'dartaotruntime') })
    Write-Host "== Depois =="
    Write-Host "  dartvm/dartaotruntime restantes: $($restantes.Count)"
}

# 5) RAM atual
$os = Get-CimInstance Win32_OperatingSystem
$freeMb = [math]::Round($os.FreePhysicalMemory / 1KB, 0)
$totalMb = [math]::Round($os.TotalVisibleMemorySize / 1MB, 0)
$load = [math]::Round((($os.TotalVisibleMemorySize - $os.FreePhysicalMemory) / $os.TotalVisibleMemorySize) * 100, 0)
Write-Host "RAM livre: $freeMb MB de $totalMb MB (carga $load%)"

Write-Host ""
Write-Host "CONDICAO PARA RODAR (leia abaixo):"
Write-Host "  Rode quando sentir lentidao anormal OU logo apos uma sessao ter sido interrompida."
Write-Host "  Se quiser ver antes de matar, rode:  powershell -ExecutionPolicy Bypass -File .\limpar.ps1  (o script ja mostra o que vai matar)."