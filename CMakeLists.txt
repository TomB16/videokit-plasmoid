cmake_minimum_required(VERSION 3.16)
project(libvideokit LANGUAGES CXX)

# Set C++ standard
set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)

# Enable AUTOMOC for Qt meta-object compiler
set(CMAKE_AUTOMOC ON)

# Find dependencies
find_package(ECM REQUIRED NO_MODULE)
set(CMAKE_MODULE_PATH ${ECM_MODULE_PATH})

find_package(KF6Config REQUIRED)
find_package(Plasma REQUIRED)
find_package(Qt6 REQUIRED COMPONENTS Core Qml Quick)

# Set Qt policies to suppress warnings
qt_policy(SET QTP0001 NEW)  # Suppress QML resource prefix warning
qt_policy(SET QTP0004 NEW)  # Suppress qmldir requirement for extra QML directories

# Define the QML plugin
qt_add_qml_module(videokit
    URI org.kde.videokit.monitor
    VERSION 1.0
    SOURCES
        src/ffmpegmon.cpp
        src/ffmpegmon.h
        src/plugin.cpp
        src/plugin.h
    QML_FILES
        package/contents/ui/main.qml
    OUTPUT_DIRECTORY
        ${CMAKE_BINARY_DIR}/org/kde/videokit/monitor
)

#set_target_properties(ffmpegmonitor PROPERTIES
#    OUTPUT_NAME "ffmpegmonitor"
#    PREFIX ""
#)

# Link libraries
target_link_libraries(videokit
    PRIVATE
    Qt6::Core
    Qt6::Qml
    Qt6::Quick
    Plasma::Plasma
)

# Install plasmoid files
set(LOCAL_PLASMADIR "$ENV{HOME}/.local/share/plasma/plasmoids")
set(GLOBAL_PLASMADIR "/usr/share/plasma/plasmoids")
set(LOCAL_QMLDIR "$ENV{HOME}/.local/lib/qml/org/kde/videokit/monitor")
set(GLOBAL_QMLDIR "/usr/lib/qt6/qml/org/kde/videokit/monitor")
#set(GLOBAL_QMLDIR2 "/usr/lib/qt/qml/org/kde/videokit/monitor")

set(LOCAL_METAINFODIR "$ENV{HOME}/.local/share/metainfo")

install(FILES
    package/metadata.json
    DESTINATION "${GLOBAL_PLASMADIR}/org.kde.videokit.monitor"
)

install(FILES
    package/contents/ui/main.qml
    DESTINATION "${GLOBAL_PLASMADIR}/org.kde.videokit.monitor/contents/ui"
)

install(FILES
    package/contents/icons/filmstrip.svg
    DESTINATION "${GLOBAL_PLASMADIR}/org.kde.videokit.monitor/contents/icons"
)

# Install QML plugin and qmldir
install(FILES
    build/libvideokit.so
    package/contents/code/qmldir
    DESTINATION "${GLOBAL_QMLDIR}")

message(STATUS "qmldir videokit main.qml target ${GLOBAL_QMLDIR}")

# Install the plasmoid package
#message(STATUS "Looking for metadata in: ${CMAKE_CURRENT_SOURCE_DIR}/package")
#plasma_install_package(package org.kde.videokit.monitor)
