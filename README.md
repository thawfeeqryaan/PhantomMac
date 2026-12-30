<div align="center">
  <img src="Assets/Fox.png" width="112" alt="Red fox mark">
  <h1>PhantomMac</h1>
  <p>Button profiles, click testing and experimental hardware controls for the wired EvoFox Phantom 2.</p>
  <img src="https://img.shields.io/badge/version-0.4.1-C50920?style=flat-square" alt="Version 0.4.1">
  <img src="https://img.shields.io/badge/macOS-14%2B-171719?style=flat-square" alt="macOS 14 or later">
  <img src="https://img.shields.io/badge/USB-confirm_each_write-AB1024?style=flat-square" alt="Confirm each USB write">
</div>

<img align="right" src="Assets/Phantom2.png" width="206" alt="Black EvoFox Phantom 2 viewed from above">

## Explore the controls

**Buttons** · Choose a profile and assign shortcuts to the wheel click or either side button.

**Lighting** · Select **Check Access** to open and close the control interface without sending a report. Choose one of eight mouse effects, adjust speed and brightness, then choose **Apply to Mouse…**. Review the command and choose **Send** or **Cancel**. The DPI stage and Indicator tabs each send a separate command. Opening Lighting pauses shortcuts.

**Preview** · Click Solid, Breathe, Spectrum, Wave, Aurora, Ember, Duet or Off to preview it. Choose **Apply to App** to keep the effect across tabs and launches or **Revert** to restore the saved look. Reset restores steady red at 85% brightness. Pick a swatch or adjust hue, brightness and speed. Animations respect Reduce Motion.

**Test** · Check which button number macOS receives while shortcuts are paused.

**Device** · Inspect USB identification and the reported polling interval.

<br clear="right">

> [!IMPORTANT]
> A click failure followed a USB transfer in an earlier build. The cause remains unknown. Use hardware controls only with a confirmed EvoFox Phantom 2. Other devices can share its USB ID. Cancel leaves the mouse unchanged. USB acceptance cannot verify the physical result. Stop if clicks change unexpectedly.

### If USB access is blocked

Detection alone cannot establish control access. If you see 0xe00002e2 and Input Monitoring is missing, open **Input Monitoring…** and use **Show App** to identify the exact copy. Only grant access if you trust this build. Input Monitoring permits observing system input. Quit and reopen that copy, then run **Check Access** again. If blocked, no command is sent. An open interface does not establish that the firmware will accept a command.

### Hardware settings

| Control | Available settings |
| --- | --- |
| Lighting | DPI breathing, Cycle breathing, Solid, Flowing water, Mono water, Comet, Neon and Ambilight |
| Speed and brightness | Speed 0–5 and brightness 1–5 |
| DPI stage | Select one of six existing sensitivity stages |
| Indicator | Red, green and blue from 0–15 for the selected stage |

The product photo does not show live device settings. Preview animations are independent of hardware effects. PhantomMac sends no command on startup or when you select an option. It checks the USB target again after confirmation and never retries automatically.

## About PhantomMac

An independent SwiftUI utility for the wired EvoFox Phantom 2 on macOS 14+. Tested on an Intel Mac running Sonoma. No package dependencies or background service. The setup link opens in your browser.

## Install on an Intel Mac

Open PhantomMac.dmg and drag PhantomMac to Applications. Eject the disk image and launch the copy from Applications. This is a local ad hoc build. If macOS blocks the downloaded copy, use the source build below. There is no need to disable Gatekeeper.

## Build from source

Install Apple Command Line Tools and run these commands from the repository root in Terminal.

```sh
bash test.sh
bash test.sh --inspect
bash build.sh
open build/PhantomMac.app
```

The first command checks report construction and shortcut handling offline. The second adds a read-only device check. The third compiles for the current CPU, creates an app bundle and signs it locally. The last opens Buttons. Run `bash package.sh` to build and verify `build/PhantomMac.dmg`. The local signature is ad hoc, without Apple notarization. For a downloaded copy, build from reviewed source if Gatekeeper blocks the binary.

## First session

