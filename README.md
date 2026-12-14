# Air Conditioner Control for Omarchy

Control any air conditioner or climate device through Home Assistant from the
Omarchy bar. See ambient and target temperature plus power state at a glance,
then adjust temperature, mode, fan speed, and power without opening the Home
Assistant dashboard.

It uses Home Assistant's local REST API and works with any `climate.*` entity
exposed by Home Assistant—across Daikin, Mitsubishi Electric, LG, Samsung,
Gree, Midea, Panasonic, Fujitsu, Sensibo, Tado, Nest, Ecobee, Broadlink/SmartIR,
ESPHome, HomeKit, Matter, and more. Don't have Home Assistant yet? The plugin
also includes optional one-click local Home Assistant Container setup (using a
digest-pinned official image). It does not connect directly to any vendor cloud
or replace Home Assistant's climate integrations.

## Screenshots

<table>
<tr>
<td align="center" valign="top"><img src="docs/screenshots/single-ac-external.png" alt="Single-AC home screen" width="420"><br><sub></sub></td>
<td align="center" valign="top"><img src="docs/screenshots/multi-ac-external.png" alt="Multi-AC home screen" width="420"><br><sub></sub></td>
</tr>
</table>


## Requirements

- Omarchy 4.5 or 4.6+ (Qt 6.12 / Quattro shell).
- A Home Assistant server with one or more `climate.*` air conditioner / HVAC integrations configured.

## Supported AC brands & integrations

This plugin controls any `climate.*` entity created by Home Assistant, displays
each unit's real brand name automatically from Home Assistant's device registry,
and adapts its available modes, fan speeds, temperature range, and single or
dual-setpoint controls to each unit.

Works with Home Assistant integrations including:

- **Daikin** (local controllers, ONECTA, AirBase, SKYFi)
- **Mitsubishi Electric** (MELCloud, Kumo Cloud, ESPHome)
- **LG** (ThinQ), **Samsung** (SmartThings), **Panasonic** (Comfort Cloud), **Fujitsu**
- **Gree**, **Midea**, **Haier**, **Hisense**, **Toshiba**, **Hitachi**
- **Smart AC controllers & IR bridges:** Sensibo, Tado, Broadlink / SmartIR, Cielo, Aqara
- **Thermostats & open protocols:** Nest, Ecobee, Honeywell, ESPHome, HomeKit, Matter

Support for specific controls (such as fan speed or available HVAC modes)
depends on what each Home Assistant integration exposes for your device. Check
Home Assistant's [Climate integrations list](https://www.home-assistant.io/integrations/#climate)
for hardware setup details.

## Install

Review the source, then install from the plugin repository:

```bash
omarchy plugin add https://github.com/twentylines/omarchy-air-conditioner-control.git --enable
```

## First setup

1. Click the Air Conditioner Control widget in the bar.
2. Enter the Home Assistant address, such as
   `http://homeassistant.local:8123`.
3. Paste a long-lived token from **Home Assistant → Profile → Security →
   Long-Lived Access Tokens**.
4. Choose the climate entity when more than one is available.

The token is stored locally in
`~/.config/omarchy/home-assistant-ac.json` with owner-only permissions. It
is sent to the helper through standard input and is not put in command-line
arguments or displayed in the bar.

Both the plugin helper and external history logger reject HTTP redirects,
including redirects within the same server. The token and any control request
are sent only to the configured URL. If Home Assistant or a reverse proxy
redirects that address, configure its final URL directly (including HTTPS and
any base path); the client reports a redirect error instead of following it.

## What the app does

- Shows the selected AC's ambient temperature, target, and power state in the
  bar.
- Opens controls for target temperature, supported climate modes, fan speeds,
  and power.
- Updates controls immediately while waiting for Home Assistant to confirm the
  requested state.
- Records ambient temperature history locally, with optional external-server
  logging for longer-running history.

## Settings

### Preferences

- **Show climate controls** toggles the mode, fan, and temperature controls.
- **Bar temperatures** chooses ambient, target, or both.
- **Temperature unit** displays Celsius, Fahrenheit, or Kelvin.
- **Ambient temperature chart** controls whether the chart is shown in the
  main panel.
- **History source** chooses **LOCAL** or **EXTERNAL SERVER** for its log.
- **Customisation** appears after enabling **Extra customisations** in
  Experimental, keeping appearance controls together in their own settings
  section.

Local history is recorded while this PC is available. The chart displays a
rolling window ending now: selecting X H shows the past X hours. It keeps up to
31 days. Long recordings are better suited to the external logger.

### Experimental

- **MasterSwitch** is a single guarded power button for every available AC,
  independent of the climate-controls toggle.
- **Multiple air conditioners** adds selected entities below the main
  selector.
- **Globally synced controls** applies shared controls to all selected ACs.
  Separate-remotes mode gives each unit its own controls. The optional
  non-power sync keeps temperature, mode, and fan settings shared while power
  remains individual.
- The bar temperature can show the average, all selected values, one unit, or a
  chosen subset. The main panel keeps the normal ambient-temperature card.
- **Decimal average** controls whether averaged multi-AC values show one decimal;
  it is off by default so the bar stays compact.
- **Extended chart history** adds 7-day, 30-day, and custom ranges up to
  744 hours. An always-on external logger is recommended for long recordings.
- **Extra customisations** enables the dedicated **Customisation** section for
  adjustable panel background, transparency, blur, corner radius, and colour
  controls. The background follows Omarchy by default, or can be set to a
  fixed colour. **Compact UI** removes idle card chrome and tightens spacing
  while preserving readable padding. **Outer panel border** can hide the
  accent outline entirely when a borderless popup is preferred.
