import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Column {
  id: mainControlsView

  required property var root
  visible: !root.setupOpen
  width: parent.width
  spacing: root.compactChromeEnabled ? Style.space(6) : Style.space(10)

  BorderSurface {
    id: heroCard
    width: parent.width
    height: Style.space(84)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, root.isOn ? 0.10 : 0.04))
    gradient: Gradient {
      GradientStop { position: 0.0; color: root.compactChromeEnabled ? "transparent" : root.alpha(root.accentColor, root.isOn ? 0.24 : 0.10) }
      GradientStop { position: 0.58; color: root.compactChromeEnabled ? "transparent" : root.alpha(root.accentColor, root.isOn ? 0.08 : 0.035) }
      GradientStop { position: 1.0; color: root.compactChromeEnabled ? "transparent" : root.alpha(root.foreground, 0.025) }
    }
    borderSpec: root.surfaceBorder(Border.flat(
      root.isOn ? root.alpha(root.accentColor, 0.58) : root.alpha(root.foreground, 0.18), 1))

    Rectangle {
      anchors.top: parent.top
      anchors.left: parent.left
      anchors.leftMargin: Style.space(16)
      width: Style.space(44)
      height: Style.space(3)
      radius: height / 2
      color: root.isOn ? root.accentColor : root.alpha(root.foreground, 0.32)
    }

    Row {
      anchors.fill: parent
      anchors.margins: Style.space(12)
      spacing: Style.space(12)

      BorderSurface {
        id: climateIcon
        width: Style.space(58)
        height: Style.space(58)
        anchors.verticalCenter: parent.verticalCenter
        radius: root.nestedRadius
        color: root.surfaceColor(root.isOn ? root.alpha(root.accentColor, 0.18) : root.alpha(root.foreground, 0.05))
        borderSpec: root.surfaceBorder(Border.flat(root.isOn ? root.alpha(root.accentColor, 0.78) : root.alpha(root.foreground, 0.22), 1))

        Rectangle {
          id: iconGlow
          anchors.centerIn: parent
          width: Style.space(42)
          height: width
          radius: width / 2
          color: root.accentColor
          opacity: root.isOn ? 0.16 : 0
          scale: root.isOn ? 1.0 : 0.72

          Behavior on opacity { NumberAnimation { duration: root.motionStandard } }
          Behavior on scale { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
        }

        ClimateModeGlyph {
          id: climateModeGlyph
          anchors.fill: parent
          text: root.climateModeIcon(root.activeMode)
          color: root.isOn ? root.accentColor : root.dim
          fontFamily: root.fontFamily
          fontSize: Style.font.display
          bold: true
        }

        Rectangle {
          visible: root.connected
          width: Style.space(7)
          height: width
          radius: width / 2
          anchors.right: parent.right
          anchors.bottom: parent.bottom
          anchors.rightMargin: Style.space(7)
          anchors.bottomMargin: Style.space(7)
          color: root.stateColor
          border.color: root.alpha(root.appearanceBackgroundColor, 0.92)
          border.width: Style.space(2)
        }
      }

      Column {
        anchors.verticalCenter: parent.verticalCenter
        width: Math.max(0, parent.width - climateIcon.width
          - (heroActions.visible ? heroActions.implicitWidth : 0) - parent.spacing * 2)
        spacing: Style.space(3)

        Row {
          width: parent.width

          Text {
            width: parent.width
            text: root.connected ? String(root.reading.name || "Air conditioner") : "Air Conditioner Control"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.title
            font.bold: true
            elide: Text.ElideRight
          }
        }

        Text {
          width: parent.width
          text: root.deviceInfoText.toUpperCase()
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.bold: true
          font.letterSpacing: 0.8
          elide: Text.ElideRight
        }
      }

      Row {
        id: heroActions
        visible: root.configured
        spacing: Style.space(6)
        anchors.verticalCenter: parent.verticalCenter

        Row {
          id: connectionStatus
          visible: root.connected
          spacing: Style.space(6)
          height: Math.max(connectionDot.height, connectionStatusText.implicitHeight)
          anchors.verticalCenter: parent.verticalCenter

          Rectangle {
            id: connectionDot
            width: Style.space(6)
            height: width
            radius: width / 2
            anchors.verticalCenter: parent.verticalCenter
            color: root.statusColor
          }

          Text {
            id: connectionStatusText
            anchors.verticalCenter: parent.verticalCenter
            text: root.connectionText
            color: root.statusColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 1.0
          }
        }

        AcButton {
          width: Style.space(34)
          height: Style.space(30)
          iconText: "󰒓"
          iconSize: Style.font.body
          // Keep the visible key compact; the tooltip contains the
          // spaced, human-readable version and its enabled state.
          text: ""
          fontSize: Style.font.bodySmall
          horizontalPadding: Style.space(6)
          fontFamily: root.fontFamily
          foreground: root.foreground
          accent: root.accentColor
          background: root.alpha(root.foreground, 0.035)
          bordered: !root.compactChromeEnabled
          radius: root.compactRadius
          tooltipText: "Open Settings"
            + (root.openSettingsShortcutActive
              ? " · " + root.openSettingsShortcutDisplay
              : " · keyboard shortcut disabled")
          onClicked: root.openSetup()
        }
      }
    }
  }

  PanelSeparator {
    visible: !root.compactChromeEnabled
    foreground: root.foreground
    strength: 0.08
  }

  AcDropdown {
    visible: root.entityOptions.length > 0
    width: parent.width
    label: "AIR CONDITIONER"
    options: root.dropdownOptions
    value: root.pendingEntity !== "" ? root.pendingEntity : root.selectedEntity
    foreground: root.foreground
    background: root.appearanceBackgroundColor
    popupBorder: root.appearancePopupBorderColor
    accent: root.controlAccentColor
    fontFamily: root.fontFamily
    controlRadius: root.compactRadius
    chromeLess: root.compactChromeEnabled
    onChanged: function(value) { root.chooseEntity(value) }
  }

  Column {
    id: selectedUnitsSection
    visible: root.multiUnitEnabled && root.selectedEntities.length > 0
    width: parent.width
    spacing: Style.space(5)

    Text {
      width: parent.width
      text: "SELECTED AIR CONDITIONERS"
      color: root.dim
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      font.bold: true
      font.letterSpacing: 0.8
    }

    Repeater {
      model: root.selectedEntities

      BorderSurface {
        required property var modelData
        readonly property color cardAccent: root.deviceCardAccent(String(modelData))
        width: selectedUnitsSection.width
        height: Style.space(32)
        radius: root.compactRadius
        color: root.surfaceColor(root.alpha(cardAccent, String(modelData) === root.selectedEntity ? 0.12 : 0.045))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(
          cardAccent, String(modelData) === root.selectedEntity ? 0.36 : 0.18), 1))

        Row {
          anchors.fill: parent
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(4)
          spacing: Style.space(6)

          Text {
            width: parent.width - removeSelectedUnitButton.width - parent.spacing
            height: parent.height
            text: root.entityDisplayName(modelData)
            color: String(modelData) === root.selectedEntity ? parent.parent.cardAccent : root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: String(modelData) === root.selectedEntity
            elide: Text.ElideRight
            verticalAlignment: Text.AlignVCenter
          }

          AcButton {
            id: removeSelectedUnitButton
            width: Style.space(24)
            height: Style.space(24)
            anchors.verticalCenter: parent.verticalCenter
            text: "×"
            fontSize: Style.font.bodySmall
            horizontalPadding: 0
            verticalPadding: 0
            fontFamily: root.fontFamily
            foreground: root.foreground
            accent: parent.parent.cardAccent
            background: root.alpha(root.foreground, 0.035)
            bordered: !root.compactChromeEnabled
            radius: width / 2
            enabled: root.selectedEntities.length > 1 && !root.actionBusy
            tooltipText: root.selectedEntities.length > 1
              ? "Remove this air conditioner from the panel" : "Keep one air conditioner selected"
            onClicked: root.removeSelectedEntity(String(modelData))
          }
        }
      }
    }
  }

  Column {
    id: separateControlsSection
    visible: root.separateRemotesActive
    width: parent.width
    spacing: Style.space(7)

    Text {
      width: parent.width
      text: "SEPARATE CONTROLS"
      color: root.foreground
      font.family: root.fontFamily
      font.pixelSize: Style.font.subtitle
      font.bold: true
    }

    Text {
      width: parent.width
      text: root.showClimateControls
        ? "Each selected air conditioner has its own remote."
        : "Climate controls are hidden; each AC keeps its own power button."
      color: root.dim
      font.family: root.fontFamily
      font.pixelSize: Style.font.caption
      wrapMode: Text.WordWrap
    }

    Flow {
      id: separateRemoteFlow
      width: parent.width
      spacing: Style.space(8)

      Repeater {
        model: root.selectedEntities

        ClimateRemote {
          required property var modelData
          width: Math.max(
            Style.space(240),
            (separateRemoteFlow.width - separateRemoteFlow.spacing) / 2)
          climate: root.unitReading(String(modelData)) || ({})
          localState: {
            var revision = root.unitLocalStateRevision
            return root.unitLocalState(String(modelData))
          }
          powerCancelEnabled: root.connected && !root.masterSwitchBusy
          showClimateControls: root.showClimateControls
          accent: root.deviceCardAccent(String(modelData))
          controlAccent: root.deviceControlAccent(String(modelData))
          cardAccent: root.deviceCardAccent(String(modelData))
          popupBackground: root.appearanceBackgroundColor
          popupBorder: root.appearancePopupBorderColor
          foreground: root.foreground
          dim: root.dim
          fontFamily: root.fontFamily
          panelRadius: root.compactRadius
          chromeLess: root.compactChromeEnabled
          enabled: root.connected && !root.actionBusy
          onTemperatureRequested: function(value) {
            root.requestUnitTemperature(String(modelData), value)
          }
          onModeRequested: function(value) {
            root.requestUnitMode(String(modelData), value)
          }
          onFanModeRequested: function(value) {
            root.requestUnitFanMode(String(modelData), value)
          }
          onPowerRequested: function(value) {
            root.requestUnitPower(String(modelData), value, true)
          }
          onPowerCancelRequested: {
            root.cancelUnitPower(String(modelData))
          }
        }
      }
    }
  }

  PanelSeparator {
    visible: !root.compactChromeEnabled
    foreground: root.foreground
    strength: 0.08
  }

  Item {
    visible: root.showMainRemote || height > 0.5
    width: parent.width
    implicitHeight: Math.max(temperatureHeader.implicitHeight, moodPill.height)
    height: root.showMainRemote ? implicitHeight : 0
    opacity: root.showMainRemote ? 1 : 0

    Behavior on height { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }

    PanelSectionHeader {
      id: temperatureHeader
      anchors.left: parent.left
      anchors.verticalCenter: parent.verticalCenter
      text: "TEMPERATURE"
      foreground: root.foreground
      fontFamily: root.fontFamily
    }

    BorderSurface {
      id: moodPill
      visible: root.connected && root.isOn
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      width: moodTextLabel.implicitWidth + Style.space(14)
      height: Style.space(22)
      radius: height / 2
      color: root.surfaceColor(root.alpha(root.accentColor, root.moodText === "COMFY" ? 0.16 : 0.09))
      borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, root.moodText === "COMFY" ? 0.55 : 0.32), 1))

      Text {
        id: moodTextLabel
        anchors.centerIn: parent
        text: root.moodText
        color: root.accentColor
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        font.letterSpacing: 0.8
      }
    }
  }

  Row {
    visible: root.showMainRemote || height > 0.5
    width: parent.width
    height: root.showMainRemote ? implicitHeight : 0
    opacity: root.showMainRemote ? 1 : 0
    spacing: Style.spacing.md

    Behavior on height { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }

    BorderSurface {
      id: ambientCard
      width: Math.round((parent.width - parent.spacing) * 0.34)
      height: Style.space(98)
      radius: root.panelRadius
      color: root.surfaceColor(root.alpha(root.foreground, 0.035))
      gradient: Gradient {
        GradientStop { position: 0.0; color: root.compactChromeEnabled ? "transparent" : root.alpha(root.ambientTemperatureTint, 0.075) }
        GradientStop { position: 0.56; color: root.compactChromeEnabled ? "transparent" : root.alpha(root.ambientTemperatureTint, 0.032) }
        GradientStop { position: 1.0; color: root.compactChromeEnabled ? "transparent" : root.alpha(root.foreground, 0.018) }
      }
      borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.16), 1))

      Column {
        anchors.centerIn: parent
        width: parent.width - Style.space(16)
        spacing: Style.space(5)

        Text {
          width: parent.width
          text: "AMBIENT"
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.bold: true
          font.letterSpacing: 1.0
          horizontalAlignment: Text.AlignHCenter
        }

        Text {
          width: parent.width
          text: root.mainAmbientText
          color: root.foreground
          font.family: root.fontFamily
          font.pixelSize: root.temperatureValueFontSize(
            root.mainAmbientText, Style.font.displayLarge)
          font.bold: true
          horizontalAlignment: Text.AlignHCenter
        }
      }
    }

    BorderSurface {
      id: targetCard
      width: parent.width - ambientCard.width - parent.spacing
      height: ambientCard.height
      radius: root.panelRadius
      color: root.compactChromeEnabled ? "transparent" : (root.isOn
        ? root.alpha(root.accentColor, root.hasLocalTarget ? 0.14 : 0.08)
        : root.alpha(root.foreground, 0.035))
      gradient: Gradient {
        GradientStop {
          position: 0.0
          color: root.compactChromeEnabled ? "transparent" : (root.isOn
            ? root.alpha(root.accentColor, root.hasLocalTarget ? 0.22 : 0.14)
            : root.alpha(root.foreground, 0.075))
        }
        GradientStop {
          position: 1.0
          color: root.compactChromeEnabled ? "transparent" : (root.isOn
            ? root.alpha(root.accentColor, root.hasLocalTarget ? 0.06 : 0.025)
            : root.alpha(root.foreground, 0.018))
        }
      }
      borderSpec: root.surfaceBorder(Border.flat(
        root.isOn
          ? root.alpha(root.accentColor, root.hasLocalTarget ? 0.72 : 0.38)
          : root.alpha(root.foreground, 0.16), 1))

      Rectangle {
        visible: root.isOn
        anchors.top: parent.top
        anchors.horizontalCenter: parent.horizontalCenter
        width: Style.space(26)
        height: Style.space(2)
        radius: height / 2
        color: root.accentColor
      }

      Text {
        id: targetLabel
        anchors.top: parent.top
        anchors.topMargin: temperatureSlider.visible ? Style.space(9) : Style.space(17)
        anchors.horizontalCenter: parent.horizontalCenter
        text: root.hasLocalTarget ? "SYNCING" : "TARGET"
        color: root.hasLocalTarget ? root.accentColor : root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        font.letterSpacing: 0.9

        Behavior on anchors.topMargin { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }
      }

      Row {
        id: targetControlRow
        anchors.top: targetLabel.bottom
        anchors.topMargin: Style.space(1)
        anchors.horizontalCenter: parent.horizontalCenter
        width: implicitWidth
        height: Style.space(38)
        spacing: Style.space(8)

        AcButton {
          id: decreaseTargetButton
          width: Style.space(34)
          height: width
          anchors.verticalCenter: parent.verticalCenter
          radius: width / 2
          iconText: ""
          horizontalPadding: 0
          verticalPadding: 0
          enabled: root.isOn && !root.otherActionBusy
          fontFamily: root.fontFamily
          foreground: root.isOn ? root.accentColor : root.dim
          accent: root.accentColor
          background: root.isOn ? root.alpha(root.accentColor, 0.09) : root.alpha(root.foreground, 0.025)
          bordered: !root.compactChromeEnabled
          tooltipText: "Lower target temperature"
          onClicked: root.adjustTarget(-1)

          OpticalGlyph {
            anchors.fill: parent
            text: "−"
            fontFamily: root.fontFamily
            fontSize: Style.font.display
            color: decreaseTargetButton.enabled
              ? (decreaseTargetButton.hot ? root.foreground : root.accentColor)
              : root.dim
          }
        }

        Item {
          width: Style.space(86)
          height: parent.height

          Text {
            anchors.fill: parent
            horizontalAlignment: Text.AlignHCenter
            verticalAlignment: Text.AlignVCenter
            text: root.isOn ? root.targetText : "OFF"
            color: root.isOn ? (root.hasLocalTarget ? root.accentColor : root.foreground) : root.dim
            font.family: root.fontFamily
            font.pixelSize: root.temperatureValueFontSize(
              root.targetText, Style.font.displayLarge)
            font.bold: true
          }
        }

        AcButton {
          id: increaseTargetButton
          width: Style.space(34)
          height: width
          anchors.verticalCenter: parent.verticalCenter
          radius: width / 2
          iconText: ""
          horizontalPadding: 0
          verticalPadding: 0
          enabled: root.isOn && !root.otherActionBusy
          fontFamily: root.fontFamily
          foreground: root.isOn ? root.accentColor : root.dim
          accent: root.accentColor
          background: root.isOn ? root.alpha(root.accentColor, 0.09) : root.alpha(root.foreground, 0.025)
          bordered: !root.compactChromeEnabled
          tooltipText: "Raise target temperature"
          onClicked: root.adjustTarget(1)

          OpticalGlyph {
            anchors.fill: parent
            text: "+"
            fontFamily: root.fontFamily
            fontSize: Style.font.display
            color: increaseTargetButton.enabled
              ? (increaseTargetButton.hot ? root.foreground : root.accentColor)
              : root.dim
          }
        }
      }

      PanelSlider {
        id: temperatureSlider
        visible: root.connected && root.isOn
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.bottom: parent.bottom
        anchors.leftMargin: Style.space(14)
        anchors.rightMargin: Style.space(14)
        anchors.bottomMargin: Style.space(6)
        height: Style.space(14)
        value: isFinite(Number(root.targetValue))
          ? root.convertTemperature(root.targetValue, root.unit, root.displayTemperatureUnitCode)
          : root.displayMinimumTemperature
        minimum: root.displayMinimumTemperature
        maximum: root.displayMaximumTemperature
        step: root.displayTemperatureStep
        integer: false
        bar: root.bar
        trackHeight: Style.space(3)
        knobSize: Style.space(12)
        trackColor: root.alpha(root.controlAccentColor, 0.22)
        fillColor: root.controlAccentColor
        knobColor: root.controlAccentColor
        tickCount: 3
        tickColor: root.alpha(root.appearanceBackgroundColor, 0.82)
        onMoved: function(value) { root.previewTarget(value) }
        onReleased: function(value) { root.commitTarget(value) }
      }
    }
  }

  Item {
    id: powerControl
    readonly property int splitPowerRows: Math.max(1, Math.ceil(root.selectedEntities.length / 2))
    width: parent.width
    visible: root.showMainRemote || height > 0.5
    height: root.showMainRemote
      ? (root.splitPowerOnly
        ? splitPowerRows * Style.space(82)
          + Math.max(0, splitPowerRows - 1) * Style.space(8)
        : Style.space(48)) : 0
    opacity: root.showMainRemote ? 1 : 0
    clip: true

    Behavior on height { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
    Behavior on opacity { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }

    ClimatePowerControl {
      id: mainPowerControl
      anchors.fill: parent
      visible: !root.splitPowerOnly
      connected: root.connected
      isOn: root.isOn
      powerPending: root.hasLocalPower && !root.powerTimedOut
      localPowerOn: root.localPower
      modePending: root.modeRestarting
      powerCanCancel: root.powerCanCancel
      actionEnabled: root.connected && !root.actionBusy && !root.masterSwitchBusy
      cancelEnabled: root.connected && !root.masterSwitchBusy
      foreground: root.foreground
      accent: root.deviceCardAccent(root.selectedEntity)
      fontFamily: root.fontFamily
      panelRadius: root.compactRadius
      chromeLess: root.compactChromeEnabled
      onPowerRequested: root.togglePower()
      onPowerCancelRequested: root.cancelPower()
    }

    Flow {
      id: splitPowerFlow
      anchors.fill: parent
      spacing: Style.space(8)
      visible: root.splitPowerOnly
      opacity: root.splitPowerOnly ? 1 : 0

      Repeater {
        model: root.selectedEntities

        Item {
          id: splitPowerCard
          required property var modelData
          readonly property string entityId: String(modelData)
          readonly property var climate: root.unitReading(entityId) || ({})
          readonly property var localState: {
            var revision = root.unitLocalStateRevision
            return root.unitLocalState(entityId)
          }
          readonly property bool connected: root.connected
            && climate.entity_id !== undefined
          readonly property bool hasLocalPower: String(localState.power || "") !== ""
          readonly property bool powerPending: hasLocalPower
            && localState.powerTimedOut !== true
          readonly property bool localPowerOn: String(localState.power || "") === "turning_on"
          readonly property bool actualIsOn: connected
            && String(climate.state || "").toLowerCase() !== "off"
          readonly property color cardAccent: root.deviceCardAccent(entityId)

          width: Math.max(
            Style.space(160),
            (splitPowerFlow.width - splitPowerFlow.spacing) / 2)
          height: Style.space(82)

          BorderSurface {
            anchors.fill: parent
            radius: root.compactRadius
            color: root.surfaceColor(root.alpha(parent.cardAccent,
              parent.powerPending || parent.localPowerOn || parent.actualIsOn ? 0.075 : 0.035))
            borderSpec: root.surfaceBorder(Border.flat(root.alpha(parent.cardAccent,
              parent.powerPending || parent.localPowerOn || parent.actualIsOn ? 0.30 : 0.14), 1))

            Column {
              anchors.fill: parent
              anchors.margins: Style.space(10)
              spacing: Style.space(5)

              Row {
                width: parent.width
                spacing: Style.space(5)

                Text {
                  width: Math.max(0,
                    parent.width - splitPowerAmbientText.implicitWidth - parent.spacing)
                  text: root.entityDisplayName(splitPowerCard.entityId)
                  color: splitPowerCard.cardAccent
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  font.bold: true
                  elide: Text.ElideRight
                }

                Text {
                  id: splitPowerAmbientText
                  width: implicitWidth
                  text: splitPowerCard.connected
                    ? root.formatTemperatureValue(
                        splitPowerCard.climate.ambient,
                        splitPowerCard.climate.unit || root.unit) : "..."
                  color: root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  elide: Text.ElideRight
                }
              }

              ClimatePowerControl {
                width: parent.width
                height: Style.space(36)
                connected: splitPowerCard.connected
                isOn: splitPowerCard.hasLocalPower
                  ? splitPowerCard.localPowerOn : splitPowerCard.actualIsOn
                powerPending: splitPowerCard.powerPending
                localPowerOn: splitPowerCard.localPowerOn
                powerCanCancel: splitPowerCard.localState.powerCanCancel === true
                compact: true
                actionEnabled: root.connected && !root.actionBusy && !root.masterSwitchBusy
                cancelEnabled: root.connected && !root.masterSwitchBusy
                foreground: root.foreground
                accent: root.deviceCardAccent(splitPowerCard.entityId)
                fontFamily: root.fontFamily
                panelRadius: root.compactRadius
                chromeLess: root.compactChromeEnabled
                onPowerRequested: function(value) {
                  root.requestUnitPower(splitPowerCard.entityId, value, true)
                }
                onPowerCancelRequested: root.cancelUnitPower(splitPowerCard.entityId)
              }
            }
          }
        }
      }
    }

  }

  Column {
    id: advancedClimateSection
    width: parent.width
    visible: (root.showMainRemote && root.climateControlsVisible) || height > 0.5
    height: root.showMainRemote && root.climateControlsVisible ? implicitHeight : 0
    enabled: root.showMainRemote && root.climateControlsVisible
    clip: true
    spacing: Style.space(8)
    opacity: root.showMainRemote && root.climateControlsVisible ? 1 : 0

    Behavior on height {
      NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
      NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
    }

    BorderSurface {
      width: parent.width
      implicitHeight: advancedClimateForm.implicitHeight + Style.space(28)
      radius: root.panelRadius
      color: root.surfaceColor(root.alpha(root.accentColor, 0.045))
      borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.25), 1))

      Column {
        id: advancedClimateForm
        anchors.left: parent.left
        anchors.right: parent.right
        anchors.top: parent.top
        anchors.margins: Style.space(14)
        spacing: Style.space(8)

        Row {
          width: parent.width
          spacing: Style.space(9)

          ClimateModeGlyph {
            width: Style.space(30)
            height: Style.space(30)
            text: root.climateModeIcon(root.activeMode)
            color: root.accentColor
            fontFamily: root.fontFamily
            fontSize: Style.font.display
          }

          Column {
            width: parent.width - Style.space(39)
            spacing: Style.space(1)

            Text {
              text: "CLIMATE CONTROLS"
              color: root.foreground
              font.family: root.fontFamily
              font.pixelSize: Style.font.subtitle
              font.bold: true
            }

            Text {
              width: parent.width
              text: "Changes preview instantly, then sync with Home Assistant."
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
            }
          }
        }

        Row {
          width: parent.width
          spacing: Style.space(8)

          AcDropdown {
            id: modeControl
            visible: root.modeOptions.length > 0
            width: root.modeOptions.length > 0
              ? (root.fanModeOptions.length > 0
                ? (parent.width - parent.spacing) / 2 : parent.width) : 0
            label: "MODE"
            options: root.modeDropdownOptions
            value: root.activeMode
            foreground: root.foreground
            background: root.appearanceBackgroundColor
            popupBorder: root.appearancePopupBorderColor
            accent: root.controlAccentColor
            fontFamily: root.fontFamily
            controlRadius: root.compactRadius
            chromeLess: root.compactChromeEnabled
            enabled: root.connected && (root.isOn || root.localMode !== "")
              && !root.actionBusy && !root.masterSwitchBusy
            onChanged: function(value) { root.requestMode(value) }
          }

          AcDropdown {
            id: fanModeControl
            visible: root.fanModeOptions.length > 0
            width: root.fanModeOptions.length > 0
              ? (root.modeOptions.length > 0
                ? (parent.width - parent.spacing) / 2 : parent.width) : 0
            label: "FAN SPEED"
            options: root.fanModeDropdownOptions
            value: root.activeFanMode
            foreground: root.foreground
            background: root.appearanceBackgroundColor
            popupBorder: root.appearancePopupBorderColor
            accent: root.controlAccentColor
            fontFamily: root.fontFamily
            controlRadius: root.compactRadius
            chromeLess: root.compactChromeEnabled
            enabled: root.connected && root.isOn && !root.actionBusy && !root.masterSwitchBusy
            onChanged: function(value) { root.requestFanMode(value) }
          }
        }
      }
    }
  }

  BorderSurface {
    id: masterSwitchCard
    readonly property bool masterSwitchVisible: root.masterSwitchEnabled && root.connected
    visible: masterSwitchVisible || height > 0.5
    width: parent.width
    implicitHeight: masterSwitchForm.implicitHeight + Style.space(28)
    height: masterSwitchVisible ? implicitHeight : 0
    opacity: masterSwitchVisible ? 1 : 0
    clip: true
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.foreground, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.16), 1))

    Behavior on height {
      NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
      NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
    }

    Column {
      id: masterSwitchForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(14)
      spacing: Style.space(7)

      Text {
        width: parent.width
        text: "MASTERSWITCH"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Control every available Home Assistant climate device at once, including rooms outside the selected AC."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      CriticalActionSplit {
        id: turnOffAllAction
        width: parent.width
        idleText: "TURN OFF ALL ACs"
        busyText: "TURNING OFF…"
        idleIcon: "⏻"
        idleTooltip: "Prepare to turn off every available climate device"
        confirmTooltip: "Turn off every available climate device"
        backTooltip: "Keep the climate devices running"
        actionColor: root.accentColor
        actionTextColor: root.accentTextColor
        idleBackground: root.alpha(root.accentColor, 0.07)
        backTextColor: root.foreground
        backBackground: root.alpha(root.foreground, 0.025)
        controlRadius: root.compactRadius
        chromeLess: root.compactChromeEnabled
        fontFamily: root.fontFamily
        confirming: root.turnOffAllConfirming
        busy: root.turnOffAllBusy
        actionEnabled: !root.masterSwitchBusy && !root.turnOnAllConfirming
          && !root.actionProcessRunning && !root.statusProcessRunning
          && !root.preferenceBusy && !root.setupBusy && !root.localServerBusy
          && !root.resetAppBusy && !root.configProcessRunning && !root.entitiesProcessRunning
        onActionRequested: root.confirmTurnOffAll()
        onBackRequested: root.cancelTurnOffAll()
      }

      CriticalActionSplit {
        id: turnOnAllAction
        width: parent.width
        idleText: "TURN ON ALL ACs"
        busyText: "TURNING ON…"
        idleIcon: "⏻"
        idleTooltip: "Prepare to turn on every available climate device"
        confirmTooltip: "Turn on every available climate device"
        backTooltip: "Keep the climate devices off"
        actionColor: root.urgent
        actionTextColor: root.contrastingTextColor(root.urgent)
        idleBackground: root.alpha(root.urgent, 0.07)
        backTextColor: root.foreground
        backBackground: root.alpha(root.foreground, 0.025)
        controlRadius: root.compactRadius
        chromeLess: root.compactChromeEnabled
        fontFamily: root.fontFamily
        confirming: root.turnOnAllConfirming
        busy: root.turnOnAllBusy
        actionEnabled: !root.masterSwitchBusy && !root.turnOffAllConfirming
          && !root.actionProcessRunning && !root.statusProcessRunning
          && !root.preferenceBusy && !root.setupBusy && !root.localServerBusy
          && !root.resetAppBusy && !root.configProcessRunning && !root.entitiesProcessRunning
        onActionRequested: root.confirmTurnOnAll()
        onBackRequested: root.cancelTurnOnAll()
      }

      BorderSurface {
        readonly property bool hasMasterSwitchStatus: root.turnOffAllMessage !== ""
          || root.turnOffAllError !== "" || root.turnOnAllMessage !== ""
          || root.turnOnAllError !== ""
        visible: hasMasterSwitchStatus || height > 0.5
        width: parent.width
        implicitHeight: masterSwitchStatus.implicitHeight + Style.space(18)
        height: hasMasterSwitchStatus ? implicitHeight : 0
        opacity: hasMasterSwitchStatus ? 1 : 0
        clip: true
        color: root.surfaceColor(root.alpha(
          root.turnOffAllError !== "" || root.turnOnAllError !== ""
            ? root.urgent : root.accentColor,
          0.09))
            borderSpec: root.surfaceBorder(Border.flat(root.alpha(
              root.turnOffAllError !== "" || root.turnOnAllError !== ""
                ? root.urgent : root.accentColor,
              0.32), 1))
        radius: root.compactRadius

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        Text {
          id: masterSwitchStatus
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: root.turnOffAllError !== "" ? root.turnOffAllError
            : root.turnOnAllError !== "" ? root.turnOnAllError
            : root.turnOffAllMessage !== "" ? root.turnOffAllMessage
            : root.turnOnAllMessage
          color: root.turnOffAllError !== "" || root.turnOnAllError !== ""
            ? root.urgent : root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }
    }
  }

  TemperatureHistoryChart {
    id: temperatureHistoryChart
    width: parent.width
    visible: root.historyChartVisible || height > 0.5
    height: root.historyChartVisible ? implicitHeight : 0
    opacity: root.historyChartVisible ? 1 : 0
    enabled: root.historyChartVisible
    clip: true
    points: root.historyChartPoints
    rangeHours: root.historyHours
    windowEndTimestamp: root.historyChartWindowEnd
    unit: root.displayTemperatureUnit
    connected: root.connected
    showLiveIndicator: root.historySource === "server"
    sourceLabel: root.historySourceLabel
    emptyMessage: root.historyEmptyMessage
    foreground: root.foreground
    accent: root.accentColor
    stale: root.historyLogStale
    warningColor: root.warning
    background: root.customAppearanceEnabled
      ? root.panelSurface : root.alpha(root.foreground, 0.035)
    borderColor: root.customAppearanceEnabled
      ? root.alpha(root.accentColor, 0.24)
      : root.alpha(root.foreground, 0.14)
    fontFamily: root.fontFamily
    panelRadius: root.uiRadius
    chromeLess: root.compactChromeEnabled

    Behavior on height {
      NumberAnimation { duration: root.motionEmphasis; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
      NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
    }
  }

  BorderSurface {
    visible: root.errorText !== "" || height > 0.5
    width: parent.width
    implicitHeight: errorLabel.implicitHeight + Style.space(20)
    height: root.errorText !== "" ? implicitHeight : 0
    opacity: root.errorText !== "" ? 1 : 0
    clip: true
    color: root.surfaceColor(root.alpha(root.urgent, 0.10))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.35), 1))
    radius: root.panelRadius

    Behavior on height {
      NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
    }
    Behavior on opacity {
      NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
    }

    Text {
      id: errorLabel
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.verticalCenter: parent.verticalCenter
      anchors.leftMargin: Style.space(10)
      anchors.rightMargin: Style.space(10)
      text: root.errorText
      color: root.urgent
      font.family: root.fontFamily
      font.pixelSize: Style.font.bodySmall
      wrapMode: Text.WordWrap
    }
  }

}
