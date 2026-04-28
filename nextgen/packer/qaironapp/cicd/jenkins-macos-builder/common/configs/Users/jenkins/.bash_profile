
# system
PS1='\u@\h:\w\$ '

# android
export ANDROID_SDK_ROOT=${HOME}/Library/Android/sdk
export ANDROID_HOME=${ANDROID_SDK_ROOT}
export NDKROOT=${ANDROID_SDK_ROOT}/ndk/23.2.8568313
export NDK_ROOT=${NDKROOT}
export PATH=$PATH:/usr/local/bin/:${ANDROID_SDK_ROOT}/platform-tools:${ANDROID_SDK_ROOT}/tools

# java
export JAVA_HOME=/usr/local/opt/openjdk@11
export PATH=$PATH:$JAVA_HOME/bin

# bbd settings
export P4_WS=/Users/jenkins/p4