- **Config file mode** is enabled from **Experimental**. Once enabled, it
  replaces the settings panes with a keyboard-first JSON editor under the
  **SETTINGS** title, where the mode can be disabled again. Press **Ctrl+S** or
  **Ctrl+Enter** to validate and save, **Ctrl+R** to reload, and use **Tab** or
  **Shift+Tab** to move through the editor actions. Arrow keys, Page Up/Down,
  the mouse wheel, and the editor scrollbar move through longer documents;
  holding the cursor keys follows the document all the way to its top or
  bottom. The saved Home Assistant connection URL and token are never included
  in the document.
- **Global Tab navigation** keeps Tab and Shift+Tab inside this panel and
  moves through its controls instead of switching to another bar panel.
- **Keyboard shortcuts** enables a dedicated **Shortcuts** section where each
  shortcut can be edited or disabled. **Reset shortcuts** restores the defaults.
- With multiple ACs and **Globally synced controls** off, the power shortcut
  followed by **1–9** targets an individual selected AC.

These options are optional and separate from the default single-AC workflow.

### Maintenance

- **Reconfigure** changes the current Home Assistant address, token, or entity.
  When reconnecting to the same address, the token can be left blank to reuse
  the saved token locally.
- **Home Assistant Settings** opens the connected Home Assistant panel.
- **Local Home Assistant** can install or reconfigure an official Home
  Assistant Container on this PC.
- **Reset App** removes this plugin's saved connection, preferences, and local
  history only.
- **Uninstall** offers separate confirmations for plugin-only, app plus
  external logger, or complete plugin-managed cleanup.

## External server history

The external server must be the same host that runs Home Assistant. The logger
discovers every available Home Assistant climate entity through that host's
local API, so an unrelated SSH machine cannot provide the chart history. When
installed, a user-owned systemd timer records while that host is on, including
while this PC sleeps, shuts down, or restarts.

The [External Server History guide](EXTERNAL_SERVER_HISTORY.md) is the complete
setup path. It creates a dedicated key once, loads it into Omarchy's stable
per-user SSH-agent socket, verifies non-interactive SSH, and then walks through
the plugin. A passphrase-protected key stays encrypted on disk; a blank
passphrase is supported but is less secure.

In Preferences, enter the SSH target as `user@host` and put the port in its
separate field. Enter the Home Assistant URL as seen from that host, usually
`http://127.0.0.1:8123`. Choose **CONNECT TO SERVER** for an existing logger;
it verifies SSH and saves the pairing without copying files, sending the token,
or reinstalling the timer. Choose **INSTALL / UPDATE TIMER** only for a
first-time setup or when the remote logger configuration needs changing.
If the chart shows its **STALE** badge, the last logged window is being shown
because the remote logger has not produced a fresh sample. If the logger is
reachable but its Home Assistant token or setup is invalid, use **INSTALL /
UPDATE TIMER** to refresh the server-side configuration.
After updating the plugin to 0.3.5d or later, use **INSTALL / UPDATE TIMER**
once to copy the redirect-protected logger to existing external installations.
The external status readout is labelled **SSH READ** because it measures the
complete time to open the history file over SSH, including connection setup,
authentication, and the remote file read. It is not ICMP latency. The plugin
reuses a short-lived SSH connection for recurring reads, so the value settles
after the first check. It is warning-coloured from 150 ms and red only above
500 ms; a normal LAN ping can still be fast when the remote logger itself is
failing.

The installer is intentionally narrow: no root privileges, package installation, open
ports, telemetry, or Home Assistant control calls. It creates only the named
user config, history file, service, and timer. The token-bearing config and
history are owner-only.

## Optional local Home Assistant installation

**Set up locally** runs the official Home Assistant Container image with data
under `~/.local/share/omarchy/homeassistant`. It uses host networking so local
air conditioner integrations can discover your units. After it starts, finish
Home Assistant onboarding, add your AC or climate integration, create a token,
and connect the plugin.

The installer pins the official Home Assistant image to an immutable registry
digest instead of following the mutable `stable` tag. To update that pin,
review the desired Home Assistant release, resolve the official
Home Assistant stable manifest to its digest, replace the `IMAGE` value in
`setup-homeassistant.sh`, test the local setup path, and trigger fresh
marketplace validation for the new commit. Do not restore the mutable tag: a
tag can change the executable image without a corresponding plugin commit or
marketplace review.

The container is not removed by normal plugin removal. **Remove everything**
is the explicit cleanup option for the plugin-managed container and its data;
unrelated Docker resources are left alone.

## Uninstall

The three choices are individually confirmed:

- **Remove everything:** plugin data, external logger, and plugin-managed local
  Home Assistant container/data.
- **Remove app + logger:** plugin data and external logger, but keep local Home
  Assistant.
- **Remove plugin only:** plugin files only; keep data, logger, and Home
  Assistant resources.

External cleanup is safe to repeat and removes only the named logger files and
user systemd units. It does not delete unrelated server or Docker data.

## Development checks

Run the standard-library regression suite with Python 3.10 or newer:

```bash
python3 -m unittest discover -s tests -v
```

The HTTP tests use temporary loopback servers and a synthetic bearer token.
They verify direct GET/POST requests and reject 301, 302, 303, 307, and 308
redirects to other hosts/ports, relative URLs, and the same origin. An HTTPS
transport stub also checks rejection of HTTPS-to-HTTP redirects. No real
Home Assistant instance or credentials are needed. GitHub Actions runs the
suite on Python 3.10, 3.13, and 3.14, plus Python and shell syntax checks.

## License

MIT. See [LICENSE](LICENSE).
