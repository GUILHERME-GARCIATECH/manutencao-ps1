@echo off
setlocal EnableExtensions EnableDelayedExpansion
title Suporte TI Corporativo - Diagnostico e Reparo
color 0B
chcp 65001 >nul

:: ==========================================================
:: Auto-elevacao para administrador
:: ==========================================================
net session >nul 2>&1
if not "%ERRORLEVEL%"=="0" (
  echo Solicitando privilegios de administrador...
  powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process -FilePath '%~f0' -Verb RunAs"
  exit /b
)

:: ==========================================================
:: Caminhos padrao
:: ==========================================================
set "SUPORTE_ROOT=%ProgramData%\SuporteTI"
set "REPORT_ROOT=%SUPORTE_ROOT%\Relatorios"
set "LOG=%SUPORTE_ROOT%\suporte_ti.log"

if not exist "%SUPORTE_ROOT%" mkdir "%SUPORTE_ROOT%" >nul 2>&1
if not exist "%REPORT_ROOT%" mkdir "%REPORT_ROOT%" >nul 2>&1
if not exist "%LOG%" (
  > "%LOG%" echo [INFO] Log de Suporte TI
)

call :LOG "Ferramenta iniciada por %USERNAME% em %COMPUTERNAME%"

:: ==========================================================
:: Menu principal
:: ==========================================================
:MENU_PRINCIPAL
cls
call :HEADER
echo  1. Diagnostico completo
echo  2. Rede e DNS
echo  3. Windows Update
echo  4. Sistema e integridade
echo  5. Disco e armazenamento
echo  6. Impressoras
echo  7. Dominio, GPO e ambiente corporativo
echo  8. Seguranca e contas locais
echo  9. Ferramentas avancadas
echo  0. Sair
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-9): " 0 9 MAIN_OPTION
if errorlevel 1 goto MENU_PRINCIPAL

if "!MAIN_OPTION!"=="0" goto SAIR
if "!MAIN_OPTION!"=="1" call :OPC_DIAG_COMPLETO
if "!MAIN_OPTION!"=="2" goto MENU_REDE
if "!MAIN_OPTION!"=="3" goto MENU_UPDATE
if "!MAIN_OPTION!"=="4" goto MENU_SISTEMA
if "!MAIN_OPTION!"=="5" goto MENU_DISCO
if "!MAIN_OPTION!"=="6" goto MENU_IMPRESSORAS
if "!MAIN_OPTION!"=="7" goto MENU_CORP
if "!MAIN_OPTION!"=="8" goto MENU_SEGURANCA
if "!MAIN_OPTION!"=="9" goto MENU_AVANCADO
goto MENU_PRINCIPAL

:MENU_REDE
cls
call :HEADER
echo  Rede e DNS
echo ----------------------------------------------------------
echo  1. Teste rapido de internet e DNS
echo  2. Testar comunicacao com host, rota e porta
echo  3. Testar portas comuns em um host
echo  4. Exibir IPConfig detalhado
echo  5. Renovar IP e limpar cache ARP
echo  6. Flush + Re-register DNS
echo  7. Ver conexoes ativas (netstat -ano)
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-7): " 0 7 MENU_OPTION
if errorlevel 1 goto MENU_REDE

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_REDE_TESTE_RAPIDO
if "!MENU_OPTION!"=="2" call :OPC_REDE_HOST
if "!MENU_OPTION!"=="3" call :OPC_REDE_PORTAS_COMUNS
if "!MENU_OPTION!"=="4" call :OPC_IPCONFIG
if "!MENU_OPTION!"=="5" call :OPC_REDE_RENOVAR
if "!MENU_OPTION!"=="6" call :OPC_DNS_FLUSH_REGISTER
if "!MENU_OPTION!"=="7" call :OPC_NETSTAT
goto MENU_REDE

:MENU_UPDATE
cls
call :HEADER
echo  Windows Update
echo ----------------------------------------------------------
echo  1. Iniciar busca e abrir tela do Windows Update
echo  2. Diagnosticar servicos do Windows Update
echo  3. Resetar componentes do Windows Update
echo  4. Listar atualizacoes de apps via winget
echo  5. Atualizar apps via winget
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-5): " 0 5 MENU_OPTION
if errorlevel 1 goto MENU_UPDATE

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_WINDOWS_UPDATE_SCAN
if "!MENU_OPTION!"=="2" call :OPC_WINDOWS_UPDATE_STATUS
if "!MENU_OPTION!"=="3" call :OPC_WINDOWS_UPDATE_RESET
if "!MENU_OPTION!"=="4" call :OPC_WINGET_LIST
if "!MENU_OPTION!"=="5" call :OPC_WINGET_UPGRADE
goto MENU_UPDATE

