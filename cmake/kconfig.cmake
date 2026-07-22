# SPDX-License-Identifier: Apache-2.0

include_guard(GLOBAL)

include(python)

function(kconfig_add_menu name file)
	list(FIND KCONFIG_MENU_NAMES_NEW "${name}" FINDED)
	if(FINDED EQUAL -1)
		set(file_path "${CMAKE_CURRENT_SOURCE_DIR}/${file}")

		set(local_menu_names "${KCONFIG_MENU_NAMES_NEW}")
		list(APPEND local_menu_names "${name}")
		set(KCONFIG_MENU_NAMES_NEW "${local_menu_names}" CACHE INTERNAL
			"Updated KCONFIG_MENU_NAMES")

		set(local_menus "${KCONFIG_MENUS_NEW}")
		list(APPEND local_menus "${file_path}")
		set(KCONFIG_MENUS_NEW "${local_menus}" CACHE INTERNAL
			"Updated KCONFIG_MENUS")
	endif()
endfunction()

set(KCONFIG_TARGETS menuconfig guiconfig)
foreach(kconfig_target ${KCONFIG_TARGETS})
	add_custom_target(
		"${kconfig_target}"
#		COMMAND
		"${CMAKE_COMMAND}" -E env --
		"${PYTHON_EXECUTABLE}"
		"${KCONFIG_ROOT}/scripts/kconfig/${kconfig_target}.py"
		"${CMAKE_BINARY_DIR}/Kconfig"
		COMMAND
		"${CMAKE_COMMAND}" --build "${CMAKE_BINARY_DIR}" -t rebuild_cache
		DEPENDS "${CMAKE_BINARY_DIR}/Kconfig"
		WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
		COMMENT "Running ${kconfig_target}"
		USES_TERMINAL
	)
	add_dependencies("${kconfig_target}" rebuild_cache)
endforeach()

function(kconfig_generate_mainmenu)
	if(NOT "${KCONFIG_MENUS_NEW}" STREQUAL "${KCONFIG_MENUS}")
		set(KCONFIG_MENU_NAMES "${KCONFIG_MENU_NAMES_NEW}" CACHE INTERNAL
			"KCONFIG_MENU_NAMES")
		set(KCONFIG_MENUS "${KCONFIG_MENUS_NEW}" CACHE INTERNAL
			"KCONFIG_MENUS")

		message(STATUS "Generation mainmenu")
		execute_process(COMMAND
			"${CMAKE_COMMAND}" -E env --
			"${PYTHON_EXECUTABLE}"
			"${KCONFIG_ROOT}/scripts/generate_mainmenu.py"
			"${KCONFIG_MENU_NAMES}" "${KCONFIG_MENUS}"
			"${CMAKE_BINARY_DIR}/Kconfig"
			WORKING_DIRECTORY ${CMAKE_SOURCE_DIR}
		)
	endif()

	set(KCONFIG_MENU_NAMES_NEW "" CACHE INTERNAL
		"Updated KCONFIG_MENU_NAMES")
	set(KCONFIG_MENUS_NEW "" CACHE INTERNAL
		"Updated KCONFIG_MENUS")
endfunction()

function(kconfig_import_dotconfig)
	if (NOT EXISTS "${CMAKE_SOURCE_DIR}/.config")
		return()
	endif()

	file(SHA512 "${CMAKE_SOURCE_DIR}/.config" new_hash)
	if (DOTCONFIG_HASH AND "${new_hash}" STREQUAL "${DOTCONFIG_HASH}")
		return()
	endif()
	set(DOTCONFIG_HASH "${new_hash}" CACHE STRING "Hash of .config" FORCE)

	message(STATUS "Importing .config")

	file(STRINGS "${CMAKE_SOURCE_DIR}/.config" dotconfig_list)

	get_cmake_property(old_variables VARIABLES)
	list(FILTER old_variables INCLUDE REGEX "^CONFIG_.*")

	foreach(line ${dotconfig_list})
		if("${line}" MATCHES "^(CONFIG_[^=]+)=([ymn]|.+$)")
			set(CONF_VARIABLE_NAME "${CMAKE_MATCH_1}")
			set(CONF_VARIABLE_VALUE "${CMAKE_MATCH_2}")
		elseif("${line}" MATCHES "^# (CONFIG_[^ ]+) is not set")
			set(CONF_VARIABLE_NAME "${CMAKE_MATCH_1}")
			set(CONF_VARIABLE_VALUE "n")
		else()
			continue()
		endif()

		if("${CONF_VARIABLE_VALUE}" STREQUAL "n")
			if (${CONF_VARIABLE_NAME})
				unset("${CONF_VARIABLE_NAME}" CACHE)
			endif()
		else()
			if("${CONF_VARIABLE_VALUE}" STREQUAL "y")
				set("${CONF_VARIABLE_NAME}" TRUE CACHE BOOL
					"${CONF_VARIABLE_NAME}" FORCE)
			else()
				if("${CONF_VARIABLE_VALUE}" MATCHES "^\"(.*)\"$")
					set("${CONF_VARIABLE_NAME}" "${CMAKE_MATCH_1}" CACHE STRING
						"${CONF_VARIABLE_NAME}" FORCE)
				else()
					set("${CONF_VARIABLE_NAME}" "${CONF_VARIABLE_VALUE}"
						CACHE INTERNAL "${CONF_VARIABLE_NAME}" FORCE)
				endif()
			endif()
		endif()

		list(REMOVE_ITEM old_variables "${CONF_VARIABLE_NAME}")
	endforeach()

	foreach(var ${old_variables})
		unset("${var}" CACHE)
	endforeach()
endfunction()

kconfig_import_dotconfig()

cmake_language(DEFER CALL kconfig_generate_mainmenu)
cmake_language(DEFER CALL kconfig_import_dotconfig)
