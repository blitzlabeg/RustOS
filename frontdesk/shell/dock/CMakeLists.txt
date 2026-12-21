# SPDX-License-Identifier: GPL-3.0-or-later
qt_add_library(frontdesk-shell-dock STATIC)
qt_add_qml_module(frontdesk-shell-dock
    URI FrontDesk.Dock
    VERSION 1.0
    QML_FILES
        Dock.qml
        DockAppPicker.qml
        DockEntry.qml
        DockGlyph.qml
        DockOverflowPopover.qml
        DockStackPopover.qml
        DockTrashEmptyPopover.qml
        DockWindowChooser.qml
)
target_link_libraries(frontdesk-shell-dock PUBLIC
    Qt6::Core Qt6::Gui Qt6::Quick
    frontdesk-design-systemplugin
)

df_qml_lint(shell-dock Dock.qml DockAppPicker.qml DockEntry.qml DockGlyph.qml DockOverflowPopover.qml DockStackPopover.qml DockTrashEmptyPopover.qml DockWindowChooser.qml)
