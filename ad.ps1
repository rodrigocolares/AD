Import-Module ActiveDirectory

# ================================
# CONFIGURAÇÕES
# ================================
$LogPath = "C:\Logs\GerenciamentoAD.log"
$ReportPath = "C:\Logs\AD-Relatorios"
$WebhookTeams = "https://outlook.office.com/webhook/SEU_WEBHOOK_AQUI"

$OU_Origem = "OU=Usuarios,DC=empresa,DC=local"
$OU_Desativados = "OU=Desativados,DC=empresa,DC=local"

# Criar diretório de relatórios se não existir
if (!(Test-Path $ReportPath)) {
    New-Item -ItemType Directory -Path $ReportPath | Out-Null
}

Function Write-Log {
    param([string]$Message)
    $TimeStamp = Get-Date -Format "yyyy-MM-dd HH:mm:ss"
    Add-Content -Path $LogPath -Value "$TimeStamp - $Message"
}

Function Send-TeamsMessage {
    param([string]$Message)

    $Body = @{
        text = $Message
    } | ConvertTo-Json

    Invoke-RestMethod -Uri $WebhookTeams -Method Post -Body $Body -ContentType 'application/json'
}

# ================================
# 1) MOVER PARA OU DESATIVADOS + DESATIVAR + TEAMS
# ================================
Function Move-And-DisableUsers {
    $Users = Get-ADUser -Filter * -SearchBase $OU_Origem -Properties Enabled
    $MovedList = @()

    foreach ($User in $Users) {
        if ($User.Enabled -eq $true) {

            # Mover para OU de desativados
            Move-ADObject -Identity $User.DistinguishedName -TargetPath $OU_Desativados

            # Desativar conta
            Disable-ADAccount -Identity $User.SamAccountName

            Write-Log "Usuário movido e desativado: $($User.SamAccountName)"

            # Registrar para CSV
            $MovedList += [PSCustomObject]@{
                SamAccountName = $User.SamAccountName
                Nome           = $User.Name
                DataAcao       = (Get-Date)
                Ação           = "Movido e Desativado"
            }

            # Enviar mensagem no Teams
            Send-TeamsMessage "Usuário **$($User.SamAccountName)** foi movido para a OU Desativados e desativado."
        }
    }

    if ($MovedList.Count -gt 0) {
        $MovedList | Export-Csv -Path "$ReportPath\UsuariosMovidosDesativados.csv" -NoTypeInformation -Encoding UTF8
    }
}

# ================================
# 2) REMOVER USUÁRIOS DESATIVADOS HÁ +20 DIAS NA OU DESATIVADOS
# ================================
Function Remove-OldDisabledUsers {
    $LimitDate = (Get-Date).AddDays(-20)
    $Users = Get-ADUser -Filter * -SearchBase $OU_Desativados -Properties whenChanged, Enabled
    $RemovedList = @()

    foreach ($User in $Users) {
        if ($User.Enabled -eq $false -and $User.whenChanged -lt $LimitDate) {

            Remove-ADUser -Identity $User.SamAccountName -Confirm:$false

            Write-Log "Usuário removido após 20 dias na OU Desativados: $($User.SamAccountName)"

            $RemovedList += [PSCustomObject]@{
                SamAccountName = $User.SamAccountName
                Nome           = $User.Name
                DataAcao       = (Get-Date)
                Ação           = "Removido"
                DiasDesativado = (New-TimeSpan -Start $User.whenChanged -End (Get-Date)).Days
            }

            Send-TeamsMessage "Usuário **$($User.SamAccountName)** foi removido do AD após 20 dias na OU Desativados."
        }
    }

    if ($RemovedList.Count -gt 0) {
        $RemovedList | Export-Csv -Path "$ReportPath\UsuariosRemovidos.csv" -NoTypeInformation -Encoding UTF8
    }
}

# ================================
# EXECUÇÃO (exemplos)
# ================================
# Move-And-DisableUsers
# Remove-OldDisabledUsers
