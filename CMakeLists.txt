cmake_minimum_required(VERSION 3.12)

set(CMAKE_C_COMPILER zigcc)
set(CMAKE_C_COMPILER_TARGET ${TARGET})
set(CMAKE_CXX_COMPILER zigcpp)
set(CMAKE_CXX_COMPILER_TARGET ${TARGET})
set(CMAKE_ASM_COMPILER zigcc)
set(CMAKE_ASM_COMPILER_TARGET ${TARGET})

project(moonlight-lvgl C)

#add_link_options($<$<CONFIG:RELEASE>:-s>)
add_subdirectory(lvgl)
target_include_directories(lvgl PUBLIC ${PROJECT_SOURCE_DIR})

file(GLOB nimcache nimcache/*.c)
add_executable(moonlight-lvgl ${nimcache})
target_link_libraries(moonlight-lvgl lvgl)