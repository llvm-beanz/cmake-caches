set(LLVM_ENABLE_ASSERTIONS On CACHE BOOL "")
set(LLVM_TARGETS_TO_BUILD "Native;SPIRV;AMDGPU" CACHE STRING "")
set(LLVM_EXPERIMENTAL_TARGETS_TO_BUILD "DirectX" CACHE STRING "")
set(CMAKE_BUILD_TYPE RelWithDebInfo CACHE STRING "")
set(CMAKE_INSTALL_PREFIX $ENV{PWD}/install CACHE STRING "")
set(LLVM_CREATE_XCODE_TOOLCHAIN On CACHE BOOL "")
set(LLVM_BUILD_EXTERNAL_COMPILER_RT On CACHE BOOL "")
set(CLANG_APPEND_VC_REV On CACHE BOOL "")
set(LLVM_BUILD_LLVM_DYLIB On CACHE BOOL "")
#set(CLANG_ENABLE_BOOTSTRAP On CACHE BOOL "")

set(LLVM_INCLUDE_DXIL_TESTS On CACHE BOOL "")

if(WIN32)
  set(CMAKE_CXX_COMPILER "clang-cl.exe" CACHE STRING "")
  set(CMAKE_C_COMPILER "clang-cl.exe" CACHE STRING "")
endif()

if(UNIX)
  set(HOME_DIR ${HOME_DIR})
else()
  set(HOME_DIR $ENV{USERPROFILE})
endif()

set(CLANG_ENABLE_HLSL On CACHE BOOL "")
if (EXISTS ${HOME_DIR}/dev/llvm-project/feme/CMakeLists.txt)
  set(feme feme)
endif()

set(LLVM_ENABLE_PROJECTS clang
                         clang-tools-extra
                         mlir
                         ${feme} CACHE STRING "")
set(LLVM_ENABLE_RUNTIMES libcxx
                         compiler-rt CACHE STRING "")

if (EXISTS ${HOME_DIR}/dev/offload-test-suite/)
  set(LLVM_EXTERNAL_OFFLOADTEST_SOURCE_DIR ${HOME_DIR}/dev/offload-test-suite/ CACHE STRING "")
  list(APPEND _external_projects OffloadTest)
endif()

if (EXISTS ${HOME_DIR}/dev/lwvm/)
  set(LLVM_EXTERNAL_LWVM_SOURCE_DIR ${HOME_DIR}/dev/lwvm/ CACHE STRING "")
  list(APPEND _external_projects LWVM)
endif()

if (EXISTS ${HOME_DIR}/dev/dxil-tools/)
  set(LLVM_EXTERNAL_DXIL_TOOLS_SOURCE_DIR ${HOME_DIR}/dev/dxil-tools/ CACHE STRING "")
  list(APPEND _external_projects dxil-tools)
endif()

set(LLVM_EXTERNAL_PROJECTS ${_external_projects} CACHE STRING "")

if (EXISTS ${HOME_DIR}/dev/offload-golden-images/)
  set(GOLDENIMAGE_DIR ${HOME_DIR}/dev/offload-golden-images/ CACHE STRING "")
endif()


if (EXISTS ${HOME_DIR}/dev/DirectXShaderCompiler/build-rel/bin/)
  set(DXC_DIR ${HOME_DIR}/dev/DirectXShaderCompiler/build-rel/bin/ CACHE STRING "")
  set(DXIL_DIS ${DXC_DIR}/llvm-dis CACHE STRING "")
elseif (EXISTS /usr/local/bin/dxil-dis)
  set(DXIL_DIS /usr/local/bin/dxil-dis CACHE STRING "")
endif()


# setup toolchain
set(LLVM_INSTALL_TOOLCHAIN_ONLY ON CACHE BOOL "")
set(LLVM_TOOLCHAIN_TOOLS
  dsymutil
  llvm-cov
  llvm-dwarfdump
  llvm-profdata
  llvm-objdump
  llvm-nm
  llvm-size
  CACHE STRING "")

set(LLVM_DISTRIBUTION_COMPONENTS
  clang
  LTO
  clang-format
  clang-tidy
  clangd
  clang-resource-headers
  #lld
  builtins
  ${LLVM_TOOLCHAIN_TOOLS}
  CACHE STRING "")

set(LLVM_RUNTIME_DISTRIBUTION_COMPONENTS
  asan
  ubsan
  lsan
  tsan
  fuzzer
  cxx-headers
  CACHE STRING "")
#set(LLDB_CODESIGN_IDENTITY "Mac Developer" CACHE STRING "")

string(TOUPPER "${CMAKE_BUILD_TYPE}" uppercase_CMAKE_BUILD_TYPE)

include(${CMAKE_CURRENT_LIST_DIR}/sccache.cmake)

if(uppercase_CMAKE_BUILD_TYPE STREQUAL "DEBUG")
  set(LLVM_OPTIMIZED_TABLEGEN On CACHE BOOL "")
  set(LLVM_USE_SANITIZER "Address;Undefined" CACHE STRING "")
  set(LLVM_OPTIMIZE_SANITIZED_BUILDS Off CACHE BOOL "")
endif()
if (CMAKE_CONFIGURATION_TYPES)
  set(CMAKE_CXX_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} -fsanitize=address,undefined -fno-sanitize=vptr,function -fno-sanitize-recover=all")
  set(CMAKE_C_FLAGS_DEBUG "${CMAKE_CXX_FLAGS_DEBUG} -fsanitize=address,undefined -fno-sanitize=vptr,function -fno-sanitize-recover=all")
  set(LLVM_OPTIMIZED_TABLEGEN On CACHE BOOL "")
endif()

find_program(CLANG_TIDY clang-tidy)
if (CLANG_TIDY)
  set(OFFLOADTEST_USE_CLANG_TIDY On CACHE BOOL "")
  set(OFFLOADTEST_CLANG_TIDY_APPLY_FIX On CACHE BOOL "")
endif()

if(NOT $ENV{TOOLCHAINS} STREQUAL "")
  message("Querying for compilers from $ENV{TOOLCHAINS}...")
  execute_process(COMMAND xcrun -toolchain $ENV{TOOLCHAINS} -find clang
   OUTPUT_VARIABLE CMAKE_C_COMPILER
   ERROR_QUIET
   OUTPUT_STRIP_TRAILING_WHITESPACE)

  execute_process(COMMAND xcrun -toolchain $ENV{TOOLCHAINS} -find clang++
   OUTPUT_VARIABLE CMAKE_CXX_COMPILER
   ERROR_QUIET
   OUTPUT_STRIP_TRAILING_WHITESPACE)

  set(CMAKE_C_COMPILER ${CMAKE_C_COMPILER} CACHE STRING "")
  set(CMAKE_ASM_COMPILER ${CMAKE_C_COMPILER} CACHE STRING "")
  set(CMAKE_CXX_COMPILER ${CMAKE_CXX_COMPILER} CACHE STRING "")
endif()

#set(LLDB_TEST_CLANG ON CACHE BOOL "")
#set(SWIFT_BUILD_PERF_TESTSUITE OFF CACHE BOOL "")
