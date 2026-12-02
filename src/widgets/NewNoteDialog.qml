import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.filebrowsing as FB
import org.mauikit.texteditor as TE

Maui.Page
{
    id: control
    background: null

    property alias editor: _editor
    property alias document: _editor.document

    property string tagColor: note.color ? note.color : "transparent"
    property var note : ({})
    property int noteIndex : -1
    title: text.split("\n")[0]
    showTitle: false

    property alias text: _editor.text
    readonly property bool useSplitToolBars: control.height > control.width

    signal noteSaved(var note, int noteIndex)
    floatingFooter: control.useSplitToolBars
    headerMargins: Maui.Style.defaultPadding
    footerMargins: control.useSplitToolBars ? Maui.Style.defaultPadding : 0
    headBar.preferredHeight: Maui.Style.rowHeightAlt
    headBar.topPadding: Maui.Style.defaultPadding
    headBar.bottomPadding: Maui.Style.defaultPadding
    footBar.preferredHeight: Maui.Style.rowHeightAlt
    footBar.topPadding: Maui.Style.defaultPadding
    footBar.bottomPadding: Maui.Style.defaultPadding

    Action
    {
        id: _boldAction
        icon.name: "format-text-bold"
        shortcut: "Ctrl+B"
        onTriggered: control.wrapSelection("**", "**")
    }

    Action
    {
        id: _italicAction
        icon.name: "format-text-italic"
        shortcut: "Ctrl+I"
        onTriggered: control.wrapSelection("*", "*")
    }

    Action
    {
        id: _underlineAction
        icon.name: "format-text-underline"
        shortcut: "Ctrl+U"
        onTriggered: control.wrapSelection("<u>", "</u>")
    }

    Action
    {
        id: _linkAction
        icon.name: "insert-link"
        shortcut: "Ctrl+L"
        onTriggered:
        {
            _linkText.text = _editor.body.selectedText
            _linkUrl.text = ""
            _linkDialog.open()
        }
    }

    Action
    {
        id: _imageAction
        icon.name: "insert-image"
        shortcut: "Ctrl+Shift+I"
        onTriggered: _imagePicker.open()
    }

    Action
    {
        id: _orderedListAction
        icon.name: "format-list-ordered"
        shortcut: "Ctrl+Shift+7"
        onTriggered: control.prefixLine("1. ")
    }

    Action
    {
        id: _unorderedListAction
        icon.name: "format-list-unordered"
        shortcut: "Ctrl+Shift+8"
        onTriggered: control.prefixLine("- ")
    }

    Action
    {
        id: _clearFormatAction
        icon.name: "edit-clear"
        shortcut: "Ctrl+Shift+0"
        onTriggered: control.clearFormat()
    }

    Action
    {
        id: _previewAction
        icon.name: control.height > control.width ? "view-split-top-bottom" : "view-split-left-right"
        checkable: true
        checked: settings.preview
        shortcut: "F9"
        onTriggered: settings.preview = checked
    }

    Action
    {
        id: _findAction
        icon.name: "edit-find"
        checkable: true
        shortcut: "Ctrl+F"
        onTriggered: editor.showFindBar = !editor.showFindBar
    }

    headBar.visible: !editor.body.readOnly
    headBar.leftContent: [

        ToolSeparator
        {
            bottomPadding: 10
            topPadding: 10
        },

        ToolButton
        {
            action: _boldAction
        },

        ToolButton
        {
            action: _italicAction
        },

        ToolButton
        {
            action: _underlineAction
        },

        ComboBox
        {
            visible: !control.useSplitToolBars
            model: [i18n("Body"), i18n("Heading 1"), i18n("Heading 2"), i18n("Heading 3"), i18n("Heading 4")]
            onActivated: (index) => control.setHeading(index)
        },

        ToolSeparator
        {
            visible: !control.useSplitToolBars
            bottomPadding: 10
            topPadding: 10
        },

        ToolButton
        {
            visible: !control.useSplitToolBars
            action: _linkAction
        },

        ToolButton
        {
            visible: !control.useSplitToolBars
            action: _imageAction
        },

        ToolSeparator
        {
            visible: !control.useSplitToolBars
            bottomPadding: 10
            topPadding: 10
        },

        ToolButton
        {
            visible: !control.useSplitToolBars
            action: _orderedListAction
        },

        ToolButton
        {
            visible: !control.useSplitToolBars
            action: _unorderedListAction
        },

        ToolSeparator
        {
            visible: !control.useSplitToolBars
            bottomPadding: 10
            topPadding: 10
        },

        ToolButton
        {
            visible: !control.useSplitToolBars
            action: _clearFormatAction
        }
    ]

    headBar.rightContent: [

        ToolButton
        {
            action: _previewAction
        },

        ToolSeparator
        {
            bottomPadding: 10
            topPadding: 10
        },

        ToolButton
        {
            action: _findAction
        }
    ]

    footBar.visible: !editor.body.readOnly && control.useSplitToolBars
    footBar.leftContent: [

        ToolButton
        {
            action: _linkAction
        },

        ToolButton
        {
            action: _imageAction
        },

        ToolSeparator
        {
            bottomPadding: 10
            topPadding: 10
        },

        ToolButton
        {
            action: _orderedListAction
        },

        ToolButton
        {
            action: _unorderedListAction
        },

        ToolSeparator
        {
            bottomPadding: 10
            topPadding: 10
        },

        ComboBox
        {
            model: [i18n("Body"), i18n("Heading 1"), i18n("Heading 2"), i18n("Heading 3"), i18n("Heading 4")]
            onActivated: (index) => control.setHeading(index)
        }
    ]

    footBar.rightContent: [
        ToolButton
        {
            action: _clearFormatAction
        }
    ]

    Dialog
    {
        id: _linkDialog
        parent: Overlay.overlay
        anchors.centerIn: parent
        title: i18n("Insert Link")
        width: Math.min(Maui.Style.units.gridUnit * 25, control.width * 0.8)
        standardButtons: Dialog.Ok | Dialog.Cancel

        ColumnLayout
        {
            width: parent.width
            spacing: Maui.Style.space.medium

            TextField
            {
                id: _linkText
                Layout.fillWidth: true
                placeholderText: i18n("Link text")
            }

            TextField
            {
                id: _linkUrl
                Layout.fillWidth: true
                placeholderText: i18n("https://...")
                inputMethodHints: Qt.ImhUrlCharactersOnly
            }
        }

        onAccepted:
        {
            var linkText = _linkText.text.length > 0 ? _linkText.text : _linkUrl.text
            var markdown = "[" + linkText + "](" + _linkUrl.text + ")"
            var body = _editor.body
            if (body.selectedText.length > 0)
                body.remove(body.selectionStart, body.selectionEnd)
            body.insert(body.cursorPosition, markdown)
        }
    }

    FB.FileDialog
    {
        id: _imagePicker
        singleSelection: true
        onUrlsSelected: (urls) =>
        {
            if (urls.length > 0)
            {
                var path = urls[0].toString()
                var altText = path.split("/").pop()
                _editor.body.insert(_editor.body.cursorPosition, "![" + altText + "](" + path + ")")
            }
        }
    }

    Maui.SplitView
    {
        anchors.fill: parent
        orientation: control.height > control.width ? Qt.Vertical : Qt.Horizontal
        background: null
        clip: true

        Maui.SplitViewItem
        {
            background: null
            padding: 0
            autoClose: false
            minimumHeight: minimumWidth
            SplitView.fillWidth: control.height <= control.width
            SplitView.fillHeight: control.height > control.width
            SplitView.minimumHeight: control.height > control.width ? minimumHeight : 0

            TE.SimpleTextEditor
            {
                id: _editor
                anchors.fill: parent

                Maui.Theme.backgroundColor: settings.editorBackgroundColor || control.Maui.Theme.backgroundColor

                fileUrl: control.note.url
                showLineNumbers: false
                document.autoReload: settings.autoReload
                document.autoSave: settings.autoSave
                body.font: settings.font
                body.color: settings.editorTextColor || Maui.Theme.textColor
                document.theme: settings.editorTheme
                document.enableSyntaxHighlighting: true
                document.formatName: "Markdown"
                body.placeholderText: i18n("Title\nBody")

                Rectangle
                {
                    anchors.bottom: parent.bottom
                    anchors.left: parent.left
                    anchors.right: parent.right
                    color: control.tagColor
                    height: 12
                }

                Timer
                {
                    id: _notifyTimer
                    running: false
                    interval: 2500
                }

                Maui.Chip
                {
                    anchors.top: parent.top
                    anchors.right: parent.right
                    anchors.margins: Maui.Style.space.big
                    visible: _notifyTimer.running
                    label.text: i18n("Note saved")
                    iconSource: "document-save"
                    Maui.Theme.backgroundColor: "yellow"
                }

                Connections
                {
                    target: control.document
                    function onFileSaved()
                    {
                        console.log("NOTE SAVED")
                        _notifyTimer.start()
                    }
                }

                Maui.ContextualMenu
                {
                    id: _editorContextMenu

                    MenuItem
                    {
                        text: i18n("Copy")
                        icon.name: "edit-copy"
                        enabled: _editor.body.selectedText.length > 0
                        onTriggered: _editor.body.copy()
                    }

                    MenuItem
                    {
                        text: i18n("Cut")
                        icon.name: "edit-cut"
                        enabled: !_editor.body.readOnly && _editor.body.selectedText.length > 0
                        onTriggered: _editor.body.cut()
                    }

                    MenuItem
                    {
                        text: i18n("Paste")
                        icon.name: "edit-paste"
                        enabled: !_editor.body.readOnly
                        onTriggered: _editor.body.paste()
                    }
                }

                TapHandler
                {
                    parent: _editor.body
                    acceptedButtons: Qt.RightButton
                    onTapped: (eventPoint) => _editorContextMenu.popup(eventPoint.position.x, eventPoint.position.y)
                }
            }
        }

        Maui.SplitViewItem
        {
            background: null
            padding: 0
            visible: _previewAction.checked
            autoClose: false
            minimumHeight: minimumWidth
            SplitView.preferredWidth: control.height <= control.width ? parent.width / 2 : 0
            SplitView.preferredHeight: control.height > control.width ? parent.height / 2 : 0
            SplitView.minimumWidth: (control.height <= control.width && visible) ? minimumWidth : 0
            SplitView.minimumHeight: (control.height > control.width && visible) ? minimumHeight : 0

            ScrollView
            {
                id: _previewPane
                anchors.fill: parent
                clip: true
                Maui.Theme.colorSet: Maui.Theme.View
                Maui.Theme.inherit: false
                background: Rectangle
                {
                    color: Maui.Theme.backgroundColor
                }

                TextEdit
                {
                    width: _previewPane.width
                    padding: Maui.Style.defaultPadding
                    text: _editor.text
                    textFormat: TextEdit.MarkdownText
                    readOnly: true
                    wrapMode: TextEdit.WrapAtWordBoundaryOrAnywhere
                    color: Maui.Theme.textColor
                    selectionColor: Maui.Theme.highlightColor
                    selectedTextColor: Maui.Theme.highlightedTextColor
                    font: settings.font
                }
            }
        }
    }

    // Wraps the selected text with before/after markers.
    // If nothing is selected, inserts markers with cursor placed between them.
    function wrapSelection(before, after)
    {
        var body = _editor.body
        if (body.selectedText.length > 0)
        {
            var selected = body.selectedText
            var start = body.selectionStart
            body.remove(body.selectionStart, body.selectionEnd)
            body.insert(start, before + selected + after)
        }
        else
        {
            var pos = body.cursorPosition
            body.insert(pos, before + after)
            body.cursorPosition = pos + before.length
        }
    }

    // Toggles a line prefix (e.g. "- " or "1. ") on the current line.
    function prefixLine(prefix)
    {
        var body = _editor.body
        var pos = body.cursorPosition
        var lineStart = body.text.lastIndexOf('\n', pos - 1) + 1

        if (body.text.substring(lineStart, lineStart + prefix.length) === prefix)
            body.remove(lineStart, lineStart + prefix.length)
        else
            body.insert(lineStart, prefix)
    }

    // Sets the heading level (1–4) on the current line, or removes it when level is 0.
    function setHeading(level)
    {
        var body = _editor.body
        var text = body.text
        var pos = body.cursorPosition
        var lineStart = text.lastIndexOf('\n', pos - 1) + 1
        var lineEnd = text.indexOf('\n', pos)
        if (lineEnd === -1) lineEnd = text.length

        var stripped = text.substring(lineStart, lineEnd).replace(/^#+\s*/, "")
        var newLine = level > 0 ? "#".repeat(level) + " " + stripped : stripped

        body.remove(lineStart, lineEnd)
        body.insert(lineStart, newLine)
    }

    // Removes inline Markdown markers from the selection, or clears line-level
    // formatting (headings, list prefixes) when nothing is selected.
    function clearFormat()
    {
        var body = _editor.body
        if (body.selectedText.length > 0)
        {
            var start = body.selectionStart
            var cleaned = body.selectedText
                .replace(/\*\*(.*?)\*\*/g, "$1")
                .replace(/`([^`]*)`/g, "$1")
                .replace(/\*(.*?)\*/g, "$1")
                .replace(/_(.*?)_/g, "$1")
                .replace(/~~(.*?)~~/g, "$1")
                .replace(/<u>(.*?)<\/u>/g, "$1")
            body.remove(body.selectionStart, body.selectionEnd)
            body.insert(start, cleaned)
        }
        else
        {
            setHeading(0)
        }
    }

    function update()
    {
        _editor.fileUrl = Qt.binding(() => { return control.note.url })
    }

    function clear()
    {
        _editor.body.clear()
        control.note = ({})
    }

    function packNote()
    {
        var note = ({})
        const content = _editor.body.text
        if (content.length > 0)
        {
            note = {
                url: _editor.fileUrl,
                content: content,
                format: ".md"
            }

            if (control.tagColor !== "transparent")
            {
                note["color"] = control.tagColor
            }
        }
        return note
    }

    function saveNote()
    {
        if (FB.FM.fileExists(document.fileUrl))
        {
            if (document.modified)
            {
                console.log("Saving a new note but existing file", document.fileUrl)
                document.saveAs(document.fileUrl)
            }

            console.log("trying to update note in the main model", noteIndex, notesModel.mappedToSource(noteIndex))
            list.update(packNote(), notesModel.mappedToSource(noteIndex))
            return packNote()
        }
        else
        {
            return list.insert(packNote())
        }
    }
}
