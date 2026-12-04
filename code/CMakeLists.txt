cmake_minimum_required(VERSION 3.5)
project(Simon64-128 LANGUAGES C)

set(SOURCES
        simon.c
        main.c)

add_executable(Simon64-128 ${SOURCES})