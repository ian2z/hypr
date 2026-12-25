import QtQuick
import QtQuick.Layouts
import Quickshell.Bluetooth
import "../style"
import "../services"

Rectangle {
    id: root

    property bool isOpen: false
    signal closeRequested()

    width: 340
    height: mainCol.implicitHeight + 28
    radius: 24
    color: Theme.backgroundTransparent
    border.color: Theme.primary
    border.width: 1
    clip: true

    visible: opacity > 0.01
    opacity: isOpen ? 1.0 : 0.0
    scale: isOpen ? 1.0 : 0.94
    transformOrigin: Item.TopLeft

    Behavior on opacity {
        NumberAnimation { duration: 220; easing.type: Easing.OutQuint }
    }
    Behavior on scale {
        NumberAnimation { duration: 260; easing.type: Easing.OutQuint }
    }
    Behavior on height {
        NumberAnimation { duration: 240; easing.type: Easing.OutQuint }
    }

    // Absorve cliques dentro do painel lateral para não disparar o dismissArea
    MouseArea {
        anchors.fill: parent
        acceptedButtons: Qt.AllButtons
        hoverEnabled: true
    }

    ColumnLayout {
        id: mainCol
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: 14
        spacing: 10

        // Cabeçalho do Menu Bluetooth
        RowLayout {
            Layout.fillWidth: true
            spacing: 8

            Rectangle {
                Layout.preferredWidth: 30
                Layout.preferredHeight: 30
                radius: 9
                color: SystemService.btEnabled ? Theme.primary : Theme.surface

                Text {
                    anchors.centerIn: parent
                    text: SystemService.btEnabled ? "" : "󰂲"
                    font.family: Theme.fontFamily
                    font.pixelSize: 15
                    color: SystemService.btEnabled ? Theme.textOnPrimary : Theme.textMuted
                }
            }

            ColumnLayout {
                Layout.fillWidth: true
                spacing: 0

                Text {
                    text: "Bluetooth"
                    font.family: Theme.fontFamily
                    font.pixelSize: 12
                    font.bold: true
                    color: Theme.text
                }

                Text {
                    text: {
                        if (!SystemService.btEnabled) return "Adapter off"
                        if (SystemService.btScanning) return "Scanning for devices..."
                        var count = SystemService.pairedBtDevices.length
                        return count === 1 ? "1 paired device" : (count + " paired devices")
                    }
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: SystemService.btScanning ? Theme.primary : Theme.textSubtle
                }
            }

            // Botão Escanear / Parar
            Rectangle {
                Layout.preferredHeight: 28
                Layout.preferredWidth: scanRow.implicitWidth + 16
                radius: 8
                color: {
                    if (SystemService.btScanning) return Theme.primary
                    return scanMouse.containsMouse ? Theme.surfaceActive : Theme.surface
                }
                border.width: 1
                border.color: SystemService.btScanning ? Theme.primary : Theme.borderSubtle

                Behavior on color { ColorAnimation { duration: 140 } }

                RowLayout {
                    id: scanRow
                    anchors.centerIn: parent
                    spacing: 5

                    Text {
                        id: scanIcon
                        text: SystemService.btScanning ? "󰑐" : "󰍉"
                        font.family: Theme.fontFamily
                        font.pixelSize: 12
                        color: SystemService.btScanning ? Theme.textOnPrimary : Theme.primary

                        RotationAnimation on rotation {
                            from: 0
                            to: 360
                            duration: 1100
                            loops: Animation.Infinite
                            running: SystemService.btScanning && root.visible
                            onRunningChanged: {
                                if (!running) scanIcon.rotation = 0
                            }
                        }
                    }

                    Text {
                        text: SystemService.btScanning ? "Stop" : "Scan"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                        color: SystemService.btScanning ? Theme.textOnPrimary : Theme.text
                    }
                }

                MouseArea {
                    id: scanMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SystemService.toggleBluetoothScan()
                }
            }

            // Botão Fechar Menu
            Rectangle {
                Layout.preferredWidth: 28
                Layout.preferredHeight: 28
                radius: 8
                color: closeMouse.containsMouse ? Theme.surfaceActive : "transparent"

                Text {
                    anchors.centerIn: parent
                    text: "󰅖"
                    font.family: Theme.fontFamily
                    font.pixelSize: 13
                    color: closeMouse.containsMouse ? Theme.primary : Theme.textMuted
                }

                MouseArea {
                    id: closeMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: {
                        SystemService.stopBluetoothScan()
                        root.closeRequested()
                    }
                }
            }
        }

        // Divisor sutil
        Rectangle {
            Layout.fillWidth: true
            height: 1
            color: Theme.borderSubtle
        }

        // Estado: Bluetooth Desligado
        RowLayout {
            visible: !SystemService.btEnabled
            Layout.fillWidth: true
            spacing: 10

            Text {
                text: "Turn on Bluetooth to connect or pair devices."
                font.family: Theme.fontFamily
                font.pixelSize: 11
                color: Theme.textSubtle
                wrapMode: Text.WordWrap
                Layout.fillWidth: true
            }

            Rectangle {
                Layout.preferredHeight: 28
                Layout.preferredWidth: enableLbl.implicitWidth + 18
                radius: 8
                color: enableMouse.containsMouse ? Theme.accent : Theme.primary

                Text {
                    id: enableLbl
                    anchors.centerIn: parent
                    text: "Turn On"
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    font.bold: true
                    color: Theme.textOnPrimary
                }

                MouseArea {
                    id: enableMouse
                    anchors.fill: parent
                    hoverEnabled: true
                    cursorShape: Qt.PointingHandCursor
                    onClicked: SystemService.toggleBluetooth()
                }
            }
        }

        // Lista Rolável de Dispositivos (Pareados + Disponíveis)
        Flickable {
            id: devicesFlick
            visible: SystemService.btEnabled
            Layout.fillWidth: true
            Layout.preferredHeight: Math.min(devicesCol.implicitHeight, 320)
            contentWidth: width
            contentHeight: devicesCol.implicitHeight
            clip: true
            boundsBehavior: Flickable.StopAtBounds

            ColumnLayout {
                id: devicesCol
                width: devicesFlick.width
                spacing: 6

                // -------------------------------------------------------------
                // SEÇÃO 1: DISPOSITIVOS PAREADOS
                // -------------------------------------------------------------
                Text {
                    text: "Paired"
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    font.bold: true
                    color: Theme.textSubtle
                }

                Text {
                    visible: SystemService.pairedBtDevices.length === 0
                    text: "No paired devices."
                    font.family: Theme.fontFamily
                    font.pixelSize: 11
                    color: Theme.textSubtle
                    Layout.leftMargin: 4
                    Layout.bottomMargin: 4
                }

                Repeater {
                    model: SystemService.pairedBtDevices

                    Rectangle {
                        id: pairedRow
                        required property var modelData
                        readonly property bool isConnected: modelData ? modelData.connected : false
                        readonly property bool isBusy: modelData
                            ? (modelData.state === BluetoothDeviceState.Connecting || modelData.state === BluetoothDeviceState.Disconnecting)
                            : false
                        readonly property string batText: SystemService.btDeviceBatteryText(modelData)

                        Layout.fillWidth: true
                        implicitHeight: 42
                        radius: Theme.radiusSmall
                        color: {
                            if (pairedMouse.containsMouse) return Theme.surfaceActive
                            return isConnected ? Theme.surface : "transparent"
                        }
                        border.width: isConnected ? 1 : 0
                        border.color: Theme.primary

                        Behavior on color { ColorAnimation { duration: 120 } }

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            // Ícone do Dispositivo
                            Text {
                                text: SystemService.btDeviceIcon(pairedRow.modelData)
                                font.family: Theme.fontFamily
                                font.pixelSize: 15
                                color: pairedRow.isConnected ? Theme.primary : Theme.textMuted
                            }

                            // Nome + Status / Bateria
                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    text: pairedRow.modelData
                                        ? (pairedRow.modelData.name || pairedRow.modelData.deviceName || pairedRow.modelData.address)
                                        : ""
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    font.bold: pairedRow.isConnected
                                    color: pairedRow.isConnected ? Theme.text : Theme.textMuted
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: {
                                        if (pairedRow.modelData && pairedRow.modelData.state === BluetoothDeviceState.Connecting) return "Connecting..."
                                        if (pairedRow.modelData && pairedRow.modelData.state === BluetoothDeviceState.Disconnecting) return "Disconnecting..."
                                        if (pairedRow.isConnected) {
                                            return pairedRow.batText !== "" ? ("Connected • " + pairedRow.batText) : "Connected"
                                        }
                                        return "Disconnected"
                                    }
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 9
                                    color: pairedRow.isConnected ? Theme.green : (pairedRow.isBusy ? Theme.primary : Theme.textSubtle)
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            // Botão Conectar / Desconectar
                            Rectangle {
                                Layout.preferredHeight: 24
                                Layout.preferredWidth: connLbl.implicitWidth + 14
                                radius: 7
                                color: {
                                    if (connMouse.containsMouse) {
                                        return pairedRow.isConnected ? Theme.red : Theme.primary
                                    }
                                    return pairedRow.isConnected ? Theme.surfaceActive : Theme.surface
                                }
                                border.width: 1
                                border.color: pairedRow.isConnected ? Theme.border : Theme.borderSubtle
                                z: 2

                                Text {
                                    id: connLbl
                                    anchors.centerIn: parent
                                    text: {
                                        if (pairedRow.isBusy) return "..."
                                        return pairedRow.isConnected ? "Disconnect" : "Connect"
                                    }
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.bold: true
                                    color: connMouse.containsMouse ? Theme.textOnPrimary : Theme.text
                                }

                                MouseArea {
                                    id: connMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: SystemService.toggleBluetoothDevice(pairedRow.modelData)
                                }
                            }

                            // Botão Esquecer / Remover Dispositivo
                            Rectangle {
                                Layout.preferredWidth: 24
                                Layout.preferredHeight: 24
                                radius: 7
                                color: forgetMouse.containsMouse ? Theme.red : "transparent"
                                z: 2

                                Text {
                                    anchors.centerIn: parent
                                    text: "󰆴"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 13
                                    color: forgetMouse.containsMouse ? Theme.textOnPrimary : Theme.textSubtle
                                }

                                MouseArea {
                                    id: forgetMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: SystemService.forgetBluetoothDevice(pairedRow.modelData)
                                }
                            }
                        }

                        // Clicar na linha também alterna conectar/desconectar
                        MouseArea {
                            id: pairedMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SystemService.toggleBluetoothDevice(pairedRow.modelData)
                        }
                    }
                }

                // -------------------------------------------------------------
                // SEÇÃO 2: DISPOSITIVOS DISPONÍVEIS (PAREAMENTO)
                // -------------------------------------------------------------
                Rectangle {
                    visible: SystemService.btScanning || SystemService.availableBtDevices.length > 0
                    Layout.fillWidth: true
                    Layout.topMargin: 4
                    height: 1
                    color: Theme.borderSubtle
                }

                RowLayout {
                    visible: SystemService.btScanning || SystemService.availableBtDevices.length > 0
                    Layout.fillWidth: true
                    Layout.topMargin: 2

                    Text {
                        text: "Available devices"
                        font.family: Theme.fontFamily
                        font.pixelSize: 10
                        font.bold: true
                        color: Theme.textSubtle
                    }

                    Item { Layout.fillWidth: true }

                    Text {
                        visible: SystemService.btScanning
                        text: "scanning..."
                        font.family: Theme.fontFamily
                        font.pixelSize: 9
                        color: Theme.primary
                    }
                }

                Text {
                    visible: SystemService.btScanning && SystemService.availableBtDevices.length === 0
                    text: "Put your device in pairing mode..."
                    font.family: Theme.fontFamily
                    font.pixelSize: 10
                    color: Theme.textSubtle
                    Layout.leftMargin: 4
                }

                Repeater {
                    model: SystemService.availableBtDevices

                    Rectangle {
                        id: availRow
                        required property var modelData
                        readonly property bool isPairing: modelData ? modelData.pairing : false

                        Layout.fillWidth: true
                        implicitHeight: 40
                        radius: Theme.radiusSmall
                        color: availMouse.containsMouse ? Theme.surface : "transparent"

                        RowLayout {
                            anchors.fill: parent
                            anchors.leftMargin: 8
                            anchors.rightMargin: 8
                            spacing: 8

                            Text {
                                text: SystemService.btDeviceIcon(availRow.modelData)
                                font.family: Theme.fontFamily
                                font.pixelSize: 14
                                color: Theme.textSubtle
                            }

                            ColumnLayout {
                                Layout.fillWidth: true
                                spacing: 1

                                Text {
                                    text: availRow.modelData
                                        ? (availRow.modelData.name || availRow.modelData.deviceName || availRow.modelData.address)
                                        : ""
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 11
                                    color: Theme.textMuted
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }

                                Text {
                                    text: availRow.isPairing
                                        ? "Pairing..."
                                        : (availRow.modelData ? availRow.modelData.address : "")
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 9
                                    color: availRow.isPairing ? Theme.primary : Theme.textSubtle
                                    elide: Text.ElideRight
                                    Layout.fillWidth: true
                                }
                            }

                            Rectangle {
                                Layout.preferredHeight: 24
                                Layout.preferredWidth: pairLbl.implicitWidth + 14
                                radius: 7
                                color: availRow.isPairing
                                    ? Theme.orange
                                    : (pairBtnMouse.containsMouse ? Theme.primary : Theme.surface)
                                border.width: 1
                                border.color: availRow.isPairing ? Theme.orange : Theme.borderSubtle
                                z: 2

                                Text {
                                    id: pairLbl
                                    anchors.centerIn: parent
                                    text: availRow.isPairing ? "Cancel" : "Pair"
                                    font.family: Theme.fontFamily
                                    font.pixelSize: 10
                                    font.bold: true
                                    color: (availRow.isPairing || pairBtnMouse.containsMouse)
                                        ? Theme.textOnPrimary
                                        : Theme.text
                                }

                                MouseArea {
                                    id: pairBtnMouse
                                    anchors.fill: parent
                                    hoverEnabled: true
                                    cursorShape: Qt.PointingHandCursor
                                    onClicked: SystemService.pairBluetoothDevice(availRow.modelData)
                                }
                            }
                        }

                        MouseArea {
                            id: availMouse
                            anchors.fill: parent
                            hoverEnabled: true
                            cursorShape: Qt.PointingHandCursor
                            onClicked: SystemService.pairBluetoothDevice(availRow.modelData)
                        }
                    }
                }
            }
        }
    }
}
