import QtQuick
import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.filebrowsing as FB

import org.maui.buho

import "../../widgets"

StackView
{
    id: control
    background: null

    property var windowRoot : null
    property var currentNote : ({})

    Action
    {
        id: _newNoteAction
        text: i18n("New Note")
        icon.name: "list-add"
        shortcut: "Ctrl+N"
        enabled: control.depth <= 1
        onTriggered: newNote()
    }

    Action
    {
        id: _pasteAction
        text: i18n("Paste")
        icon.name: "edit-paste"
        shortcut: "Ctrl+V"
        enabled: control.depth <= 1
        onTriggered: newNote(Maui.Handy.getClipboardText())
    }

    Shortcut
    {
        sequence: "Escape"
        context: Qt.WindowShortcut
        enabled: control.depth <= 1 && (_selectionbar.count > 0 || cardsView.selectionMode)
        onActivated:
        {
            _selectionbar.clear()
            cardsView.selectionMode = false
        }
    }

    property alias cardsView : cardsView

    property alias list : notesList
    property alias model : notesModel

    property alias currentIndex : cardsView.currentIndex

    readonly property Flickable flickable : currentItem.flickable

    property string currentTitle: ""

    onDepthChanged: if (depth <= 1) currentTitle = ""

    property var _pendingExport: []

    property var noteWindowsMap : (new Map())
    property bool notePerWindow : false

    function setNote(note)
    {
        if(notePerWindow)
        {
            var window
            if(noteWindowsMap.has(note.url))
            {
                window = noteWindowsMap.get(note.url)
                window.requestActivate()

            }else
            {
                console.log("Creating new noite in a new window")
                window = _editNoteWindowComponent.createObject(root, {'note': note, 'noteIndex': control.currentIndex})
                noteWindowsMap.set(note.url, window)
            }

            window.forceActiveFocus()
        }else
        {
            control.push(_editNoteComponent, {'note': note,'noteIndex': control.currentIndex})
            currentTitle = note.title || ""
            control.currentItem.editor.body.forceActiveFocus()
        }
    }

    function newNote(contents)
    {
        if(notePerWindow)
        {
            console.log("Creating new noite in a new window")
            var window = _newNoteWindowComponent.createObject(root, {'text': contents})
            window.forceActiveFocus()
        }else
        {
            currentTitle = ""
            control.push(_newNoteComponent, {'text': contents})
            control.currentItem.editor.body.forceActiveFocus()
        }
    }


    Component
    {
        id: _newNoteComponent
        NewNoteDialog
        {
            id: _note
            onTitleChanged: control.currentTitle = title
            headBar.farLeftContent: ToolButton
            {
                icon.name: "go-previous"
                onClicked:
                {
                    _note.note = _note.saveNote()
                    control.pop()
                }
            }
        }
    }

    Component
    {
        id: _newNoteWindowComponent
        Maui.ApplicationWindow
        {
            id: _window
            property alias text : _note.text

            transientParent: null

            title: _note.title
            width: control.width
            height: control.height

            NewNoteDialog
            {
                id: _note
                anchors.fill: parent
                Maui.Controls.showCSD: true
                showTitle: true

                headBar.farLeftContent: Button
                {
                    text: i18n("Save")
                    visible: (_note.document.modified || String(_note.document.fileUrl).length === 0) && _note.text.length>0
                    onClicked:
                    {
                        _note.note = _note.saveNote()
                        // _note.update()

                        console.log("The new note has been saved as", _note.note.url)
                        if(!noteWindowsMap.has(_note.note.url))
                            noteWindowsMap.set(_note.note.url, _window)
                    }
                }
            }

            Maui.PopupPage
            {
                id: _closeDialog
                property bool preventClosing : true
                headBar.visible: false

                Maui.ListItemTemplate
                {
                    Layout.fillWidth: true
                    label2.text: i18n("The note changes have not been saved. Are you sure you want to close the note?")
                    iconSource: "dialog-warning"
                    label2.wrapMode: TextEdit.WordWrap

                    iconSizeHint: 32
                    spacing: Maui.Style.space.big

                    // template.iconVisible: true
                    // standardButtons: Dialog.Save | Dialog.Discard
                }

                actions: [
                    Action
                    {
                        text: i18n("Save")
                        Maui.Controls.status: Maui.Controls.Positive
                        onTriggered:
                        {
                            _note.saveNote()
                            _closeDialog.preventClosing = false
                            _window.close()
                        }
                    },

                    Action
                    {
                        Maui.Controls.status: Maui.Controls.Negative
                        text: i18n("Discard")
                        onTriggered:
                        {
                            _closeDialog.preventClosing = false
                            _window.close()
                        }
                    }]
            }

            onClosing: (close) =>
                       {
                           if(!_closeDialog.preventClosing)
                           {
                               close.accepted = true
                               return
                           }

                           if((_note.document.modified || !FB.FM.fileExists(_note.document.fileUrl)) && _note.text.length>0)
                           {
                               _closeDialog.open()
                               close.accepted = false
                               return
                           }

                           console.log("Notes opened still", noteWindowsMap.keys(),_note.note.url )

                           noteWindowsMap.delete(_note.note.url)
                           console.log("Notes opened still", noteWindowsMap.keys(),_note.note.url )

                           close.accepted = true
                           destroy()
                       }

            function forceActiveFocus()
            {
                _note.editor.body.forceActiveFocus()
            }
        }
    }

    Component
    {
        id: _editNoteComponent
        NewNoteDialog
        {
            id: _note
            onTitleChanged: control.currentTitle = title
            headBar.farLeftContent: ToolButton
            {
                icon.name: "go-previous"
                onClicked:
                {
                    _note.saveNote()
                    control.pop()
                }
            }
        }
    }

    Component
    {
        id: _editNoteWindowComponent

        Maui.ApplicationWindow
        {
            property alias note : _note.note
            property alias noteIndex : _note.noteIndex

            width: control.width
            height: control.height
            transientParent: null

            NewNoteDialog
            {
                id: _note
                anchors.fill: parent
                Maui.Controls.showCSD: true
            }

            onClosing: (close) =>
                       {
                           _note.saveNote()
                           noteWindowsMap.delete(_note.note.url)
                           close.accepted = true
                           destroy()
                       }

            function forceActiveFocus()
            {
                _note.editor.body.forceActiveFocus()
            }
        }
    }

    Maui.InfoDialog
    {
        id: _removeNotesDialog
        implicitWidth: Maui.Style.units.gridUnit * 22
        template.iconSizeHint: 32
        template.iconVisible: true

        Binding
        {
            target: _removeNotesDialog.footer.contentItem
            property: "layoutDirection"
            value: Qt.RightToLeft
        }
        property var notes: []

        title: i18n("Delete")
        message: i18np("Are you sure you want to delete this note? This action cannot be undone.",
                       "Are you sure you want to delete these %1 notes? This action cannot be undone.", notes.length)

        template.iconSource: "user-trash"

        standardButtons: Dialog.Discard | Dialog.Cancel
        Component.onCompleted: standardButton(Dialog.Discard).text = i18n("Delete")

        onDiscarded:
        {
            var indices = []
            for (var uri of notes)
            {
                var idx = notesList.indexOfNote(uri)
                if (idx >= 0) indices.push(idx)
            }
            indices.sort(function(a, b) { return b - a })
            for (var i = 0; i < indices.length; i++)
                notesList.remove(indices[i])
            for (var uri of notes)
            {
                if (_selectionbar.contains(uri))
                    _selectionbar.removeAtUri(uri)
            }
            close()
        }

        onRejected: close()
    }

    FB.TagsDialog
    {
        id: _tagsDialog
        property var notePaths: []
        composerList.strict: false
        onTagsReady:
        {
            for (const path of notePaths)
            {
                const index = notesList.indexOfNote(path)
                if (index >= 0)
                    notesList.refreshNote(index)
            }
            _selectionbar.clear()
        }
    }

    FB.FileDialog
    {
        id: _exportDialog
        onUrlsSelected: (urls) =>
        {
            if (urls.length > 0)
            {
                var destDir = urls[0].toString()
                if (destDir.endsWith("/"))
                    destDir = destDir.slice(0, -1)
                for (var item of control._pendingExport)
                {
                    var title = (item.title || "").trim().replace(/^#+\s*/, "")
                    var safeName = title.replace(/[\/\\:*?"<>|]/g, "_").replace(/\s{2,}/g, " ").trim()
                    if (!safeName)
                        safeName = decodeURIComponent(item.path.toString().split("/").pop().replace(/\.[^.]+$/, ""))
                    FB.FM.copy([item.path], destDir + "/" + encodeURIComponent(safeName + ".md"))
                }
            }
            _selectionbar.clear()
            control._pendingExport = []
        }
    }

    initialItem: Maui.AltBrowser
    {
        id: cardsView
        background: null
        readonly property bool useSplitToolBars: height > width

        Maui.Controls.showCSD: true

        gridView.itemSize: Math.min(300, control.width* 0.4)
        gridView.cellHeight: 180

        enableLassoSelection: true

        viewType: control.width > Maui.Style.units.gridUnit * 30 ? Maui.AltBrowser.ViewType.Grid : Maui.AltBrowser.ViewType.List

        floatingFooter: cardsView.useSplitToolBars
        headBar.preferredHeight: Maui.Style.rowHeightAlt
        headBar.topPadding: Maui.Style.defaultPadding
        headBar.bottomPadding: Maui.Style.defaultPadding
        footBar.preferredHeight: Maui.Style.rowHeightAlt
        footBar.topPadding: Maui.Style.defaultPadding
        footBar.bottomPadding: Maui.Style.defaultPadding
        altHeader: Maui.Handy.isMobile && !cardsView.useSplitToolBars
        headerMargins: Maui.Style.defaultPadding
        footerMargins: cardsView.useSplitToolBars ? Maui.Style.defaultPadding : 0
        holder.visible: notesList.count === 0 || cardsView.count === 0
        holder.emoji: "view-pim-notes"
        holder.title :i18n("No notes!")
        holder.body: i18n("You can quickly create a new note")

        headBar.leftContent: [
            ToolButton
            {
                icon.name: "list-add"
                onClicked: control.newNote()
            },

            ToolSeparator
            {
                bottomPadding: 10
                topPadding: 10
            }
        ]

        headBar.middleContent: Maui.SearchField
        {
            Layout.fillWidth: true
            Layout.maximumWidth: Maui.Style.units.gridUnit * 20
            Layout.alignment: Qt.AlignCenter
            placeholderText: i18n("Search ") + control.list.count + " " + i18n("notes")
            onAccepted: control.model.filter = text
            onCleared: control.model.filter = ""
        }

        headBar.rightContent: [

            ToolSeparator
            {
                visible: cardsView.useSplitToolBars
                bottomPadding: 10
                topPadding: 10
            },

            Maui.ToolButtonMenu
            {
                visible: cardsView.useSplitToolBars
                icon.name: "overflow-menu"

                MenuItem
                {
                    text: i18n("Settings")
                    icon.name: "settings-configure"
                    onTriggered: windowRoot.openSettingsDialog()
                }

                MenuItem
                {
                    text: i18n("Shortcuts")
                    icon.name: "configure-shortcuts"
                    onTriggered: windowRoot.openShortcutsDialog()
                }

                MenuItem
                {
                    text: i18n("About")
                    icon.name: "documentinfo"
                    onTriggered: Maui.App.aboutDialog()
                }
            },

            Label
            {
                visible: !cardsView.useSplitToolBars
                text: i18n("Sort")
                font.weight: Font.DemiBold
                verticalAlignment: Text.AlignVCenter
            },

            ComboBox
            {
                id: _sortComboBox
                visible: !cardsView.useSplitToolBars
                implicitWidth: 180
                currentIndex: 0

                model: [
                    i18n("Modified (newest)"),
                    i18n("Modified (oldest)"),
                    i18n("Created (newest)"),
                    i18n("Created (oldest)"),
                    i18n("Title (A-Z)")
                ]

                readonly property var _sorts: [
                    { sort: "modified", order: Qt.DescendingOrder },
                    { sort: "modified", order: Qt.AscendingOrder  },
                    { sort: "added",    order: Qt.DescendingOrder },
                    { sort: "added",    order: Qt.AscendingOrder  },
                    { sort: "title",    order: Qt.AscendingOrder  }
                ]

                onActivated: (index) =>
                {
                    notesModel.sort = _sorts[index].sort
                    notesModel.sortOrder = _sorts[index].order
                }
            },

            ToolSeparator
            {
                visible: !cardsView.useSplitToolBars
                bottomPadding: 10
                topPadding: 10
            },

            Maui.ToolButtonMenu
            {
                visible: !cardsView.useSplitToolBars
                icon.name: "overflow-menu"

                MenuItem
                {
                    text: i18n("Settings")
                    icon.name: "settings-configure"
                    onTriggered: windowRoot.openSettingsDialog()
                }

                MenuItem
                {
                    text: i18n("Shortcuts")
                    icon.name: "configure-shortcuts"
                    onTriggered: windowRoot.openShortcutsDialog()
                }

                MenuItem
                {
                    text: i18n("About")
                    icon.name: "documentinfo"
                    onTriggered: Maui.App.aboutDialog()
                }
            }
        ]

        footerColumn: [
            Maui.ToolBar
            {
                visible: cardsView.useSplitToolBars
                width: cardsView.width
                position: ToolBar.Footer
                background: Rectangle
                {
                    color: Maui.Theme.backgroundColor
                    radius: Maui.Style.radiusV
                    border.color: Maui.Theme.alternateBackgroundColor
                    border.pixelAligned: false
                    antialiasing: true
                }

                middleContent: RowLayout
                {
                    Layout.alignment: Qt.AlignHCenter | Qt.AlignVCenter
                    spacing: Maui.Style.space.small

                    Label
                    {
                        text: i18n("Sort")
                        font.weight: Font.DemiBold
                        verticalAlignment: Text.AlignVCenter
                    }

                    ComboBox
                    {
                        implicitWidth: 180
                        currentIndex: _sortComboBox.currentIndex

                        model: _sortComboBox.model
                        readonly property var _sorts: _sortComboBox._sorts

                        onActivated: (index) =>
                        {
                            _sortComboBox.currentIndex = index
                            notesModel.sort = _sorts[index].sort
                            notesModel.sortOrder = _sorts[index].order
                        }
                    }
                }
            }
        ]

        property string typingQuery

        Maui.Chip
        {
            z: cardsView.z + 99999
            Maui.Theme.colorSet:Maui.Theme.Complementary
            visible: _typingTimer.running
            label.text: cardsView.typingQuery
            anchors.left: parent.left
            anchors.bottom: parent.bottom
            showCloseButton: false
            anchors.margins: Maui.Style.space.medium
        }

        Timer
        {
            id: _typingTimer
            interval: 250
            onTriggered:
            {
                const index = notesList.indexOfName(cardsView.typingQuery)
                if(index > -1)
                {
                    control.currentIndex = notesModel.mappedFromSource(index)
                }

                cardsView.typingQuery = ""
            }
        }

        Connections
        {
            target: cardsView.currentView
            ignoreUnknownSignals: true

            function onItemsSelected(indexes)
            {
                console.log(indexes)
                for(var index of indexes)
                    select(notesModel.get(index))
            }

            function onKeyPress(event)
            {
                const index = cardsView.currentIndex
                const item = notesModel.get(index)

                var pat = /^([a-zA-Z0-9 _-]+)$/
                if(event.count === 1 && pat.test(event.text))
                {
                    cardsView.typingQuery += event.text
                    _typingTimer.restart()
                }

                if((event.key == Qt.Key_Left || event.key == Qt.Key_Right || event.key == Qt.Key_Down || event.key == Qt.Key_Up) && (event.modifiers & Qt.ControlModifier) && (event.modifiers & Qt.ShiftModifier))
                {
                    cardsView.currentView.itemsSelected([index])
                }

                if(event.key === Qt.Key_Return)
                {
                    currentNote = item
                    setNote(currentNote)
                }
            }
        }

        model: Maui.BaseModel
        {
            id: notesModel
            list: Notes
            {
                id: notesList
            }
            sortOrder: Qt.DescendingOrder
            sort: "modified"
            recursiveFilteringEnabled: true
            sortCaseSensitivity: Qt.CaseInsensitive
            filterCaseSensitivity: Qt.CaseInsensitive
        }

        footer: Maui.SelectionBar
        {
            id: _selectionbar
            anchors.horizontalCenter: parent.horizontalCenter
            width: Math.max(0, Math.min(cardsView.width-(Maui.Style.space.medium*2), implicitWidth))

            maxListHeight: control.height - Maui.Style.space.medium
            display: ToolButton.IconOnly

            onVisibleChanged:
            {
                if(!visible)
                {
                    cardsView.selectionMode = false
                }
            }

            onExitClicked:
            {
                clear()
            }

            listDelegate: Maui.ListBrowserDelegate
            {
                height: Maui.Style.rowHeight
                width: ListView.view.width

                background: Rectangle
                {
                    color: model.color ? model.color : "transparent"
                    radius:Maui.Style.radiusV
                }

                label1.text: model.title
                template.iconVisible: false
                iconSource: "view-pim-notes"
                checkable: true
                checked: true
                onToggled: _selectionbar.removeAtIndex(index)
            }

            Action
            {
                text: i18n("Export")
                icon.name: "document-export"
                onTriggered:
                {
                    control._pendingExport = Array.from(_selectionbar.items)
                    _exportDialog.open()
                }
            }

            Action
            {
                text: i18n("Tags")
                icon.name: "tag"

                onTriggered:
                {
                    _tagsDialog.notePaths = Array.from(_selectionbar.uris)
                    _tagsDialog.composerList.urls = Array.from(_selectionbar.items).map(item => item.url)
                    _tagsDialog.open()
                }
            }
        }

        listDelegate: CardDelegate
        {
            id: _listDelegate
            width: ListView.view.width
            checkable: cardsView.selectionMode
            checked: _selectionbar.contains(model.path)
            isCurrentItem: ListView.isCurrentItem

            onTagsEdited: notesList.refreshNote(notesList.indexOfNote(model.path))

            onClicked: (mouse) =>
                       {
                           cardsView.currentView.currentIndex = index

                           if(cardsView.selectionMode || (mouse.button == Qt.LeftButton && (mouse.modifiers & Qt.ControlModifier)))
                           {
                               cardsView.currentView.itemsSelected([index])
                           }else if(Maui.Handy.singleClick)
                           {
                               currentNote = notesModel.get(index)
                               setNote(currentNote)
                           }
                       }

            onDoubleClicked:
            {
                cardsView.currentView.currentIndex = index
                if(!Maui.Handy.singleClick && !cardsView.selectionMode)
                {
                    currentNote = notesModel.get(index)
                    setNote(currentNote)
                }
            }

            onRightClicked:
            {
                cardsView.currentView.currentIndex = index
                currentNote = notesModel.get(index)
                _notesMenu.show()
            }

            onPressAndHold:
            {
                cardsView.currentView.currentIndex = index
                currentNote = notesModel.get(index)
                _notesMenu.show()
            }

            onToggled:
            {
                cardsView.currentView.currentIndex = index
                select(notesModel.get(index))
            }

            Connections
            {
                target: _selectionbar
                ignoreUnknownSignals: true

                function onUriRemoved(uri)
                {
                    if(uri === model.url)
                    {
                        _listDelegate.checked = false
                    }
                }

                function onUriAdded(uri)
                {
                    if(uri === model.url)
                    {
                        _listDelegate.checked = true
                    }
                }

                function onCleared()
                {
                    _listDelegate.checked = false
                }
            }
        }

        gridDelegate: Item
        {
            id: delegate
            width: cardsView.gridView.cellWidth
            height: cardsView.gridView.cellHeight

            property bool isCurrentItem: GridView.isCurrentItem

            CardDelegate
            {
                id: _gridDelegate
                anchors.fill: parent
                anchors.margins: Maui.Style.space.medium
                checkable: cardsView.selectionMode
                checked: _selectionbar.contains(model.path)
                isCurrentItem: parent.isCurrentItem

                onTagsEdited: notesList.refreshNote(notesList.indexOfNote(model.path))

                onClicked: (mouse) =>
                           {
                               cardsView.currentView.currentIndex = index
                               console.log(index, notesModel.mappedToSource(index), notesList.indexOfNote(model.url))

                               if(cardsView.selectionMode || (mouse.button == Qt.LeftButton && (mouse.modifiers & Qt.ControlModifier)))
                               {
                                   cardsView.currentView.itemsSelected([index])
                               }else if(Maui.Handy.singleClick)
                               {
                                   currentNote = notesModel.get(index)
                                   setNote(currentNote)
                               }
                           }

                onDoubleClicked:
                {
                    cardsView.currentView.currentIndex = index
                    if(!Maui.Handy.singleClick && !cardsView.selectionMode)
                    {
                        currentNote = notesModel.get(index)
                        setNote(currentNote)
                    }
                }

                onRightClicked:
                {
                    cardsView.currentView.currentIndex = index
                    currentNote = notesModel.get(index)
                    _notesMenu.show()
                }

                onPressAndHold:
                {
                    cardsView.currentView.currentIndex = index
                    currentNote = notesModel.get(index)
                    _notesMenu.show()
                }

                onToggled:
                {
                    cardsView.currentView.currentIndex = index
                    select(notesModel.get(index))
                }
            }

            Connections
            {
                target: _selectionbar
                ignoreUnknownSignals: true

                function onUriRemoved(uri)
                {
                    if(uri === model.url)
                    {
                        _gridDelegate.checked = false
                    }
                }

                function onUriAdded(uri)
                {
                    if(uri === model.url)
                    {
                        _gridDelegate.checked = true
                    }
                }

                function onCleared()
                {
                    _gridDelegate.checked = false
                }
            }
        }

        Maui.ContextualMenu
        {
            id: _notesMenu

            MenuItem
            {
                icon.name: "edit-select"
                text: _selectionbar.contains(currentNote.path) ? i18n("Deselect") : i18n("Select")
                onTriggered:
                {
                    cardsView.selectionMode = true
                    select(currentNote)
                }
            }

            MenuItem
            {
                icon.name: "edit-delete"
                text: i18n("Delete")
                Maui.Controls.status: Maui.Controls.Negative
                onTriggered:
                {
                    _removeNotesDialog.notes = [currentNote.path]
                    _notesMenu.close()
                    _removeNotesDialog.open()
                }
            }

            MenuSeparator {}

            ColorsBar
            {
                id: colorBar
                padding: control.padding
                width: parent.width
                currentColor: currentNote.color || ""
                onColorPicked:
                {
                    notesList.update(({"color": color}), notesModel.mappedToSource(cardsView.currentIndex))
                    _notesMenu.close()
                }
            }
        }
    }

    function select(item)
    {
        if(_selectionbar.contains(item.path))
        {
            _selectionbar.removeAtUri(item.path)
        }else
        {
            _selectionbar.append(item.path, item)

        }
    }
}
