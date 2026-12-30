cmake_minimum_required(VERSION 3.20)
project(ZED_Bank LANGUAGES CXX)
# A VISE plugin (.asi with vise_plugin_init). Builds on its own: include/vise.h is VISE 0.6.0's public C ABI (MIT).
add_library(ZED_Bank SHARED src/main.cpp)
target_include_directories(ZED_Bank PRIVATE include)
set_target_properties(ZED_Bank PROPERTIES
    PREFIX "" OUTPUT_NAME "ZED_Bank" SUFFIX ".asi"
    CXX_STANDARD 20 CXX_STANDARD_REQUIRED ON
    MSVC_RUNTIME_LIBRARY "MultiThreaded")
if(MSVC)
    target_compile_options(ZED_Bank PRIVATE /W4 /permissive- /utf-8)
endif()
