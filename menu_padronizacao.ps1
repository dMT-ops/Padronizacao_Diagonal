# menu_padronizacao.ps1
# Sistema de Padronização Remota - Diagonal

# Configurações
$Global:LogPath = "C:\Logs\PadronizacaoDiagonal.log"
$Global:MaquinasFile = "maquinas.txt"

# Catálogo de aplicativos COM LINKS DO DROPBOX
$Global:AppCatalog = @{
    "2xClient" = @{
        Name = "2X Client"
        SetupFile = "2xclient-x64.msi"
        DesktopName = "Instalar 2X Client.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/e0yayjuv8anrhkcduh4eb/2xclient-x64.msi?rlkey=oh8p4z0q51bwsm4q0brvufqj3&st=f8b4niaz&raw=1"
    }
    "Java" = @{
        Name = "Java Runtime 8"
        SetupFile = "4-jre-8u231-windows-x64.exe"
        DesktopName = "Instalar Java.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/s380dkxmblogegvapaq7a/4-jre-8u231-windows-x64.exe?rlkey=g6t99dtkh0vd6kz1frzpppsic&st=tw2yl4al&raw=1"
    }
    "Chrome" = @{
        Name = "Google Chrome"
        SetupFile = "5-ChromeSetup.exe"
        DesktopName = "Instalar Chrome.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/1ic9uzlqx0b31o8v8x0u9/5-ChromeSetup.exe?rlkey=mqyfv5kufwlm8bj50l7qxd4nt&st=14hp98p8&raw=1"
    }
    "7Zip" = @{
        Name = "7-Zip"
        SetupFile = "7z2401-x64.exe"
        DesktopName = "Instalar 7-Zip.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/bkcdam1nl6qdq9wq8ig2d/7z2401-x64.exe?rlkey=njlfxjg4uerqkrl0h1pcu63w4&st=e6hb0j7b&raw=1"
    }
    "AnyDesk" = @{
        Name = "AnyDesk"
        SetupFile = "AnyDesk_Diagonal.exe"
        DesktopName = "Instalar AnyDesk.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/zsfr0hc885dl5n3csi15f/AnyDesk_Diagonal.exe?rlkey=tqer40sv7yk3z06hgzrw6mm88&st=1tgzxpk4&raw=1"
    }
    "EPSKit" = @{
        Name = "EPS Kit"
        SetupFile = "epskit_x64.exe"
        DesktopName = "Instalar EPS Kit.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/8c9wnhb6vw3w35fx59ut4/epskit_x64.exe?rlkey=2o60nack9ulp6w7wx7egk5v97&st=sli34265&raw=1"
    }
    "FortiClient" = @{
        Name = "FortiClient VPN"
        SetupFile = "FortiClientVPN.exe"
        DesktopName = "Instalar FortiClient.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/ntr5321fzoaxvt626sade/FortiClientVPN.exe?rlkey=qqqxhmcsqnsdaidnqpxrtddgm&st=d2wwjse3&raw=1"
    }
    "FoxitPDF" = @{
        Name = "Foxit PDF Reader"
        SetupFile = "FoxitPDFReader20241_L10N_Setup_Prom.exe"
        DesktopName = "Instalar Foxit PDF.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/40hmpbmvxfk5wya95r31g/FoxitPDFReader20241_L10N_Setup_Prom.exe?rlkey=qi9188j0s33x4q3cla2asmkb3&st=k3s0k1uw&raw=1"
    }
    "NDDPrint" = @{
        Name = "NDD Print Agent"
        SetupFile = "nddPrintAgentSetup-x64_5.19.6.exe"
        DesktopName = "Instalar NDD Print.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/12enj5qu61fnz09ri4fi7/nddPrintAgentSetup-x64_5.19.6.exe?rlkey=2yswe4295cuyoklpyhdx1t0jw&st=qcvlkfud&raw=1"
    }
    "Office" = @{
        Name = "Microsoft Office"
        SetupFile = "OfficeSetup.exe"
        DesktopName = "Instalar Office.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/c8h5p2w8esubv2oagjxpd/OfficeSetup.exe?rlkey=zhennnelxp1wy9ij1ijiwh57u&st=bl2td3yo&raw=1"
    }
}

