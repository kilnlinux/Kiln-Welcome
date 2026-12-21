cmake_minimum_required(VERSION 3.21)
project(kiln-welcome VERSION 0.1.0 LANGUAGES CXX)
set(CMAKE_CXX_STANDARD 17)
set(CMAKE_AUTOMOC ON)
find_package(Qt6 6.5 REQUIRED COMPONENTS Quick QuickControls2 ShaderTools)
qt_standard_project_setup(REQUIRES 6.5)
qt_policy(SET QTP0004 NEW)
include(GNUInstallDirs)

qt_add_executable(kiln-welcome welcome/main.cpp common/runner.cpp common/runner.h)
qt_add_qml_module(kiln-welcome URI KilnWelcome NO_IMPORT_SCAN QML_FILES welcome/Main.qml
    RESOURCES welcome/mars.jpg)
# The globe shader: compiled to welcome/globe.frag.qsb, beside welcome/Main.qml
# and welcome/mars.jpg in the module's resources, where Main.qml looks for it.
qt_add_shaders(kiln-welcome "welcome-shaders" PREFIX "/qt/qml/KilnWelcome" FILES welcome/globe.frag)
target_include_directories(kiln-welcome PRIVATE common)
target_link_libraries(kiln-welcome PRIVATE Qt6::Quick Qt6::QuickControls2)

install(TARGETS kiln-welcome RUNTIME DESTINATION bin)
install(FILES data/kiln-welcome.desktop DESTINATION share/applications)
# Opens at login until the user unticks "Show at login".
install(FILES data/kiln-welcome.desktop DESTINATION ${CMAKE_INSTALL_FULL_SYSCONFDIR}/xdg/autostart)
