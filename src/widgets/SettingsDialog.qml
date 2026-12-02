import QtQuick

import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.texteditor as TE

Maui.SettingsDialog
{
    id: control

    Component
    {
        id:_fontPageComponent

        Maui.SettingsPage
        {
            title: i18n("Font")

            Maui.FontPicker
            {
                Layout.fillWidth: true
                showStyle: false

                mfont: settings.font

                onFontModified:
                {
                    settings.font = font
                }
            }
        }
    }

    Component
    {
        id: _colorSchemesPageComponent

        TE.ColorSchemesPage
        {
            backgroundColor: settings.editorBackgroundColor || Maui.Theme.backgroundColor
            currentTheme: settings.editorTheme
            onCurrentThemeChanged: settings.editorTheme = currentTheme
            onColorsPicked: (background, text) =>
            {
                settings.editorBackgroundColor = background
                settings.editorTextColor = text
            }
        }
    }

    Maui.SectionGroup
    {
        title: i18n("Editor")

        Maui.FlexSectionItem
        {
            label1.text:  i18n("Auto Save")
            label2.text: i18n("Auto saves your file every few seconds")
            Switch
            {
                checkable: true
                checked: settings.autoSave
                onToggled: settings.autoSave = !settings.autoSave
            }
        }

        Maui.FlexSectionItem
        {
            label1.text:  i18n("Auto Reload")
            label2.text: i18n("Auto reload the text on external changes.")
            Switch
            {
                checkable: true
                checked: settings.autoReload
                onToggled: settings.autoReload = !settings.autoReload
            }
        }

        Maui.FlexSectionItem
        {
            label1.text: i18n("Color Scheme")
            label2.text: i18n("Configure the color scheme of the editor.")

            ToolButton
            {
                checkable: true
                onToggled: control.addPage(_colorSchemesPageComponent)
                icon.name: "go-next"
            }
        }

        Maui.FlexSectionItem
        {
            label1.text: i18n("Font")
            label2.text: i18n("Font family and size.")

            ToolButton
            {
                checkable: true
                icon.name: "go-next"
                onToggled: control.addPage(_fontPageComponent)
            }
        }
    }
}
