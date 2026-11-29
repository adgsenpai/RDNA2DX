set(CMAKE_SYSTEM_NAME Windows)
set(CMAKE_SYSTEM_PROCESSOR x86_64)
find_program(CMAKE_CXX_COMPILER NAMES x86_64-w64-mingw32-g++-posix x86_64-w64-mingw32-g++
    HINTS "${CMAKE_CURRENT_LIST_DIR}/../.tools/mingw/usr/bin" REQUIRED)
