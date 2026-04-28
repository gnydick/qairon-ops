### Helpers
function Set-System-Env([string]$name, [string]$value)
{
    $envTarget = [System.EnvironmentVariableTarget]::Machine
    $varValue = [System.Environment]::SetEnvironmentVariable($name,$value,$envTarget)
    return  [System.Environment]::GetEnvironmentVariable($name,$envTarget)
}

function Append-To-System-Path([string]$targetPath)
{
    $env:PATH = Set-System-Env "PATH" "$env:PATH;$targetPath"
    return $env:PATH
}

function Prepend-To-System-Path([string]$targetPath)
{
    $env:PATH = Set-System-Env "PATH" "$targetPath;$env:PATH"
    return $env:PATH
}

### Powershell setup
$ErrorActionPreference="Stop"

### Set persistent ENV variables
echo "PATH: $env:PATH"

# bbd
Set-System-Env "SHELLOPTS" "igncr"
Set-System-Env "P4_WS" "C:/p4"
Set-System-Env "IsBuildMachine" "1"
Prepend-To-System-Path "C:\cygwin64\bin"

#java
$env:JAVA_HOME = Set-System-Env 'JAVA_HOME' 'C:\Program Files\Java\jdk-11.0.15'
Append-To-System-Path "C:\Program Files\Java\jdk-11.0.15\bin"

#android
$env:ANDROID_SDK_ROOT = Set-System-Env "ANDROID_SDK_ROOT" "C:/Android/sdk"
$env:ANDROID_HOME = Set-System-Env "ANDROID_HOME" $env:ANDROID_SDK_ROOT
$env:NDK_ROOT = Set-System-Env "NDK_ROOT" $env:ANDROID_SDK_ROOT\ndk\25.2.9519653
$env:NDKROOT = Set-System-Env "NDKROOT" $env:NDK_ROOT
Append-To-System-Path "C:\Android\sdk\platform-tools"
Append-To-System-Path "C:\Android\sdk\tools"

### DirectX
.\directx_Jun2010_redist.exe /Q /C /T:"$pwd" | Out-Host
.\DXSETUP.exe /silent | Out-Host