# Função para carregar máquinas do arquivo
function Get-MaquinasRemotas {
    if (Test-Path $MaquinasFile) {
        return Get-Content $MaquinasFile | Where-Object { $_ -and $_.Trim() -ne "" }
    } else {
        Write-Host "Arquivo $MaquinasFile não encontrado!" -ForegroundColor Red
        Write-Host "Crie um arquivo 'maquinas.txt' com os IPs das máquinas (um por linha)" -ForegroundColor Yellow
        return @()
    }
}

# Função para selecionar máquina remota
function Select-MaquinaRemota {
    $maquinas = Get-MaquinasRemotas
    if ($maquinas.Count -eq 0) {
        Write-Host "Nenhuma máquina encontrada no arquivo $MaquinasFile" -ForegroundColor Red
        return $null
    }
    
    Write-Host "`nMáquinas disponíveis:" -ForegroundColor Yellow
    for ($i = 0; $i -lt $maquinas.Count; $i++) {
        Write-Host "$($i+1). $($maquinas[$i])" -ForegroundColor White
    }
    
    $selected = Read-Host "`nSelecione a máquina (número)"
    if ($selected -match "^\d+$" -and [int]$selected -le $maquinas.Count) {
        return $maquinas[[int]$selected-1]
    } else {
        Write-Host "Seleção inválida!" -ForegroundColor Red
        return $null
    }
}

# Função para executar comando remoto
function Invoke-RemoteCommand {
    param($ComputerName, $ScriptBlock, $Credential)
    
    try {
        $session = New-PSSession -ComputerName $ComputerName -Credential $Credential
        $result = Invoke-Command -Session $session -ScriptBlock $ScriptBlock
        Remove-PSSession $session
        return $result
    } catch {
        Write-Host "Erro ao conectar em $ComputerName : $($_.Exception.Message)" -ForegroundColor Red
        return $null
    }
}

# 1. VERIFICAR INFORMAÇÕES DA MÁQUINA
function Start-VerificarInformacoes {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    
    Write-Host "`nColetando informações de $maquina..." -ForegroundColor Yellow
    
    $infoScript = {
        # Informações do sistema
        $system = Get-WmiObject Win32_ComputerSystem
        $os = Get-WmiObject Win32_OperatingSystem
        $processor = Get-WmiObject Win32_Processor | Select-Object -First 1
        $memory = [math]::Round($system.TotalPhysicalMemory / 1GB, 2)
        
        # Aplicativos instalados
        $apps = Get-WmiObject Win32_Product | Select-Object Name, Version
        
        Write-Host "=== INFORMACOES DO SISTEMA ===" -ForegroundColor Green
        Write-Host "Computador: $($system.Name)"
        Write-Host "Sistema: $($os.Caption)"
        Write-Host "Processador: $($processor.Name)"
        Write-Host "Memoria: $memory GB"
        Write-Host "Usuario Logado: $env:USERNAME"
        Write-Host "Dominio: $env:USERDOMAIN"
        
        Write-Host "`n=== APLICATIVOS INSTALADOS ===" -ForegroundColor Green
        foreach ($app in $apps) {
            Write-Host "- $($app.Name) v$($app.Version)"
        }
    }
    
    Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $infoScript -Credential $credential
    Write-Host "`nPressione Enter para continuar..." -ForegroundColor Gray
    $null = Read-Host
}

# 2. DEPLOY DE APLICATIVOS
function Start-DeployAplicativos {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    
    do {
        Clear-Host
        Write-Host "=== DEPLOY DE APLICATIVOS - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        
        $i = 1
        foreach ($appKey in $AppCatalog.Keys) {
            Write-Host "$i. $($AppCatalog[$appKey].Name)" -ForegroundColor White
            $i++
        }
        Write-Host "$i. INSTALAR TODOS OS APLICATIVOS" -ForegroundColor Yellow
        Write-Host "$($i+1). VOLTAR" -ForegroundColor Red
        Write-Host "`n"
        
        $choice = Read-Host "Selecione o aplicativo para instalar"
        
        if ($choice -eq $i) {
            # Instalar todos
            Write-Host "`nInstalando TODOS os aplicativos em $maquina..." -ForegroundColor Yellow
            foreach ($appKey in $AppCatalog.Keys) {
                Install-RemoteApp -Maquina $maquina -AppKey $appKey -Credential $credential
            }
            Write-Host "`nTodos os aplicativos foram instalados!" -ForegroundColor Green
            Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
            $null = Read-Host
        } elseif ($choice -eq ($i+1)) {
            return
        } elseif ($choice -match "^\d+$" -and [int]$choice -le $AppCatalog.Count) {
            $appKey = ($AppCatalog.Keys | Select-Object -Index ([int]$choice-1))
            Install-RemoteApp -Maquina $maquina -AppKey $appKey -Credential $credential
        } else {
            Write-Host "Opcao invalida!" -ForegroundColor Red
            Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
            $null = Read-Host
        }
    } while ($true)
}

