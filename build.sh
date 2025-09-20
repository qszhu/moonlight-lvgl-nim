#!/bin/bash
set -e

cmake -B build -DTARGET=aarch64-linux-gnu #-DCMAKE_BUILD_TYPE=Release
cmake --build build #--verbose
