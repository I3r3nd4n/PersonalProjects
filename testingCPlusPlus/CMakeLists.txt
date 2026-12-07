cmake_minimum_required(VERSION 4.3)
project(testingCPlusPlus)

set(CMAKE_CXX_STANDARD 20)

add_executable(Day1 Day1.cpp)
add_executable(Day2 Day2.cpp)
add_executable(Day3 Day3.cpp)
add_executable(Day4 Day4.cpp)
add_executable(Day5 Day5.cpp
        Day5.cpp)
add_executable(Day6 Day6.cpp
        Day6.cpp)

add_executable(Day7 WIN32 Day7.cpp
        Day7.cpp)

add_executable(Day8 Day8.cpp
        Day8.cpp)
add_executable(Day9 Day9.cpp
        Day9.cpp)


if (WIN32)
    target_link_libraries(Day7 PRIVATE comctl32 user32 gdi32)
endif()
