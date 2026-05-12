# provisioning.ps1
# Script de aprovisionamiento de identidades adaptado para leer variables desde .env
# Desarrollado para el desafío de Identity Cybersecurity Analyst

Clear-Host
Write-Host "==========================================================================" -ForegroundColor Cyan
Write-Host "    EJECUTANDO AUTOMATIZACIÓN DE ALTA DESDE VARIABLES DE ENTORNO (.env)   " -ForegroundColor Cyan
Write-Host "==========================================================================" -ForegroundColor Cyan

# 1. Cargar el archivo .env de forma segura en la memoria del Proceso
$EnvPath = Join-Path $PSScriptRoot ".env"
if (-not (Test-Path $EnvPath)) {
    Write-Error "CRÍTICO: No se encontró el archivo de variables de entorno .env en: $EnvPath"
    Exit
}

Write-Host "[*] Cargando variables criptográficas desde el archivo .env corporativo..." -ForegroundColor Yellow
Get-Content $EnvPath | Where-Object { $_ -and $_ -notmatch '^#' } | ForEach-Object {
    $Partes = $_ -split '=', 2
    if ($Partes.Count -eq 2) {
        $Key = $Partes[0].Trim()
        $Value = $Partes[1].Trim()
        [System.Environment]::SetEnvironmentVariable($Key, $Value, 'Process')
    }
}

# 2. Cargar módulos oficiales del SDK de Microsoft Graph
Import-Module Microsoft.Graph.Authentication
Import-Module Microsoft.Graph.Users

# 3. Autenticación desatendida mediante Client Credentials Flow (App-Only)
try {
    Write-Host "[*] Protegiendo Client Secret en un objeto SecureString..." -ForegroundColor Yellow
    $SecureSecret = ConvertTo-SecureString $env:CLIENT_SECRET -AsPlainText -Force
    $Credential   = New-Object System.Management.Automation.PSCredential($env:CLIENT_ID, $SecureSecret)
    
    Write-Host "[*] Conectando de forma desatendida con Microsoft Graph API..." -ForegroundColor Yellow
    Connect-MgGraph -TenantId $env:TENANT_ID -Credential $Credential -NoWelcome
    Write-Host "[+] Autenticación Exitosa en Tenant: $env:TENANT_ID" -ForegroundColor Green
}
catch {
    Write-Host "[-] ERROR CRÍTICO DE AUTENTICACIÓN: $_" -ForegroundColor Red
    Exit
}

# 4. Dataset Oficial de Colaboradores a Aprovisionar
$Colaboradores = @(
    @{ GivenName = "Carlos";    Surname = "Ruiz";      JobTitle = "Security Analyst";     Department = "Cybersecurity";    MailNickname = "cruiz" },
    @{ GivenName = "Ana";       Surname = "Belen";     JobTitle = "Backend Developer";    Department = "Engineering";      MailNickname = "abelen" },
    @{ GivenName = "Luis";      Surname = "Mora";      JobTitle = "Talent Acquisition";   Department = "Human Resources";  MailNickname = "lmora" },
    @{ GivenName = "Elena";     Surname = "Sanchis";   JobTitle = "Financial Controller"; Department = "Finance";          MailNickname = "esanchis" },
    @{ GivenName = "Jorge";     Surname = "Exposito";  JobTitle = "DevOps Junior";        Department = "IT Operations";    MailNickname = "jexposito" }
) # <--- Aquí faltaba cerrar este paréntesis

Write-Host "`n[*] Iniciando validación y creación de $($Colaboradores.Count) identidades..." -ForegroundColor Cyan
Write-Host "--------------------------------------------------------------------------"

# 5. Iteración y aprovisionamiento controlado
foreach ($User in $Colaboradores) {
    $UPN = "$($User.MailNickname)@$($env:DOMAIN_NAME)"
    $DisplayName = "$($User.GivenName) $($User.Surname)"
    
    Write-Host "`n[*] Evaluando cuenta: $DisplayName ($UPN)" -ForegroundColor White
    
    try {
        $ExistingUser = Get-MgUser -Filter "userPrincipalName eq '$UPN'" -ErrorAction SilentlyContinue
        if ($ExistingUser) {
            Write-Host "[-] OMITIDO: El UPN corporativo [$UPN] ya se encuentra registrado en Entra ID." -ForegroundColor Yellow
            continue
        }
    }
    catch {
        Write-Host "[-] Advertencia en control de existencia: $_" -ForegroundColor Yellow
    }
    
    $RandomGuid = [guid]::NewGuid().ToString().Split('-')[0]
    $TemporaryPassword = "Nx!$($RandomGuid.ToUpper())"

    $PasswordProfile = @{
        Password = $TemporaryPassword
        ForceChangePasswordNextSignIn = $true
    }

    try {
        $UserParams = @{
            DisplayName       = $DisplayName
            GivenName         = $User.GivenName
            Surname           = $User.Surname
            JobTitle          = $User.JobTitle
            Department        = $User.Department
            MailNickname      = $User.MailNickname
            UserPrincipalName = $UPN
            AccountEnabled    = $true
            PasswordProfile   = $PasswordProfile
        }

        $CreatedUser = New-MgUser @UserParams
        
        if ($CreatedUser) {
            Write-Host "[+] ÉXITO: Usuario aprovisionado en la nube." -ForegroundColor Green
            Write-Host "    -> Puesto/Área:  $($User.JobTitle) / $($User.Department)" -ForegroundColor Gray
        }
    }
    catch {
        Write-Host "[-] ERROR AL REGISTRAR A [$DisplayName]: $_" -ForegroundColor Red
    }
}

# 6. Desconexión segura de la sesión API
Disconnect-MgGraph | Out-Null
Write-Host "`n==========================================================================" -ForegroundColor Cyan
Write-Host "         PROCESAMIENTO DE IDENTIDADES CON .ENV FINALIZADO CON ÉXITO        " -ForegroundColor Cyan
Write-Host "=========================================================================="