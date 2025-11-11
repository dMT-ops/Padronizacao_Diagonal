# Script para criar todo o sistema localmente
$scriptContent = @'
# menu_padronizacao.ps1
# Sistema de Padronização Remota - Diagonal

# Configurações
$Global:LogPath = "C:\Logs\PadronizacaoDiagonal.log"
$Global:MaquinasFile = "maquinas.txt"

# Criar diretório de logs se não existir
$logDir = Split-Path $LogPath -Parent
if (!(Test-Path $logDir)) {
    New-Item -ItemType Directory -Path $logDir -Force
}

# Função de logging
function Write-Log {
    param($Message, $Level = "INFO")
    $timestamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    $logMessage = "[$timestamp] [$Level] $Message"
    Write-Host $logMessage -ForegroundColor $(if($Level -eq "ERROR"){"Red"}elseif($Level -eq "WARNING"){"Yellow"}else{"White"})
    Add-Content -Path $LogPath -Value $logMessage
}

# Catálogo de aplicativos COM LINKS DO DROPBOX
$Global:AppCatalog = @{
    "2xClient" = @{
        Name = "2X Client"
        SetupFile = "2xclient-x64.msi"
        DesktopName = "Instalar 2X Client.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/e0yayjuv8anrhkcduh4eb/2xclient-x64.msi?rlkey=oh8p4z0q51bwsm4q0brvufqj3&st=f8b4niaz&raw=1"
        InstallArgs = "/quiet /norestart"
        IsMSI = $true
    }
    "Java" = @{
        Name = "Java Runtime 8"
        SetupFile = "4-jre-8u231-windows-x64.exe"
        DesktopName = "Instalar Java.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/s380dkxmblogegvapaq7a/4-jre-8u231-windows-x64.exe?rlkey=g6t99dtkh0vd6kz1frzpppsic&st=tw2yl4al&raw=1"
        InstallArgs = "/s"
        IsMSI = $false
    }
    "Chrome" = @{
        Name = "Google Chrome"
        SetupFile = "5-ChromeSetup.exe"
        DesktopName = "Instalar Chrome.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/1ic9uzlqx0b31o8v8x0u9/5-ChromeSetup.exe?rlkey=mqyfv5kufwlm8bj50l7qxd4nt&st=14hp98p8&raw=1"
        InstallArgs = "--silent --install"
        IsMSI = $false
    }
    "7Zip" = @{
        Name = "7-Zip"
        SetupFile = "7z2401-x64.exe"
        DesktopName = "Instalar 7-Zip.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/bkcdam1nl6qdq9wq8ig2d/7z2401-x64.exe?rlkey=njlfxjg4uerqkrl0h1pcu63w4&st=e6hb0j7b&raw=1"
        InstallArgs = "/S"
        IsMSI = $false
    }
    "AnyDesk" = @{
        Name = "AnyDesk"
        SetupFile = "AnyDesk_Diagonal.exe"
        DesktopName = "Instalar AnyDesk.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/zsfr0hc885dl5n3csi15f/AnyDesk_Diagonal.exe?rlkey=tqer40sv7yk3z06hgzrw6mm88&st=1tgzxpk4&raw=1"
        InstallArgs = "--install --silent"
        IsMSI = $false
    }
    "EPSKit" = @{
        Name = "EPS Kit"
        SetupFile = "epskit_x64.exe"
        DesktopName = "Instalar EPS Kit.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/8c9wnhb6vw3w35fx59ut4/epskit_x64.exe?rlkey=2o60nack9ulp6w7wx7egk5v97&st=sli34265&raw=1"
        InstallArgs = "/S"
        IsMSI = $false
    }
    "FortiClient" = @{
        Name = "FortiClient VPN"
        SetupFile = "FortiClientVPN.exe"
        DesktopName = "Instalar FortiClient.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/ntr5321fzoaxvt626sade/FortiClientVPN.exe?rlkey=qqqxhmcsqnsdaidnqpxrtddgm&st=d2wwjse3&raw=1"
        InstallArgs = "/quiet"
        IsMSI = $false
    }
    "FoxitPDF" = @{
        Name = "Foxit PDF Reader"
        SetupFile = "FoxitPDFReader20241_L10N_Setup_Prom.exe"
        DesktopName = "Instalar Foxit PDF.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/40hmpbmvxfk5wya95r31g/FoxitPDFReader20241_L10N_Setup_Prom.exe?rlkey=qi9188j0s33x4q3cla2asmkb3&st=k3s0k1uw&raw=1"
        InstallArgs = "/quiet"
        IsMSI = $false
    }
    "NDDPrint" = @{
        Name = "NDD Print Agent"
        SetupFile = "nddPrintAgentSetup-x64_5.19.6.exe"
        DesktopName = "Instalar NDD Print.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/12enj5qu61fnz09ri4fi7/nddPrintAgentSetup-x64_5.19.6.exe?rlkey=2yswe4295cuyoklpyhdx1t0jw&st=qcvlkfud&raw=1"
        InstallArgs = "/S"
        IsMSI = $false
    }
    "Office" = @{
        Name = "Microsoft Office"
        SetupFile = "OfficeSetup.exe"
        DesktopName = "Instalar Office.exe"
        DropboxUrl = "https://www.dropbox.com/scl/fi/c8h5p2w8esubv2oagjxpd/OfficeSetup.exe?rlkey=zhennnelxp1wy9ij1ijiwh57u&st=bl2td3yo&raw=1"
        InstallArgs = "/configure"
        IsMSI = $false
    }
}