:MENU_SISTEMA
cls
call :HEADER
echo  Sistema e integridade
echo ----------------------------------------------------------
echo  1. Diagnostico/Reparo guiado com DISM + SFC
echo  2. Reparar arquivos de sistema (SFC)
echo  3. Informacoes do sistema
echo  4. Verificar servicos criticos
echo  5. Criar ponto de restauracao
echo  6. Diagnostico de memoria
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-6): " 0 6 MENU_OPTION
if errorlevel 1 goto MENU_SISTEMA

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_DISM_SFC
if "!MENU_OPTION!"=="2" call :OPC_SFC
if "!MENU_OPTION!"=="3" call :OPC_SYSINFO
if "!MENU_OPTION!"=="4" call :OPC_SERVICOS_CRITICOS
if "!MENU_OPTION!"=="5" call :OPC_RESTORE_POINT
if "!MENU_OPTION!"=="6" call :OPC_MEMORIA
goto MENU_SISTEMA

:MENU_DISCO
cls
call :HEADER
echo  Disco e armazenamento
echo ----------------------------------------------------------
echo  1. Verificar/agendar CHKDSK
echo  2. Otimizar disco (/C /O)
echo  3. Teste de velocidade de disco (WinSAT)
echo  4. Exibir espaco e volumes
echo  5. Limpar arquivos temporarios do usuario
echo  6. Backup de drivers
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-6): " 0 6 MENU_OPTION
if errorlevel 1 goto MENU_DISCO

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_CHKDSK
if "!MENU_OPTION!"=="2" call :OPC_DEFRAG
if "!MENU_OPTION!"=="3" call :OPC_WINSAT
if "!MENU_OPTION!"=="4" call :OPC_DISK_SPACE
if "!MENU_OPTION!"=="5" call :OPC_TEMP_CLEAN
if "!MENU_OPTION!"=="6" call :OPC_DRIVERS_BACKUP
goto MENU_DISCO

:MENU_IMPRESSORAS
cls
call :HEADER
echo  Impressoras
echo ----------------------------------------------------------
echo  1. Listar impressoras e filas
echo  2. Limpar spooler/fila de impressao
echo  3. Reiniciar servico de impressao
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-3): " 0 3 MENU_OPTION
if errorlevel 1 goto MENU_IMPRESSORAS

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_PRINTERS_LIST
if "!MENU_OPTION!"=="2" call :OPC_SPOOLER_CLEAN
if "!MENU_OPTION!"=="3" call :OPC_SPOOLER_RESTART
goto MENU_IMPRESSORAS

:MENU_CORP
cls
call :HEADER
echo  Dominio, GPO e ambiente corporativo
echo ----------------------------------------------------------
echo  1. Forcar politicas de grupo (gpupdate /force)
echo  2. Exibir resultado de politicas (gpresult /r)
echo  3. Diagnostico basico de dominio
echo  4. Testar compartilhamento SMB
echo  5. Sincronizar hora
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-5): " 0 5 MENU_OPTION
if errorlevel 1 goto MENU_CORP

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_GPUPDATE
if "!MENU_OPTION!"=="2" call :OPC_GPRESULT
if "!MENU_OPTION!"=="3" call :OPC_DOMAIN_DIAG
if "!MENU_OPTION!"=="4" call :OPC_TEST_SMB
if "!MENU_OPTION!"=="5" call :OPC_TIME_SYNC
goto MENU_CORP

:MENU_SEGURANCA
cls
call :HEADER
echo  Seguranca e contas locais
echo ----------------------------------------------------------
echo  1. Firewall do Windows (mostrar/ativar/desativar)
echo  2. Status do Microsoft Defender
echo  3. Ativar conta Administrador local
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-3): " 0 3 MENU_OPTION
if errorlevel 1 goto MENU_SEGURANCA

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_FIREWALL
if "!MENU_OPTION!"=="2" call :OPC_DEFENDER_STATUS
if "!MENU_OPTION!"=="3" call :OPC_ADMIN_LOCAL
goto MENU_SEGURANCA

:MENU_AVANCADO
cls
call :HEADER
echo  Ferramentas avancadas
echo ----------------------------------------------------------
echo  1. Gerenciador de Tarefas
echo  2. Visualizador de Eventos
echo  3. Drivers ocultos no Gerenciador de Dispositivos
echo  4. Reset da pilha de rede (Winsock/IP)
echo  5. Visualizar log da ferramenta
echo  0. Voltar
echo ==========================================================
call :READ_OPTION "Escolha uma opcao (0-5): " 0 5 MENU_OPTION
if errorlevel 1 goto MENU_AVANCADO

if "!MENU_OPTION!"=="0" goto MENU_PRINCIPAL
if "!MENU_OPTION!"=="1" call :OPC_TASKMGR
if "!MENU_OPTION!"=="2" call :OPC_EVENTVWR
if "!MENU_OPTION!"=="3" call :OPC_HIDDEN_DEVICES
if "!MENU_OPTION!"=="4" call :OPC_REDE_RESET
if "!MENU_OPTION!"=="5" call :OPC_VIEW_LOG
goto MENU_AVANCADO

