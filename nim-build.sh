#!/bin/bash
NIM_HOME=/opt/homebrew/Cellar/nim/2.0.0_1/nim
NIM=$NIM_HOME/bin/nim
NIMBASE=$NIM_HOME/lib/nimbase.h
NIM_CACHE=./nimcache

rm -r $NIM_CACHE
$NIM c \
  -d:danger \
  --os:linux \
  --compileOnly \
  --nimcache:$NIM_CACHE \
  $@

cp $NIMBASE $NIM_CACHE

./build.sh

  #--os:any \
  #--mm:arc \
  #-d:useMalloc \

  #--cpu:arm64 \
  #--threads:off \