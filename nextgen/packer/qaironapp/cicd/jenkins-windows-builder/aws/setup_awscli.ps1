## powershell setup
$ErrorActionPreference="Stop"

# ## enable EC2SetPassword
# $ec2ConfigPath = Join-Path (Get-Item Env:\ProgramFiles).Value "Amazon\Ec2ConfigService\Settings\Config.xml"
# $ec2config = [xml] (Get-Content -Path $ec2ConfigPath)
# ($ec2config.EC2ConfigurationSettings.Plugins.Plugin | where {$_.name -eq "Ec2SetPassword"}).state = "Enabled"
# $ec2config.save($ec2ConfigPath)

## config EC2Launch
$launchConfigPath = "C:\ProgramData\Amazon\EC2-Windows\Launch\Config\LaunchConfig.json"
$launchConfig = Get-Content -Path $launchConfigPath | ConvertFrom-Json
$launchConfig.adminPasswordType = 'Random'
$launchConfig
Set-Content -Value ($launchConfig | ConvertTo-Json) -Path $launchConfigPath

#enable sec proto
# New-ItemProperty -Path "$HklmSoftwarePath\Policies\Microsoft\Cryptography\Configuration\SSL\00010002" -Name "Functions"  -PropertyType String -Value ("TLS_ECDHE_ECDSA_WITH_AES_256_GCM_SHA384, TLS_ECDHE_RSA_WITH_AES_256_GCM_SHA384, TLS_ECDHE_ECDSA_WITH_AES_256_CBC_SHA384,TLS_ECDHE_RSA_WITH_AES_256_CBC_SHA384")

$TLS12Protocol = [System.Net.SecurityProtocolType] 'Ssl3 , Tls12'
[System.Net.ServicePointManager]::SecurityProtocol = $TLS12Protocol

$webClient = New-Object System.NET.WebClient

##aws cli
$webClient.DownloadFile(
        "https://awscli.amazonaws.com/AWSCLIV2.msi",
        "$pwd/AWSCLIV2.msi")

MsiExec.exe /i AWSCLIV2.msi /qn | Out-Default
# Reload PATH
$env:Path = [System.Environment]::GetEnvironmentVariable("Path","Machine")

#check
aws configure list

