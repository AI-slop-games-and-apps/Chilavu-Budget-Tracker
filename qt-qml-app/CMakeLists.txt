cmake_minimum_required(VERSION 3.21)
project(chilavu-budget-tracker VERSION 1.0.0 LANGUAGES C CXX)

set(CMAKE_CXX_STANDARD 20)
set(CMAKE_CXX_STANDARD_REQUIRED ON)
set(CMAKE_AUTOMOC ON)
set(CMAKE_POSITION_INDEPENDENT_CODE ON)

find_package(Qt6 6.5 REQUIRED COMPONENTS
    Core
    Gui
    Qml
    Quick
    QuickControls2
)

qt_standard_project_setup(REQUIRES 6.5)

if(POLICY QTP0001)
    qt_policy(SET QTP0001 NEW)
endif()
if(POLICY QTP0004)
    qt_policy(SET QTP0004 NEW)
endif()

set(CHILAVU_QML_FILES
    qml/Main.qml
    qml/components/AppIcon.qml
    qml/components/AppButton.qml
    qml/components/AppSwitch.qml
    qml/components/TopBar.qml
    qml/components/MobileBottomNav.qml
    qml/components/CategoryFilterBar.qml
    qml/components/WeeklyBarChart.qml
    qml/components/AnalysisLineChart.qml
    qml/components/CalendarPicker.qml
    qml/components/NumericKeypad.qml
    qml/components/InitialSetupDialog.qml
    qml/components/AddExpenseDialog.qml
    qml/components/SettingsDialog.qml
    qml/views/OverviewView.qml
    qml/views/MonthView.qml
    qml/views/AnalysisView.qml
)

# Flatten QML resource aliases into the Chilavu module root so all components
# resolve consistently across Qt 6.5, Qt 6.8 (Debian Trixie), and Qt 6.9 (Android).
foreach(qml_file IN LISTS CHILAVU_QML_FILES)
    get_filename_component(qml_basename "${qml_file}" NAME)
    set_source_files_properties("${qml_file}" PROPERTIES QT_RESOURCE_ALIAS "${qml_basename}")
endforeach()

qt_add_executable(chilavu_app
    src/main.cpp
    src/logic/BudgetLogic.cpp
    src/services/StorageService.cpp
)

target_include_directories(chilavu_app PRIVATE
    ${CMAKE_CURRENT_SOURCE_DIR}/src/logic
    ${CMAKE_CURRENT_SOURCE_DIR}/src/services
)

qt_add_qml_module(chilavu_app
    URI Chilavu
    VERSION 1.0
    SOURCES
        src/logic/ThemeManager.h
        src/logic/ThemeManager.cpp
        src/logic/BudgetController.h
        src/logic/BudgetController.cpp
    QML_FILES
        ${CHILAVU_QML_FILES}
)

target_link_libraries(chilavu_app PRIVATE
    Qt6::Core
    Qt6::Gui
    Qt6::Qml
    Qt6::Quick
    Qt6::QuickControls2
)

if(ANDROID)
    set_target_properties(chilavu_app PROPERTIES
        QT_ANDROID_PACKAGE_SOURCE_DIR "${CMAKE_CURRENT_SOURCE_DIR}/android"
        QT_ANDROID_PACKAGE_NAME "org.chilavu.budgettracker"
        QT_ANDROID_VERSION_NAME "${PROJECT_VERSION}"
        QT_ANDROID_VERSION_CODE 1
        QT_ANDROID_MIN_SDK_VERSION 26
        QT_ANDROID_TARGET_SDK_VERSION 35
    )
elseif(UNIX AND NOT APPLE)
    set_target_properties(chilavu_app PROPERTIES
        OUTPUT_NAME "chilavu-budget-tracker"
    )
    include(GNUInstallDirs)
    install(TARGETS chilavu_app
        RUNTIME DESTINATION ${CMAKE_INSTALL_BINDIR}
    )
    install(FILES packaging/org.chilavu.budgettracker.desktop
        DESTINATION ${CMAKE_INSTALL_DATADIR}/applications
    )
    install(FILES packaging/chilavu-budget-tracker.svg
        DESTINATION ${CMAKE_INSTALL_DATADIR}/icons/hicolor/scalable/apps
    )
endif()

if(NOT ANDROID)
    find_package(Qt6 COMPONENTS Test QUIET)
    if(Qt6Test_FOUND)
        enable_testing()

        qt_add_executable(tst_budget_logic
            tests/tst_budget_logic.cpp
            src/logic/BudgetLogic.cpp
        )
        target_include_directories(tst_budget_logic PRIVATE
            ${CMAKE_CURRENT_SOURCE_DIR}/src/logic
        )
        target_link_libraries(tst_budget_logic PRIVATE
            Qt6::Core
            Qt6::Test
        )
        add_test(NAME tst_budget_logic COMMAND tst_budget_logic)

        qt_add_executable(tst_theme_manager
            tests/tst_theme_manager.cpp
            src/logic/ThemeManager.cpp
        )
        target_include_directories(tst_theme_manager PRIVATE
            ${CMAKE_CURRENT_SOURCE_DIR}/src/logic
        )
        target_link_libraries(tst_theme_manager PRIVATE
            Qt6::Core
            Qt6::Gui
            Qt6::Qml
            Qt6::QuickControls2
            Qt6::Test
        )
        add_test(NAME tst_theme_manager COMMAND tst_theme_manager)

        add_test(NAME tst_qml_smoke COMMAND chilavu_app --smoke-test)
        set_tests_properties(tst_qml_smoke PROPERTIES
            ENVIRONMENT "QT_QPA_PLATFORM=offscreen"
        )
    endif()
endif()
