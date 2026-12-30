#!/bin/sh
for B in O2 O3 LTO ThinLTO;
do
  #mkdir -p /home/cbieneman/dev/llvm-project/build-$B
  cmake -B /home/cbieneman/dev/llvm-project/build-$B -G Ninja -DCMAKE_C_COMPILER=clang -DCMAKE_CXX_COMPILER=clang++ -DLLVM_USE_LINKER=lld -DBOOTSTRAP_LLVM_USE_LINKER=lld -C /home/cbieneman/dev/cmake-caches/blog/$B/Stage1.cmake /home/cbieneman/dev/llvm-project/llvm
  ninja -C /home/cbieneman/dev/llvm-project/build-$B stage2-distribution
done