:: ==========================================================
:: Rotinas principais
:: ==========================================================
:OPC_DIAG_COMPLETO
call :BEGIN_ACTION "Diagnostico completo"
echo Gerando diagnostico completo em "%REPORT_ROOT%"...
call :RUN_PS_BLOCK "DIAGNOSTICO_COMPLETO"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_REDE_TESTE_RAPIDO
call :BEGIN_ACTION "Teste rapido de internet e DNS"
echo Testando conectividade externa...
ping 1.1.1.1 -n 4
ping 8.8.8.8 -n 4
echo.
echo Testando resolucao DNS...
nslookup www.microsoft.com
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_REDE_HOST
call :ASK_HOST "Digite o IP ou hostname da maquina: "
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Teste de comunicacao com !TARGET!"
set "RC=0"
echo Testando ping em !TARGET! ...
ping "!TARGET!" -n 4
set "RC=%ERRORLEVEL%"
echo.
choice /C SN /N /M "Deseja fazer tracert? [S/N]: "
if not errorlevel 2 (
  tracert "!TARGET!"
  set "RC=%ERRORLEVEL%"
)
echo.
choice /C SN /N /M "Deseja testar uma porta especifica? [S/N]: "
if not errorlevel 2 (
  call :ASK_PORT
  if not errorlevel 1 (
    powershell -NoProfile -ExecutionPolicy Bypass -Command "$target=$env:TARGET; $port=[int]$env:PORT; Test-NetConnection -ComputerName $target -Port $port"
    set "RC=%ERRORLEVEL%"
  )
)
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_REDE_PORTAS_COMUNS
call :ASK_HOST "IP ou hostname para teste de portas comuns: "
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Teste de portas comuns em !TARGET!"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$target=$env:TARGET; $ports=3389,445,80,443,53,22; $result=foreach($p in $ports){$t=Test-NetConnection -ComputerName $target -Port $p -WarningAction SilentlyContinue; [pscustomobject]@{Host=$target;Port=$p;Aberta=$t.TcpTestSucceeded;PingMs=if($t.PingReplyDetails){$t.PingReplyDetails.RoundtripTime}else{$null}}}; $result | Sort-Object Port | Format-Table -AutoSize"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_IPCONFIG
call :BEGIN_ACTION "IPConfig detalhado"
ipconfig /all | more
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_REDE_RENOVAR
call :CONFIRM_DANGER "Renovar IP e limpar ARP" "Pode derrubar conexoes remotas, VPNs e sessoes ativas."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Renovar IP e limpar ARP"
ipconfig /release
ipconfig /renew
arp -d *
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_DNS_FLUSH_REGISTER
call :BEGIN_ACTION "Flush e register DNS"
ipconfig /flushdns
ipconfig /registerdns
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_NETSTAT
call :BEGIN_ACTION "Netstat conexoes ativas"
netstat -ano | more
echo.
echo Dica: associe o PID ao processo no Gerenciador de Tarefas.
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_WINDOWS_UPDATE_SCAN
call :BEGIN_ACTION "Windows Update StartScan"
echo Iniciando busca por atualizacoes e abrindo configuracoes...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process 'usoclient.exe' -ArgumentList 'StartScan' -WindowStyle Hidden" 2>nul
start ms-settings:windowsupdate
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_WINDOWS_UPDATE_STATUS
call :BEGIN_ACTION "Diagnostico Windows Update"
echo Servicos relacionados:
sc query wuauserv
sc query bits
sc query cryptsvc
sc query msiserver
echo.
echo Ultimos eventos do Windows Update:
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-WindowsUpdateClient'; StartTime=(Get-Date).AddDays(-14)} -MaxEvents 20 -ErrorAction SilentlyContinue | Select-Object TimeCreated,Id,LevelDisplayName,Message | Format-List"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_WINDOWS_UPDATE_RESET
call :CONFIRM_DANGER "Resetar componentes do Windows Update" "Renomeia caches do Windows Update, reinicia servicos e pode exigir nova busca de atualizacoes."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Reset Windows Update"
echo Parando servicos do Windows Update...
net stop wuauserv >nul 2>&1
net stop bits >nul 2>&1
net stop cryptsvc >nul 2>&1
net stop msiserver >nul 2>&1

echo Renomeando pastas de cache...
call :MAKE_STAMP
set "SD=%SystemRoot%\SoftwareDistribution"
set "CR=%SystemRoot%\System32\Catroot2"
if exist "%SD%" ren "%SD%" "SoftwareDistribution.old_!SAFE_STAMP!" >nul 2>&1
if exist "%CR%" ren "%CR%" "Catroot2.old_!SAFE_STAMP!" >nul 2>&1

echo Limpando eventuais jobs do BITS...
del /f /q "%ALLUSERSPROFILE%\Application Data\Microsoft\Network\Downloader\qmgr*.dat" >nul 2>&1

echo Iniciando servicos novamente...
net start msiserver >nul 2>&1
net start cryptsvc >nul 2>&1
net start bits >nul 2>&1
net start wuauserv >nul 2>&1

echo Disparando nova varredura...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Start-Process 'usoclient.exe' -ArgumentList 'StartScan' -WindowStyle Hidden" 2>nul
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
echo Concluido. Tente verificar atualizacoes novamente.
pause
goto :EOF