# Função para carregar máquinas do arquivo
function Get-MaquinasRemotas {
    if (Test-Path $MaquinasFile) {
        $maquinas = Get-Content $MaquinasFile | Where-Object { $_ -and $_.Trim() -ne "" }
        Write-Log "Carregadas $($maquinas.Count) máquinas do arquivo $MaquinasFile"
        return $maquinas
    } else {
        Write-Log "Arquivo $MaquinasFile não encontrado!" "ERROR"
        Write-Host "Crie um arquivo 'maquinas.txt' com os IPs das máquinas (um por linha)" -ForegroundColor Yellow
        return @()
    }
}

# Função para selecionar máquina remota
function Select-MaquinaRemota {
    $maquinas = Get-MaquinasRemotas
    if ($maquinas.Count -eq 0) {
        Write-Log "Nenhuma máquina encontrada no arquivo $MaquinasFile" "ERROR"
        return $null
    }
    
    Write-Host "`nMáquinas disponíveis:" -ForegroundColor Yellow
    for ($i = 0; $i -lt $maquinas.Count; $i++) {
        Write-Host "$($i+1). $($maquinas[$i])" -ForegroundColor White
    }
    
    $selected = Read-Host "`nSelecione a máquina (número)"
    if ($selected -match "^\d+$" -and [int]$selected -le $maquinas.Count -and [int]$selected -gt 0) {
        $maquinaSelecionada = $maquinas[[int]$selected-1]
        Write-Log "Máquina selecionada: $maquinaSelecionada"
        return $maquinaSelecionada
    } else {
        Write-Log "Seleção inválida: $selected" "ERROR"
        return $null
    }
}

# Função para executar comando remoto
function Invoke-RemoteCommand {
    param($ComputerName, $ScriptBlock, $Credential, $ArgumentList = @())
    
    try {
        Write-Log "Conectando à máquina: $ComputerName"
        $session = New-PSSession -ComputerName $ComputerName -Credential $Credential -ErrorAction Stop
        $result = Invoke-Command -Session $session -ScriptBlock $ScriptBlock -ArgumentList $ArgumentList -ErrorAction Stop
        Remove-PSSession $session
        Write-Log "Comando executado com sucesso em: $ComputerName"
        return $result
    } catch {
        Write-Log "Erro ao conectar em $ComputerName : $($_.Exception.Message)" "ERROR"
        return $null
    }
}

