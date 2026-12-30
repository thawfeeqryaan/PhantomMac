# PhantomMac 0.2.0

An independent SwiftUI utility for the wired EvoFox Phantom 2 on macOS 14+. Tested on an Intel Mac running Sonoma. No package dependencies, network calls or background service.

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
3. In **Buttons**, pick Everyday, Coding, Gaming or Custom. Select a number on the black diagram to inspect it. Positions 6–8 are illustrative. Assign Find to button 4 for a reversible test. Choose Enable shortcuts. If prompted, review the app in System Settings → Privacy & Security → Accessibility, then retry. Test in a text editor. A Find field should open. Select Default to restore a switch.
4. Keep the window open or minimized. Pause, return to Test or quit to stop shortcuts. The event tap is session-wide while enabled. Other mice can trigger these mappings too. Detection refreshes every two seconds. The app observes other mouse down/up events and generates Command shortcuts using US key positions. It does not monitor typed text. Profiles save shortcut choices in local UserDefaults.
5. **Device** displays USB details. Hardware writes are disabled after a click failure followed a transfer in a previous build. The cause is unknown. Avoid the earlier 0.1.0 build.

## What is known

| Input or control | Evidence and limits |
| --- | --- |
| Buttons 1, 2, 3 | Left, right and wheel click in the standard mouse layout |
| Buttons 4, 5 | Both codes seen in Test. Check which physical side switch produces each code |
| Extra switches | Repeated 1 may indicate rapid fire. A sensitivity or light change without a click suggests internal processing |
| DPI | Offline packet tests only |
| Lighting | Eight distinct effect codes, six speeds, five brightness levels and a separate 4-bit RGB stage indicator. Offline tests only |
| Polling | Displays the USB interval. 1,000,000 µs per second divided by 1,000 µs gives a nominal 1,000 Hz. No polling writes |
| Onboard memory | No persistent write or firmware commands. A verified read, backup and recovery path is needed before editing shared storage |

## Learn the code in order

1. Run `hidutil list | grep -i 30fa`. The pipe sends the device list through a filter. Usage page 1 with usage 2 identifies a mouse. Usage 6 identifies a keyboard-like interface on the same device.
2. Open `Sources/Device.swift`. A HID descriptor describes how a device exchanges data. The app checks for five button bits and matches the vendor feature report on the same USB location. A shared USB ID alone is insufficient.
3. Open `Sources/Report.swift`. A report is a short message. The first byte selects report 7. The next selects a command. Stage 1 becomes index 0 because the wire format starts counting at zero. The effect field sets its high bit, so codes 8–12 would duplicate 0–4 in the reference encoding.
4. Read `Tests/main.swift`. Change a test expectation locally and rerun the offline tests to see which assumption broke, then restore it. Six speeds × five brightness values × eight effects gives 240 distinct reports.
5. Follow a click from `App.swift` to `Engine.swift` and `Mapping.swift`. A mapped down event sends a shortcut. Its matching up event is consumed to keep the pair together. Primary clicks pass through.
6. Read `ClickPad.swift` and `Mouse.swift`. The test pad uses local AppKit mouse events. The hardware screen is informational only.
7. Run `git status` and `git log --oneline` in the local repository. Build products are ignored. Commit one independently tested change at a time.

## References

- [Amkette product help](https://www.amkette.com/pages/evofox-phantom-2-help)
- [SathiyaSenpai's Linux project](https://github.com/SathiyaSenpai/evofox-phantom2-linux) for community protocol research. This Swift implementation does not bundle the Linux driver or vendor software.

Unaffiliated with Amkette. Physical switch positions, shortcut permissions and live hardware effects require verification on each setup.