:OPC_WINGET_LIST
call :COMMAND_EXISTS "winget"
if errorlevel 1 (
  echo winget nao encontrado neste Windows.
  pause
  goto :EOF
)
call :BEGIN_ACTION "Listar atualizacoes winget"
winget upgrade
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_WINGET_UPGRADE
call :COMMAND_EXISTS "winget"
if errorlevel 1 (
  echo winget nao encontrado neste Windows.
  pause
  goto :EOF
)
call :CONFIRM_DANGER "Atualizar todos os apps via winget" "Pode demorar, alterar versoes de aplicativos e exigir fechamento de programas."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "winget upgrade --all"
winget upgrade --all --include-unknown --accept-package-agreements --accept-source-agreements
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_DISM_SFC
call :CONFIRM_DANGER "DISM + SFC" "Pode demorar bastante. Em maquinas lentas, deixe a janela aberta ate terminar."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "DISM RestoreHealth e SFC"
echo Executando DISM /Online /Cleanup-Image /RestoreHealth...
DISM /Online /Cleanup-Image /RestoreHealth
echo.
echo Executando SFC /scannow...
sfc /scannow
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_SFC
call :BEGIN_ACTION "SFC scannow"
sfc /scannow
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_SYSINFO
call :BEGIN_ACTION "Informacoes do sistema"
systeminfo | more
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_SERVICOS_CRITICOS
call :BEGIN_ACTION "Verificar servicos criticos"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$names='wuauserv','bits','spooler','w32time','winmgmt','cryptsvc','msiserver'; Get-Service -Name $names -ErrorAction SilentlyContinue | Select-Object Name,DisplayName,Status,StartType | Sort-Object Name | Format-Table -AutoSize"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_RESTORE_POINT
call :BEGIN_ACTION "Criar ponto de restauracao"
echo Tentando criar ponto de restauracao...
powershell -NoProfile -ExecutionPolicy Bypass -Command "Checkpoint-Computer -Description 'Ponto de Restauracao Manual - Suporte TI' -RestorePointType 'MODIFY_SETTINGS'" 2>&1 | more
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_MEMORIA
call :CONFIRM_DANGER "Diagnostico de memoria" "Abrira o Diagnostico de Memoria do Windows e pode exigir reinicio."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Diagnostico de memoria"
mdsched
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
goto :EOF

:OPC_CHKDSK
call :CONFIRM_DANGER "CHKDSK C: /F" "Pode agendar verificacao no boot e exigir reinicio."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "CHKDSK C: /F"
chkdsk C: /F
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_DEFRAG
call :BEGIN_ACTION "Otimizar disco"
defrag /C /O /U /V
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_WINSAT
call :COMMAND_EXISTS "winsat"
if errorlevel 1 (
  echo WinSAT nao encontrado neste Windows.
  pause
  goto :EOF
)
call :BEGIN_ACTION "WinSAT disk"
winsat disk
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_DISK_SPACE
call :BEGIN_ACTION "Espaco em disco e volumes"
powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,DriveType,VolumeName,@{n='SizeGB';e={[math]::Round($_.Size/1GB,2)}},@{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,2)}},@{n='FreePct';e={if($_.Size){[math]::Round(($_.FreeSpace/$_.Size)*100,1)}}} | Format-Table -AutoSize; if(Get-Command Get-Volume -ErrorAction SilentlyContinue){Get-Volume | Select-Object DriveLetter,FileSystemLabel,FileSystem,HealthStatus,OperationalStatus,SizeRemaining,Size | Format-Table -AutoSize}"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_TEMP_CLEAN
call :CONFIRM_DANGER "Limpar arquivos temporarios do usuario" "Remove arquivos e pastas dentro de %TEMP%. Arquivos em uso serao ignorados."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Limpeza TEMP"
pushd "%TEMP%"
if errorlevel 1 (
  echo Nao foi possivel acessar "%TEMP%". Limpeza cancelada.
  set "RC=1"
  call :END_ACTION "%RC%"
  pause
  goto :EOF
)
del /f /s /q *.* >nul 2>&1
for /d %%D in (*) do rd /s /q "%%D" >nul 2>&1
popd
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
echo Concluido.
pause
goto :EOF

:OPC_DRIVERS_BACKUP
call :BEGIN_ACTION "Backup de drivers"
call :MAKE_STAMP
set "DEST=C:\BackupDrivers\!SAFE_STAMP!"
if not exist "C:\BackupDrivers" mkdir "C:\BackupDrivers" >nul 2>&1
mkdir "!DEST!" >nul 2>&1
pnputil /export-driver * "!DEST!"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
echo Drivers exportados para: "!DEST!"
pause
goto :EOF

