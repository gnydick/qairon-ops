#!/bin/sh -x
set -e
# store $PWD
__mrjob_PWD=$PWD
if [ $__mrjob_PWD = "/" ]; then
  __mrjob_PWD=""
fi
{
  # download files and mark them executable
  aws s3 cp s3://mrjob-ef7f7027f7c7990e/tmp/vote_score.hadoop.20200221.124048.728473/files/mrjob.zip $__mrjob_PWD/mrjob.zip
  chmod u+rx $__mrjob_PWD/mrjob.zip
  # bootstrap commands
  __mrjob_PYTHON_LIB=$(python -c 'from distutils.sysconfig import get_python_lib; print(get_python_lib())')
  sudo rm -rf $__mrjob_PYTHON_LIB/mrjob
  sudo unzip $__mrjob_PWD/mrjob.zip -d $__mrjob_PYTHON_LIB
  sudo python -m compileall -q -f $__mrjob_PYTHON_LIB/mrjob && true
} 1>&2 