# cmake-kconfig

Minimal cmake subproject with Kconfig integration adapted from
[Zephyr](https://github.com/zephyrproject-rtos/zephyr), inspired by
[xmake](https://xmake.io/).

- Adds `CMake` menu where you can set build type and C/CXX flags.
- Doesn't generate `autoconf.h`.
- Generates CONFIG_* CMake variables from `.config` file.

## Usage

```bash
# Installation
git submodule add https://github.com/SuicideCatt/cmake-kconfig submodule/path/CMakeKconfig
git submodule update --init --recursive
```

```cmake
# File: CMakeLists.txt
# ...
# This subproject automaticly setup kconfig targets
add_subdirectory(third_party/module/CMakeKconfig)
# ...
kconfig_add_menu(MenuName Kconfig) # add your menu
```

### Config example

```kconfig
# File: Kconfig
config EXAMPLE_NAME
	#bool "Description"
	# ...
```

```cmake
# File: CMakeLists.txt
if(CONFIG_EXAMPLE_NAME)
	# ...
endif()
```

## Special thanks
- [Zephyr/Kconfiglib](https://github.com/zephyrproject-rtos/Kconfiglib)
- [jameswalmsley/cmake-kconfig](https://github.com/jameswalmsley/cmake-kconfig)
