JAVA17_HOME=$(ls -d /usr/lib/jvm/java-17-amazon-corretto.*)
export JAVA_HOME=$JAVA17_HOME
export PATH=$JAVA_HOME/bin:$PATH


export EXTRA_ARGS="--server http://ip-10-6-46-122.us-west-2.compute.internal:8889"