# Função para instalar aplicativo remoto
function Install-RemoteApp {
    param($Maquina, $AppKey, $Credential)
    
    $app = $AppCatalog[$AppKey]
    Write-Host "`nInstalando $($app.Name) em $Maquina..." -ForegroundColor Yellow
    
    $installScript = {
        param($AppName, $DropboxUrl, $SetupFile)
        
        $tempPath = "C:\Temp\Instaladores"
        if (!(Test-Path $tempPath)) { New-Item -ItemType Directory -Path $tempPath -Force }
        
        $localFile = "$tempPath\$SetupFile"
        
        # Download do arquivo
        try {
            Write-Host "Baixando $AppName..." -ForegroundColor Gray
            Invoke-WebRequest -Uri $DropboxUrl -OutFile $localFile
            Write-Host "Download concluido" -ForegroundColor Green
        } catch {
            Write-Host "Erro no download: $($_.Exception.Message)" -ForegroundColor Red
            return
        }
        
        # Instalação
        try {
            Write-Host "Instalando $AppName..." -ForegroundColor Gray
            if ($SetupFile -like "*.msi") {
                Start-Process msiexec -ArgumentList "/i `"$localFile`" /quiet /norestart" -Wait
            } else {
                Start-Process $localFile -ArgumentList "/S" -Wait
            }
            Write-Host "$AppName instalado com sucesso!" -ForegroundColor Green
        } catch {
            Write-Host "Erro na instalacao: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    Invoke-RemoteCommand -ComputerName $Maquina -ScriptBlock $installScript -ArgumentList $app.Name, $app.DropboxUrl, $app.SetupFile -Credential $Credential
    Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
    $null = Read-Host
}

# 3. DISPOSITIVOS
function Start-GerenciarDispositivos {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    
    do {
        Clear-Host
        Write-Host "=== DISPOSITIVOS - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        Write-Host "1. Ver Impressoras" -ForegroundColor White
        Write-Host "2. Ver Dispositivos de Audio" -ForegroundColor White
        Write-Host "3. Ver Dispositivos de Video" -ForegroundColor White
        Write-Host "4. Ver Todos os Dispositivos" -ForegroundColor White
        Write-Host "5. Abrir Gerenciador de Dispositivos" -ForegroundColor White
        Write-Host "6. Voltar" -ForegroundColor Red
        Write-Host "`n"
        
        $choice = Read-Host "Selecione uma opcao"
        
        switch ($choice) {
            "1" {
                $script = { Get-WmiObject Win32_Printer | Select-Object Name, DriverName, PortName }
                $printers = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== IMPRESSORAS ===" -ForegroundColor Yellow
                $printers | Format-Table -AutoSize
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "2" {
                $script = { Get-WmiObject Win32_SoundDevice | Select-Object Name, Status }
                $audio = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== DISPOSITIVOS DE AUDIO ===" -ForegroundColor Yellow
                $audio | Format-Table -AutoSize
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "3" {
                $script = { Get-WmiObject Win32_VideoController | Select-Object Name, VideoProcessorDriverVersion }
                $video = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== DISPOSITIVOS DE VIDEO ===" -ForegroundColor Yellow
                $video | Format-Table -AutoSize
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "4" {
                $script = { Get-WmiObject Win32_PnPEntity | Select-Object Name, Status | Where-Object {$_.Name} }
                $devices = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== TODOS OS DISPOSITIVOS ===" -ForegroundColor Yellow
                $devices | Select-Object -First 20 | Format-Table -AutoSize
                Write-Host "(Mostrando primeiros 20 dispositivos)" -ForegroundColor Gray
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "5" {
                $script = { Start-Process devmgmt.msc }
                Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Gerenciador de Dispositivos aberto na máquina remota." -ForegroundColor Green
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "6" { return }
            default { 
                Write-Host "Opcao invalida!" -ForegroundColor Red
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
        }
    } while ($true)
}

# 4. CONFIGURAÇÕES DO SISTEMA
function Start-ConfiguracoesSistema {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    
    do {
        Clear-Host
        Write-Host "=== CONFIGURACOES DO SISTEMA - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        Write-Host "1. Abrir Gerenciador de Tarefas" -ForegroundColor White
        Write-Host "2. Abrir Painel de Controle" -ForegroundColor White
        Write-Host "3. Abrir Configuracoes do Windows" -ForegroundColor White
        Write-Host "4. Ver Informacoes do Sistema" -ForegroundColor White
        Write-Host "5. Voltar" -ForegroundColor Red
        Write-Host "`n"
        
        $choice = Read-Host "Selecione uma opcao"
        
        switch ($choice) {
            "1" {
                $script = { Start-Process taskmgr }
                Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Gerenciador de Tarefas aberto na máquina remota." -ForegroundColor Green
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "2" {
                $script = { Start-Process control }
                Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Painel de Controle aberto na máquina remota." -ForegroundColor Green
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "3" {
                $script = { Start-Process ms-settings: }
                Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Configuracoes do Windows abertas na máquina remota." -ForegroundColor Green
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "4" {
                $script = { Start-Process msinfo32 }
                Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Informacoes do Sistema abertas na máquina remota." -ForegroundColor Green
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "5" { return }
            default { 
                Write-Host "Opcao invalida!" -ForegroundColor Red
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
        }
    } while ($true)
}

# 5. REDES
function Start-GerenciarRedes {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    
    do {
        Clear-Host
        Write-Host "=== REDES - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        Write-Host "1. Ver Configuracoes de IP" -ForegroundColor White
        Write-Host "2. Testar Conectividade" -ForegroundColor White
        Write-Host "3. Ver Adaptadores de Rede" -ForegroundColor White
        Write-Host "4. Voltar" -ForegroundColor Red
        Write-Host "`n"
        
        $choice = Read-Host "Selecione uma opcao"
        
        switch ($choice) {
            "1" {
                $script = { ipconfig /all }
                $ipconfig = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== CONFIGURACOES DE IP ===" -ForegroundColor Yellow
                $ipconfig
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "2" {
                $target = Read-Host "Digite o IP ou hostname para testar"
                $script = { param($t) Test-Connection $t -Count 4 }
                $ping = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -ArgumentList $target -Credential $credential
                Write-Host "`n=== TESTE DE CONECTIVIDADE ===" -ForegroundColor Yellow
                $ping
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "3" {
                $script = { Get-WmiObject Win32_NetworkAdapter | Where-Object {$_.PhysicalAdapter} | Select-Object Name, AdapterType, NetConnectionStatus }
                $adapters = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== ADAPTADORES DE REDE ===" -ForegroundColor Yellow
                $adapters | Format-Table -AutoSize
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "4" { return }
            default { 
                Write-Host "Opcao invalida!" -ForegroundColor Red
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
        }
    } while ($true)
}

# MENU PRINCIPAL
function Show-MainMenu {
    do {
        Clear-Host
        Write-Host "`n`n"
        Write-Host "    SISTEMA DE PADRONIZACAO REMOTA - DIAGONAL" -ForegroundColor Cyan
        Write-Host "    ==========================================" -ForegroundColor DarkGray
        Write-Host "`n"
        Write-Host "    1. VERIFICAR INFORMACOES DA MAQUINA" -ForegroundColor White
        Write-Host "    2. DEPLOY DE APLICATIVOS" -ForegroundColor White
        Write-Host "    3. DISPOSITIVOS" -ForegroundColor White
        Write-Host "    4. CONFIGURACOES DO SISTEMA" -ForegroundColor White
        Write-Host "    5. REDES" -ForegroundColor White
        Write-Host "    6. SAIR" -ForegroundColor Red
        Write-Host "`n"
        Write-Host "    ==========================================" -ForegroundColor DarkGray
        Write-Host "`n"
        
        $mainOption = Read-Host "Selecione uma opcao [1-6]"
        
        switch ($mainOption) {
            "1" { Start-VerificarInformacoes }
            "2" { Start-DeployAplicativos }
            "3" { Start-GerenciarDispositivos }
            "4" { Start-ConfiguracoesSistema }
            "5" { Start-GerenciarRedes }
            "6" { 
                Write-Host "`nSaindo do sistema... Obrigado!" -ForegroundColor Green
                exit 
            }
            default { 
                Write-Host "`nOpcao invalida! Digite um numero de 1 a 6." -ForegroundColor Red
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
        }
    } while ($true)
}

# INICIAR SISTEMA
Write-Host "Iniciando Sistema de Padronizacao Diagonal..." -ForegroundColor Yellow
Start-Sleep -Seconds 2
Show-MainMenu