# 1. VERIFICAR INFORMAÇÕES DA MÁQUINA
function Start-VerificarInformacoes {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    if (!$credential) {
        Write-Log "Credenciais não fornecidas" "ERROR"
        return
    }
    
    Write-Log "Coletando informações de $maquina..."
    
    $infoScript = {
        try {
            # Informações do sistema
            $system = Get-CimInstance Win32_ComputerSystem
            $os = Get-CimInstance Win32_OperatingSystem
            $processor = Get-CimInstance Win32_Processor | Select-Object -First 1
            $memory = [math]::Round($system.TotalPhysicalMemory / 1GB, 2)
            
            # Aplicativos instalados (apenas alguns relevantes)
            $apps = Get-Package | Select-Object Name, Version | Sort-Object Name
            
            Write-Host "=== INFORMACOES DO SISTEMA ===" -ForegroundColor Green
            Write-Host "Computador: $($system.Name)"
            Write-Host "Sistema: $($os.Caption)"
            Write-Host "Processador: $($processor.Name)"
            Write-Host "Memoria: $memory GB"
            Write-Host "Usuario Logado: $env:USERNAME"
            Write-Host "Dominio: $env:USERDOMAIN"
            
            Write-Host "`n=== APLICATIVOS INSTALADOS (PRINCIPAIS) ===" -ForegroundColor Green
            $apps | Select-Object -First 20 | Format-Table -AutoSize
            if ($apps.Count -gt 20) {
                Write-Host "... e mais $($apps.Count - 20) aplicativos" -ForegroundColor Gray
            }
        } catch {
            Write-Host "Erro ao coletar informações: $($_.Exception.Message)" -ForegroundColor Red
        }
    }
    
    $result = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $infoScript -Credential $credential
    Write-Host "`nPressione Enter para continuar..." -ForegroundColor Gray
    $null = Read-Host
}

