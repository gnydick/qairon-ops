#!/bin/bash

# https://confluence.corp.imvu.com/pages/viewpage.action?spaceKey=AS&title=Prerequisites#Prerequisites-InstallWindowsInstallguideforWindows

### brew ###
export HOMEBREW_NO_ENV_HINTS=1

echo "update brew"
brew update-reset
brew upgrade


### bash 5 ###
echo "install bash"
brew install bash
sudo $SHELL -ec 'echo "/usr/local/bin/bash" >> /etc/shells'


### install jq ###
echo "install jq"
brew install jq


### git ###
echo "install git"
brew install git


### make ###
echo "install make"
brew install make #TODO: research (provided with Xcode)


### python ###
echo "install pyenv"
brew install pyenv

### jenkins user ###
echo "create jenkins user"

# create group
echo "create jenkins user: create group"
sudo dscl . create /Groups/jenkins
sudo dscl . create /Groups/jenkins RealName "Jenkins agent"
sudo dscl . create /Groups/jenkins gid 1010

# create user
echo "create jenkins user: create user"
sudo dscl . -create /Users/jenkins
sudo dscl . -create /Users/jenkins RealName "Jenkins Builder Node User"
sudo dscl . -create /Users/jenkins UniqueID "1010"
sudo dscl . -create /Users/jenkins PrimaryGroupID 1010
sudo dscl . -create /Users/jenkins NFSHomeDirectory /Users/jenkins
sudo dscl . -create /Users/jenkins UserShell /usr/local/bin/bash
sudo dseditgroup -o create -q com.apple.access_ssh
sudo dseditgroup -o edit -a jenkins -t user com.apple.access_ssh
sudo dscl . change /Groups/com.apple.access_ssh RecordName com.apple.access_ssh com.apple.access_ssh-disabled

#sudo dscl . -append /Users/jenkins AuthenticationAuthority ";DisabledTags;SecureToken"
# enables password for jenkins user + setting autologin feature
# this feature fixes issue with vnc connectivity
# and "an error occurred while attempting to obtain endpoint for listener ClientCallsAuxiliary"
USER_PASS=$(aws secretsmanager get-secret-value --secret-id jenkins-macos-user-password --query SecretString --output text | sed 's:/*$::')
sudo dscl . -passwd /Users/jenkins $USER_PASS
sudo python3 scripts/set_kcpassword.py "$USER_PASS"
sudo /usr/bin/defaults write /Library/Preferences/com.apple.loginwindow autoLoginUser "jenkins"

# user homedir
echo "create jenkins user: create home directory"
sudo mkdir /Users/jenkins
sudo chown -R jenkins:1010 /Users/jenkins

echo "create jenkins user: copy bash profile"
sudo -iu jenkins touch /Users/jenkins/.bash_profile
sudo $SHELL -ec "cat configs/Users/jenkins/.bash_profile >> /Users/jenkins/.bash_profile"


### java ###
# install java
echo "install openjdk@11"
brew install openjdk@11
sudo ln -sfn $(brew --prefix)/opt/openjdk@11/libexec/openjdk.jdk /Library/Java/JavaVirtualMachines/openjdk-11.jdk


### Xcode ###
echo "install Xcode"
# install Xcode cli tools -
echo "install Xcode: xcode cli tools"
hdiutil attach -quiet -noverify -mountpoint "/Volumes/CommandLineToolsForXcode" Command_Line_Tools_for_Xcode.dmg
sudo installer -pkg "/Volumes/CommandLineToolsForXcode/Command Line Tools.pkg" -target / || true
hdiutil detach -quiet "/Volumes/CommandLineToolsForXcode"
# Print version
pkgutil --pkg-info=com.apple.pkg.CLTools_Executables

# install Xcode
echo "install Xcode: install xcode"
xip -x Xcode.xip
sudo mv Xcode.app /Applications/
sudo xcode-select --switch /Applications/Xcode.app/Contents/Developer
echo "install Xcode: accept licence"
sudo xcodebuild -license accept
echo "install Xcode: run first launch"
sudo xcodebuild -runFirstLaunch

# Print version
/usr/bin/xcodebuild -version


### p4 ### +
echo "install perforce"
# cli
echo "install perforce: cli"
tar -xvf helix-core-server.tgz
sudo mv p4 /usr/local/bin/p4
sudo chmod +x /usr/local/bin/p4