:OPC_PRINTERS_LIST
call :BEGIN_ACTION "Listar impressoras e filas"
powershell -NoProfile -ExecutionPolicy Bypass -Command "if(Get-Command Get-Printer -ErrorAction SilentlyContinue){Get-Printer | Select-Object Name,DriverName,PortName,PrinterStatus,Shared,Published | Format-Table -AutoSize; Write-Host ''; Get-Printer | ForEach-Object { $p=$_.Name; try { Get-PrintJob -PrinterName $p -ErrorAction Stop | Select-Object @{n='Printer';e={$p}},ID,DocumentName,JobStatus,SubmittedTime } catch {} } | Format-Table -AutoSize } else { Write-Host 'Cmdlets de impressao nao disponiveis neste Windows.' }"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_SPOOLER_CLEAN
call :CONFIRM_DANGER "Limpar fila de impressao" "Cancela trabalhos locais pendentes e reinicia o Spooler."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Limpeza do Spooler"
net stop spooler >nul 2>&1
del /f /q "%SystemRoot%\System32\spool\PRINTERS\*.*" >nul 2>&1
net start spooler >nul 2>&1
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
echo Concluido.
pause
goto :EOF

:OPC_SPOOLER_RESTART
call :BEGIN_ACTION "Reiniciar Spooler"
net stop spooler
net start spooler
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_GPUPDATE
call :BEGIN_ACTION "gpupdate force"
gpupdate /force
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_GPRESULT
call :COMMAND_EXISTS "gpresult"
if errorlevel 1 (
  echo gpresult nao encontrado neste Windows.
  pause
  goto :EOF
)
call :BEGIN_ACTION "gpresult r"
gpresult /r | more
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_DOMAIN_DIAG
call :BEGIN_ACTION "Diagnostico basico de dominio"
echo Computador: %COMPUTERNAME%
echo Usuario: %USERDOMAIN%\%USERNAME%
echo Dominio DNS: %USERDNSDOMAIN%
echo LogonServer: %LOGONSERVER%
echo.
echo Testando controlador de dominio...
call :COMMAND_EXISTS "nltest"
if errorlevel 1 (
  echo nltest nao encontrado neste Windows.
) else (
  if defined USERDNSDOMAIN (
    nltest /dsgetdc:%USERDNSDOMAIN%
  ) else (
    echo USERDNSDOMAIN nao definido. A maquina pode estar fora de dominio.
  )
)
echo.
echo Testando canal seguro quando possivel...
powershell -NoProfile -ExecutionPolicy Bypass -Command "try { Test-ComputerSecureChannel -Verbose } catch { Write-Host ('Nao foi possivel testar canal seguro: ' + $_.Exception.Message) }"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_TEST_SMB
set "SMB_PATH="
set /p "SMB_PATH=Digite o caminho UNC (ex: \\servidor\compartilhamento): "
set "SMB_PATH=%SMB_PATH:"=%"
if not defined SMB_PATH (
  echo Caminho nao informado.
  timeout /t 1 >nul
  goto :EOF
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=$env:SMB_PATH; if($p -notmatch '^\\\\[^\\]+\\[^\\]+' -or $p -match '[;&|<>!]'){exit 1}"
if errorlevel 1 (
  echo Caminho UNC invalido ou inseguro.
  pause
  goto :EOF
)
call :BEGIN_ACTION "Teste SMB !SMB_PATH!"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$p=$env:SMB_PATH; $server=($p -replace '^\\\\','').Split('\')[0]; Write-Host ('Servidor: ' + $server); Test-NetConnection -ComputerName $server -Port 445; Write-Host ''; Write-Host ('Test-Path ' + $p + ': ' + (Test-Path -LiteralPath $p)); if(Test-Path -LiteralPath $p){Get-ChildItem -LiteralPath $p -ErrorAction SilentlyContinue | Select-Object -First 10 Name,Mode,LastWriteTime | Format-Table -AutoSize}"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_TIME_SYNC
call :BEGIN_ACTION "Sincronizar hora"
net start w32time >nul 2>&1
w32tm /resync
w32tm /query /status
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_FIREWALL
call :BEGIN_ACTION "Firewall Windows"
echo Estado atual do Firewall:
netsh advfirewall show allprofiles state
echo.
choice /C MAD /N /M "Escolha: [M]ostrar novamente  [A]tivar  [D]esativar : "
if errorlevel 3 (
  call :CONFIRM_DANGER "Desativar Firewall do Windows" "Desativa o firewall em todos os perfis de rede."
  if not errorlevel 1 netsh advfirewall set allprofiles state off
) else if errorlevel 2 (
  netsh advfirewall set allprofiles state on
) else (
  netsh advfirewall show allprofiles state
)
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_DEFENDER_STATUS
call :BEGIN_ACTION "Status Microsoft Defender"
powershell -NoProfile -ExecutionPolicy Bypass -Command "if(Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue){Get-MpComputerStatus | Select-Object AMServiceEnabled,AntivirusEnabled,RealTimeProtectionEnabled,AntivirusSignatureLastUpdated,FullScanEndTime,QuickScanEndTime | Format-List} else {Write-Host 'Cmdlet Get-MpComputerStatus nao disponivel neste Windows.'}"
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_ADMIN_LOCAL
call :CONFIRM_DANGER "Ativar conta Administrador local" "Ativa a conta local 'Administrador'. Use apenas quando houver procedimento interno aprovado."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Ativar Administrador local"
net user administrador /active:yes
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
pause
goto :EOF

:OPC_TASKMGR
call :LOG "Abrindo Gerenciador de Tarefas"
start "" taskmgr
goto :EOF

:OPC_EVENTVWR
call :LOG "Abrindo Visualizador de Eventos"
start "" eventvwr.msc
goto :EOF

:OPC_HIDDEN_DEVICES
call :LOG "Abrindo Gerenciador de Dispositivos com drivers ocultos"
set devmgr_show_nonpresent_devices=1
start "" devmgmt.msc
echo Dica: no menu Exibir, selecione Mostrar dispositivos ocultos.
pause
goto :EOF

:OPC_REDE_RESET
call :CONFIRM_DANGER "Reset da pilha de rede" "Redefine Winsock/IP e normalmente exige reinicio. Em acesso remoto, voce pode perder a conexao."
if errorlevel 1 goto :EOF
call :BEGIN_ACTION "Reset Winsock/IP"
netsh winsock reset
netsh int ip reset
set "RC=%ERRORLEVEL%"
call :END_ACTION "%RC%"
echo Concluido. Reinicie o computador.
pause
goto :EOF

:OPC_VIEW_LOG
if not exist "%LOG%" (
  echo Log nao encontrado: "%LOG%"
  pause
  goto :EOF
)
type "%LOG%" | more
pause
goto :EOF

:: ==========================================================
:: Helpers
:: ==========================================================
:HEADER
echo ==========================================================
echo           SUPORTE TI CORPORATIVO - DIAGNOSTICO
echo ==========================================================
echo Computador: %COMPUTERNAME%    Usuario: %USERDOMAIN%\%USERNAME%
echo Log: "%LOG%"
echo Relatorios: "%REPORT_ROOT%"
echo.
goto :EOF

:READ_OPTION
set "PROMPT_TEXT=%~1"
set "MIN_OPTION=%~2"
set "MAX_OPTION=%~3"
set "OUT_VAR=%~4"
set "USER_CHOICE="
set /p "USER_CHOICE=%PROMPT_TEXT%"
set "USER_CHOICE=%USER_CHOICE:"=%"
if not defined USER_CHOICE goto INVALID_OPTION
if not "!USER_CHOICE:~3!"=="" goto INVALID_OPTION
for /f "delims=0123456789" %%A in ("!USER_CHOICE!") do goto INVALID_OPTION
if !USER_CHOICE! LSS %MIN_OPTION% goto INVALID_OPTION
if !USER_CHOICE! GTR %MAX_OPTION% goto INVALID_OPTION
set "%OUT_VAR%=!USER_CHOICE!"
exit /b 0

:INVALID_OPTION
echo Opcao invalida.
timeout /t 1 >nul
exit /b 1

:ASK_HOST
set "TARGET="
set /p "TARGET=%~1"
set "TARGET=%TARGET:"=%"
if not defined TARGET (
  echo Host/IP nao informado.
  timeout /t 1 >nul
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -Command "$h=$env:TARGET; if([string]::IsNullOrWhiteSpace($h) -or $h.Length -gt 253 -or $h -match '[;&|<>!]'){exit 1}"
if errorlevel 1 (
  echo Host/IP invalido ou inseguro.
  pause
  exit /b 1
)
exit /b 0

:ASK_PORT
set "PORT="
set /p "PORT=Digite a porta (1-65535): "
set "PORT=%PORT:"=%"
if not defined PORT (
  echo Porta nao informada.
  timeout /t 1 >nul
  exit /b 1
)
if not "!PORT:~5!"=="" (
  echo Porta invalida.
  timeout /t 1 >nul
  exit /b 1
)
for /f "delims=0123456789" %%A in ("!PORT!") do (
  echo Porta invalida.
  timeout /t 1 >nul
  exit /b 1
)
if !PORT! LSS 1 (
  echo Porta invalida.
  timeout /t 1 >nul
  exit /b 1
)
if !PORT! GTR 65535 (
  echo Porta invalida.
  timeout /t 1 >nul
  exit /b 1
)
exit /b 0

:CONFIRM_DANGER
echo.
echo ACAO DE RISCO: %~1
echo Impacto: %~2
set "CONFIRM_TEXT="
set /p "CONFIRM_TEXT=Digite CONFIRMAR para continuar: "
if /I not "%CONFIRM_TEXT%"=="CONFIRMAR" (
  echo Acao cancelada.
  timeout /t 1 >nul
  exit /b 1
)
exit /b 0

:BEGIN_ACTION
set "CURRENT_ACTION=%~1"
for /f "usebackq delims=" %%T in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "[DateTimeOffset]::Now.ToUnixTimeSeconds()"`) do set "ACTION_START_EPOCH=%%T"
call :LOG "INICIO - %~1"
goto :EOF

:END_ACTION
set "ACTION_RC=%~1"
if not defined ACTION_RC set "ACTION_RC=0"
for /f "usebackq delims=" %%T in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "[DateTimeOffset]::Now.ToUnixTimeSeconds()"`) do set "ACTION_END_EPOCH=%%T"
set /a ACTION_DURATION=ACTION_END_EPOCH-ACTION_START_EPOCH >nul 2>&1
if not defined ACTION_DURATION set "ACTION_DURATION=0"
call :LOG "FIM - !CURRENT_ACTION! - Codigo=!ACTION_RC! - Duracao=!ACTION_DURATION!s"
goto :EOF

:LOG
set "LOG_MSG=%~1"
for /f "usebackq delims=" %%T in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Date -Format 'yyyy-MM-dd HH:mm:ss'"`) do set "LOG_STAMP=%%T"
>> "%LOG%" echo([!LOG_STAMP!] !LOG_MSG!
goto :EOF

:MAKE_STAMP
for /f "usebackq delims=" %%T in (`powershell -NoProfile -ExecutionPolicy Bypass -Command "Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'"`) do set "SAFE_STAMP=%%T"
goto :EOF

:COMMAND_EXISTS
where "%~1" >nul 2>&1
exit /b %ERRORLEVEL%

:RUN_PS_BLOCK
set "PS_BLOCK=%~1"
set "SUPPORT_BAT=%~f0"
set "PS_OUT=%TEMP%\suporte_%~1_%RANDOM%%RANDOM%.ps1"
powershell -NoProfile -ExecutionPolicy Bypass -Command "$src=$env:SUPPORT_BAT; $name=$env:PS_BLOCK; $out=$env:PS_OUT; $lines=Get-Content -LiteralPath $src; $startMarker='#<PSBLOCK:'+$name+'>'; $endMarker='#</PSBLOCK:'+$name+'>'; $start=[Array]::IndexOf($lines,$startMarker); $end=[Array]::IndexOf($lines,$endMarker); if($start -lt 0 -or $end -le $start){Write-Error ('Bloco PowerShell nao encontrado: '+$name); exit 77}; $lines[($start+1)..($end-1)] | Set-Content -LiteralPath $out -Encoding UTF8"
if errorlevel 1 (
  echo Nao foi possivel preparar o bloco PowerShell.
  exit /b 1
)
powershell -NoProfile -ExecutionPolicy Bypass -File "%PS_OUT%"
set "PS_BLOCK_RC=%ERRORLEVEL%"
del /f /q "%PS_OUT%" >nul 2>&1
exit /b %PS_BLOCK_RC%

:SAIR
call :LOG "Ferramenta encerrada pelo usuario"
echo Saindo...
timeout /t 1 >nul
exit /b

:: ==========================================================
:: Blocos PowerShell embutidos
:: ==========================================================
#<PSBLOCK:DIAGNOSTICO_COMPLETO>
$ErrorActionPreference = 'Continue'
$root = Join-Path $env:ProgramData 'SuporteTI'
$reportRoot = Join-Path $root 'Relatorios'
$stamp = Get-Date -Format 'yyyy-MM-dd_HH-mm-ss'
$dest = Join-Path $reportRoot $stamp
New-Item -ItemType Directory -Path $dest -Force | Out-Null

$summary = Join-Path $dest 'Resumo.txt'
Set-Content -Path $summary -Encoding UTF8 -Value @(
  'Relatorio de Diagnostico - Suporte TI'
  ('Gerado em: ' + (Get-Date -Format 'yyyy-MM-dd HH:mm:ss'))
  ('Computador: ' + $env:COMPUTERNAME)
  ('Usuario: ' + $env:USERDOMAIN + '\' + $env:USERNAME)
  ('Pasta: ' + $dest)
)

function Add-Section {
  param(
    [string]$Title,
    [scriptblock]$Script
  )
  Add-Content -Path $summary -Encoding UTF8 -Value "`r`n===== $Title ====="
  try {
    $text = (& $Script 2>&1 | Out-String -Width 300).TrimEnd()
    if ([string]::IsNullOrWhiteSpace($text)) { $text = 'Sem dados retornados.' }
    Add-Content -Path $summary -Encoding UTF8 -Value $text
  } catch {
    Add-Content -Path $summary -Encoding UTF8 -Value ('ERRO: ' + $_.Exception.Message)
  }
}

function Save-Output {
  param(
    [string]$FileName,
    [scriptblock]$Script
  )
  $path = Join-Path $dest $FileName
  try {
    $text = (& $Script 2>&1 | Out-String -Width 300).TrimEnd()
    if ([string]::IsNullOrWhiteSpace($text)) { $text = 'Sem dados retornados.' }
    Set-Content -Path $path -Encoding UTF8 -Value $text
  } catch {
    Set-Content -Path $path -Encoding UTF8 -Value ('ERRO: ' + $_.Exception.Message)
  }
}

Add-Section 'Sistema' {
  $os = Get-CimInstance Win32_OperatingSystem
  $cs = Get-CimInstance Win32_ComputerSystem
  [pscustomobject]@{
    ComputerName = $env:COMPUTERNAME
    User = "$env:USERDOMAIN\$env:USERNAME"
    Domain = $cs.Domain
    PartOfDomain = $cs.PartOfDomain
    Manufacturer = $cs.Manufacturer
    Model = $cs.Model
    OS = $os.Caption
    Version = $os.Version
    Build = $os.BuildNumber
    InstallDate = $os.InstallDate
    LastBoot = $os.LastBootUpTime
    UptimeDays = [math]::Round(((Get-Date) - $os.LastBootUpTime).TotalDays, 2)
  } | Format-List
}

Add-Section 'Rede - resumo' {
  if (Get-Command Get-NetIPConfiguration -ErrorAction SilentlyContinue) {
    Get-NetIPConfiguration | Format-List InterfaceAlias,IPv4Address,IPv6Address,IPv4DefaultGateway,DNSServer
  } else {
    ipconfig /all
  }
}

Add-Section 'Conectividade' {
  $targets = '1.1.1.1','8.8.8.8','www.microsoft.com'
  foreach ($target in $targets) {
    $ok = Test-Connection -ComputerName $target -Count 2 -Quiet -ErrorAction SilentlyContinue
    [pscustomobject]@{Target=$target;PingOk=$ok}
  }
  Resolve-DnsName www.microsoft.com -ErrorAction SilentlyContinue | Select-Object -First 4 Name,Type,IPAddress
}

Add-Section 'Discos' {
  Get-CimInstance Win32_LogicalDisk | Select-Object DeviceID,DriveType,VolumeName,
    @{n='SizeGB';e={[math]::Round($_.Size/1GB,2)}},
    @{n='FreeGB';e={[math]::Round($_.FreeSpace/1GB,2)}},
    @{n='FreePct';e={if($_.Size){[math]::Round(($_.FreeSpace/$_.Size)*100,1)}}} |
    Format-Table -AutoSize
}

Add-Section 'Servicos criticos' {
  $names = 'wuauserv','bits','spooler','w32time','winmgmt','cryptsvc','msiserver'
  Get-Service -Name $names -ErrorAction SilentlyContinue |
    Select-Object Name,DisplayName,Status,StartType |
    Sort-Object Name |
    Format-Table -AutoSize
}

Add-Section 'Windows Update - eventos recentes' {
  Get-WinEvent -FilterHashtable @{LogName='System'; ProviderName='Microsoft-Windows-WindowsUpdateClient'; StartTime=(Get-Date).AddDays(-14)} -MaxEvents 20 -ErrorAction SilentlyContinue |
    Select-Object TimeCreated,Id,LevelDisplayName,Message |
    Format-List
}

Add-Section 'Microsoft Defender' {
  if (Get-Command Get-MpComputerStatus -ErrorAction SilentlyContinue) {
    Get-MpComputerStatus |
      Select-Object AMServiceEnabled,AntivirusEnabled,RealTimeProtectionEnabled,AntivirusSignatureLastUpdated,FullScanEndTime,QuickScanEndTime |
      Format-List
  } else {
    'Get-MpComputerStatus nao disponivel.'
  }
}

Add-Section 'Dominio e logon' {
  [pscustomobject]@{
    UserDomain = $env:USERDOMAIN
    UserDnsDomain = $env:USERDNSDOMAIN
    LogonServer = $env:LOGONSERVER
  } | Format-List
  if (-not (Get-Command nltest.exe -ErrorAction SilentlyContinue)) {
    'nltest nao encontrado neste Windows.'
  } elseif ($env:USERDNSDOMAIN) {
    nltest /dsgetdc:$env:USERDNSDOMAIN
  } else {
    'USERDNSDOMAIN nao definido.'
  }
}

Add-Section 'Impressoras' {
  if (Get-Command Get-Printer -ErrorAction SilentlyContinue) {
    Get-Printer | Select-Object Name,DriverName,PortName,PrinterStatus,Shared,Published | Format-Table -AutoSize
  } else {
    'Cmdlets de impressao nao disponiveis.'
  }
}

Save-Output 'ipconfig-all.txt' { ipconfig /all }
Save-Output 'rotas.txt' { route print }
Save-Output 'netstat-ano.txt' { netstat -ano }
Save-Output 'gpresult-r.txt' { gpresult /r }
Save-Output 'eventos-sistema.txt' {
  Get-WinEvent -FilterHashtable @{LogName='System'; Level=2,3; StartTime=(Get-Date).AddDays(-3)} -MaxEvents 50 -ErrorAction SilentlyContinue |
    Select-Object TimeCreated,ProviderName,Id,LevelDisplayName,Message |
    Format-List
}
Save-Output 'eventos-aplicativo.txt' {
  Get-WinEvent -FilterHashtable @{LogName='Application'; Level=2,3; StartTime=(Get-Date).AddDays(-3)} -MaxEvents 50 -ErrorAction SilentlyContinue |
    Select-Object TimeCreated,ProviderName,Id,LevelDisplayName,Message |
    Format-List
}

Write-Host ''
Write-Host 'Diagnostico concluido.'
Write-Host ('Relatorio principal: ' + $summary)
Write-Host ('Pasta do relatorio: ' + $dest)
#</PSBLOCK:DIAGNOSTICO_COMPLETO>