# Função para instalar aplicativo remoto
function Install-RemoteApp {
    param($Maquina, $AppKey, $Credential)
    
    $app = $AppCatalog[$AppKey]
    Write-Log "Iniciando instalação do $($app.Name) em $Maquina"
    
    $installScript = {
        param($AppName, $DropboxUrl, $SetupFile, $IsMSI, $InstallArgs)
        
        $tempPath = "C:\Temp\Instaladores"
        if (!(Test-Path $tempPath)) { 
            New-Item -ItemType Directory -Path $tempPath -Force | Out-Null
        }
        
        $localFile = "$tempPath\$SetupFile"
        
        # Download do arquivo
        try {
            Write-Host "Baixando $AppName..." -ForegroundColor Gray
            $progressPreference = 'silentlyContinue'
            Invoke-WebRequest -Uri $DropboxUrl -OutFile $localFile -UseBasicParsing
            $progressPreference = 'Continue'
            
            if (Test-Path $localFile) {
                Write-Host "Download concluído: $localFile" -ForegroundColor Green
            } else {
                Write-Host "Falha no download" -ForegroundColor Red
                return $false
            }
        } catch {
            Write-Host "Erro no download: $($_.Exception.Message)" -ForegroundColor Red
            return $false
        }
        
        # Instalação
        try {
            Write-Host "Instalando $AppName..." -ForegroundColor Gray
            if ($IsMSI) {
                $process = Start-Process "msiexec.exe" -ArgumentList "/i `"$localFile`" $InstallArgs" -Wait -PassThru -NoNewWindow
            } else {
                $process = Start-Process $localFile -ArgumentList $InstallArgs -Wait -PassThru -NoNewWindow
            }
            
            if ($process.ExitCode -eq 0 -or $process.ExitCode -eq 3010) {
                Write-Host "$AppName instalado com sucesso! (Exit Code: $($process.ExitCode))" -ForegroundColor Green
                return $true
            } else {
                Write-Host "$AppName instalação com alerta (Exit Code: $($process.ExitCode))" -ForegroundColor Yellow
                return $true
            }
        } catch {
            Write-Host "Erro na instalação: $($_.Exception.Message)" -ForegroundColor Red
            return $false
        }
    }
    
    $success = Invoke-RemoteCommand -ComputerName $Maquina -ScriptBlock $installScript -Credential $Credential -ArgumentList $app.Name, $app.DropboxUrl, $app.SetupFile, $app.IsMSI, $app.InstallArgs
    
    if ($success) {
        Write-Log "Instalação do $($app.Name) concluída em $Maquina"
    } else {
        Write-Log "Falha na instalação do $($app.Name) em $Maquina" "ERROR"
    }
    
    Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
    $null = Read-Host
}

# 2. DEPLOY DE APLICATIVOS
function Start-DeployAplicativos {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    if (!$credential) {
        Write-Log "Credenciais não fornecidas" "ERROR"
        return
    }
    
    do {
        Clear-Host
        Write-Host "=== DEPLOY DE APLICATIVOS - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        
        $i = 1
        $appKeys = @($AppCatalog.Keys)
        foreach ($appKey in $appKeys) {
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
            foreach ($appKey in $appKeys) {
                Install-RemoteApp -Maquina $maquina -AppKey $appKey -Credential $credential
            }
            Write-Host "`nProcesso de instalação em lote concluído!" -ForegroundColor Green
            Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
            $null = Read-Host
        } elseif ($choice -eq ($i+1)) {
            return
        } elseif ($choice -match "^\d+$" -and [int]$choice -le $appKeys.Count -and [int]$choice -gt 0) {
            $appKey = $appKeys[[int]$choice-1]
            Install-RemoteApp -Maquina $maquina -AppKey $appKey -Credential $credential
        } else {
            Write-Host "Opção inválida!" -ForegroundColor Red
            Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
            $null = Read-Host
        }
    } while ($true)
}

# 3. DISPOSITIVOS
function Start-GerenciarDispositivos {
    $maquina = Select-MaquinaRemota
    if (!$maquina) { return }
    
    $credential = Get-Credential -Message "Credenciais para $maquina"
    if (!$credential) {
        Write-Log "Credenciais não fornecidas" "ERROR"
        return
    }
    
    do {
        Clear-Host
        Write-Host "=== DISPOSITIVOS - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        Write-Host "1. Ver Impressoras" -ForegroundColor White
        Write-Host "2. Ver Dispositivos de Audio" -ForegroundColor White
        Write-Host "3. Ver Dispositivos de Video" -ForegroundColor White
        Write-Host "4. Ver Todos os Dispositivos" -ForegroundColor White
        Write-Host "5. Voltar" -ForegroundColor Red
        Write-Host "`n"
        
        $choice = Read-Host "Selecione uma opção"
        
        switch ($choice) {
            "1" {
                $script = { Get-CimInstance Win32_Printer | Select-Object Name, DriverName, PortName, Shared }
                $printers = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== IMPRESSORAS ===" -ForegroundColor Yellow
                if ($printers) {
                    $printers | Format-Table -AutoSize
                } else {
                    Write-Host "Nenhuma impressora encontrada ou erro ao acessar." -ForegroundColor Red
                }
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "2" {
                $script = { Get-CimInstance Win32_SoundDevice | Select-Object Name, Status, Manufacturer }
                $audio = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== DISPOSITIVOS DE AUDIO ===" -ForegroundColor Yellow
                if ($audio) {
                    $audio | Format-Table -AutoSize
                } else {
                    Write-Host "Nenhum dispositivo de áudio encontrado." -ForegroundColor Gray
                }
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "3" {
                $script = { Get-CimInstance Win32_VideoController | Select-Object Name, VideoProcessorDriverVersion, @{Name="MemoryMB";Expression={$_.AdapterRAM/1MB}} }
                $video = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== DISPOSITIVOS DE VIDEO ===" -ForegroundColor Yellow
                if ($video) {
                    $video | Format-Table -AutoSize
                } else {
                    Write-Host "Nenhum dispositivo de vídeo encontrado." -ForegroundColor Gray
                }
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "4" {
                $script = { Get-CimInstance Win32_PnPEntity | Select-Object Name, Status | Where-Object {$_.Name} | Sort-Object Name }
                $devices = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== TODOS OS DISPOSITIVOS ===" -ForegroundColor Yellow
                if ($devices) {
                    $devices | Select-Object -First 20 | Format-Table -AutoSize
                    Write-Host "(Mostrando primeiros 20 dispositivos de $($devices.Count))" -ForegroundColor Gray
                } else {
                    Write-Host "Nenhum dispositivo encontrado." -ForegroundColor Gray
                }
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "5" { return }
            default { 
                Write-Host "Opção inválida!" -ForegroundColor Red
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
    if (!$credential) {
        Write-Log "Credenciais não fornecidas" "ERROR"
        return
    }
    
    do {
        Clear-Host
        Write-Host "=== CONFIGURAÇÕES DO SISTEMA - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        Write-Host "1. Ver Informações do Sistema" -ForegroundColor White
        Write-Host "2. Ver Serviços em Execução" -ForegroundColor White
        Write-Host "3. Ver Processos" -ForegroundColor White
        Write-Host "4. Voltar" -ForegroundColor Red
        Write-Host "`n"
        
        $choice = Read-Host "Selecione uma opção"
        
        switch ($choice) {
            "1" {
                $script = {
                    $computerSystem = Get-CimInstance Win32_ComputerSystem
                    $os = Get-CimInstance Win32_OperatingSystem
                    $processor = Get-CimInstance Win32_Processor | Select-Object -First 1
                    
                    Write-Host "=== INFORMACOES DO SISTEMA ===" -ForegroundColor Green
                    Write-Host "Nome do Computador: $($computerSystem.Name)"
                    Write-Host "Sistema Operacional: $($os.Caption)"
                    Write-Host "Versão: $($os.Version)"
                    Write-Host "Processador: $($processor.Name)"
                    Write-Host "Memória Total: $([math]::Round($computerSystem.TotalPhysicalMemory/1GB, 2)) GB"
                    Write-Host "Usuário Logado: $env:USERNAME"
                    Write-Host "Domínio: $env:USERDOMAIN"
                    Write-Host "Diretório do Sistema: $env:SystemRoot"
                }
                Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "2" {
                $script = { Get-Service | Where-Object {$_.Status -eq "Running"} | Select-Object Name, DisplayName, Status | Sort-Object Name }
                $services = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== SERVIÇOS EM EXECUÇÃO ===" -ForegroundColor Yellow
                if ($services) {
                    $services | Format-Table -AutoSize
                }
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "3" {
                $script = { Get-Process | Select-Object Name, CPU, WorkingSet, Id | Sort-Object CPU -Descending | Select-Object -First 15 }
                $processes = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== PROCESSOS (TOP 15 POR CPU) ===" -ForegroundColor Yellow
                if ($processes) {
                    $processes | Format-Table -AutoSize
                }
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "4" { return }
            default { 
                Write-Host "Opção inválida!" -ForegroundColor Red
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
    if (!$credential) {
        Write-Log "Credenciais não fornecidas" "ERROR"
        return
    }
    
    do {
        Clear-Host
        Write-Host "=== REDES - $maquina ===" -ForegroundColor Green
        Write-Host "`n"
        Write-Host "1. Ver Configurações de IP" -ForegroundColor White
        Write-Host "2. Testar Conectividade com Google" -ForegroundColor White
        Write-Host "3. Ver Adaptadores de Rede" -ForegroundColor White
        Write-Host "4. Voltar" -ForegroundColor Red
        Write-Host "`n"
        
        $choice = Read-Host "Selecione uma opção"
        
        switch ($choice) {
            "1" {
                $script = { 
                    Write-Host "=== CONFIGURAÇÕES DE IP ===" -ForegroundColor Yellow
                    ipconfig /all 
                }
                $result = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "2" {
                Write-Host "Testando conectividade com Google..." -ForegroundColor Yellow
                $script = { 
                    $result = Test-Connection "8.8.8.8" -Count 3 -Quiet
                    if ($result) {
                        Write-Host "Conectividade: OK" -ForegroundColor Green
                    } else {
                        Write-Host "Conectividade: FALHA" -ForegroundColor Red
                    }
                    Test-Connection "8.8.8.8" -Count 3
                }
                $result = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "3" {
                $script = { 
                    Get-NetAdapter | Where-Object {$_.Status -eq "Up"} | Select-Object Name, InterfaceDescription, LinkSpeed, Status 
                }
                $adapters = Invoke-RemoteCommand -ComputerName $maquina -ScriptBlock $script -Credential $credential
                Write-Host "`n=== ADAPTADORES DE REDE ATIVOS ===" -ForegroundColor Yellow
                if ($adapters) {
                    $adapters | Format-Table -AutoSize
                } else {
                    Write-Host "Nenhum adaptador de rede ativo encontrado." -ForegroundColor Red
                }
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
            "4" { return }
            default { 
                Write-Host "Opção inválida!" -ForegroundColor Red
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
        Write-Host "    SISTEMA DE PADRONIZAÇÃO REMOTA - DIAGONAL" -ForegroundColor Cyan
        Write-Host "    ==========================================" -ForegroundColor DarkGray
        Write-Host "`n"
        Write-Host "    1. VERIFICAR INFORMAÇÕES DA MÁQUINA" -ForegroundColor White
        Write-Host "    2. DEPLOY DE APLICATIVOS" -ForegroundColor White
        Write-Host "    3. DISPOSITIVOS" -ForegroundColor White
        Write-Host "    4. CONFIGURAÇÕES DO SISTEMA" -ForegroundColor White
        Write-Host "    5. REDES" -ForegroundColor White
        Write-Host "    6. SAIR" -ForegroundColor Red
        Write-Host "`n"
        Write-Host "    ==========================================" -ForegroundColor DarkGray
        Write-Host "`n"
        
        $mainOption = Read-Host "Selecione uma opção [1-6]"
        
        switch ($mainOption) {
            "1" { Start-VerificarInformacoes }
            "2" { Start-DeployAplicativos }
            "3" { Start-GerenciarDispositivos }
            "4" { Start-ConfiguracoesSistema }
            "5" { Start-GerenciarRedes }
            "6" { 
                Write-Host "`nSaindo do sistema... Obrigado!" -ForegroundColor Green
                Write-Log "Sistema finalizado pelo usuário"
                exit 
            }
            default { 
                Write-Host "`nOpção inválida! Digite um número de 1 a 6." -ForegroundColor Red
                Write-Host "Pressione Enter para continuar..." -ForegroundColor Gray
                $null = Read-Host
            }
        }
    } while ($true)
}

# INICIAR SISTEMA
Write-Host "Iniciando Sistema de Padronização Diagonal..." -ForegroundColor Yellow
Write-Log "Sistema iniciado"
Start-Sleep -Seconds 2

# Verificar se é administrador
$isAdmin = ([Security.Principal.WindowsPrincipal] [Security.Principal.WindowsIdentity]::GetCurrent()).IsInRole([Security.Principal.WindowsBuiltInRole] "Administrator")
if (-not $isAdmin) {
    Write-Host "AVISO: Execute como Administrador para melhor funcionalidade!" -ForegroundColor Yellow
}

Show-MainMenu
'@

# Criar o arquivo principal
$scriptContent | Out-File -FilePath "menu_padronizacao.ps1" -Encoding UTF8

# Criar arquivo de máquinas exemplo
"# Adicione os IPs das máquinas abaixo (um por linha)`n# Exemplo:`n# 192.168.1.100`n# 192.168.1.101" | Out-File -FilePath "maquinas.txt" -Encoding UTF8

# Criar script de inicialização
$starterContent = @'
# ExecutarSistema.ps1
Write-Host "=== SISTEMA DE PADRONIZAÇÃO DIAGONAL ===" -ForegroundColor Cyan
Write-Host "Inicializando..." -ForegroundColor Yellow

if (-not (Test-Path "menu_padronizacao.ps1")) {
    Write-Host "ERRO: Arquivo principal não encontrado!" -ForegroundColor Red
    pause
    exit 1
}

# Verificar política de execução
try {
    Get-ExecutionPolicy -Scope CurrentUser
} catch {
    Write-Host "Habilitando execução de scripts..." -ForegroundColor Yellow
    Set-ExecutionPolicy RemoteSigned -Scope Process -Force
}

Write-Host "Iniciando sistema principal..." -ForegroundColor Green
.\menu_padronizacao.ps1
'@

$starterContent | Out-File -FilePath "ExecutarSistema.ps1" -Encoding UTF8

Write-Host "Sistema criado com sucesso!" -ForegroundColor Green
Write-Host "Arquivos criados:" -ForegroundColor Yellow
Write-Host "- menu_padronizacao.ps1 (Script principal)" -ForegroundColor White
Write-Host "- maquinas.txt (Lista de máquinas - edite com os IPs)" -ForegroundColor White
Write-Host "- ExecutarSistema.ps1 (Inicializador)" -ForegroundColor White
Write-Host "`nExecute o sistema com: .\ExecutarSistema.ps1" -ForegroundColor Cyan
