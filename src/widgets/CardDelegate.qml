import QtQuick
import QtQml
import QtQuick.Controls
import QtQuick.Layouts

import org.mauikit.controls as Maui
import org.mauikit.filebrowsing as FB

Maui.ItemDelegate
{
    id: control

    implicitWidth: 200
    implicitHeight: Math.min(120, _layout.implicitHeight)

    property int cardRadius: Maui.Style.radiusV

    property bool checkable: false
    property bool checked : false
    readonly property string noteUrl: model.url || ""

    signal toggled(bool state)
    signal tagsEdited()

    draggable: true
    mouseArea.z: -1

    Drag.keys: ["text/uri-list"]
    Drag.mimeData: Drag.active ?
                       {
                           "text/uri-list": control.filterSelectedItems(model.path)
                       } : {}

Rectangle
{
    anchors.fill: parent
    color: Qt.darker(Maui.Theme.textColor)
    opacity: 0.2
    visible: control.checkable || control.checked
    radius: control.cardRadius
}

background: Rectangle
{
    color: control.isCurrentItem || control.hovered || control.containsPress ? Qt.tint(control.Maui.Theme.backgroundColor, Qt.rgba(control.Maui.Theme.highlightColor.r, control.Maui.Theme.highlightColor.g, control.Maui.Theme.highlightColor.b, 0.2)) : control.Maui.Theme.backgroundColor
    radius: control.cardRadius

    Item
    {
        id: _tagColor
        visible: model.color && model.color.length
        anchors.left: parent.left
        anchors.top: parent.top
        anchors.bottom: parent.bottom
        width: visible ? 12 : 0
        clip: true

        Rectangle
        {
            anchors.fill: parent
            anchors.rightMargin: -control.cardRadius
            color: model.color
            radius: control.cardRadius
        }
    }

    Rectangle
    {
        anchors.fill: parent
        color: "transparent"
        border.color: control.isCurrentItem || control.checked ? Maui.Theme.highlightColor : "transparent"
        radius: control.cardRadius
    }
}

Maui.Holder
{
    anchors.fill: parent
    visible: !body.visible && !title.visible
    title: i18n("Empty")
    body: i18n("Edit this note")
}

Maui.Icon
{
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    anchors.margins: Maui.Style.space.medium
    source: "love"
    color: model.color ? Qt.darker(model.color, 3) : Maui.Theme.textColor
    height: Maui.Style.iconSizes.small
    width: height
    visible: model.favorite == 1
}

CheckBox
{

    visible: control.checkable || control.checked
    anchors.margins: Maui.Style.space.medium
    anchors.right: parent.right
    anchors.bottom: parent.bottom
    Binding on checked
    {
        value: control.checked
        restoreMode: Binding.RestoreBinding
    }
    onToggled:
    {
        control.checked = state
        control.toggled(state)
    }
}

ColumnLayout
{
    id: _layout
    anchors.fill: parent
    anchors.margins: Maui.Style.space.medium
    anchors.leftMargin: _tagColor.width + Maui.Style.space.medium
    anchors.bottomMargin: tagsList.visible ? Maui.Style.space.medium + tagsList.implicitHeight + spacing : Maui.Style.space.medium
    spacing: Maui.Style.space.medium
    clip: true

    Label
    {
        id: date
        padding: 0
        visible: text.length > 0
        opacity: 0.7
        Layout.alignment: Qt.AlignLeft | Qt.AlignTop

        Layout.fillWidth: true
        text: Qt.formatDateTime(new Date(model.modified), "h:mm d MMM yyyy")
        color: Maui.Theme.textColor
        elide: Qt.ElideRight
        wrapMode: TextEdit.NoWrap
        font.family: settings.font.family
        font.weight: Font.Bold
        font.bold: true
        font.pointSize: Maui.Style.fontSizes.small
    }

    Label
    {
        id: title
        padding: 0
        visible: title.text.length > 0

        Layout.alignment: Qt.AlignLeft | Qt.AlignTop
        Layout.preferredHeight: model.preview ? parent.height * 0.4 : implicitHeight

        Layout.fillWidth: true

        text: model.title ? model.title.replace(/^#+\s*/, "") : ""
        color: Maui.Theme.textColor
        elide: Qt.ElideRight
        wrapMode: TextEdit.WrapAnywhere
        font.family: settings.font.family
        font.weight: Font.Bold
        font.bold: true
        font.pointSize: Maui.Style.fontSizes.large
        clip: true
    }

    Text
    {
        id: body
        Layout.fillHeight: true
        Layout.fillWidth: true
        padding: 0
        visible: model.content && text.length > 0
        text: model.content ? model.content.replace(/^#[^\n]*\n?/, "") : ""
        color: Maui.Theme.textColor
        wrapMode: TextEdit.WrapAnywhere
        font.family: settings.font.family
        textFormat: TextEdit.MarkdownText
        font.pointSize: Maui.Style.fontSizes.medium

    }
}

FB.TagList
{
    id: tagsList
    anchors.left: _layout.left
    anchors.right: _layout.right
    anchors.bottom: parent.bottom
    anchors.bottomMargin: Maui.Style.space.medium
    visible: count > 0
    showPlaceHolder: false
    list.urls: control.noteUrl.length > 0 ? [control.noteUrl] : []
    list.strict: false
    onTagRemoved: (index) =>
    {
        list.removeFromUrls(index)
        control.tagsEdited()
    }
}

}
