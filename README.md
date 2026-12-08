# LiquidCC12

Theos source project for an iOS 12 rootful jailbreak tweak, prepared as a source folder so it can be committed to GitHub and packaged with Theos.

## Included in this source

- Adds a translucent second Control Center page; swipe down on the open Control Center to show it and swipe up to return.
- Uses large, rounded glass-style cards on that page and lets Settings adjust card size, icon size, and corner radius.
- Adds a pencil button that opens the LiquidCC12 settings pane.
- Lets Settings show or hide the cards on the added page.
- Adds optional ON/OFF text labels over `UISwitch` controls.
- The pencil enters edit mode on the added page: tap cards to remove them and use `+` to add them back. Settings also has per-card visibility controls and sizing sliders.
- Keeps the original iOS Control Center underneath, including its native controls.

## Build

Build on Ubuntu with Theos installed and an iOS SDK available, or push this folder to GitHub and run the included Ubuntu Actions workflow:

```sh
make package
```

The generated Debian package appears under `packages/`. No compiled `.deb` is included in this source folder. After pushing this folder as a repository, run the workflow from the Actions tab and download its `LiquidCC12-rootful-deb` artifact.

## Current limitations

- The added page contains its own shortcut cards; it does not move Apple's native Control Center modules between pages. The Wi-Fi, Bluetooth, brightness, focus, and recording cards currently open the relevant Settings areas rather than replacing native toggles. The torch and camera cards have direct actions. Editing applies to the added page; Apple's first page remains native.
- iOS 12's private Control Center view hierarchy differs across point releases and device models. The glass treatment on native module surfaces is best-effort and needs testing on the target phone.
- `UISwitch` custom on/off images may not render on every system switch. The tweak's visual switch-label behavior needs on-device validation.
- Swipe-down page opening can compete with iOS's native Control Center dismissal gesture on some devices. If it does, the gesture region/priority needs adjustment for that device.
- This workspace has no iOS/Theos toolchain, so the source has not been compiled or installed. Do not treat it as a tested package yet.

## Folder layout

- `Tweak.xm` — SpringBoard and UISwitch hooks
- `preferences/` — PreferenceLoader bundle and settings plist
- `control`, `Makefile` — rootful Debian package metadata and Theos build targets

## Compatibility

Target: iOS 12.0–12.5.7, rootful jailbreak, arm64/arm64e. The project has not been compiled or tested on-device in this workspace.
