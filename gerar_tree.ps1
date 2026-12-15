$path = "D:\apps\app_lang\anotacoes\MPV\MVP-0.1\backend"
$outputFile = "d:\lixo\tudo.md"

# Cria o diretório se não existir
if (!(Test-Path "d:\lixo")) {
    New-Item -ItemType Directory -Path "d:\lixo" -Force | Out-Null
}

$result = Get-ChildItem -Path $path -Recurse | ForEach-Object {
    $item = $_
    $depth = ($item.FullName.Substring($path.Length)).Split('\').Count - 1
    $prefix = if ($depth -ge 0) { ('  ' * $depth) } else { '' }
    
    if ($item.PSIsContainer) {
        $info = '[DIR]'
    } else {
        $info = ('{0,10:N0} bytes' -f $item.Length)
    }
    
    '{0}{1}  {2}  [criado: {3:yyyy-MM-dd HH:mm:ss}]' -f $prefix, $item.Name, $info, $item.CreationTime
}

$result | Out-File -FilePath $outputFile -Encoding UTF8
Write-Host "Arquivo gerado em $outputFile"