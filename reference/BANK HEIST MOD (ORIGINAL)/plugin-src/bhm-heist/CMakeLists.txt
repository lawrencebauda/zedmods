cmake_minimum_required(VERSION 3.20)
project(bhm_heist LANGUAGES CXX)
# A VISE plugin (.asi). Builds on its own: include/ is the public C ABI of VISE 0.9.10 (MIT). The build used so far: MinGW-w64,
#   x86_64-w64-mingw32-g++ -std=c++20 -O2 -shared -static -s -Iinclude src/main.cpp -o bhm-heist.asi
add_library(bhm_heist SHARED src/main.cpp)
target_include_directories(bhm_heist PRIVATE include)
set_target_properties(bhm_heist PROPERTIES PREFIX "" OUTPUT_NAME "bhm-heist" SUFFIX ".asi"
    CXX_STANDARD 20 CXX_STANDARD_REQUIRED ON MSVC_RUNTIME_LIBRARY "MultiThreaded")
if(MSVC)
    target_compile_options(bhm_heist PRIVATE /W4 /permissive- /utf-8)
endif()
