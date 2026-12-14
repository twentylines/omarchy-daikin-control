import QtQuick
import QtQuick.Controls
import qs.Commons
import qs.Commons as Commons
import qs.Ui

Column {
  id: settingsView

  required property var root

  property alias configFileEditor: configFileEditor
  property alias configFileEditorScroll: configFileEditorScroll
  property alias setupHostField: setupHostField
  property alias setupPortField: setupPortField
  property alias setupTokenField: setupTokenField
  property alias reconnectHostField: reconnectHostField
  property alias reconnectPortField: reconnectPortField
  property alias reconnectTokenField: reconnectTokenField
  property alias setupEntityDropdown: setupEntityDropdown
  property alias reconnectEntityDropdown: reconnectEntityDropdown
  property alias remoteHistoryTargetField: remoteHistoryTargetField
  property alias remoteHistoryPortField: remoteHistoryPortField
  property alias remoteHistoryUrlField: remoteHistoryUrlField
  property alias resetConfirmButton: resetConfirmButton
  property alias uninstallBackButton: uninstallBackButton
  visible: root.setupOpen
  width: parent.width
  spacing: root.compactChromeEnabled ? Style.space(6) : Style.space(10)

  BorderSurface {
    id: setupHero
    width: parent.width
    height: Style.space(94)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.foreground, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.16), 1))

    Column {
      anchors.centerIn: parent
      width: parent.width - Style.space(36)
      spacing: Style.space(4)

      Text {
        width: parent.width
        text: root.configured ? "SETTINGS" : "SETUP"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.title
        font.bold: true
        horizontalAlignment: Text.AlignHCenter
      }

      Text {
        width: parent.width
        text: root.configured
          ? "Connection, controls, and local setup."
          : "Connect Home Assistant to control your air conditioners from the bar."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
      }

      Text {
        width: parent.width
        text: "VERSION " + root.pluginVersion
        color: root.accentColor
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        font.letterSpacing: 0.8
        horizontalAlignment: Text.AlignHCenter
      }
    }
  }

  BorderSurface {
    id: settingsNavigationCard
    visible: root.configured
    width: parent.width
    implicitHeight: settingsNavigationForm.implicitHeight
      + (root.compactChromeEnabled ? Style.space(12) : Style.space(20))
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.foreground, 0.025))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.14), 1))

    Column {
      id: settingsNavigationForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: root.compactChromeEnabled ? Style.space(6) : Style.space(10)
      spacing: root.compactChromeEnabled ? Style.space(4) : Style.space(7)

      AcButton {
        id: backToControlsButton
        visible: root.configured
        width: parent.width
        height: root.compactChromeEnabled ? Style.space(32) : Style.space(38)
        focusable: true
        text: "BACK TO AC CONTROLS"
        iconText: "←"
        iconSize: Style.font.body
        fontSize: Style.font.bodySmall
        enabled: !root.setupBusy && !root.localServerBusy && !root.setupTransitioning
          && !root.uninstallBusy && !root.uninstallConfirming
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.accentColor, 0.08)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        tooltipText: "Return to the AC controls"
        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) {
            event.accepted = true
            root.cancelSetup()
          }
        }
        onClicked: root.cancelSetup()
      }

      ChromeToggle {
        id: configFileModeToggle
        visible: root.configFileModeEnabled
        width: parent.width
        label: "CONFIG FILE MODE"
        description: "Replace the setting cards with a keyboard-first JSON editor. Secrets stay hidden."
        checked: root.configFileModeEnabled
        enabled: !root.preferenceBusy && !root.configFileBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setConfigFileModeEnabled(!root.configFileModeEnabled)
        Keys.onPressed: function(event) {
          if (event.key === Qt.Key_Escape) {
            event.accepted = true
            root.cancelSetup()
          } else if (event.key === Qt.Key_Tab) {
            event.accepted = true
            if (root.configFileBackwardTab(event))
              backToControlsButton.forceActiveFocus()
            else
              configFileEditor.forceActiveFocus()
          } else if (event.key === Qt.Key_Backtab) {
            event.accepted = true
            backToControlsButton.forceActiveFocus()
          }
        }
      }

      Row {
        id: settingsSectionChoices
        visible: !root.configFileModeEnabled
        width: parent.width
        spacing: Style.space(6)

        Repeater {
          model: root.settingsSections

          AcButton {
            required property var modelData
            width: (settingsSectionChoices.width
              - settingsSectionChoices.spacing * (root.settingsSections.length - 1))
              / root.settingsSections.length
            height: root.compactChromeEnabled ? Style.space(30) : Style.space(34)
            text: modelData.label
            fontSize: Style.font.caption
            horizontalPadding: Style.space(3)
            foreground: root.foreground
            accent: root.accentColor
            background: root.alpha(root.foreground, 0.025)
            bordered: !root.compactChromeEnabled
            selected: root.settingsSection === modelData.value
            radius: root.compactRadius
            onClicked: root.settingsSection = modelData.value
          }
        }
      }
    }
  }

  BorderSurface {
    id: configFileCard
    visible: root.configured && root.configFileModeEnabled
    width: parent.width
    implicitHeight: configFileForm.implicitHeight + Style.space(28)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))
    onVisibleChanged: if (visible) root.scheduleConfigFileRefresh()
    Keys.onPressed: function(event) {
      if (event.key === Qt.Key_Escape) {
        event.accepted = true
        root.cancelSetup()
      } else if ((event.modifiers & Qt.ControlModifier) !== 0
          && event.key === Qt.Key_R) {
        event.accepted = true
        root.reloadConfigFile()
      } else if ((event.modifiers & Qt.ControlModifier) !== 0
          && event.key === Qt.Key_S) {
        event.accepted = true
        root.applyConfigFile()
      }
    }

    Column {
      id: configFileForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(14)
      spacing: Style.space(8)

      Row {
        width: parent.width
        spacing: Style.space(8)

        Column {
          width: parent.width - configFileHint.implicitWidth - parent.spacing
          spacing: Style.space(2)

          Text {
            width: parent.width
            text: "KEYBOARD CONFIG"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }

          Text {
            width: parent.width
            text: "PREFERENCES JSON · TOKEN HIDDEN"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.7
          }
        }

        Text {
          id: configFileHint
          text: "CTRL+S / CTRL+ENTER"
          color: root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.bold: true
          verticalAlignment: Text.AlignVCenter
        }
      }

      Text {
        width: parent.width
        text: "Edit JSON with the keyboard. Ctrl+S or Ctrl+Enter applies, Ctrl+R reloads, and Tab cycles through the editor actions. Esc returns to AC controls. Use "
          + root.shortcutDisplay(root.shortcutValue("open_settings"))
          + " to reopen Settings when Keyboard shortcuts are enabled. The saved Home Assistant connection URL and token stay protected and are never shown here."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      Flickable {
        id: configFileEditorScroll
        width: parent.width
        height: Style.space(420)
        // The attached scrollbar is drawn over the right edge of its
        // viewport. Reserve a real gutter so the editor's rounded
        // border remains continuous at the top-right corner.
        readonly property real editorRightInset: Style.space(18)
        contentWidth: configFileEditor.width
        contentHeight: Math.max(height,
          configFileEditor.contentHeight + configFileEditor.topPadding
            + configFileEditor.bottomPadding)
        clip: true
        boundsBehavior: Flickable.StopAtBounds
        flickableDirection: Flickable.VerticalFlick
        interactive: true
        ScrollBar.vertical: ScrollBar {
          policy: ScrollBar.AlwaysOn
          interactive: true
        }

        onContentHeightChanged: Qt.callLater(root.ensureConfigFileCursorVisible)

        TextArea {
          id: configFileEditor
          width: Math.max(1, configFileEditorScroll.width
            - configFileEditorScroll.editorRightInset)
          height: Math.max(configFileEditorScroll.height,
            contentHeight + topPadding + bottomPadding)
          text: root.configFileText
          enabled: !root.configFileBusy
          color: root.foreground
          selectionColor: root.alpha(root.controlAccentColor, 0.36)
          selectedTextColor: root.foreground
          font.family: "monospace"
          font.pixelSize: Style.font.caption
          readonly property var editorBorderSpec: Border.flat(
            configFileEditor.activeFocus
              ? root.controlAccentColor
              : root.alpha(root.controlAccentColor, 0.34),
            Math.max(1, Style.space(1)))
          leftPadding: Style.space(10) + Border.left(editorBorderSpec)
          rightPadding: Style.space(10) + Border.right(editorBorderSpec)
          topPadding: Style.space(10) + Border.top(editorBorderSpec)
          bottomPadding: Style.space(10) + Border.bottom(editorBorderSpec)
          selectByMouse: true
          persistentSelection: true
          textFormat: TextEdit.PlainText
          wrapMode: TextEdit.NoWrap
          activeFocusOnTab: true
          background: BorderSurface {
            color: root.alpha(root.appearanceBackgroundColor, 0.88)
            radius: root.compactRadius
            borderSpec: configFileEditor.editorBorderSpec
          }
          onTextChanged: {
            if (!root.configFileEditorSyncing) {
              if (text !== root.configFileText) root.configFileText = text
              if (!root.configFileBusy) root.configFileStatus = ""
            }
            Qt.callLater(root.ensureConfigFileCursorVisible)
          }
          onCursorPositionChanged: {
            // Do one immediate pass for key-repeat, then another after
            // Qt has laid out the newly selected line.
            root.ensureConfigFileCursorVisible()
            Qt.callLater(root.ensureConfigFileCursorVisible)
          }
          onVisibleChanged: {
            if (visible && root.configFileModeEnabled) {
              root.scheduleConfigFileRefresh()
              Qt.callLater(root.focusConfigFileEditor)
            }
          }
          onActiveFocusChanged: {
            if (activeFocus) {
              if (String(text || "").trim() === "")
                root.scheduleConfigFileRefresh()
              Qt.callLater(root.ensureConfigFileCursorVisible)
            }
          }

          WheelHandler {
            id: configFileWheelHandler
            target: null
            onWheel: function(event) {
              var delta = Number(event.angleDelta.y || 0)
              if (delta === 0) delta = Number(event.pixelDelta.y || 0)
              if (delta !== 0) {
                root.scrollConfigFileBy(-delta / 3)
                event.accepted = true
              }
            }
          }

          Keys.onEscapePressed: function(event) {
            event.accepted = true
            root.cancelSetup()
          }
          Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
              event.accepted = true
              if (root.configFileBackwardTab(event))
                configFileModeToggle.forceActiveFocus()
              else
                configFileApplyButton.forceActiveFocus()
            } else if ((event.modifiers & Qt.ControlModifier) !== 0
                && (event.key === Qt.Key_Return || event.key === Qt.Key_Enter
                  || event.key === Qt.Key_S)) {
              event.accepted = true
              root.applyConfigFile()
            } else if ((event.modifiers & Qt.ControlModifier) !== 0
                && event.key === Qt.Key_R) {
              event.accepted = true
              root.reloadConfigFile()
            } else if (event.key === Qt.Key_Up || event.key === Qt.Key_Down
                || event.key === Qt.Key_PageUp || event.key === Qt.Key_PageDown) {
              root.ensureConfigFileCursorVisible()
              Qt.callLater(root.ensureConfigFileCursorVisible)
            }
          }
        }

        // Some Qt builds coalesce cursor-change callbacks while a key
        // is held. Keep the viewport following the cursor until the
        // repeat finishes, including the exact bottom end position.
        Timer {
          id: configFileCursorVisibilityTimer
          interval: 16
          repeat: true
          running: root.setupOpen && root.configFileModeEnabled
            && configFileEditor.visible && configFileEditor.activeFocus
          onTriggered: root.ensureConfigFileCursorVisible()
        }
      }

      Text {
        visible: root.configFileStatus !== ""
        width: parent.width
        text: root.configFileStatus
        color: root.accentColor
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      Text {
        visible: root.configFileError !== ""
        width: parent.width
        text: root.configFileError
        color: root.urgent
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      Row {
        width: parent.width
        spacing: Style.space(8)

        AcButton {
          id: configFileApplyButton
          width: parent.width - configFileReloadButton.width - parent.spacing
          height: Style.space(38)
          text: root.configFileBusy ? "APPLYING…" : "APPLY CONFIG"
          iconText: root.configFileBusy ? "" : "✓"
          iconSize: Style.font.body
          fontSize: Style.font.bodySmall
          enabled: !root.configFileBusy && !root.preferenceBusy
          fontFamily: root.fontFamily
          foreground: root.accentTextColor
          accent: root.accentColor
          background: root.accentColor
          bordered: false
          radius: root.compactRadius
          focusable: true
          Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
              event.accepted = true
              if (root.configFileBackwardTab(event))
                configFileEditor.forceActiveFocus()
              else
                configFileReloadButton.forceActiveFocus()
            } else if (event.key === Qt.Key_Escape) {
              event.accepted = true
              root.cancelSetup()
            }
          }
          onClicked: root.applyConfigFile()
        }

        AcButton {
          id: configFileReloadButton
          width: Style.space(102)
          height: Style.space(38)
          text: "RELOAD"
          fontSize: Style.font.caption
          enabled: !root.configFileBusy && !root.preferenceBusy
          fontFamily: root.fontFamily
          foreground: root.foreground
          accent: root.accentColor
          background: root.alpha(root.foreground, 0.025)
          bordered: !root.compactChromeEnabled
          radius: root.compactRadius
          focusable: true
          tooltipText: "Discard edits and reload the current settings"
          Keys.onPressed: function(event) {
            if (event.key === Qt.Key_Tab || event.key === Qt.Key_Backtab) {
              event.accepted = true
              if (root.configFileBackwardTab(event))
                configFileApplyButton.forceActiveFocus()
              else
                configFileModeToggle.forceActiveFocus()
            } else if (event.key === Qt.Key_Escape) {
              event.accepted = true
              root.cancelSetup()
            }
          }
          onClicked: {
            root.reloadConfigFile()
          }
        }
      }
    }
  }

  BorderSurface {
    id: setupCard
    visible: !root.configured
    width: parent.width
    implicitHeight: setupForm.implicitHeight + Style.space(32)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.foreground, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.16), 1))

    Column {
      id: setupForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(16)
      spacing: Style.space(9)

      Row {
        width: parent.width
        spacing: Style.space(8)

        Text {
          width: parent.width - setupStep.implicitWidth - parent.spacing
          text: root.configured ? "Connection settings" : "Connect Home Assistant"
          color: root.foreground
          font.family: root.fontFamily
          font.pixelSize: Style.font.subtitle
          font.bold: true
        }

        Text {
          id: setupStep
          text: root.setupEntityOptions.length > 0 ? "2 / 2" : "1 / 2"
          color: root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.bold: true
          font.letterSpacing: 0.8
        }
      }

      Text {
        width: parent.width
        text: root.setupEntityOptions.length > 0
          ? "Home Assistant is connected. Choose which climate entity this widget should control."
          : "Use the same Home Assistant account that already manages your air conditioners."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      Text {
        text: "HOME ASSISTANT ADDRESS"
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        font.letterSpacing: 0.8
      }

      Row {
        id: setupAddressRow
        width: parent.width
        spacing: Style.space(5)

        Text {
          id: setupSchemeLabel
          text: root.setupAddressScheme + "://"
          color: root.controlAccentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          font.bold: true
          anchors.verticalCenter: parent.verticalCenter
        }

        TextField {
          id: setupHostField
          width: Math.max(0, setupAddressRow.width
            - setupSchemeLabel.implicitWidth - setupPortSeparator.implicitWidth
            - setupPortField.width - setupAddressRow.spacing * 3)
          enabled: !root.setupBusy && !root.localServerBusy
          placeholderText: "homeassistant.local or 192.168.0.10"
          text: root.setupAddressHost
          foreground: root.foreground
          accent: root.controlAccentColor
          font.family: root.fontFamily
          inputMethodHints: Qt.ImhUrlCharactersOnly
          selectByMouse: true
          background: BorderSurface {
            color: root.controlSurfaceColor(setupHostField)
            borderSpec: root.controlSurfaceBorder(setupHostField)
            radius: root.compactRadius
          }
          onTextChanged: {
            if (!root.setupAddressSyncing && text !== root.setupAddressHost)
              root.setupAddressHost = text
          }
          onEditingFinished: root.updateSetupUrlFromAddress()
          onAccepted: {
            root.updateSetupUrlFromAddress()
            setupPortField.forceActiveFocus()
          }
          Keys.onEscapePressed: if (root.configured) root.cancelSetup()
        }

        Text {
          id: setupPortSeparator
          text: ":"
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.body
          anchors.verticalCenter: parent.verticalCenter
        }

        TextField {
          id: setupPortField
          width: Style.space(72)
          enabled: !root.setupBusy && !root.localServerBusy
          placeholderText: "8123"
          text: root.setupAddressPort
          foreground: root.foreground
          accent: root.controlAccentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          horizontalAlignment: Text.AlignHCenter
          inputMethodHints: Qt.ImhDigitsOnly
          maximumLength: 5
          validator: IntValidator { bottom: 1; top: 65535 }
          selectByMouse: true
          background: BorderSurface {
            color: root.controlSurfaceColor(setupPortField)
            borderSpec: root.controlSurfaceBorder(setupPortField)
            radius: root.compactRadius
          }
          onTextChanged: {
            if (!root.setupAddressSyncing && text !== root.setupAddressPort)
              root.setupAddressPort = text
          }
          onEditingFinished: root.updateSetupUrlFromAddress()
          onAccepted: {
            root.updateSetupUrlFromAddress()
            setupTokenField.forceActiveFocus()
          }
        }
      }

      Text {
        width: parent.width
        text: "Enter the Home Assistant hostname or IP address and port. HTTP is the default; HTTPS and reverse-proxy paths are supported."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      Text {
        text: "LONG-LIVED ACCESS TOKEN"
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        font.bold: true
        font.letterSpacing: 0.8
      }

      TextField {
        id: setupTokenField
        width: parent.width
        enabled: !root.setupBusy && !root.localServerBusy
        password: true
        placeholderText: root.configured
          ? "Paste a new token to replace the saved one"
          : "Paste your Home Assistant token"
        text: root.setupToken
        foreground: root.foreground
        accent: root.controlAccentColor
        font.family: root.fontFamily
        selectByMouse: true
        background: BorderSurface {
          color: root.controlSurfaceColor(setupTokenField)
          borderSpec: root.controlSurfaceBorder(setupTokenField)
          radius: root.compactRadius
        }
        onTextChanged: if (text !== root.setupToken) root.setupToken = text
        onAccepted: root.submitSetup()
        Keys.onEscapePressed: if (root.configured) root.cancelSetup()
      }

      Text {
        width: parent.width
        text: "In Home Assistant, open your profile → Security → Long-Lived Access Tokens → Create Token. Copy it immediately, Home Assistant only shows it once, then paste it here."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      AcDropdown {
        id: setupEntityDropdown
        visible: root.setupEntityOptions.length > 0
        width: parent.width
        label: "AIR CONDITIONER"
        options: root.setupDropdownOptions
        value: root.setupSelectedEntity
        foreground: root.foreground
        background: root.appearanceBackgroundColor
        popupBorder: root.appearancePopupBorderColor
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        controlRadius: root.compactRadius
        chromeLess: root.compactChromeEnabled
        onChanged: function(value) { root.setupSelectedEntity = value }
      }

      BorderSurface {
        visible: root.setupError !== ""
        width: parent.width
        implicitHeight: setupMessage.implicitHeight + Style.space(18)
        color: root.surfaceColor(root.alpha(root.setupEntityOptions.length > 0 ? root.accentColor : root.urgent, 0.09))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.setupEntityOptions.length > 0 ? root.accentColor : root.urgent, 0.32), 1))
        radius: root.compactRadius

        Text {
          id: setupMessage
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: root.setupError
          color: root.setupEntityOptions.length > 0 ? root.accentColor : root.urgent
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          wrapMode: Text.WordWrap
        }
      }

      BorderSurface {
        id: onboardingControlsCard
        visible: !root.configured
        width: parent.width
        implicitHeight: onboardingControlsForm.implicitHeight + Style.space(24)
        radius: root.compactRadius
        color: root.surfaceColor(root.alpha(root.accentColor, 0.045))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.22), 1))

        Column {
          id: onboardingControlsForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(12)
          spacing: Style.space(8)

          Row {
            width: parent.width
            spacing: Style.space(8)

            Text {
              width: Style.space(28)
              height: Style.space(28)
              text: "󰒓"
              color: root.accentColor
              font.family: root.fontFamily
              font.pixelSize: Style.font.display
              horizontalAlignment: Text.AlignHCenter
              verticalAlignment: Text.AlignVCenter
            }

            Column {
              width: parent.width - Style.space(36)
              spacing: Style.space(1)

              Text {
                width: parent.width
                text: "CHOOSE YOUR CONTROLS"
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                font.bold: true
                font.letterSpacing: 0.8
              }

              Text {
                width: parent.width
                text: "These preferences are saved with your connection and can be changed later."
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
            }
          }

          ChromeToggle {
            width: parent.width
            label: "Show climate controls"
            description: "Show mode, fan-speed, and per-AC temperature controls in the panel."
            checked: root.showClimateControls
            enabled: !root.setupBusy
            foreground: root.foreground
            accent: root.controlAccentColor
            fontFamily: root.fontFamily
            chromeLess: root.compactChromeEnabled
            onClicked: root.showClimateControls = !root.showClimateControls
          }

          ChromeToggle {
            width: parent.width
            label: "MasterSwitch"
            description: "One guarded power button turns every available AC on or off, independently of climate controls."
            checked: root.masterSwitchEnabled
            enabled: !root.setupBusy
            foreground: root.foreground
            accent: root.controlAccentColor
            fontFamily: root.fontFamily
            chromeLess: root.compactChromeEnabled
            onClicked: root.masterSwitchEnabled = !root.masterSwitchEnabled
          }

          BorderSurface {
            visible: root.masterSwitchEnabled || height > 0.5
            width: parent.width
            implicitHeight: onboardingMasterSwitchWarning.implicitHeight + Style.space(18)
            height: root.masterSwitchEnabled ? implicitHeight : 0
            opacity: root.masterSwitchEnabled ? 1 : 0
            clip: true
            color: root.surfaceColor(root.alpha(root.urgent, 0.07))
            borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.25), 1))
            radius: root.compactRadius

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            Text {
              id: onboardingMasterSwitchWarning
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              anchors.leftMargin: Style.space(10)
              anchors.rightMargin: Style.space(10)
              text: "Warning: I'm not responsible for wrecking your electricity bill."
              color: root.urgent
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
            }
          }

        }
      }

      AcButton {
        width: parent.width
        height: Style.space(40)
        text: root.setupActionLabel
        iconText: root.setupBusy ? "" : "→"
        iconSize: Style.font.body
        fontSize: Style.font.bodySmall
        enabled: root.setupCanSubmit
        fontFamily: root.fontFamily
        foreground: root.accentTextColor
        accent: root.accentColor
        background: root.accentColor
        bordered: false
        radius: root.compactRadius
        onClicked: root.submitSetup()

        LoadingRing {
          visible: root.setupBusy
          anchors.left: parent.left
          anchors.leftMargin: Style.space(14)
          anchors.verticalCenter: parent.verticalCenter
          width: Style.space(16)
          height: width
          color: root.accentTextColor
          strokeWidth: Style.space(2)
        }
      }

      AcButton {
        width: parent.width
        height: Style.space(40)
        text: "HOME ASSISTANT SETTINGS"
        iconText: "󰏌"
        iconSize: Style.font.body
        fontSize: Style.font.bodySmall
        enabled: !root.setupBusy && !root.localServerBusy
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.foreground, 0.025)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        tooltipText: "Open the Home Assistant address used by this widget"
        onClicked: root.openHomeAssistantSettings()
      }

      Text {
        width: parent.width
        text: root.configured
          ? "Changing this connection replaces the saved Home Assistant token."
          : "Your air conditioner or climate integration must already be set up in Home Assistant."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        horizontalAlignment: Text.AlignHCenter
        wrapMode: Text.WordWrap
      }
    }
  }

  BorderSurface {
    id: localServerCard
    visible: !root.configured
    width: parent.width
    implicitHeight: localServerForm.implicitHeight + Style.space(32)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))

    Column {
      id: localServerForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(16)
      spacing: Style.space(9)

      Row {
        width: parent.width
        spacing: Style.space(9)

        Text {
          width: Style.space(30)
          height: Style.space(30)
          text: "󰒓"
          color: root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.display
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
        }

        Column {
          width: parent.width - Style.space(39)
          spacing: Style.space(1)

          Text {
            width: parent.width
            text: root.configured ? "RUN HOME ASSISTANT LOCALLY" : "NO SERVER YET?"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }

          Text {
            width: parent.width
            text: "Create a self-hosted Home Assistant server on this PC for your AC setup."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            wrapMode: Text.WordWrap
          }
        }
      }

      BorderSurface {
        width: parent.width
        implicitHeight: localServerDetails.implicitHeight + Style.space(18)
        color: root.surfaceColor(root.alpha(root.foreground, 0.025))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.11), 1))
        radius: root.compactRadius

        Text {
          id: localServerDetails
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: "This pulls the official Home Assistant Container image, stores its data in ~/.local/share/omarchy/homeassistant by default, and keeps it running through Docker. You still need to finish Home Assistant onboarding, add your AC or climate integration, and create a long-lived token."
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }

      Text {
        width: parent.width
        text: "Docker may ask for administrator permission to install or start its service. Host networking helps local AC discovery, so your firewall controls whether other devices can reach Home Assistant."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      BorderSurface {
        visible: root.localServerConfirming || height > 0.5
        width: parent.width
        implicitHeight: localServerConfirmDetails.implicitHeight + Style.space(18)
        height: root.localServerConfirming ? implicitHeight : 0
        opacity: root.localServerConfirming ? 1 : 0
        clip: true
        color: root.surfaceColor(root.alpha(root.accentColor, 0.08))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.30), 1))
        radius: root.compactRadius

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        Text {
          id: localServerConfirmDetails
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: "This runs the local setup script. It may install Docker, download Home Assistant, and ask for administrator permission."
          color: root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(8)

        CriticalActionSplit {
          id: localServerAction
          width: parent.width - localServerGuideButton.width - parent.spacing
          height: Style.space(40)
          idleText: root.localServerReady ? "OPEN HOME ASSISTANT" : "SET UP LOCALLY"
          busyText: "SETTING UP…"
          confirmText: "RUN SETUP"
          idleIcon: root.localServerReady ? "↗" : "󰒓"
          idleTooltip: root.localServerReady
            ? "Open the local Home Assistant server"
            : "Prepare the local Home Assistant setup"
          confirmTooltip: "Run the local Home Assistant setup script"
          backTooltip: "Cancel local Home Assistant setup"
          actionColor: root.accentColor
          actionTextColor: root.accentTextColor
          idleBackground: root.alpha(root.accentColor, 0.07)
          backTextColor: root.foreground
          backBackground: root.alpha(root.foreground, 0.025)
          controlRadius: root.compactRadius
          chromeLess: root.compactChromeEnabled
          fontFamily: root.fontFamily
          confirming: root.localServerConfirming
          busy: root.localServerBusy
          actionEnabled: !root.localServerBusy && !root.setupBusy && !root.preferenceBusy
          onActionRequested: root.localServerReady
            ? root.openLocalServer() : root.requestLocalServerSetup()
          onBackRequested: root.cancelLocalServerSetup()
        }

        AcButton {
          id: localServerGuideButton
          width: Style.space(112)
          height: Style.space(40)
          text: "GUIDE"
          fontSize: Style.font.caption
          fontFamily: root.fontFamily
          foreground: root.foreground
          accent: root.accentColor
          background: root.alpha(root.foreground, 0.025)
          bordered: !root.compactChromeEnabled
          radius: root.compactRadius
          tooltipText: root.homeAssistantLinuxGuideUrl
          enabled: !root.localServerBusy && !root.localServerConfirming
          onClicked: Qt.openUrlExternally(root.homeAssistantLinuxGuideUrl)
        }
      }

      BorderSurface {
        readonly property bool hasLocalServerStatus: root.localServerMessage !== ""
          || root.localServerError !== ""
        visible: hasLocalServerStatus || height > 0.5
        width: parent.width
        implicitHeight: localServerStatus.implicitHeight + Style.space(18)
        height: hasLocalServerStatus ? implicitHeight : 0
        opacity: hasLocalServerStatus ? 1 : 0
        clip: true
        color: root.surfaceColor(root.alpha(root.localServerError !== "" ? root.urgent : root.accentColor, 0.09))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.localServerError !== "" ? root.urgent : root.accentColor, 0.32), 1))
        radius: root.compactRadius

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        Text {
          id: localServerStatus
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: root.localServerError !== ""
            ? root.localServerError : root.localServerMessage
          color: root.localServerError !== "" ? root.urgent : root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.bodySmall
          wrapMode: Text.WordWrap
        }
      }
    }
  }

  BorderSurface {
    id: advancedSettingsCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "preferences"
    width: parent.width
    implicitHeight: advancedSettingsForm.implicitHeight + Style.space(32)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))

    Column {
      id: advancedSettingsForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(16)
      spacing: Style.space(9)

      Text {
        width: parent.width
        text: "PREFERENCES"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Optional controls stay hidden until you ask for them. All choices are saved locally."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      ChromeToggle {
        width: parent.width
        label: "Show climate controls"
        description: "Show mode, fan-speed, and per-AC temperature controls in the panel."
        checked: root.showClimateControls
        enabled: !root.setupBusy && !root.preferenceBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setShowClimateControlsEnabled(!root.showClimateControls)
      }

      BorderSurface {
        id: barTemperaturesSettingsCard
        width: parent.width
        implicitHeight: barTemperaturesSettingsForm.implicitHeight + Style.space(20)
        color: root.surfaceColor(root.alpha(root.foreground, 0.018))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.10), 1))
        radius: root.compactRadius

        Column {
          id: barTemperaturesSettingsForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(10)
          spacing: Style.space(7)

          Text {
            width: parent.width
            text: "BAR TEMPERATURES"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Text {
            width: parent.width
            text: "Choose whether the bar shows the ambient temperature, target temperature, or both."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          Row {
            id: temperatureDisplayChoices
            width: parent.width
            spacing: Style.space(6)

            Repeater {
              model: [
                { value: "ambient", label: "AMBIENT" },
                { value: "target", label: "TARGET" },
                { value: "both", label: "BOTH" },
              ]

              AcButton {
                required property var modelData
                width: (temperatureDisplayChoices.width
                  - temperatureDisplayChoices.spacing * 2) / 3
                height: Style.space(34)
                text: modelData.label
                fontSize: Style.font.caption
                horizontalPadding: Style.space(4)
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                selected: root.temperatureDisplay === modelData.value
                enabled: !root.preferenceBusy
                radius: root.compactRadius
                tooltipText: "Show " + modelData.label.toLowerCase() + " temperature in the bar"
                onClicked: root.setTemperatureDisplay(modelData.value)
              }
            }
          }
        }
      }

      BorderSurface {
        id: temperatureUnitSettingsCard
        width: parent.width
        implicitHeight: temperatureUnitSettingsForm.implicitHeight + Style.space(20)
        color: root.surfaceColor(root.alpha(root.foreground, 0.018))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.10), 1))
        radius: root.compactRadius

        Column {
          id: temperatureUnitSettingsForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(10)
          spacing: Style.space(7)

          Text {
            width: parent.width
            text: "TEMPERATURE UNIT"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Text {
            width: parent.width
            text: "Choose the unit shown by the panel and chart. Controls are converted before they are sent to Home Assistant."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          Row {
            id: temperatureUnitChoices
            readonly property int optionCount: 3
            width: parent.width
            spacing: Style.space(6)

            Repeater {
              model: [
                { value: "celsius", label: "CELSIUS" },
                { value: "fahrenheit", label: "FAHRENHEIT" },
                { value: "kelvin", label: "KELVIN" },
              ]

              AcButton {
                required property var modelData
                width: (temperatureUnitChoices.width
                  - temperatureUnitChoices.spacing * (temperatureUnitChoices.optionCount - 1))
                  / temperatureUnitChoices.optionCount
                height: Style.space(34)
                text: modelData.label
                fontSize: Style.font.caption
                horizontalPadding: Style.space(3)
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                selected: root.displayTemperatureUnitCode === modelData.value
                enabled: !root.preferenceBusy
                radius: root.compactRadius
                tooltipText: "Show temperatures in " + modelData.label.toLowerCase()
                onClicked: root.setTemperatureUnit(modelData.value)
              }
            }
          }
        }
      }

      BorderSurface {
        id: historySettingsGroup
        width: parent.width
        implicitHeight: historySettingsGroupForm.implicitHeight + Style.space(20)
        color: root.surfaceColor(root.alpha(root.foreground, 0.018))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.10), 1))
        radius: root.compactRadius

        Column {
          id: historySettingsGroupForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(10)
          spacing: Style.space(7)

          Text {
            width: parent.width
            text: "AMBIENT TEMPERATURE CHART"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          ChromeToggle {
            width: parent.width
            label: "Ambient temperature chart"
            description: "Show the recorded ambient temperature history in the main panel."
            checked: root.historyEnabled
            enabled: !root.setupBusy && !root.preferenceBusy
            foreground: root.foreground
            accent: root.controlAccentColor
            fontFamily: root.fontFamily
            chromeLess: root.compactChromeEnabled
            onClicked: root.setHistoryEnabled(!root.historyEnabled)
          }

          BorderSurface {
            id: historySourceSettingsCard
            width: parent.width
            implicitHeight: historySourceSettingsForm.implicitHeight + Style.space(20)
            color: root.surfaceColor(root.alpha(root.foreground, 0.012))
            borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.06), 1))
            radius: root.compactRadius

            Column {
              id: historySourceSettingsForm
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.top: parent.top
              anchors.margins: Style.space(10)
              spacing: Style.space(7)

              Text {
                width: parent.width
                text: "HISTORY SOURCE"
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                font.bold: true
                font.letterSpacing: 0.8
              }

              Text {
                width: parent.width
                text: "Choose where the ambient chart is recorded."
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }

              Row {
                id: historySourceChoices
                width: parent.width
                spacing: Style.space(6)

                AcButton {
                  width: (parent.width - parent.spacing) / 2
                  height: Style.space(34)
                  text: "LOCAL"
                  fontSize: Style.font.caption
                  horizontalPadding: Style.space(4)
                  foreground: root.foreground
                  accent: root.accentColor
                  background: root.alpha(root.foreground, 0.025)
                  bordered: !root.compactChromeEnabled
                  selected: root.historySource === "local"
                  enabled: !root.preferenceBusy
                  radius: root.compactRadius
                  tooltipText: "Log on this PC while it is on"
                  onClicked: root.setHistorySource("local")
                }

                AcButton {
                  width: (parent.width - parent.spacing) / 2
                  height: Style.space(34)
                  text: "EXTERNAL SERVER"
                  fontSize: Style.font.caption
                  horizontalPadding: Style.space(4)
                  foreground: root.foreground
                  accent: root.accentColor
                  background: root.alpha(root.foreground, 0.025)
                  bordered: !root.compactChromeEnabled
                  selected: root.historySource === "server"
                  enabled: !root.preferenceBusy
                  radius: root.compactRadius
                  tooltipText: "Log on the same external host that runs Home Assistant"
                  onClicked: root.setHistorySource("server")
                }
              }

              Column {
        id: remoteHistorySection
        visible: root.historySource === "server" || height > 0.5
        width: parent.width
        height: root.historySource === "server" ? implicitHeight : 0
        opacity: root.historySource === "server" ? 1 : 0
        clip: true
        spacing: Style.space(7)

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        BorderSurface {
          id: remoteHistoryCard
          width: parent.width
          implicitHeight: (root.remoteHistoryConfigured && !root.remoteHistoryReconfiguring
            ? remoteHistoryPairedSummary.implicitHeight : remoteHistoryForm.implicitHeight)
            + Style.space(24)
          radius: root.compactRadius
          color: root.surfaceColor(root.alpha(root.accentColor, 0.045))
          borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.24), 1))

          Behavior on implicitHeight {
            NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
          }

          Column {
            id: remoteHistoryPairedSummary
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Style.space(12)
            spacing: Style.space(7)
            visible: root.remoteHistoryConfigured && !root.remoteHistoryReconfiguring
            height: visible ? implicitHeight : 0
            opacity: visible ? 1 : 0
            clip: true

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            Row {
              width: parent.width
              spacing: Style.space(8)

              Text {
                width: Style.space(28)
                height: Style.space(28)
                text: "󰒓"
                color: root.accentColor
                font.family: root.fontFamily
                font.pixelSize: Style.font.display
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
              }

              Column {
                width: parent.width - Style.space(36)
                spacing: Style.space(1)

                Text {
                  width: parent.width
                  text: "EXTERNAL SERVER"
                  color: root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  font.bold: true
                  font.letterSpacing: 0.8
                }

                Row {
                  width: parent.width
                  spacing: Style.space(8)

                  Text {
                    text: root.remoteHistoryStatusText
                    color: root.remoteHistoryStatusColor
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.caption
                    font.bold: true
                    font.letterSpacing: 0.8
                  }

                  Text {
                    text: "·"
                    color: root.dim
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.caption
                    font.bold: true
                    verticalAlignment: Text.AlignVCenter
                  }

                  ServerStatus {
                    id: externalHistoryConnectionStatus
                    visible: root.remoteHistoryConnected
                    connected: true
                    pingMs: root.remoteHistoryPingMs
                    hideConnectedDot: true
                    metricDotBeforeValue: true
                    statusSpacing: Style.space(8)
                    foreground: root.foreground
                    warningColor: root.warning
                    urgentColor: root.urgent
                    metricLabel: "SSH READ"
                    fontFamily: root.fontFamily
                  }
                }
              }
            }

            BorderSurface {
              width: parent.width
              implicitHeight: remoteHistoryPairedTarget.implicitHeight + Style.space(16)
              color: root.surfaceColor(root.alpha(root.accentColor, 0.07))
              borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.24), 1))
              radius: root.compactRadius

              Text {
                id: remoteHistoryPairedTarget
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Style.space(10)
                anchors.rightMargin: Style.space(10)
                text: root.remoteHistoryTarget + ":" + root.remoteHistoryPortText
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                elide: Text.ElideRight
              }
            }

            AcButton {
              width: parent.width
              height: Style.space(36)
              text: "RECONNECT / CHANGE"
              fontSize: Style.font.caption
              fontFamily: root.fontFamily
              foreground: root.foreground
              accent: root.accentColor
              background: root.alpha(root.foreground, 0.025)
              bordered: !root.compactChromeEnabled
              radius: root.compactRadius
              enabled: !root.remoteHistoryBusy && !root.preferenceBusy
              tooltipText: "Edit the external server connection"
              onClicked: {
                root.beginRemoteHistoryReconfigure()
              }
            }
          }

          Column {
            id: remoteHistoryForm
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.top: parent.top
            anchors.margins: Style.space(12)
            spacing: Style.space(7)
            visible: !root.remoteHistoryConfigured || root.remoteHistoryReconfiguring
            height: visible ? implicitHeight : 0
            opacity: visible ? 1 : 0
            clip: true

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            Row {
              width: parent.width
              spacing: Style.space(8)

              Text {
                width: Style.space(28)
                height: Style.space(28)
                text: "󰒓"
                color: root.accentColor
                font.family: root.fontFamily
                font.pixelSize: Style.font.display
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
              }

              Column {
                width: parent.width - Style.space(36)
                spacing: Style.space(1)

                Text {
                  width: parent.width
                  text: "EXTERNAL SERVER"
                  color: root.foreground
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  font.bold: true
                  font.letterSpacing: 0.8
                }

                Text {
                  width: parent.width
                  text: "The external server must be the same host that runs Home Assistant. It records there while this PC sleeps, shuts down, or restarts."
                  color: root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  wrapMode: Text.WordWrap
                }
              }
            }

            BorderSurface {
              width: parent.width
              implicitHeight: remoteHistorySafetyText.implicitHeight + Style.space(18)
              color: root.surfaceColor(root.alpha(root.foreground, 0.025))
              borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.12), 1))
              radius: root.compactRadius

              Text {
                id: remoteHistorySafetyText
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Style.space(10)
                anchors.rightMargin: Style.space(10)
                text: "SAFE BY DESIGN · Reviewable source files only. No root privileges, package installs, open ports, telemetry, or Home Assistant control calls. One user timer reads every available climate state and writes one owner-only 31-day file on the external host."
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
            }

            Row {
              id: remoteHistoryTargetRow
              width: parent.width
              spacing: Style.space(8)

              Column {
                width: parent.width - remoteHistoryPortColumn.width - parent.spacing
                spacing: Style.space(3)

                Text {
                  width: parent.width
                  text: "SSH SERVER ADDRESS"
                  color: root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  font.bold: true
                  font.letterSpacing: 0.8
                }

                TextField {
                  id: remoteHistoryTargetField
                  width: parent.width
                  height: Style.space(38)
                  text: root.remoteHistoryTarget
                  placeholderText: "user@server-ip"
                  enabled: !root.remoteHistoryBusy
                  foreground: root.foreground
                  accent: root.controlAccentColor
                  font.family: root.fontFamily
                  selectByMouse: true
                  background: BorderSurface {
                    color: root.controlSurfaceColor(remoteHistoryTargetField)
                    borderSpec: root.controlSurfaceBorder(remoteHistoryTargetField)
                    radius: root.compactRadius
                  }
                  onTextChanged: if (text !== root.remoteHistoryTarget)
                    root.remoteHistoryTarget = text
                }
              }

              Column {
                id: remoteHistoryPortColumn
                width: Style.space(74)
                spacing: Style.space(3)

                Text {
                  width: parent.width
                  text: "SSH PORT"
                  color: root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  font.bold: true
                  font.letterSpacing: 0.8
                }

                TextField {
                  id: remoteHistoryPortField
                  width: parent.width
                  height: Style.space(38)
                  text: root.remoteHistoryPortText
                  placeholderText: "22"
                  enabled: !root.remoteHistoryBusy
                  foreground: root.foreground
                  accent: root.controlAccentColor
                  font.family: root.fontFamily
                  inputMethodHints: Qt.ImhFormattedNumbersOnly
                  selectByMouse: true
                  background: BorderSurface {
                    color: root.controlSurfaceColor(remoteHistoryPortField)
                    borderSpec: root.controlSurfaceBorder(remoteHistoryPortField)
                    radius: root.compactRadius
                  }
                  onTextChanged: if (text !== root.remoteHistoryPortText)
                    root.remoteHistoryPortText = text
                }
              }
            }

            Text {
              width: parent.width
              text: "HOME ASSISTANT URL ON EXTERNAL SERVER"
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              font.bold: true
              font.letterSpacing: 0.8
            }

            TextField {
              id: remoteHistoryUrlField
              width: parent.width
              height: Style.space(38)
              text: root.remoteHistoryUrl
              placeholderText: root.remoteHistoryDefaultUrl
              enabled: !root.remoteHistoryBusy
              foreground: root.foreground
              accent: root.controlAccentColor
              font.family: root.fontFamily
              inputMethodHints: Qt.ImhUrlCharactersOnly
              selectByMouse: true
              background: BorderSurface {
                color: root.controlSurfaceColor(remoteHistoryUrlField)
                borderSpec: root.controlSurfaceBorder(remoteHistoryUrlField)
                radius: root.compactRadius
              }
              onTextChanged: if (text !== root.remoteHistoryUrl)
                root.remoteHistoryUrl = text
            }

            Text {
              width: parent.width
              text: "Use the URL reachable from that same external host, usually http://127.0.0.1:8123. CONNECT TO SERVER only verifies SSH and saves this pairing. INSTALL / UPDATE TIMER is only for first-time setup or when the remote logger needs changing."
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
            }

            Column {
              id: remoteHistoryActionColumn
              width: parent.width
              spacing: Style.space(6)

              AcButton {
                id: remoteHistoryConnectButton
                width: parent.width
                height: Style.space(44)
                text: root.remoteHistoryBusy && root.remoteHistoryAction === "connect"
                  ? "CONNECTING…" : "CONNECT TO SERVER"
                iconText: root.remoteHistoryBusy ? "" : "󰒓"
                iconSize: Style.font.body
                fontSize: Style.font.bodySmall
                fontFamily: root.fontFamily
                foreground: root.accentTextColor
                accent: root.accentColor
                background: root.accentColor
                bordered: false
                radius: root.compactRadius
                enabled: !root.remoteHistoryBusy
                  && !root.remoteHistorySourceBusy && !root.preferenceBusy
                tooltipText: "Verify the SSH address and pair with an existing external history server"
                onClicked: root.startRemoteHistoryConnect()

                LoadingRing {
                  visible: root.remoteHistoryBusy && root.remoteHistoryAction === "connect"
                  anchors.left: parent.left
                  anchors.leftMargin: Style.space(12)
                  anchors.verticalCenter: parent.verticalCenter
                  width: Style.space(16)
                  height: width
                  color: root.accentTextColor
                  strokeWidth: Style.space(2)
                }
              }

              AcButton {
                id: remoteHistoryInstallButton
                width: parent.width
                height: Style.space(44)
                text: root.remoteHistoryBusy && root.remoteHistoryAction === "install"
                  ? "INSTALLING…" : "INSTALL / UPDATE TIMER"
                iconText: root.remoteHistoryBusy ? "" : "󰒓"
                iconSize: Style.font.body
                fontSize: Style.font.bodySmall
                fontFamily: root.fontFamily
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.foreground, 0.06)
                bordered: !root.compactChromeEnabled
                radius: root.compactRadius
                enabled: !root.remoteHistoryBusy
                  && !root.remoteHistorySourceBusy && !root.preferenceBusy
                tooltipText: "Copy the reviewed files and install or update the user timer over SSH"
                onClicked: root.startRemoteHistoryInstall()

                LoadingRing {
                  visible: root.remoteHistoryBusy && root.remoteHistoryAction === "install"
                  anchors.left: parent.left
                  anchors.leftMargin: Style.space(12)
                  anchors.verticalCenter: parent.verticalCenter
                  width: Style.space(16)
                  height: width
                  color: root.foreground
                  strokeWidth: Style.space(2)
                }
              }

              AcButton {
                id: remoteHistoryCancelButton
                visible: root.remoteHistoryConfigured && root.remoteHistoryReconfiguring
                width: parent.width
                height: visible ? Style.space(40) : 0
                text: "CANCEL"
                fontSize: Style.font.caption
                fontFamily: root.fontFamily
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                radius: root.compactRadius
                enabled: !root.remoteHistoryBusy && !root.preferenceBusy
                tooltipText: "Keep the current external-server pairing"
                onClicked: root.cancelRemoteHistoryReconfigure()
              }
            }

            Row {
              id: remoteHistoryLinkRow
              width: parent.width
              spacing: Style.space(6)

              AcButton {
                width: parent.width
                height: Style.space(38)
                text: "GUIDE"
                iconText: "󰏌"
                iconSize: Style.font.body
                fontSize: Style.font.caption
                horizontalPadding: Style.space(3)
                fontFamily: root.fontFamily
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                radius: root.compactRadius
                tooltipText: "Open the external-server setup guide on GitHub"
                enabled: !root.remoteHistoryBusy && !root.remoteHistorySourceBusy
                onClicked: root.openExternalHistoryGuide()
              }
            }

            Row {
              id: remoteHistoryCopyRow
              width: parent.width
              spacing: Style.space(6)

              AcButton {
                width: parent.width
                height: Style.space(38)
                text: root.remoteHistorySourceBusy ? "PREPARING…" : "COPY SOURCE"
                fontSize: Style.font.caption
                horizontalPadding: Style.space(3)
                fontFamily: root.fontFamily
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                radius: root.compactRadius
                tooltipText: "Copy all reviewable external-server and uninstall source files"
                enabled: !root.remoteHistoryBusy && !root.remoteHistorySourceBusy
                onClicked: root.copyRemoteHistorySource()
              }
            }

            BorderSurface {
              visible: root.remoteHistoryMessage !== "" || root.remoteHistoryError !== ""
              width: parent.width
              implicitHeight: remoteHistoryStatus.implicitHeight + Style.space(16)
              color: root.surfaceColor(root.alpha(root.remoteHistoryError !== "" ? root.urgent : root.accentColor, 0.08))
              borderSpec: root.surfaceBorder(Border.flat(root.alpha(
                root.remoteHistoryError !== "" ? root.urgent : root.accentColor, 0.28), 1))
              radius: root.compactRadius

              Text {
                id: remoteHistoryStatus
                anchors.left: parent.left
                anchors.right: parent.right
                anchors.verticalCenter: parent.verticalCenter
                anchors.leftMargin: Style.space(10)
                anchors.rightMargin: Style.space(10)
                text: root.remoteHistoryError !== ""
                  ? root.remoteHistoryError : root.remoteHistoryMessage
                color: root.remoteHistoryError !== "" ? root.urgent : root.accentColor
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }
            }
          }
        }
      }

            }
          }

      BorderSurface {
        id: historyRangeSettingsCard
        readonly property bool historyVisible: root.historyEnabled
        visible: historyVisible || height > 0.5
        width: parent.width
        implicitHeight: historyRangeSettingsForm.implicitHeight + Style.space(20)
        height: historyVisible ? implicitHeight : 0
        opacity: historyVisible ? 1 : 0
        clip: true
        color: root.surfaceColor(root.alpha(root.foreground, 0.012))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.06), 1))
        radius: root.compactRadius

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        Column {
          id: historyRangeSettingsForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(10)
          spacing: Style.space(7)

          Text {
            width: parent.width
            text: "CHART RANGE"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Text {
            width: parent.width
            text: "READINGS FROM THE LAST "
              + root.formatHistoryDuration(root.historyHours)
            color: root.accentColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.35
            wrapMode: Text.WordWrap
          }

          Row {
            id: historyRangeChoices
            width: parent.width
            spacing: Style.space(5)

          Repeater {
            model: root.historyRangeOptions

            AcButton {
              required property var modelData
              width: (historyRangeChoices.width
                - historyRangeChoices.spacing * (root.historyRangeOptions.length - 1))
                / root.historyRangeOptions.length
              height: Style.space(34)
              text: modelData.label
              fontSize: Style.font.caption
              horizontalPadding: Style.space(2)
              foreground: root.foreground
              accent: root.accentColor
              background: root.alpha(root.foreground, 0.025)
              bordered: !root.compactChromeEnabled
              selected: modelData.value === "custom"
                ? root.historyCustom
                : !root.historyCustom && root.historyHours === Number(modelData.value)
              enabled: !root.preferenceBusy
              radius: root.compactRadius
              tooltipText: modelData.value === "custom"
                ? "Use a custom chart range from 1 to " + root.historyMaximumHours() + " hours"
                : "Show the last " + modelData.label.toLowerCase()
              onClicked: root.chooseHistoryRange(modelData.value)
            }
          }
        }

        Row {
          visible: root.experimentalHistoryEnabled && (root.historyCustom || height > 0.5)
          width: parent.width
          height: root.experimentalHistoryEnabled && root.historyCustom ? implicitHeight : 0
          opacity: root.experimentalHistoryEnabled && root.historyCustom ? 1 : 0
          clip: true
          spacing: Style.space(8)

          Behavior on height {
            NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
          }
          Behavior on opacity {
            NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
          }

          TextField {
            id: customHistoryHoursField
            width: parent.width - applyCustomHistoryButton.width - parent.spacing
            height: Style.space(38)
            text: root.customHistoryHoursText
            placeholderText: "Hours (1–" + root.historyMaximumHours() + ")"
            enabled: !root.preferenceBusy
            foreground: root.foreground
            accent: root.controlAccentColor
            font.family: root.fontFamily
            inputMethodHints: Qt.ImhFormattedNumbersOnly
            selectByMouse: true
            background: BorderSurface {
              color: root.controlSurfaceColor(customHistoryHoursField)
              borderSpec: root.controlSurfaceBorder(customHistoryHoursField)
              radius: root.compactRadius
            }
            onTextChanged: if (text !== root.customHistoryHoursText)
              root.customHistoryHoursText = text
            onAccepted: root.applyCustomHistoryRange()
          }

          AcButton {
            id: applyCustomHistoryButton
            width: Style.space(76)
            height: Style.space(38)
            text: "APPLY"
            fontSize: Style.font.caption
            enabled: !root.preferenceBusy
            foreground: root.accentTextColor
            accent: root.accentColor
            background: root.accentColor
            bordered: false
            radius: root.compactRadius
            onClicked: root.applyCustomHistoryRange()
          }
        }

          Text {
            readonly property bool showHistoryDescription: root.historySource === "local"
              || root.experimentalHistoryEnabled
            visible: showHistoryDescription || height > 0.5
            width: parent.width
            height: showHistoryDescription ? implicitHeight : 0
            opacity: showHistoryDescription ? 1 : 0
            clip: true
            text: root.experimentalHistoryEnabled
              ? "The chart shows the selected period ending now. Extended history adds 7-day, 30-day, and custom ranges."
              : "The chart shows the selected hours ending now. Local logging pauses while this PC sleeps or is off. Enable Extended chart history for longer ranges."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }
          }
        }
      }
    }
  }
  }
  }

  BorderSurface {
    id: experimentalCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "experimental"
    width: parent.width
    implicitHeight: experimentalForm.implicitHeight + Style.space(32)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))

    Column {
      id: experimentalForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(16)
      spacing: Style.space(9)

      Text {
        width: parent.width
        text: "EXPERIMENTAL"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Optional features for multi-aircon panels, longer history, and custom styling."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      BorderSurface {
        width: parent.width
        implicitHeight: experimentalWarning.implicitHeight + Style.space(18)
        color: root.surfaceColor(root.alpha(root.urgent, 0.07))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.25), 1))
        radius: root.compactRadius

        Text {
          id: experimentalWarning
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: "EXPERIMENTAL · Optional extras; some details may be less polished."
          color: root.urgent
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }

      ChromeToggle {
        visible: !root.configFileModeEnabled
        width: parent.width
        label: "Config file mode"
        description: "Use the keyboard-first JSON editor above the settings panes. The Home Assistant token stays protected."
        checked: root.configFileModeEnabled
        enabled: !root.preferenceBusy && !root.configFileBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setConfigFileModeEnabled(!root.configFileModeEnabled)
      }

      ChromeToggle {
        width: parent.width
        label: "Global Tab navigation"
        description: "Keep Tab and Shift+Tab inside this panel and move through its controls instead of switching panels."
        checked: root.globalTabNavigationEnabled
        enabled: !root.preferenceBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setGlobalTabNavigationEnabled(!root.globalTabNavigationEnabled)
      }

      ChromeToggle {
        width: parent.width
        label: "MasterSwitch"
        description: "One guarded power button turns every available AC on or off, independently of climate controls."
        checked: root.masterSwitchEnabled
        enabled: !root.preferenceBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setMasterSwitchEnabled(!root.masterSwitchEnabled)
      }

      BorderSurface {
        visible: root.masterSwitchEnabled || height > 0.5
        width: parent.width
        implicitHeight: masterSwitchWarning.implicitHeight + Style.space(18)
        height: root.masterSwitchEnabled ? implicitHeight : 0
        opacity: root.masterSwitchEnabled ? 1 : 0
        clip: true
        color: root.surfaceColor(root.alpha(root.urgent, 0.07))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.25), 1))
        radius: root.compactRadius

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        Text {
          id: masterSwitchWarning
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: "Warning: I'm not responsible for wrecking your electricity bill."
          color: root.urgent
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }

      ChromeToggle {
        width: parent.width
        label: "Multi-aircon panel"
        description: "Add several Home Assistant climate entities below the panel selector."
        checked: root.multiUnitEnabled
        enabled: !root.preferenceBusy && root.selectedEntities.length > 0
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setMultiUnitEnabled(!root.multiUnitEnabled)
      }

      BorderSurface {
        id: multiAirconOptionsCard
        visible: root.multiUnitEnabled || height > 0.5
        width: parent.width
        implicitHeight: multiAirconOptions.implicitHeight + Style.space(20)
        height: root.multiUnitEnabled ? implicitHeight : 0
        opacity: root.multiUnitEnabled ? 1 : 0
        clip: true
        color: root.surfaceColor(root.alpha(root.accentColor, 0.025))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.18), 1))
        radius: root.compactRadius

        Behavior on height { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }

        Column {
          id: multiAirconOptions
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(10)
          height: root.multiUnitEnabled ? implicitHeight : 0
          opacity: root.multiUnitEnabled ? 1 : 0
          clip: true
          spacing: Style.space(7)

          Behavior on height { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
          Behavior on opacity { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }

          ChromeToggle {
            width: parent.width
            label: "Globally synced controls"
            description: "Use one remote for every selected air conditioner, including power."
            checked: root.globalSyncControls
            enabled: !root.preferenceBusy && root.selectedEntities.length > 1
            foreground: root.foreground
            accent: root.controlAccentColor
            fontFamily: root.fontFamily
            chromeLess: root.compactChromeEnabled
            borderSpec: Border.none()
            onClicked: root.setGlobalSyncControls(!root.globalSyncControls)
          }

          Column {
            visible: (!root.globalSyncControls && root.selectedEntities.length > 1) || height > 0.5
            width: parent.width
            height: !root.globalSyncControls && root.selectedEntities.length > 1
              ? implicitHeight : 0
            opacity: !root.globalSyncControls && root.selectedEntities.length > 1 ? 1 : 0
            clip: true
            spacing: Style.space(5)

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            ChromeToggle {
              width: parent.width
              label: "Sync non-power controls"
              description: "Recommended · sync temperature, mode, and fan while each AC keeps its own power button."
              checked: root.syncNonPowerControls
              enabled: !root.preferenceBusy
              foreground: root.foreground
              accent: root.controlAccentColor
              fontFamily: root.fontFamily
              chromeLess: root.compactChromeEnabled
              borderSpec: Border.none()
              onClicked: root.setSyncNonPowerControls(!root.syncNonPowerControls)
            }
          }

          Text {
            width: parent.width
            text: root.selectedEntities.length > 1
              ? (root.globalSyncControls
                ? "The main remote controls all selected ACs together."
                : root.syncNonPowerControls
                  ? "Temperature, mode, and fan stay synced; each AC gets its own power button."
                  : "The main panel will show one compact remote per selected AC.")
              : "Add another air conditioner from the main panel to unlock sync choices."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          Text {
            width: parent.width
            text: "BAR AMBIENT TEMPERATURE"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Text {
            width: parent.width
            text: "Choose the summary shown in the Omarchy bar."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          Row {
            id: barTemperatureChoices
            width: parent.width
            spacing: Style.space(5)

            Repeater {
              model: [
                { value: "average", label: "AVG" },
                { value: "all", label: "ALL" },
                { value: "selected", label: "SELECT" },
              ]

              AcButton {
                required property var modelData
                width: (barTemperatureChoices.width
                  - barTemperatureChoices.spacing * 2) / 3
                height: Style.space(32)
                text: modelData.label
                fontSize: Style.font.caption
                horizontalPadding: Style.space(2)
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                selected: root.barTemperatureMode === modelData.value
                enabled: !root.preferenceBusy
                radius: root.compactRadius
                tooltipText: modelData.value === "average"
                  ? "Average the selected ambient temperatures"
                  : modelData.value === "all" ? "Show all selected ambient temperatures"
                  : "Choose which selected ambient temperatures appear"
                onClicked: root.setBarTemperatureMode(modelData.value)
              }
            }
          }

          Column {
            visible: root.barTemperatureMode === "selected"
            width: parent.width
            spacing: Style.space(5)

            Repeater {
              model: root.selectedEntities

              AcButton {
                required property var modelData
                width: parent.width
                height: Style.space(32)
                text: (root.barTemperatureEntities.indexOf(String(modelData)) >= 0 ? "✓  " : "○  ")
                  + root.entityDisplayName(modelData)
                fontSize: Style.font.caption
                leftAlign: true
                horizontalPadding: Style.space(10)
                foreground: root.foreground
                accent: root.accentColor
                background: root.alpha(root.accentColor,
                  root.barTemperatureEntities.indexOf(String(modelData)) >= 0 ? 0.10 : 0.025)
                bordered: !root.compactChromeEnabled
                selected: root.barTemperatureEntities.indexOf(String(modelData)) >= 0
                enabled: !root.preferenceBusy
                radius: root.compactRadius
                onClicked: root.toggleBarTemperatureEntity(String(modelData))
              }
            }
          }

          ChromeToggle {
            width: parent.width
            label: "Decimal average"
            description: "Show one decimal when averaging multiple AC temperatures."
            checked: root.averageTemperatureDecimals
            enabled: !root.preferenceBusy && root.selectedEntities.length > 1
            foreground: root.foreground
            accent: root.controlAccentColor
            fontFamily: root.fontFamily
            chromeLess: root.compactChromeEnabled
            borderSpec: Border.none()
            onClicked: root.setAverageTemperatureDecimals(!root.averageTemperatureDecimals)
          }
        }
      }

      ChromeToggle {
        width: parent.width
        label: "Extended chart history"
        description: "Unlock 7-day, 30-day, and custom ranges. An always-on external logger is recommended for long recordings."
        checked: root.experimentalHistoryEnabled
        enabled: !root.preferenceBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setExperimentalHistoryEnabled(!root.experimentalHistoryEnabled)
      }

      BorderSurface {
        visible: root.experimentalHistoryEnabled
        width: parent.width
        implicitHeight: extendedHistoryNotice.implicitHeight + Style.space(18)
        color: root.surfaceColor(root.alpha(root.accentColor, 0.06))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.22), 1))
        radius: root.compactRadius

        Text {
          id: extendedHistoryNotice
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.verticalCenter: parent.verticalCenter
          anchors.leftMargin: Style.space(10)
          anchors.rightMargin: Style.space(10)
          text: "Includes 7-day, 30-day, and custom ranges up to 744 hours. For long recordings, an always-on external logger on the Home Assistant host is recommended. It discovers available climate entities automatically."
          color: root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }
      }

      AcButton {
        visible: root.experimentalHistoryEnabled
        width: parent.width
        height: Style.space(34)
        text: "EXTERNAL SERVER SETTINGS"
        iconText: "󰏌"
        iconSize: Style.font.body
        fontSize: Style.font.caption
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.foreground, 0.025)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        tooltipText: "Open Preferences and configure the external Home Assistant host"
        enabled: !root.preferenceBusy
        onClicked: root.settingsSection = "preferences"
      }

      ChromeToggle {
        id: shortcutsToggle
        width: parent.width
        label: "Keyboard shortcuts"
        description: "Enable global controls for the panel, AC power, settings navigation, and refresh. Edit them in Shortcuts."
        checked: root.shortcutsEnabled
        enabled: !root.preferenceBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setShortcutsEnabled(!root.shortcutsEnabled)
      }

      AcButton {
        visible: root.shortcutsEnabled
        width: parent.width
        height: Style.space(34)
        text: "OPEN SHORTCUTS"
        iconText: "→"
        iconSize: Style.font.body
        fontSize: Style.font.caption
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.foreground, 0.025)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        enabled: !root.preferenceBusy
        tooltipText: "Open the keyboard shortcut editor"
        onClicked: root.settingsSection = "shortcuts"
      }

      ChromeToggle {
        width: parent.width
        label: "Extra customisations"
        description: "Enable a dedicated Customisation section for colours and surface finish."
        checked: root.customAppearanceEnabled
        enabled: !root.preferenceBusy
        foreground: root.foreground
        accent: root.controlAccentColor
        fontFamily: root.fontFamily
        chromeLess: root.compactChromeEnabled
        onClicked: root.setCustomAppearanceEnabled(!root.customAppearanceEnabled)
      }

      AcButton {
        visible: root.customAppearanceEnabled
        width: parent.width
        height: Style.space(34)
        text: "OPEN CUSTOMISATION"
        iconText: "→"
        iconSize: Style.font.body
        fontSize: Style.font.caption
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.foreground, 0.025)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        enabled: !root.preferenceBusy
        tooltipText: "Open the customisation editor"
        onClicked: root.settingsSection = "customisation"
      }

      Component {
        id: appearanceOptionsComponent

        Column {
          id: appearanceOptions
        visible: root.customAppearanceEnabled || height > 0.5
        width: parent.width
        height: root.customAppearanceEnabled ? implicitHeight : 0
        opacity: root.customAppearanceEnabled ? 1 : 0
        clip: true
        spacing: root.compactChromeEnabled ? Style.space(5) : Style.space(7)

        Behavior on height { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
        Behavior on opacity { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }

        ChromeToggle {
          width: parent.width
          label: "Compact UI · flatten inner cards"
          description: "Use a flatter, tighter layout while keeping the popup outline visible."
          checked: root.compactUiEnabled
          enabled: !root.preferenceBusy
          foreground: root.foreground
          accent: root.controlAccentColor
          fontFamily: root.fontFamily
          chromeLess: root.compactChromeEnabled
          compact: root.compactChromeEnabled
          onClicked: root.setCompactUiEnabled(!root.compactUiEnabled)
        }

        ChromeToggle {
          width: parent.width
          label: "Outer panel border"
          description: "Show the accent outline around the popup. Turn this off to remove that outline."
          checked: root.appearanceOuterBorderEnabled
          enabled: !root.preferenceBusy
          foreground: root.foreground
          accent: root.controlAccentColor
          fontFamily: root.fontFamily
          chromeLess: root.compactChromeEnabled
          compact: root.compactChromeEnabled
          onClicked: root.setAppearanceOuterBorderEnabled(
            !root.appearanceOuterBorderEnabled)
        }

        ChromeToggle {
          width: parent.width
          label: "Auto · Omarchy background"
          description: "Follow Omarchy's current popup background. Turn this off to choose a fixed panel colour."
          checked: root.appearanceAutoBackground
          enabled: !root.preferenceBusy
          foreground: root.foreground
          accent: root.controlAccentColor
          fontFamily: root.fontFamily
          chromeLess: root.compactChromeEnabled
          compact: root.compactChromeEnabled
          onClicked: root.setAppearanceAutoBackground(!root.appearanceAutoBackground)
        }

        AppearanceColorRow {
          id: appearanceBackgroundRow
          visible: !root.appearanceAutoBackground
          width: parent.width
          label: "PANEL BACKGROUND"
          valueColor: root.customBackgroundColor
          valueText: root.customBackgroundHexText
          swatches: root.appearanceBackgroundPalette
          foreground: root.foreground
          accent: root.accentColor
          accentTextColor: root.accentTextColor
          fontFamily: root.fontFamily
          enabled: !root.preferenceBusy
          chromeLess: root.compactChromeEnabled
          compact: root.compactChromeEnabled
          onSubmitted: function(value) {
            root.setAppearanceColor("appearance_background", value)
          }
        }

        ChromeToggle {
          width: parent.width
          label: "Auto · Omarchy accent"
          description: "Follow Omarchy's current accent. Turn this off to choose a fixed colour."
          checked: root.appearanceAutoAccent
          enabled: !root.preferenceBusy
          foreground: root.foreground
          accent: root.controlAccentColor
          fontFamily: root.fontFamily
          chromeLess: root.compactChromeEnabled
          onClicked: root.setAppearanceAutoAccent(!root.appearanceAutoAccent)
        }

        AppearanceColorRow {
          id: appearanceAccentRow
          visible: !root.appearanceAutoAccent
          width: parent.width
          label: "ACCENT COLOUR"
          valueColor: root.customAccentColor
          valueText: root.customAccentHexText
          swatches: ["#8FA79F", "#8EA7C7", "#C89AAB", "#D0A66A", "#A99BC7"]
          foreground: root.foreground
          accent: root.accentColor
          accentTextColor: root.accentTextColor
          fontFamily: root.fontFamily
          enabled: !root.preferenceBusy
          chromeLess: root.compactChromeEnabled
          compact: root.compactChromeEnabled
          onSubmitted: function(value) {
            root.setAppearanceColor("appearance_accent", value)
          }
        }

        AppearanceColorRow {
          id: appearanceControlRow
          visible: !root.appearanceAutoAccent
          width: parent.width
          label: "SWITCH & SLIDER COLOUR"
          valueColor: root.customControlColor
          valueText: root.customControlHexText
          swatches: ["#8FA79F", "#8EA7C7", "#C89AAB", "#D0A66A", "#A99BC7"]
          foreground: root.foreground
          accent: root.accentColor
          accentTextColor: root.accentTextColor
          fontFamily: root.fontFamily
          enabled: !root.preferenceBusy
          chromeLess: root.compactChromeEnabled
          compact: root.compactChromeEnabled
          onSubmitted: function(value) {
            root.setAppearanceColor("appearance_control", value)
          }
        }

        ChromeToggle {
          width: parent.width
          label: "Per-device colours"
          description: root.appearanceAutoAccent
            ? "Turn off Auto · Omarchy accent to assign colours to individual AC cards."
            : "Give each selected AC its own accent on the panel."
          checked: root.appearanceDeviceColorsEnabled
          enabled: !root.preferenceBusy && !root.appearanceAutoAccent
            && root.selectedEntities.length > 0
          foreground: root.foreground
          accent: root.interactionAccentColor
          fontFamily: root.fontFamily
          chromeLess: root.compactChromeEnabled
          onClicked: root.setAppearanceDeviceColorsEnabled(
            !root.appearanceDeviceColorsEnabled)
        }

        Column {
          id: appearanceDeviceColorOptions
          visible: root.deviceColorsActive || height > 0.5
          width: parent.width
          height: root.deviceColorsActive ? implicitHeight : 0
          opacity: root.deviceColorsActive ? 1 : 0
          clip: true
          spacing: Style.space(6)

          Behavior on height { NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic } }
          Behavior on opacity { NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic } }

          Text {
            width: parent.width
            text: "AC CARD COLOURS"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Repeater {
            model: root.selectedEntities

            AppearanceColorRow {
              required property var modelData
              width: appearanceDeviceColorOptions.width
              label: root.entityDisplayName(modelData)
              valueColor: root.appearanceDeviceColor(modelData)
              valueText: root.appearanceDeviceColorText(modelData)
              swatches: root.appearanceDevicePalette
              foreground: root.foreground
              accent: root.accentColor
              accentTextColor: root.accentTextColor
              fontFamily: root.fontFamily
              enabled: !root.preferenceBusy
              chromeLess: root.compactChromeEnabled
              compact: root.compactChromeEnabled
              onSubmitted: function(value) {
                root.setAppearanceDeviceColor(String(modelData), value)
              }
            }
          }
        }

        Row {
          width: parent.width
          spacing: Style.space(7)

          Text {
            width: Style.space(92)
            height: Style.space(28)
            text: "TRANSPARENCY"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            verticalAlignment: Text.AlignVCenter
          }

          PanelSlider {
            id: transparencySlider
            width: parent.width - Style.space(92) - transparencyValueField.width - parent.spacing * 2
            height: Style.space(28)
            value: root.appearanceTransparency
            minimum: 0
            maximum: 100
            step: 1
            integer: true
            bar: root.bar
            trackHeight: Style.space(3)
            knobSize: Style.space(12)
            trackColor: root.alpha(root.controlAccentColor, 0.22)
            fillColor: root.controlAccentColor
            knobColor: root.controlAccentColor
            onMoved: function(value) {
              root.appearanceTransparency = value
              root.appearanceTransparencyText = root.formatAppearanceValue(value)
            }
            onReleased: function(value) { root.setAppearanceNumber("appearance_transparency", value) }
          }

          TextField {
            id: transparencyValueField
            width: Style.space(48)
            height: Style.space(30)
            text: root.appearanceTransparencyText
            enabled: !root.preferenceBusy
            foreground: root.foreground
            accent: root.controlAccentColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            horizontalAlignment: Text.AlignHCenter
            inputMethodHints: Qt.ImhFormattedNumbersOnly
            selectByMouse: true
            background: BorderSurface {
              color: root.controlSurfaceColor(transparencyValueField)
              borderSpec: root.controlSurfaceBorder(transparencyValueField)
              radius: root.compactRadius
            }
            onTextChanged: if (text !== root.appearanceTransparencyText) root.appearanceTransparencyText = text
            onAccepted: root.setAppearanceNumber("appearance_transparency", text)
          }
        }

        Row {
          width: parent.width
          spacing: Style.space(7)

          Text {
            width: Style.space(92)
            height: Style.space(28)
            text: "BLUR"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            verticalAlignment: Text.AlignVCenter
          }

          PanelSlider {
            id: blurSlider
            width: parent.width - Style.space(92) - blurValueField.width - parent.spacing * 2
            height: Style.space(28)
            value: root.appearanceBlur
            minimum: 0
            maximum: 24
            step: 1
            integer: true
            bar: root.bar
            trackHeight: Style.space(3)
            knobSize: Style.space(12)
            trackColor: root.alpha(root.controlAccentColor, 0.22)
            fillColor: root.controlAccentColor
            knobColor: root.controlAccentColor
            onMoved: function(value) {
              root.appearanceBlur = value
              root.appearanceBlurText = root.formatAppearanceValue(value)
            }
            onReleased: function(value) { root.setAppearanceNumber("appearance_blur", value) }
          }

          TextField {
            id: blurValueField
            width: Style.space(48)
            height: Style.space(30)
            text: root.appearanceBlurText
            enabled: !root.preferenceBusy
            foreground: root.foreground
            accent: root.controlAccentColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            horizontalAlignment: Text.AlignHCenter
            inputMethodHints: Qt.ImhFormattedNumbersOnly
            selectByMouse: true
            background: BorderSurface {
              color: root.controlSurfaceColor(blurValueField)
              borderSpec: root.controlSurfaceBorder(blurValueField)
              radius: root.compactRadius
            }
            onTextChanged: if (text !== root.appearanceBlurText) root.appearanceBlurText = text
            onAccepted: root.setAppearanceNumber("appearance_blur", text)
          }
        }

        Row {
          width: parent.width
          spacing: Style.space(7)

          Text {
            width: Style.space(92)
            height: Style.space(28)
            text: "CORNER RADIUS"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            verticalAlignment: Text.AlignVCenter
          }

          PanelSlider {
            id: radiusSlider
            width: parent.width - Style.space(92) - radiusValueField.width - parent.spacing * 2
            height: Style.space(28)
            value: root.appearanceRadius
            minimum: 8
            maximum: 32
            step: 1
            integer: true
            bar: root.bar
            trackHeight: Style.space(3)
            knobSize: Style.space(12)
            trackColor: root.alpha(root.controlAccentColor, 0.22)
            fillColor: root.controlAccentColor
            knobColor: root.controlAccentColor
            onMoved: function(value) {
              root.appearanceRadius = value
              root.appearanceRadiusText = root.formatAppearanceValue(value)
            }
            onReleased: function(value) { root.setAppearanceNumber("appearance_radius", value) }
          }

          TextField {
            id: radiusValueField
            width: Style.space(48)
            height: Style.space(30)
            text: root.appearanceRadiusText
            enabled: !root.preferenceBusy
            foreground: root.foreground
            accent: root.controlAccentColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            horizontalAlignment: Text.AlignHCenter
            inputMethodHints: Qt.ImhFormattedNumbersOnly
            selectByMouse: true
            background: BorderSurface {
              color: root.controlSurfaceColor(radiusValueField)
              borderSpec: root.controlSurfaceBorder(radiusValueField)
              radius: root.compactRadius
            }
            onTextChanged: if (text !== root.appearanceRadiusText) root.appearanceRadiusText = text
            onAccepted: root.setAppearanceNumber("appearance_radius", text)
          }
        }

        Text {
          width: parent.width
          text: "Transparency and softness affect the plugin surface; your compositor still controls system-wide blur."
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }

        AcButton {
          width: parent.width
          height: Style.space(34)
          visible: root.customAppearanceEnabled
          text: root.preferenceKind === "reset_appearance"
            ? "RESETTING…" : "RESET CUSTOMISATIONS"
          fontSize: Style.font.caption
          fontFamily: root.fontFamily
          foreground: root.foreground
          accent: root.accentColor
          background: root.alpha(root.foreground, 0.025)
          bordered: !root.compactChromeEnabled
          radius: root.compactRadius
          enabled: !root.preferenceBusy
          tooltipText: "Restore the default visual values without changing this switch"
          onClicked: root.resetCustomisations()
        }
      }
      }
    }
  }

  BorderSurface {
    id: shortcutsCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "shortcuts"
      && root.shortcutsEnabled
    width: parent.width
    implicitHeight: shortcutsForm.implicitHeight + Style.space(40)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))

    Column {
      id: shortcutsForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(20)
      spacing: Style.space(11)

      Text {
        width: parent.width
        text: "SHORTCUTS"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Click a key field, then press the combination you want. Each shortcut can be disabled separately."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      Repeater {
        model: root.shortcutDefinitions

        delegate: BorderSurface {
          required property var modelData
          width: parent.width
          implicitHeight: Math.max(54, shortcutRow.implicitHeight) + Style.space(14)
          color: root.surfaceColor(root.alpha(root.foreground, 0.018))
          borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.11), 1))
          radius: root.compactRadius

          Row {
            id: shortcutRow
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Style.space(9)
            anchors.rightMargin: Style.space(9)
            spacing: Style.space(7)

            Column {
              width: shortcutRow.width - shortcutCaptureField.width
                - shortcutToggle.implicitWidth - shortcutRow.spacing * 2
              spacing: Style.space(2)
              anchors.verticalCenter: parent.verticalCenter

              Text {
                width: parent.width
                text: modelData.label
                color: root.foreground
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                font.bold: true
                elide: Text.ElideRight
              }

              Text {
                width: parent.width
                text: modelData.description
                color: root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                wrapMode: Text.WordWrap
              }

              Text {
                width: parent.width
                text: modelData.scope + " · " + root.shortcutStatus(modelData.id)
                color: root.shortcutStatus(modelData.id) === "ACTIVE"
                  ? root.accentColor : root.dim
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                font.bold: true
              }
            }

            FocusScope {
              id: shortcutCaptureField
              width: Style.space(150)
              height: Style.space(36)
              activeFocusOnTab: true
              Keys.priority: Keys.BeforeItem
              Keys.onPressed: function(event) {
                root.captureShortcut(modelData.id, event)
              }

              BorderSurface {
                anchors.fill: parent
                color: root.compactChromeEnabled ? "transparent" : (root.shortcutCaptureId === modelData.id
                  ? root.alpha(root.accentColor, 0.12)
                  : root.alpha(root.foreground, 0.025))
                borderSpec: root.surfaceBorder(Border.controlSpec(
                  parent.activeFocus ? "focus" : "normal",
                  root.foreground, root.controlAccentColor))
                radius: root.compactRadius
              }

              Text {
                anchors.fill: parent
                anchors.leftMargin: Style.space(7)
                anchors.rightMargin: Style.space(7)
                text: root.shortcutCaptureId === modelData.id
                  ? "PRESS KEYS…" : root.shortcutDisplay(root.shortcutValue(modelData.id))
                color: root.shortcutCaptureId === modelData.id
                  ? root.accentColor : root.foreground
                font.family: root.fontFamily
                font.pixelSize: Style.font.caption
                font.bold: true
                fontSizeMode: Text.HorizontalFit
                minimumPixelSize: 8
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                wrapMode: Text.NoWrap
                elide: Text.ElideNone
              }

              MouseArea {
                anchors.fill: parent
                enabled: !root.preferenceBusy
                cursorShape: Qt.PointingHandCursor
                onClicked: {
                  root.shortcutCaptureId = modelData.id
                  shortcutCaptureField.forceActiveFocus()
                }
              }
            }

            ToggleSwitch {
              id: shortcutToggle
              width: implicitWidth
              checked: root.shortcutEnabled(modelData.id)
              enabled: !root.preferenceBusy && !root.shortcutCaptureActive
              interactive: true
              foreground: root.foreground
              accent: root.controlAccentColor
              anchors.verticalCenter: parent.verticalCenter
              onToggled: root.setShortcutEnabled(
                modelData.id, !root.shortcutEnabled(modelData.id))
            }
          }
        }
      }

      BorderSurface {
        id: multiAcPowerShortcutsCard
        readonly property bool individualPowerAvailable: root.multiUnitEnabled
          && !root.globalSyncControls && root.selectedEntities.length > 1
        visible: individualPowerAvailable || height > 0.5
        width: parent.width
        implicitHeight: multiAcPowerShortcutsForm.implicitHeight + Style.space(20)
        height: individualPowerAvailable ? implicitHeight : 0
        opacity: individualPowerAvailable ? 1 : 0
        clip: true
        color: root.surfaceColor(root.alpha(root.accentColor, 0.045))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.22), 1))
        radius: root.compactRadius

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        Column {
          id: multiAcPowerShortcutsForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(10)
          spacing: Style.space(6)

          Text {
            width: parent.width
            text: "INDIVIDUAL AC POWER"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Text {
            width: parent.width
            text: "The power shortcut followed by 1–9 targets one selected AC. Available while Globally synced controls is off."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          Repeater {
            model: Math.min(9, root.selectedEntities.length)

            delegate: BorderSurface {
              required property int index
              width: parent.width
              implicitHeight: Style.space(44)
              color: root.surfaceColor(root.alpha(root.accentColor,
                root.shortcutEnabled("toggle_power") ? 0.055 : 0.018))
              borderSpec: root.surfaceBorder(Border.flat(root.alpha(
                root.shortcutEnabled("toggle_power") ? root.accentColor : root.foreground,
                root.shortcutEnabled("toggle_power") ? 0.20 : 0.10), 1))
              radius: root.compactRadius

              Row {
                id: multiShortcutRow
                anchors.fill: parent
                anchors.leftMargin: Style.space(8)
                anchors.rightMargin: Style.space(8)
                spacing: Style.space(8)

                Text {
                  id: multiShortcutNumber
                  width: Style.space(24)
                  height: parent.height
                  text: String(index + 1)
                  color: root.shortcutEnabled("toggle_power")
                    ? root.accentColor : root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.body
                  font.bold: true
                  horizontalAlignment: Text.AlignHCenter
                  verticalAlignment: Text.AlignVCenter
                }

                Column {
                  width: parent.width - multiShortcutNumber.width
                    - multiShortcutStatus.width - parent.spacing * 2
                  anchors.verticalCenter: parent.verticalCenter
                  spacing: Style.space(1)

                  Text {
                    width: parent.width
                    text: root.entityDisplayName(root.selectedEntities[index])
                    color: root.foreground
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.caption
                    font.bold: true
                    elide: Text.ElideRight
                  }

                  Text {
                    width: parent.width
                    text: root.shortcutDisplay(root.shortcutValue("toggle_power"))
                      + " + " + (index + 1)
                    color: root.dim
                    font.family: root.fontFamily
                    font.pixelSize: Style.font.caption
                    fontSizeMode: Text.HorizontalFit
                    minimumPixelSize: 8
                    wrapMode: Text.NoWrap
                    elide: Text.ElideNone
                  }
                }

                Text {
                  id: multiShortcutStatus
                  width: Style.space(68)
                  height: parent.height
                  text: root.shortcutEnabled("toggle_power") ? "ACTIVE" : "DISABLED"
                  color: root.shortcutEnabled("toggle_power")
                    ? root.accentColor : root.dim
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  font.bold: true
                  horizontalAlignment: Text.AlignRight
                  verticalAlignment: Text.AlignVCenter
                }
              }
            }
          }
        }
      }

      Text {
        visible: root.multiUnitEnabled && root.globalSyncControls
          && root.selectedEntities.length > 1
        width: parent.width
        text: "Individual AC power shortcuts appear here when Globally synced controls is off."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.caption
        wrapMode: Text.WordWrap
      }

      AcButton {
        width: parent.width
        height: Style.space(34)
        text: root.preferenceKind === "reset_shortcuts"
          ? "RESETTING…" : "RESET SHORTCUTS"
        fontSize: Style.font.caption
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.foreground, 0.025)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        enabled: !root.preferenceBusy
        tooltipText: "Restore the default keys and per-shortcut switches"
        onClicked: root.resetShortcuts()
      }
    }
  }

  BorderSurface {
    id: customisationCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "customisation"
      && root.customAppearanceEnabled
    width: parent.width
    implicitHeight: customisationForm.implicitHeight
      + (root.compactChromeEnabled ? Style.space(20) : Style.space(40))
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))

    Column {
      id: customisationForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: root.uiCardPadding
      spacing: root.uiGroupSpacing

      Text {
        width: parent.width
        text: "CUSTOMISATION"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Tune colours, per-device accents, and the panel's surface finish."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      BorderSurface {
        id: customisationOptionsSurface
        width: parent.width
        implicitHeight: customisationOptionsForm.implicitHeight
          + (root.compactChromeEnabled ? Style.space(16) : Style.space(24))
        color: root.surfaceColor(root.alpha(root.foreground, 0.018))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.10), 1))
        radius: root.compactRadius

        Column {
          id: customisationOptionsForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: root.compactChromeEnabled ? Style.space(8) : Style.space(12)
          spacing: root.compactChromeEnabled ? Style.space(6) : Style.space(8)

          Loader {
            id: customisationOptionsLoader
            width: parent.width
            active: root.customAppearanceEnabled
            sourceComponent: appearanceOptionsComponent
            height: item ? item.implicitHeight : 0
            onLoaded: if (item) item.width = width
          }
        }
      }
    }
  }

  BorderSurface {
    id: connectionMaintenanceCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "maintenance"
    width: parent.width
    implicitHeight: connectionMaintenanceForm.implicitHeight + Style.space(24)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))

    Column {
      id: connectionMaintenanceForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(12)
      spacing: Style.space(8)

      Row {
        width: parent.width
        spacing: Style.space(8)

        Text {
          width: Style.space(30)
          height: Style.space(30)
          text: "󰒓"
          color: root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.display
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
        }

        Column {
          width: parent.width - Style.space(38)
          spacing: Style.space(2)

          Text {
            width: parent.width
            text: "HOME ASSISTANT CONNECTION"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }

          Row {
            id: currentConnectionRow
            width: parent.width
            spacing: Style.space(5)

            Text {
              width: parent.width - currentConnectionStatus.implicitWidth - parent.spacing
              text: root.activeHomeAssistantUrl || root.setupUrl
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              elide: Text.ElideMiddle
            }

            ServerStatus {
              id: currentConnectionStatus
              connected: root.connected
              pingMs: root.homeAssistantPingMs
              foreground: root.foreground
              warningColor: root.warning
              urgentColor: root.urgent
              fontFamily: root.fontFamily
            }
          }
        }
      }

      Row {
        width: parent.width
        spacing: Style.space(8)

        AcButton {
          id: reconnectToggleButton
          width: parent.width - maintenanceHomeAssistantSettingsButton.width - parent.spacing
          height: Style.space(38)
          text: root.connectionEditing ? "CANCEL" : "RECONFIGURE"
          iconText: root.connectionEditing ? "󰅖" : "󰑐"
          iconSize: Style.font.body
          fontSize: Style.font.bodySmall
          fontFamily: root.fontFamily
          foreground: root.foreground
          accent: root.accentColor
          background: root.alpha(root.accentColor, 0.08)
          bordered: !root.compactChromeEnabled
          radius: root.compactRadius
          enabled: !root.setupBusy && !root.localServerBusy && !root.preferenceBusy
          tooltipText: root.connectionEditing
            ? "Discard connection changes" : "Change the Home Assistant address or token"
          onClicked: root.connectionEditing
            ? root.cancelReconnect() : root.beginReconnect()
        }

        AcButton {
          id: maintenanceHomeAssistantSettingsButton
          width: Style.space(196)
          height: Style.space(38)
          text: "HOME ASSISTANT SETTINGS"
          iconText: "󰏌"
          iconSize: Style.font.body
          fontSize: Style.font.caption
          horizontalPadding: Style.space(3)
          fontFamily: root.fontFamily
          foreground: root.foreground
          accent: root.accentColor
          background: root.alpha(root.foreground, 0.025)
          bordered: !root.compactChromeEnabled
          radius: root.compactRadius
          enabled: !root.setupBusy && !root.localServerBusy
          tooltipText: "Open the current Home Assistant address"
          onClicked: root.openHomeAssistantSettings()
        }
      }

      Column {
        id: reconnectEditor
        visible: root.connectionEditing || height > 0.5
        width: parent.width
        height: root.connectionEditing ? implicitHeight : 0
        opacity: root.connectionEditing ? 1 : 0
        clip: true
        spacing: Style.space(7)

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        Text {
          text: "HOME ASSISTANT ADDRESS"
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.bold: true
          font.letterSpacing: 0.8
        }

        Row {
          id: reconnectAddressRow
          width: parent.width
          spacing: Style.space(5)

          Text {
            id: reconnectSchemeLabel
            text: root.setupAddressScheme + "://"
            color: root.controlAccentColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            font.bold: true
            anchors.verticalCenter: parent.verticalCenter
          }

          TextField {
            id: reconnectHostField
            width: Math.max(0, reconnectAddressRow.width
              - reconnectSchemeLabel.implicitWidth - reconnectPortSeparator.implicitWidth
              - reconnectPortField.width - reconnectAddressRow.spacing * 3)
            enabled: root.connectionEditing && !root.setupBusy
            placeholderText: "homeassistant.local or 192.168.0.10"
            text: root.setupAddressHost
            foreground: root.foreground
            accent: root.controlAccentColor
            font.family: root.fontFamily
            inputMethodHints: Qt.ImhUrlCharactersOnly
            selectByMouse: true
            background: BorderSurface {
              color: root.controlSurfaceColor(reconnectHostField)
              borderSpec: root.controlSurfaceBorder(reconnectHostField)
              radius: root.compactRadius
            }
            onTextChanged: {
              if (!root.setupAddressSyncing && text !== root.setupAddressHost)
                root.setupAddressHost = text
            }
            onEditingFinished: root.updateSetupUrlFromAddress()
            onAccepted: {
              root.updateSetupUrlFromAddress()
              reconnectPortField.forceActiveFocus()
            }
            Keys.onEscapePressed: root.cancelReconnect()
          }

          Text {
            id: reconnectPortSeparator
            text: ":"
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.body
            anchors.verticalCenter: parent.verticalCenter
          }

          TextField {
            id: reconnectPortField
            width: Style.space(72)
            enabled: root.connectionEditing && !root.setupBusy
            placeholderText: "8123"
            text: root.setupAddressPort
            foreground: root.foreground
            accent: root.controlAccentColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            horizontalAlignment: Text.AlignHCenter
            inputMethodHints: Qt.ImhDigitsOnly
            maximumLength: 5
            validator: IntValidator { bottom: 1; top: 65535 }
            selectByMouse: true
            background: BorderSurface {
              color: root.controlSurfaceColor(reconnectPortField)
              borderSpec: root.controlSurfaceBorder(reconnectPortField)
              radius: root.compactRadius
            }
            onTextChanged: {
              if (!root.setupAddressSyncing && text !== root.setupAddressPort)
                root.setupAddressPort = text
            }
            onEditingFinished: root.updateSetupUrlFromAddress()
            onAccepted: {
              root.updateSetupUrlFromAddress()
              reconnectTokenField.forceActiveFocus()
            }
          }
        }

        Text {
          width: parent.width
          text: "Enter the Home Assistant hostname or IP address and port. HTTP is the default; HTTPS and reverse-proxy paths remain supported."
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }

        Text {
          text: "LONG-LIVED ACCESS TOKEN"
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          font.bold: true
          font.letterSpacing: 0.8
        }

        TextField {
          id: reconnectTokenField
          width: parent.width
          enabled: root.connectionEditing && !root.setupBusy
          password: true
          placeholderText: "Leave blank to reuse the saved token for this address"
          text: root.setupToken
          foreground: root.foreground
          accent: root.controlAccentColor
          font.family: root.fontFamily
          selectByMouse: true
          background: BorderSurface {
            color: root.controlSurfaceColor(reconnectTokenField)
            borderSpec: root.controlSurfaceBorder(reconnectTokenField)
            radius: root.compactRadius
          }
          onTextChanged: if (text !== root.setupToken) root.setupToken = text
          onAccepted: root.submitSetup(true)
          Keys.onEscapePressed: root.cancelReconnect()
        }

        Text {
          width: parent.width
          text: "For the current Home Assistant address, leaving this blank reuses the saved token locally. Enter a new token only when changing servers or rotating credentials."
          color: root.dim
          font.family: root.fontFamily
          font.pixelSize: Style.font.caption
          wrapMode: Text.WordWrap
        }

        AcDropdown {
          id: reconnectEntityDropdown
          visible: root.setupEntityOptions.length > 0
          width: parent.width
          label: "AIR CONDITIONER"
          options: root.setupDropdownOptions
          value: root.setupSelectedEntity
          foreground: root.foreground
          background: root.appearanceBackgroundColor
          popupBorder: root.appearancePopupBorderColor
          accent: root.controlAccentColor
          fontFamily: root.fontFamily
          controlRadius: root.compactRadius
          chromeLess: root.compactChromeEnabled
          onChanged: function(value) { root.setupSelectedEntity = value }
        }

        AcButton {
          width: parent.width
          height: Style.space(38)
          text: root.setupBusy ? "RECONFIGURING…" : "RECONFIGURE"
          iconText: root.setupBusy ? "" : "󰑐"
          iconSize: Style.font.body
          fontSize: Style.font.bodySmall
          fontFamily: root.fontFamily
          enabled: root.reconnectCanSubmit && root.connectionEditing
          foreground: root.accentTextColor
          accent: root.accentColor
          background: root.accentColor
          bordered: false
          radius: root.compactRadius
          onClicked: root.submitSetup(true)

          LoadingRing {
            visible: root.setupBusy
            anchors.left: parent.left
            anchors.leftMargin: Style.space(14)
            anchors.verticalCenter: parent.verticalCenter
            width: Style.space(16)
            height: width
            color: root.accentTextColor
            strokeWidth: Style.space(2)
          }
        }

        BorderSurface {
          visible: root.setupError !== ""
          width: parent.width
          implicitHeight: reconnectMessage.implicitHeight + Style.space(18)
          color: root.surfaceColor(root.alpha(root.urgent, 0.09))
          borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.32), 1))
          radius: root.compactRadius

          Text {
            id: reconnectMessage
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Style.space(10)
            anchors.rightMargin: Style.space(10)
            text: root.setupError
            color: root.urgent
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            wrapMode: Text.WordWrap
          }
        }
      }
    }
  }

  BorderSurface {
    id: localServerMaintenanceCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "maintenance"
    width: parent.width
    implicitHeight: localServerMaintenanceForm.implicitHeight + Style.space(24)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.accentColor, 0.035))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.accentColor, 0.20), 1))

    Column {
      id: localServerMaintenanceForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(12)
      spacing: Style.space(8)

      Row {
        width: parent.width
        spacing: Style.space(8)

        Text {
          width: Style.space(30)
          height: Style.space(30)
          text: "󰒓"
          color: root.accentColor
          font.family: root.fontFamily
          font.pixelSize: Style.font.display
          horizontalAlignment: Text.AlignHCenter
          verticalAlignment: Text.AlignVCenter
        }

        Column {
          width: parent.width - Style.space(38)
          spacing: Style.space(2)

          Text {
            width: parent.width
            text: "LOCAL HOME ASSISTANT"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.subtitle
            font.bold: true
          }

          Row {
            id: localServerAddressRow
            width: parent.width
            spacing: Style.space(5)

            Text {
              width: parent.width
                - (root.localHomeAssistantConfigured
                  ? localServerConnectionStatus.implicitWidth : 0)
                - (root.localHomeAssistantConfigured ? parent.spacing : 0)
              text: root.localHomeAssistantConfigured
                ? root.activeHomeAssistantUrl
                : (root.localServerReady ? "READY · RECONFIGURE TO USE" : "OPTIONAL · NOT SELECTED")
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              elide: Text.ElideMiddle
            }

            ServerStatus {
              id: localServerConnectionStatus
              visible: root.localHomeAssistantConfigured
              connected: root.localHomeAssistantConnected
              pingMs: root.localHomeAssistantConfigured ? root.homeAssistantPingMs : -1
              offlineText: root.localHomeAssistantConfigured ? "OFFLINE" : "NOT ACTIVE"
              foreground: root.foreground
              urgentColor: root.urgent
              fontFamily: root.fontFamily
            }
          }
        }
      }

        AcButton {
          id: localServerDetailsToggle
        width: parent.width
        height: Style.space(38)
        text: root.localServerExpanded
          ? "HIDE LOCAL SERVER SETUP"
          : (root.localHomeAssistantConfigured ? "LOCAL SERVER OPTIONS" : "SET UP LOCALLY")
        iconText: root.localServerExpanded ? "↑" : "󰒓"
        iconSize: Style.font.body
        fontSize: Style.font.bodySmall
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.foreground, 0.025)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        enabled: !root.localServerBusy && !root.setupBusy && !root.preferenceBusy
        onClicked: root.localServerExpanded = !root.localServerExpanded
      }

      Column {
        id: localServerMaintenanceDetails
        visible: root.localServerExpanded || height > 0.5
        width: parent.width
        height: root.localServerExpanded ? implicitHeight : 0
        opacity: root.localServerExpanded ? 1 : 0
        clip: true
        spacing: Style.space(7)

        Behavior on height {
          NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
        }
        Behavior on opacity {
          NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
        }

        BorderSurface {
          width: parent.width
          implicitHeight: localServerMaintenanceDetailsText.implicitHeight + Style.space(18)
          color: root.surfaceColor(root.alpha(root.foreground, 0.025))
          borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.11), 1))
          radius: root.compactRadius

          Text {
            id: localServerMaintenanceDetailsText
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Style.space(10)
            anchors.rightMargin: Style.space(10)
            text: "Optional official Home Assistant Container on this PC. Docker may ask for administrator approval; data stays in ~/.local/share/omarchy/homeassistant. Your current connection is unchanged until you reconfigure above."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }
        }

        Row {
          width: parent.width
          spacing: Style.space(8)

          CriticalActionSplit {
            id: localServerMaintenanceAction
            width: parent.width - localServerMaintenanceGuide.width - parent.spacing
            height: Style.space(38)
            idleText: root.localServerReady || root.localHomeAssistantConfigured
              ? "OPEN HOME ASSISTANT" : "SET UP LOCALLY"
            busyText: "SETTING UP…"
            confirmText: "RUN SETUP"
            idleIcon: root.localServerReady || root.localHomeAssistantConfigured ? "↗" : "󰒓"
            idleTooltip: root.localServerReady || root.localHomeAssistantConfigured
              ? "Open the local Home Assistant server"
              : "Prepare the local Home Assistant setup"
            confirmTooltip: "Run the local Home Assistant setup script"
            backTooltip: "Cancel local Home Assistant setup"
            actionColor: root.accentColor
            actionTextColor: root.accentTextColor
            idleBackground: root.alpha(root.accentColor, 0.07)
            backTextColor: root.foreground
            backBackground: root.alpha(root.foreground, 0.025)
            controlRadius: root.compactRadius
            chromeLess: root.compactChromeEnabled
            fontFamily: root.fontFamily
            confirming: root.localServerConfirming
            busy: root.localServerBusy
            actionEnabled: !root.localServerBusy && !root.setupBusy && !root.preferenceBusy
            onActionRequested: root.localServerReady || root.localHomeAssistantConfigured
              ? root.openLocalServer() : root.requestLocalServerSetup()
            onBackRequested: root.cancelLocalServerSetup()
          }

          AcButton {
            id: localServerMaintenanceGuide
            width: Style.space(96)
            height: Style.space(38)
            text: "GUIDE"
            fontSize: Style.font.caption
            fontFamily: root.fontFamily
            foreground: root.foreground
            accent: root.accentColor
            background: root.alpha(root.foreground, 0.025)
            bordered: !root.compactChromeEnabled
            radius: root.compactRadius
            tooltipText: root.homeAssistantLinuxGuideUrl
            enabled: !root.localServerBusy && !root.localServerConfirming
            onClicked: Qt.openUrlExternally(root.homeAssistantLinuxGuideUrl)
          }
        }

        BorderSurface {
          readonly property bool hasLocalServerMaintenanceStatus: root.localServerMessage !== ""
            || root.localServerError !== ""
          visible: hasLocalServerMaintenanceStatus || height > 0.5
          width: parent.width
          implicitHeight: localServerMaintenanceStatus.implicitHeight + Style.space(18)
          height: hasLocalServerMaintenanceStatus ? implicitHeight : 0
          opacity: hasLocalServerMaintenanceStatus ? 1 : 0
          clip: true
          color: root.surfaceColor(root.alpha(root.localServerError !== "" ? root.urgent : root.accentColor, 0.09))
          borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.localServerError !== "" ? root.urgent : root.accentColor, 0.32), 1))
          radius: root.compactRadius

          Behavior on height {
            NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
          }
          Behavior on opacity {
            NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
          }

          Text {
            id: localServerMaintenanceStatus
            anchors.left: parent.left
            anchors.right: parent.right
            anchors.verticalCenter: parent.verticalCenter
            anchors.leftMargin: Style.space(10)
            anchors.rightMargin: Style.space(10)
            text: root.localServerError !== ""
              ? root.localServerError : root.localServerMessage
            color: root.localServerError !== "" ? root.urgent : root.accentColor
            font.family: root.fontFamily
            font.pixelSize: Style.font.bodySmall
            wrapMode: Text.WordWrap
          }
        }
      }
    }
  }

  BorderSurface {
    id: aboutCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "maintenance"
    width: parent.width
    implicitHeight: aboutForm.implicitHeight + Style.space(32)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.foreground, 0.025))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.foreground, 0.14), 1))

    Column {
      id: aboutForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(16)
      spacing: Style.space(8)

      Text {
        width: parent.width
        text: "PROJECT & HELP"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Air Conditioner Control · Made by Sai"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.body
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Find setup help, Home Assistant notes, and future tutorials on the project page."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      AcButton {
        width: parent.width
        height: Style.space(40)
        text: "OPEN GITHUB HELP"
        iconText: "󰊤"
        iconSize: Style.font.body
        fontSize: Style.font.bodySmall
        fontFamily: root.fontFamily
        foreground: root.foreground
        accent: root.accentColor
        background: root.alpha(root.accentColor, 0.09)
        bordered: !root.compactChromeEnabled
        radius: root.compactRadius
        tooltipText: root.githubUrl
        onClicked: Qt.openUrlExternally(root.githubUrl)
      }
    }
  }

  BorderSurface {
    id: appDataCard
    visible: root.configured && !root.configFileModeEnabled
      && root.settingsSection === "maintenance"
    width: parent.width
    implicitHeight: appDataForm.implicitHeight + Style.space(32)
    radius: root.panelRadius
    color: root.surfaceColor(root.alpha(root.urgent, 0.025))
    borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.20), 1))

    Column {
      id: appDataForm
      anchors.left: parent.left
      anchors.right: parent.right
      anchors.top: parent.top
      anchors.margins: Style.space(16)
      spacing: Style.space(8)

      Text {
        width: parent.width
        text: "APP DATA & RESET"
        color: root.foreground
        font.family: root.fontFamily
        font.pixelSize: Style.font.subtitle
        font.bold: true
      }

      Text {
        width: parent.width
        text: "Manage the plugin's saved data and installation."
        color: root.dim
        font.family: root.fontFamily
        font.pixelSize: Style.font.bodySmall
        wrapMode: Text.WordWrap
      }

      BorderSurface {
        id: resetCard
        width: parent.width
        implicitHeight: resetForm.implicitHeight + Style.space(20)
        color: root.surfaceColor(root.alpha(root.urgent, 0.035))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.20), 1))
        radius: root.compactRadius

        Column {
          id: resetForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(12)
          spacing: Style.space(7)

          Text {
            width: parent.width
            text: "RESET PLUGIN"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Text {
            width: parent.width
            text: "Start the Air Conditioner Control setup again from the beginning."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          Column {
            visible: root.resetAppConfirming || height > 0.5
            width: parent.width
            height: root.resetAppConfirming ? implicitHeight : 0
            opacity: root.resetAppConfirming ? 1 : 0
            clip: true
            spacing: Style.space(7)

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            Item {
              id: resetConfirmWarning
              width: parent.width
              height: root.resetAppConfirming ? resetWarningSurface.implicitHeight : 0
              implicitHeight: height
              opacity: root.resetAppConfirming ? 1 : 0
              visible: opacity > 0.01
              clip: true

              Behavior on height {
                NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
              }
              Behavior on opacity {
                NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
              }

              BorderSurface {
                id: resetWarningSurface
                width: parent.width
                implicitHeight: resetAppWarning.implicitHeight + Style.space(18)
                color: root.surfaceColor(root.alpha(root.urgent, 0.07))
                borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.25), 1))
                radius: root.compactRadius

                Text {
                  id: resetAppWarning
                  anchors.left: parent.left
                  anchors.right: parent.right
                  anchors.verticalCenter: parent.verticalCenter
                  anchors.leftMargin: Style.space(10)
                  anchors.rightMargin: Style.space(10)
                  text: "This resets the plugin's saved Home Assistant connection, preferences, and local temperature history. It does not reset Home Assistant, its Docker container, any Home Assistant data, or an external server timer/history file."
                  color: root.urgent
                  font.family: root.fontFamily
                  font.pixelSize: Style.font.caption
                  wrapMode: Text.WordWrap
                }
              }
            }
          }

          Item {
            id: resetActionArea
            width: parent.width
            height: Style.space(40)
            clip: true

            AcButton {
              id: resetButton
              anchors.fill: parent
              visible: opacity > 0.01
              opacity: 1 - resetSplitFrame.splitProgress
              text: "RESET PLUGIN"
              fontSize: Style.font.bodySmall
              fontFamily: root.fontFamily
              foreground: root.urgent
              accent: root.urgent
              background: root.alpha(root.urgent, 0.08)
              bordered: !root.compactChromeEnabled
              radius: root.compactRadius
              enabled: !root.resetAppBusy && !root.resetAppConfirming && !root.setupBusy
                && !root.localServerBusy && !root.preferenceBusy
                && !root.uninstallConfirming && !root.uninstallBusy
                && !root.configProcessRunning && !root.entitiesProcessRunning
              onClicked: root.requestResetApp()

            }

            Item {
              id: resetSplitFrame
              anchors.fill: parent
              clip: true
              property real splitProgress: root.resetAppConfirming ? 1 : 0
              readonly property real backWidth: Style.space(86) * splitProgress
              readonly property real splitGap: Style.space(8) * splitProgress
              visible: opacity > 0.01
              opacity: splitProgress

              Behavior on splitProgress {
                NumberAnimation { duration: root.motionEmphasis; easing.type: Easing.OutCubic }
              }

              AcButton {
                id: resetBackButton
                x: 0
                width: resetSplitFrame.backWidth
                height: parent.height
                visible: resetSplitFrame.splitProgress > 0.02
                opacity: Math.min(1, resetSplitFrame.splitProgress * 1.5)
                clip: true
                text: "BACK"
                iconText: "←"
                iconSize: Style.font.body
                fontSize: Style.font.bodySmall
                horizontalPadding: Style.space(4)
                fontFamily: root.fontFamily
                foreground: root.foreground
                accent: root.urgent
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                radius: root.compactRadius
                enabled: !root.resetAppBusy
                tooltipText: "Keep the app data"
                onClicked: root.cancelResetApp()
              }

              AcButton {
                id: resetConfirmButton
                x: resetSplitFrame.backWidth + resetSplitFrame.splitGap
                width: Math.max(0, parent.width - x)
                height: parent.height
                clip: true
                opacity: resetSplitFrame.splitProgress
                text: root.resetAppBusy ? "RESETTING…" : "RESET NOW"
                fontSize: Style.font.bodySmall
                fontFamily: root.fontFamily
                foreground: root.contrastingTextColor(root.urgent)
                accent: root.urgent
                background: root.urgent
                bordered: false
                radius: root.compactRadius
                enabled: !root.resetAppBusy
                tooltipText: "Remove only Air Conditioner Control data"
                onClicked: root.resetApp()

                LoadingRing {
                  visible: root.resetAppBusy
                  anchors.left: parent.left
                  anchors.leftMargin: Style.space(14)
                  anchors.verticalCenter: parent.verticalCenter
                  width: Style.space(16)
                  height: width
                  color: root.contrastingTextColor(root.urgent)
                  strokeWidth: Style.space(2)
                }
              }
            }
          }

          BorderSurface {
            readonly property bool hasResetStatus: root.resetAppMessage !== ""
              || root.resetAppError !== ""
            visible: hasResetStatus || height > 0.5
            width: parent.width
            implicitHeight: appDataStatus.implicitHeight + Style.space(18)
            height: hasResetStatus ? implicitHeight : 0
            opacity: hasResetStatus ? 1 : 0
            clip: true
            color: root.surfaceColor(root.alpha(root.resetAppError !== "" ? root.urgent : root.accentColor, 0.09))
            borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.resetAppError !== "" ? root.urgent : root.accentColor, 0.32), 1))
            radius: root.compactRadius

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            Text {
              id: appDataStatus
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              anchors.leftMargin: Style.space(10)
              anchors.rightMargin: Style.space(10)
              text: root.resetAppError !== ""
                ? root.resetAppError : root.resetAppMessage
              color: root.resetAppError !== "" ? root.urgent : root.accentColor
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              wrapMode: Text.WordWrap
            }
          }
        }
      }

      BorderSurface {
        id: uninstallCard
        width: parent.width
        implicitHeight: uninstallForm.implicitHeight + Style.space(20)
        color: root.surfaceColor(root.alpha(root.urgent, 0.035))
        borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.20), 1))
        radius: root.compactRadius

        Column {
          id: uninstallForm
          anchors.left: parent.left
          anchors.right: parent.right
          anchors.top: parent.top
          anchors.margins: Style.space(12)
          spacing: Style.space(7)

          Text {
            width: parent.width
            text: "UNINSTALL"
            color: root.foreground
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            font.bold: true
            font.letterSpacing: 0.8
          }

          Text {
            width: parent.width
            text: "Remove Air Conditioner Control from this PC. Home Assistant and Docker are never touched unless you explicitly choose the full local-server cleanup."
            color: root.dim
            font.family: root.fontFamily
            font.pixelSize: Style.font.caption
            wrapMode: Text.WordWrap
          }

          Item {
            id: uninstallActionArea
            width: parent.width
            height: Style.space(40)
            clip: true

            AcButton {
              id: uninstallButton
              anchors.fill: parent
              visible: opacity > 0.01
              opacity: 1 - uninstallSplitFrame.splitProgress
              text: "UNINSTALL"
              fontSize: Style.font.bodySmall
              fontFamily: root.fontFamily
              foreground: root.urgent
              accent: root.urgent
              background: root.alpha(root.urgent, 0.08)
              bordered: !root.compactChromeEnabled
              radius: root.compactRadius
              enabled: !root.uninstallBusy && !root.uninstallConfirming
                && !root.resetAppBusy && !root.setupBusy && !root.localServerBusy
                && !root.preferenceBusy && !root.remoteHistoryBusy
                && !root.remoteHistorySourceBusy
              tooltipText: "Choose what to remove, then confirm"
              onClicked: root.requestUninstall()
            }

            Item {
              id: uninstallSplitFrame
              anchors.fill: parent
              clip: true
              property real splitProgress: root.uninstallConfirming ? 1 : 0
              readonly property real backWidth: Style.space(86) * splitProgress
              readonly property real splitGap: Style.space(8) * splitProgress
              visible: opacity > 0.01
              opacity: splitProgress

              Behavior on splitProgress {
                NumberAnimation { duration: root.motionEmphasis; easing.type: Easing.OutCubic }
              }

              AcButton {
                id: uninstallBackButton
                x: 0
                width: uninstallSplitFrame.backWidth
                height: parent.height
                visible: uninstallSplitFrame.splitProgress > 0.02
                opacity: Math.min(1, uninstallSplitFrame.splitProgress * 1.5)
                clip: true
                text: "BACK"
                iconText: "←"
                iconSize: Style.font.body
                fontSize: Style.font.bodySmall
                horizontalPadding: Style.space(4)
                fontFamily: root.fontFamily
                foreground: root.foreground
                accent: root.urgent
                background: root.alpha(root.foreground, 0.025)
                bordered: !root.compactChromeEnabled
                radius: root.compactRadius
                enabled: !root.uninstallBusy
                tooltipText: "Close uninstall choices"
                onClicked: root.cancelUninstall()
              }

              Text {
                x: uninstallSplitFrame.backWidth + uninstallSplitFrame.splitGap
                width: Math.max(0, parent.width - x)
                height: parent.height
                color: root.urgent
                font.family: root.fontFamily
                font.pixelSize: Style.font.bodySmall
                font.bold: true
                horizontalAlignment: Text.AlignHCenter
                verticalAlignment: Text.AlignVCenter
                text: "CHOOSE WHAT TO REMOVE"
              }
            }
          }

          Column {
            id: uninstallOptions
            visible: root.uninstallConfirming || height > 0.5
            width: parent.width
            height: root.uninstallConfirming ? implicitHeight : 0
            opacity: root.uninstallConfirming ? 1 : 0
            clip: true
            spacing: Style.space(6)

            Behavior on height {
              NumberAnimation { duration: root.motionEmphasis; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            Text {
              width: parent.width
              text: "Each choice has its own notice and confirmation. Opening this list changes nothing."
              color: root.dim
              font.family: root.fontFamily
              font.pixelSize: Style.font.caption
              wrapMode: Text.WordWrap
            }

            Repeater {
              model: [
                { value: "everything", label: "REMOVE EVERYTHING" },
                { value: "app_logger", label: "REMOVE APP + LOGGER" },
                { value: "plugin", label: "REMOVE PLUGIN ONLY" },
              ]

              Item {
                id: uninstallOptionDelegate
                required property var modelData
                readonly property bool selected: root.uninstallOptionConfirming
                  && root.uninstallMode === modelData.value
                onSelectedChanged: {
                  if (selected) root.focusConfirmationItem(uninstallOptionConfirmButton)
                }
                width: uninstallOptions.width
                height: selected ? uninstallOptionConfirmation.implicitHeight : Style.space(38)
                clip: true

                Behavior on height {
                  NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
                }

                AcButton {
                  id: uninstallOptionButton
                  width: parent.width
                  height: parent.selected ? 0 : Style.space(38)
                  visible: opacity > 0.01
                  opacity: parent.selected ? 0 : 1
                  text: modelData.label
                  fontSize: Style.font.caption
                  horizontalPadding: Style.space(6)
                  fontFamily: root.fontFamily
                  foreground: root.foreground
                  accent: root.urgent
                  background: root.alpha(root.foreground, 0.025)
                  bordered: !root.compactChromeEnabled
                  selected: parent.selected
                  radius: root.compactRadius
                  enabled: !root.uninstallBusy
                  tooltipText: "Review what this uninstall scope removes"
                  onClicked: root.chooseUninstallMode(modelData.value)

                  Behavior on height {
                    NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
                  }
                  Behavior on opacity {
                    NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
                  }
                }

                Column {
                  id: uninstallOptionConfirmation
                  width: parent.width
                  height: parent.selected ? implicitHeight : 0
                  opacity: parent.selected ? 1 : 0
                  spacing: Style.space(6)

                  Behavior on height {
                    NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
                  }
                  Behavior on opacity {
                    NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
                  }

                  Item {
                    id: uninstallOptionWarning
                    width: parent.width
                    height: parent.parent.selected
                      ? uninstallOptionWarningSurface.implicitHeight : 0
                    implicitHeight: height
                    opacity: parent.parent.selected ? 1 : 0
                    visible: opacity > 0.01
                    clip: true

                    Behavior on height {
                      NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
                    }
                    Behavior on opacity {
                      NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
                    }

                    BorderSurface {
                      id: uninstallOptionWarningSurface
                      width: parent.width
                      implicitHeight: uninstallOptionNotice.implicitHeight + Style.space(18)
                      color: root.surfaceColor(root.alpha(root.urgent, 0.07))
                      borderSpec: root.surfaceBorder(Border.flat(root.alpha(root.urgent, 0.25), 1))
                      radius: root.compactRadius

                      Text {
                        id: uninstallOptionNotice
                        anchors.left: parent.left
                        anchors.right: parent.right
                        anchors.verticalCenter: parent.verticalCenter
                        anchors.leftMargin: Style.space(10)
                        anchors.rightMargin: Style.space(10)
                        text: root.uninstallNotice(modelData.value)
                        color: root.urgent
                        font.family: root.fontFamily
                        font.pixelSize: Style.font.caption
                        wrapMode: Text.WordWrap
                      }
                    }
                  }

                  Item {
                    id: uninstallOptionConfirmActionArea
                    width: parent.width
                    height: Style.space(40)
                    clip: true

                    Item {
                      id: uninstallOptionSplitFrame
                      anchors.fill: parent
                      clip: true
                      property real splitProgress: uninstallOptionDelegate.selected ? 1 : 0
                      readonly property real backWidth: Style.space(86) * splitProgress
                      readonly property real splitGap: Style.space(8) * splitProgress
                      visible: opacity > 0.01
                      opacity: splitProgress

                      Behavior on splitProgress {
                        NumberAnimation { duration: root.motionEmphasis; easing.type: Easing.OutCubic }
                      }

                      AcButton {
                        id: uninstallOptionBackButton
                        x: 0
                        width: uninstallOptionSplitFrame.backWidth
                        height: parent.height
                        visible: uninstallOptionSplitFrame.splitProgress > 0.02
                        opacity: Math.min(1, uninstallOptionSplitFrame.splitProgress * 1.5)
                        clip: true
                        text: "BACK"
                        iconText: "←"
                        iconSize: Style.font.body
                        fontSize: Style.font.bodySmall
                        horizontalPadding: Style.space(4)
                        fontFamily: root.fontFamily
                        foreground: root.foreground
                        accent: root.urgent
                        background: root.alpha(root.foreground, 0.025)
                        bordered: !root.compactChromeEnabled
                        radius: root.compactRadius
                        enabled: !root.uninstallBusy
                        tooltipText: "Choose a different uninstall scope"
                        onClicked: {
                          root.uninstallOptionConfirming = false
                          root.uninstallMode = ""
                          root.uninstallError = ""
                        }
                      }

                      AcButton {
                        id: uninstallOptionConfirmButton
                        x: uninstallOptionSplitFrame.backWidth + uninstallOptionSplitFrame.splitGap
                        width: Math.max(0, parent.width - x)
                        height: parent.height
                        clip: true
                        opacity: uninstallOptionSplitFrame.splitProgress
                        text: root.uninstallBusy
                          ? "UNINSTALLING…" : root.uninstallActionLabel()
                        fontSize: Style.font.bodySmall
                        fontFamily: root.fontFamily
                        foreground: root.contrastingTextColor(root.urgent)
                        accent: root.urgent
                        background: root.urgent
                        bordered: false
                        radius: root.compactRadius
                        enabled: !root.uninstallBusy
                        tooltipText: "Confirm this uninstall scope"
                        onClicked: root.startUninstall()

                        LoadingRing {
                          visible: root.uninstallBusy
                          anchors.left: parent.left
                          anchors.leftMargin: Style.space(14)
                          anchors.verticalCenter: parent.verticalCenter
                          width: Style.space(16)
                          height: width
                          color: root.contrastingTextColor(root.urgent)
                          strokeWidth: Style.space(2)
                        }
                      }
                    }
                  }
                }
              }
            }
          }

          BorderSurface {
            readonly property bool hasUninstallStatus: root.uninstallMessage !== ""
              || root.uninstallError !== ""
            visible: hasUninstallStatus || height > 0.5
            width: parent.width
            implicitHeight: uninstallStatus.implicitHeight + Style.space(18)
            height: hasUninstallStatus ? implicitHeight : 0
            opacity: hasUninstallStatus ? 1 : 0
            clip: true
            color: root.surfaceColor(root.alpha(root.uninstallError !== "" ? root.urgent : root.accentColor, 0.09))
            borderSpec: root.surfaceBorder(Border.flat(root.alpha(
              root.uninstallError !== "" ? root.urgent : root.accentColor, 0.30), 1))
            radius: root.compactRadius

            Behavior on height {
              NumberAnimation { duration: root.motionStandard; easing.type: Easing.OutCubic }
            }
            Behavior on opacity {
              NumberAnimation { duration: root.motionFast; easing.type: Easing.OutCubic }
            }

            Text {
              id: uninstallStatus
              anchors.left: parent.left
              anchors.right: parent.right
              anchors.verticalCenter: parent.verticalCenter
              anchors.leftMargin: Style.space(10)
              anchors.rightMargin: Style.space(10)
              text: root.uninstallError !== ""
                ? root.uninstallError : root.uninstallMessage
              color: root.uninstallError !== "" ? root.urgent : root.accentColor
              font.family: root.fontFamily
              font.pixelSize: Style.font.bodySmall
              wrapMode: Text.WordWrap
            }
          }
        }
      }
    }
  }
}
