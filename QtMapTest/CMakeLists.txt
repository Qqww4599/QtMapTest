cmake_minimum_required(VERSION 3.16)

project(QtMapTest VERSION 0.1 LANGUAGES CXX)

set(CMAKE_CXX_STANDARD_REQUIRED ON)

find_package(Qt6 6.8 REQUIRED COMPONENTS Quick)

qt_standard_project_setup(REQUIRES 6.8)

qt_add_executable(appQtMapTest
    main.cpp
)

qt_add_qml_module(appQtMapTest
    URI QtMapTest
    VERSION 1.0
    QML_FILES
        Main.qml
        MapView.qml
        TelemetryPanel.qml
        ConnectionDialog.qml
)

set_target_properties(appQtMapTest PROPERTIES
    MACOSX_BUNDLE_BUNDLE_VERSION ${PROJECT_VERSION}
    MACOSX_BUNDLE_SHORT_VERSION_STRING ${PROJECT_VERSION_MAJOR}.${PROJECT_VERSION_MINOR}
    MACOSX_BUNDLE TRUE
    WIN32_EXECUTABLE TRUE
)

target_link_libraries(appQtMapTest
    PRIVATE Qt6::Quick
)

include(GNUInstallDirs)
install(TARGETS appQtMapTest
    BUNDLE DESTINATION .
    LIBRARY DESTINATION ${CMAKE_INSTALL_LIBDIR}
    RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
)
