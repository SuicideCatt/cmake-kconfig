cmake_minimum_required(VERSION 3.13)
project(cmake-kconfig)

list(APPEND CMAKE_MODULE_PATH ${CMAKE_CURRENT_SOURCE_DIR}/cmake)

set(KCONFIG_ROOT "${CMAKE_CURRENT_SOURCE_DIR}")
include(kconfig)

kconfig_add_menu("CMake" Kconfig)

set(build_types Release Debug RelWithDebInfo MinSizeRel)

foreach(type ${build_types})
	if (CONFIG_CMAKE_BUILD_TYPE_${type})
		set(CMAKE_BUILD_TYPE "${type}" CACHE STRING
			"Choose the type of build, options are: Release Debug RelWithDebInfo MinSizeRel ..."
			FORCE)
	endif()
endforeach()

set(CMAKE_C_FLAGS "${CONFIG_CMAKE_C_FLAGS}" CACHE STRING
	"Flags used by the C compiler during all build types."
	FORCE)

set(CMAKE_CXX_FLAGS "${CONFIG_CMAKE_CXX_FLAGS}" CACHE STRING
	"Flags used by the CXX compiler during all build types."
	FORCE)