1. Connect a single Phantom 2. Check for **Detected**. The expected USB identifier is `30FA:1440`. Other models can share it.
2. In **Test**, hover over the coloured pad. Press each switch once, clearing between switches. Record any repeated numbers. Count the wheel click separately from scrolling.
3. In **Buttons**, pick Everyday, Coding, Gaming or Custom. Select a number on the product photo to inspect it. Positions 6–8 are illustrative. Assign Find to button 4 for a reversible test. Choose Enable shortcuts. If prompted, review the app in System Settings → Privacy & Security → Accessibility, then retry. Test in a text editor. A Find field should open. Select Default to restore a switch.
4. Keep the window open or minimized. Pause, return to Test or quit to stop shortcuts. The event tap is session-wide while enabled. Other mice can trigger these mappings too. Detection refreshes every two seconds. The app observes other mouse down/up events and generates Command shortcuts using US key positions. It does not monitor typed text. Profiles save shortcut choices in local UserDefaults.
5. **Device** displays USB details. Use **Lighting** to review a single hardware command and **Preview** to experiment without USB writes.

## What is known

| Input or control | Evidence and limits |
| --- | --- |
| Buttons 1, 2, 3 | Left, right and wheel click in the standard mouse layout |
| Buttons 4, 5 | Both codes seen in Test. Check which physical side switch produces each code |
| Extra switches | Repeated 1 may indicate rapid fire. A sensitivity or light change without a click suggests internal processing |
| DPI | Stage selection, tested with simulated transfers |
| Lighting | Eight distinct effect codes, six speeds, five brightness levels and a separate 4-bit RGB stage indicator. Physical results require user verification |
| Polling | Displays the USB interval. 1,000,000 µs per second divided by 1,000 µs gives a nominal 1,000 Hz. No polling writes |
| Onboard memory | No persistent write or firmware commands. A verified read, backup and recovery path is needed before editing shared storage |

## Learn the code in order

1. Run `hidutil list | grep -i 30fa`. The pipe sends the device list through a filter. Usage page 1 with usage 2 identifies a mouse. Usage 6 identifies a keyboard-like interface on the same device.
2. Open `Sources/Device.swift`. A HID descriptor describes how a device exchanges data. The app checks for five button bits and matches the vendor feature report on the same USB location. A shared USB ID alone is insufficient.
3. Open `Sources/Report.swift`. A report is a short message. The first byte selects report 7. The next selects a command. Stage 1 becomes index 0 because the wire format starts counting at zero. The effect field sets its high bit, so codes 8–12 would duplicate 0–4 in the reference encoding.
4. Read `Tests/main.swift`. Change a test expectation locally and rerun the offline tests to see which assumption broke, then restore it. Six speeds × five brightness values × eight effects gives 240 distinct reports.
5. Follow a click from `App.swift` to `Engine.swift` and `Mapping.swift`. A mapped down event sends a shortcut. Its matching up event is consumed to keep the pair together. Primary clicks pass through.
6. Read `ClickPad.swift` and `Mouse.swift`. The test pad uses local AppKit mouse events. Hardware.swift presents the confirmation and Device.swift performs the approved transfer. Tools/Lighting.swift extracts the wheel and logo masks at build time. Sources/Lighting.swift controls the on-screen preview.
7. Run `git status` and `git log --oneline` in the local repository. Build products are ignored. Commit one independently tested change at a time.

## Artwork and references

The app icon uses the supplied red fox artwork. The [black Phantom 2 product photo](https://cdn.shopify.com/s/files/1/0676/1273/7846/files/EvoFox_Phantom_2.807.png?v=1728637876&width=800) comes from [Amkette](https://www.amkette.com/products/evofox-phantom-2-gaming-mouse). Artwork and trademarks belong to their respective owners.

- [Amkette product help](https://www.amkette.com/pages/evofox-phantom-2-help)
- [SathiyaSenpai's Linux project](https://github.com/SathiyaSenpai/evofox-phantom2-linux) for community protocol research. This Swift implementation does not bundle the Linux driver or vendor software.

Unaffiliated with Amkette. Physical switch positions, shortcut permissions and live hardware effects require verification on each setup.