# p4v
echo "install perforce: p4v"
sudo hdiutil attach -quiet -noverify -mountpoint "/Volumes/P4V" P4V.dmg
sudo mkdir /Applications/Perforce && sudo cp -R /Volumes/P4V/* "$_"/
sudo hdiutil detach -quiet "/Volumes/P4V"


### android ###permission
echo "install android commandline tools"
unzip commandlinetools-mac.zip
sudo mv cmdline-tools /Users/jenkins/
sudo chown -R jenkins:1010 /Users/jenkins/cmdline-tools
sudo -Hi -u jenkins bash -ec 'mkdir -p $ANDROID_SDK_ROOT/cmdline-tools'
sudo -Hi -u jenkins bash -ec 'mv cmdline-tools $ANDROID_SDK_ROOT/cmdline-tools/latest'
android_packages='
  "platform-tools" "platforms;android-28" "platforms;android-29" "platforms;android-30" "platforms;android-31"
  "build-tools;28.0.3" "build-tools;30.0.3" "cmake;3.10.2.4988404" "ndk;21.1.6352462" "ndk;23.2.8568313" "ndk;25.2.9519653"'
sudo -Hi -u jenkins bash -ec "yes | \${ANDROID_SDK_ROOT}/cmdline-tools/latest/bin/sdkmanager $android_packages"


### qcli ###
echo "install qcli"
sudo cp qcli /usr/local/bin/qcli
sudo chown ${USER}:admin /usr/local/bin/qcli
sudo chmod a+x /usr/local/bin/qcli


### keychain ###
# TODO: research; it seems like we are unable to add trusted cert without GUI password prompt invocation.
# TODO: Got an error: SecTrustSettingsSetTrustSettings: The authorization was denied since no user interaction was possible.
echo "add AppleWWDRCA and AppleWWDRCAG3 certificates to the system keychain"
curl https://developer.apple.com/certificationauthority/AppleWWDRCA.cer --output AppleWWDRCA.cer
curl https://www.apple.com/certificateauthority/AppleWWDRCAG3.cer --output AppleWWDRCAG3.cer

# TODO: research, next line
sudo security authorizationdb read com.apple.trust-settings.admin >> trust-settings
sudo security authorizationdb write com.apple.trust-settings.admin allow
sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain AppleWWDRCA.cer
sudo security add-trusted-cert -d -r trustRoot -k /Library/Keychains/System.keychain AppleWWDRCAG3.cer
sudo security authorizationdb write com.apple.trust-settings.admin < trust-settings

#TODO: research: move to main.pkr.hcl, after jenkins user creation
### ARD
echo 'disable remote access for all users'
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -deactivate \
  -configure -access -off
echo 'enable remote access for jenkins user and restart'
sudo /System/Library/CoreServices/RemoteManagement/ARDAgent.app/Contents/Resources/kickstart -activate \
  -configure -users jenkins -access -on -privs -all -restart -agent


### jenkins agent ###
echo "install jenkins agent"
# setup dirs
echo "install jenkins agent: setup dirs"
sudo mkdir -p /Users/jenkins/bin
sudo mkdir -p /Users/jenkins/root_path/ws

sudo mkdir -p /Users/jenkins/p4
sudo mkdir /var/logs/jenkins

sudo cp scripts/jenkins_launchd.sh /Users/jenkins/bin/
sudo chmod ug+x /Users/jenkins/bin/jenkins_launchd.sh

sudo cp scripts/set_kcpassword.py /Users/jenkins/bin/

sudo cp scripts/agent.sh /Users/jenkins/bin/
sudo chmod ug+x /Users/jenkins/bin/agent.sh

# add authorized key file for jenkins agent
sudo mkdir -p /Users/jenkins/.ssh
sudo chmod 700 /Users/jenkins/.ssh
sudo cp configs/Users/jenkins/authorized_keys /Users/jenkins/.ssh

sudo chown -R jenkins:1010 /Users/jenkins

# add sshd changes to allow ssh access
sudo sed -i  '' 's/PasswordAuthentication no/PasswordAuthentication yes/'  /etc/ssh/sshd_config
sudo sed -i  '' 's/UsePAM no/UsePAM yes/'  /etc/ssh/sshd_config
sudo sed -i  '' 's/ChallengeResponseAuthentication no/ChallengeResponseAuthentication yes /'  /etc/ssh/sshd_config