### Powershell setup

$jenkinsPasswordPayload  = aws secretsmanager get-secret-value --secret-id  $env:JENKINS_USER_ACCOUNT_PASSWORD_ARN | ConvertFrom-Json

$ErrorActionPreference="Stop"


$SecurePassword = ConvertTo-SecureString -String $jenkinsPasswordPayload.SecretString -AsPlainText -Force

# Create user
$jenkinsUser = New-LocalUser -Name "jenkins" -Description "Jenkins agent user" -PasswordNeverExpires -Password $SecurePassword
# Add-LocalGroupMember -Group Administrators -Member jenkins
# Create folder
# Set FullControl on folder to user
$jenkinsFolder = New-Item -Path 'C:\jenkins' -ItemType Directory -Force
New-Item -Path 'C:\jenkins\work' -ItemType Directory -Force
$jenkinsFolderACL = Get-Acl -Path $jenkinsFolder
$jenkinsAccessRule = New-Object System.Security.AccessControl.FileSystemAccessRule($jenkinsUser,"FullControl", "ContainerInherit,ObjectInherit", "None", "Allow")
$jenkinsFolderACL.SetAccessRule($jenkinsAccessRule)
$jenkinsFolderACL | Set-Acl -Path $jenkinsFolder

