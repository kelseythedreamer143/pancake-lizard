qt_add_executable(eggshell main.cpp)

install(TARGETS eggshell RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR})

add_subdirectory(build)
add_subdirectory(launch)
add_subdirectory(core)
add_subdirectory(debug)
add_subdirectory(ipc)
add_subdirectory(window)
add_subdirectory(io)
add_subdirectory(widgets)
add_subdirectory(ui)
add_subdirectory(windowmanager)

if (DBUS)
	add_subdirectory(dbus)
endif()

if (X11)
	add_subdirectory(x11)
endif()

add_subdirectory(services)