### Microsoft VisualStudio BuildTools
c:\vs_offline\vs_buildtools.exe `
    --noweb `
    --quiet `
    --wait `
    --norestart `
    --includeOptional `
    --installPath "%ProgramFiles(x86)%\Microsoft Visual Studio\2019\BuildTools" `
    --add  Microsoft.VisualStudio.Component.Roslyn.Compiler `
    --add  Microsoft.Component.MSBuild `
    --add  Microsoft.VisualStudio.Component.CoreBuildTools `
    --add  Microsoft.VisualStudio.Workload.MSBuildTools `
    --add  Microsoft.VisualStudio.Component.VC.CoreBuildTools `
    --add  Microsoft.VisualStudio.Component.VC.Tools.x86.x64 `
    --add  Microsoft.VisualStudio.Component.VC.Redist.14.Latest `
    --add  Microsoft.VisualStudio.Component.VC.CMake.Project `
    --add  Microsoft.VisualStudio.Component.TestTools.BuildTools `
    --add  Microsoft.Net.Component.4.8.SDK `
    --add  Microsoft.Net.Component.4.6.1.TargetingPack `
    --add  Microsoft.VisualStudio.Component.VC.ASAN `
    --add  Microsoft.VisualStudio.Component.TextTemplating `
    --add  Microsoft.VisualStudio.Component.VC.CoreIde `
    --add  Microsoft.VisualStudio.ComponentGroup.NativeDesktop.Core `
    --add  Microsoft.VisualStudio.Workload.VCTools `
    --add  Microsoft.VisualStudio.Component.NuGet.BuildTools `
    --add  Microsoft.Net.Component.3.5.DeveloperTools `
    --add  Microsoft.Net.Component.4.TargetingPack `
    --add  Microsoft.Net.Component.4.5.TargetingPack `
    --add  Microsoft.Net.Component.4.5.1.TargetingPack `
    --add  Microsoft.Net.Component.4.5.2.TargetingPack `
    --add  Microsoft.Net.Component.4.6.TargetingPack `
    --add  Microsoft.Net.Component.4.6.2.TargetingPack `
    --add  Microsoft.Net.ComponentGroup.TargetingPacks.Common `
    --add  Microsoft.NetCore.Component.Runtime.5.0 `
    --add  Microsoft.NetCore.Component.Runtime.3.1 `
    --add  Microsoft.NetCore.Component.SDK `
    --add  Microsoft.Net.Core.Component.SDK.2.1 `
    --add  Microsoft.Component.ClickOnce.MSBuild `
    --add  Microsoft.VisualStudio.Wcf.BuildTools.ComponentGroup `
    --add  Microsoft.VisualStudio.Workload.XamarinBuildTools `
    --add  Microsoft.VisualStudio.Workload.ManagedDesktopBuildTools `
    --add  Microsoft.Component.NetFX.Native `
    --add  Microsoft.VisualStudio.ComponentGroup.UWP.BuildTools `
    --add  Microsoft.VisualStudio.Workload.UniversalBuildTools `
    | Out-Host

### vc redist 2010
### https://docs.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist?view=msvc-170
.\vcredist_x64_2010.exe /Q  | Out-Host


### vc redist 2015-2022
### https://docs.microsoft.com/en-us/cpp/windows/latest-supported-vc-redist?view=msvc-170
# .\vcredist_x64_2015-2022.exe /Q  | Out-Host


### Win10 SDK
.\win10sdk-v10.0.18362.1.exe /features + /q /norestart | Out-Host


### Git
.\Git-2.33.0.2-64-bit.exe /VERYSILENT /NORESTART | Out-Host


### P4
## updated to r22.1, s3 bucket has versioning so previous versions may be retrieved
.\helix-p4-x64.exe /S /v/qn | Out-Host


## Java
#jdk
.\jdk-11.0.15_windows-x64_bin.exe /s | Out-Host

#jce policy (https://docs.oracle.com/cd/E60058_01/PDF/8.0.6.x/8.0.6.0.0/AG_HTML/Enabling_Unlimited_Cryptographic_Policy_for_Java.htm)
Expand-Archive -Path .\jce_policy-8.zip -DestinationPath . -Force -Verbose
Copy-Item -Path '.\UnlimitedJCEPolicyJDK8\*.jar' -Destination "$env:JAVA_HOME\lib\security" -Recurse


### Cygwin
# Download Cygwin installer
New-Item -Path C:\cygwin64 -ItemType Directory -Force
.\cygwin-setup-x86_64.exe --quiet-mode --root C:\cygwin64 --site http://cygwin.mirror.constant.com `
 --packages mingw64-i686-gcc-g++,mingw64-x86_64-gcc-g++,gcc-g++,bash,curl,gmp,autoconf,automake,bison,libtool,make,jq,zip,unzip,alternatives,ca-certificates,python39,python39-setuptools,python39-pip `
 | Out-Host

### ssh
$ssh_dir = New-Item -Path 'C:\ssh' -ItemType Directory -Force
echo 'Download SSH Zip'
aws s3 cp s3://$env:S3_BUCKET_NAME/windows/OpenSSH-Win64.zip C:/temp/OpenSSH-Win64.zip


Expand-Archive -LiteralPath C:\temp\OpenSSH-Win64.zip -DestinationPath c:\ssh\
PowerShell -ExecutionPolicy Bypass -File C:\ssh\OpenSSH-Win64\install-sshd.ps1

New-NetFirewallRule -Name sshd -DisplayName 'OpenSSH Server (sshd)' -Enabled True -Direction Inbound -Protocol TCP -Action Allow -LocalPort 22

New-ItemProperty -Path "HKLM:\SOFTWARE\OpenSSH" -Name DefaultShell -Value "C:\cygwin64\bin\bash.exe" -PropertyType String -Force
Set-Service -Name ssh-agent -StartupType 'Automatic'
Set-Service -Name sshd -StartupType 'Automatic'
Start-Service ssh-agent
Start-Service sshd


### Cross-Compiling
.\v19_clang-11.0.1-centos7.exe /S | Out-Host
.\v20_clang-13.0.1-centos7.exe /S | Out-Host


### Install ANDROID SDK
New-Item -Path $env:ANDROID_SDK_ROOT -ItemType Directory

Expand-Archive -Path .\commandlinetools-win-8092744_latest.zip -DestinationPath $env:ANDROID_SDK_ROOT -Force -Verbose;

echo "Android: accept licenses"
C:\cygwin64\bin\bash.exe -c "/bin/chmod a+x /cygdrive/c/Android/sdk/cmdline-tools/bin/sdkmanager.bat" | Out-Host
C:\cygwin64\bin\bash.exe -c "/bin/yes | /cygdrive/c/Android/sdk/cmdline-tools/bin/sdkmanager.bat --sdk_root=$env:ANDROID_SDK_ROOT --licenses" | Out-Host
#Start-Process -FilePath "$env:ANDROID_SDK_ROOT\cmdline-tools\bin\sdkmanager.bat" -ArgumentList "--sdk_root=$env:ANDROID_SDK_ROOT","--licenses" -Wait -NoNewWindow;
echo "Android: install packages" | Out-Host
& $env:ANDROID_SDK_ROOT\cmdline-tools\bin\sdkmanager.bat `
 "--sdk_root=$env:ANDROID_SDK_ROOT" `
 "platform-tools" "platforms;android-28" "platforms;android-29" "platforms;android-30" "platforms;android-31" "build-tools;28.0.3" `
 "build-tools;30.0.3" "cmake;3.10.2.4988404" "ndk;21.4.7075529" "ndk;23.2.8568313" "ndk;25.2.9519653" `
 | Out-Host

## enable remote desktop
Set-ItemProperty -Path 'HKLM:\System\CurrentControlSet\Control\Terminal Server' -name "fDenyTSConnections" -value 0
Enable-NetFirewallRule -DisplayGroup "Remote Desktop"