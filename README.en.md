# BLEUnlock

## Please note that I don't distribute this app on the Mac App Store. You can find it here for free!

![CI](https://github.com/bifrost-proxy/BLEUnlock/actions/workflows/test.yml/badge.svg)
![Github All Releases](https://img.shields.io/github/downloads/bifrost-proxy/BLEUnlock/total.svg)

BLEUnlock is a small menu bar utility that locks and unlocks your Mac by proximity of your iPhone, Apple Watch, or any other Bluetooth Low Energy device.

This document is also available in [Simplified Chinese (简体中文)](README.md).

> This repository is a fork of the original [ts1/BLEUnlock](https://github.com/ts1/BLEUnlock), created by Takeshi Sone. Many thanks to Takeshi Sone for open-sourcing BLEUnlock under the MIT license, and to the developers who contributed core features, CI, installation, and release capabilities.

## Features

- No iPhone app is required
- Works with any BLE devices that periodically transmits signal from [static MAC address](#notes-on-mac-address)
- Unlocks your Mac for you when the BLE device is near your Mac, without entering password
- Locks your Mac when the BLE device is away from your Mac
- Optionally runs your own script upon lock/unlock
- Optionally wakes from display sleep
- Optionally pauses and unpauses music/video playback when you're away and back
- Password is securely stored in Keychain
- Devices are ordered by ascending absolute RSSI, so the strongest signals appear first
- Device-list scanning reads advertisements only and never connects to unbound peripherals
- Devices with resolved MAC addresses appear in black; unresolved devices appear in gray, for at-a-glance distinction.
- Hold ⌥ (Option) in the device list to reveal full MAC address and UUID. Release and reopen for compact display.

## Security Notice

BLEUnlock identifies your device by its BLE MAC address and determines proximity based on RSSI signal strength. BLE broadcasts are unencrypted and public, which means a nearby attacker could:

1. Sniff the MAC address of your paired BLE device
2. Spoof the same MAC address using a readily available BLE development board
3. Approach your Mac with the forged signal to trigger an automatic unlock

This is inherent to all RSSI-based proximity solutions. There is no cryptographic authentication in the BLE broadcast layer.

Additionally, because BLEUnlock does not require installing companion software on the monitored device, it cannot determine whether the device itself is locked or unlocked. If your device is lost and picked up by someone else, that person can carry it near your Mac to trigger an automatic unlock — the Mac only sees the BLE signal, not the device's lock state.

**Recommendation**: If you have high security requirements, **disable RSSI unlocking** (set *Unlock Settings* → *Disable*). RSSI-based **locking** (auto-lock when you walk away) is safe to use, as it only locks your Mac and cannot grant access.

For users who need both security and convenience, consider using Apple's built-in Unlock with Apple Watch feature instead for unlocking, and BLEUnlock only for automatic locking.

## Requirements

- A Mac with Bluetooth Low Energy support
- macOS 10.13 (High Sierra) or later
- iPhone 5s or newer, Apple Watch (all), or another BLE device that has [static MAC address](#notes-on-mac-address) and transmits signal periodically

## Installation

### Using Homebrew Cask

```sh
brew install --cask bifrost-proxy/tap/unlock
```

> Homebrew uses `owner/tap/cask` names. The npm-style name `@bifrost-proxy/unlock` is not valid Homebrew syntax.
> Releases without Developer ID use ad-hoc signing; the Cask removes the app quarantine attribute only after Homebrew verifies SHA-256 and installs the app.

### Using the installation script

```sh
curl -fsSL https://raw.githubusercontent.com/bifrost-proxy/BLEUnlock/master/install.sh | bash
```

The script downloads the latest DMG and checksum from this repository, verifies SHA-256, app signature integrity, and the bundle ID, replaces `/Applications/BLEUnlock.app`, and verifies the installed signature again. Because macOS 26 attributes third-party menu bar items to their launch source, the script does not auto-launch after installation there; open BLEUnlock from Finder's Applications folder instead.

### Manual installation

Download the dmg file from [Releases](https://github.com/bifrost-proxy/BLEUnlock/releases), open it, and move BLEUnlock to the Applications folder.

> The release pipeline always verifies bundle signature integrity. It uses Developer ID signing and notarization when configured, otherwise it falls back to ad-hoc signing so nested executables cannot leave the bundle with missing or inconsistent signatures. Ad-hoc signing does not establish developer trust, so macOS may still block the first launch; right-click the app in Finder and choose **Open**.
>
> When double-clicking for the first time, macOS shows "cannot be opened because Apple cannot check it for malicious software" with only "Done" and "Move to Trash":
> 1. Move `BLEUnlock.app` to `/Applications`.
> 2. Open Terminal and run: `sudo xattr -rd com.apple.quarantine /Applications/BLEUnlock.app` to clear the quarantine flag.
> 3. If it is still blocked, open **System Settings** -> **Privacy & Security**, scroll down, and click **Open Anyway** for BLEUnlock.
> 4. Launch the app again and confirm **Open**.
> 5. After the app starts, grant the requested Bluetooth, Accessibility, Keychain, and Notification permissions.
>
> To reduce repeated permission prompts when updating, replace the existing `/Applications/BLEUnlock.app` instead of running copies from different folders.

Use **Updates → Check for Updates…** in the app menu to query this repository's Latest Release. When a newer version is available, choose **Install Update**; the app verifies the DMG SHA-256, code signature, bundle ID, and version before replacing the current installation and relaunching.

## Setting up

On the first launch, it asks for the following permissions, which you must grant:

Permission | Description
-----------|---
Bluetooth | Obviously, Bluetooth access is required. Choose *OK*.
Accessibility | This is required to unlock the locked screen. Click *Open System Preferences*, click the lock icon on the bottom left to unlock, and turn on BLEUnlock.
Keychain | (Not always asked) If asked, you have to choose **Always Allow** because it is required while the screen is locked.
Notification | (Optional) BLEUnlock shows a message on the lock screen when it locks the screen. It is helpful to know if it's working properly. Additionally, to see the message on the lock screen, you need to set *Show previews* to *always* in the *Notification* preference pane.

> NOTE: The number of permissions required increases with each version of macOS, so if you are using an older OS, you may not be asked for one or more permissions.

Then it asks your login password to unlock the lock screen.
It will be stored safely in Keychain.

Finally, from the menu bar icon, select *Device*.
It starts scanning nearby BLE devices.
Select your device, and you're done!

## Options

Option | Description
-------|---
Lock Screen Now | It locks the screen regardless of whether the BLE device is nearby or not; it will unlock once the BLE device moves away and then moves closer again. This is useful to ensure that the screen is locked before you leave your seat.
Unlock Settings | Groups the unlock logic and unlock RSSI settings in one submenu. The logic chooses whether *any* selected device or *all* selected devices must be near. The RSSI value controls how close the BLE device needs to be before unlocking. Choose *Disable* there to disable unlocking.
Lock Settings | Groups the lock logic and lock RSSI settings in one submenu. The logic chooses whether locking happens when *any* selected device goes away or only when *all* selected devices are away. The RSSI value controls how far the BLE device needs to be before locking. Choose *Disable* there to disable locking.
Delay to Lock | Duration of time before it locks the Mac when it detects that the BLE device is away. If the BLE device comes closer within that time, no lock will occur.
No-Signal Timeout | Time between last signal reception and locking. If you experience frequent "Signal is lost" locking, increase this value.
Wake on Proximity | Wakes up the display from sleep when the BLE device approaches while locking.
Wake without Unlocking | BLEUnlock will not unlock the Mac when the display wakes up from sleep, whether automatically via "Wake on Proximity" or manually. This allows for compatibility with the macOS built-in unlock with Apple Watch feature (which can operate immediately after BLEUnlock wakes the screen), or if you just prefer the lock screen to appear more quickly but don't want it to auto-unlock.
Pause "Now Playing" while Locked | On lock/unlock, BLEUnlock pauses/unpauses playback of music or video (including Apple Music, QuickTime Player and Spotify) that is controlled by *Now Playing* widget or the ⏯ key on the keyboard.
Use Screensaver to Lock | If this option is set, BLEUnlock launches screensaver instead of locking. For this option to work properly, you need to set *Require password **immediately** after sleep or screen saver begins* option in *Security & Privacy* preference pane.
Turn Off Screen on Lock | Turn off the display immediately when locking.
Set Password... | If you changed your login password, use this.
Passive Mode | By default it actively tries to connect to the BLE device and read the RSSI. Most of the time, the default is recommended and works stably. However, if you are using other Bluetooth things like keyboard, mouse, track pad or most notably Bluetooth Personal Hotspot, the default mode may interfere with each other. 2.4GHz WiFi may interfere as well. If you are experiencing instability of Bluetooth, turn on Passive Mode.
Launch at Login | Launches BLEUnlock when you login.
Run in Background (Hide Menu Bar Icon) | Hides the menu bar icon without showing a Dock icon while BLEUnlock keeps scanning and performing automatic lock/unlock actions. To restore the menu bar icon, open BLEUnlock again from Applications; this also turns off background hiding.
Set Minimum RSSI | Devices with RSSI below this value will not be displayed in the device scan list. The default is `-60 dBm`.

On macOS 26 or later, you can also confirm that BLEUnlock is enabled in System Settings > Menu Bar > Allow in the Menu Bar.

### Background Performance

With at least one bound device and background mode enabled, BLEUnlock targets average CPU below 10% and maximum resident memory below 80 MB in steady state. Developers can run `scripts/profile-background.sh <PID> 60` for a 60-second sample; the script fails if either limit is exceeded.

## Troubleshooting

### The menu bar icon is missing on macOS 26 and BLEUnlock is not in Settings

macOS 26 Control Center records which application launched a third-party menu bar item. If a terminal, development tool, or installation script launches BLEUnlock for the first time, Control Center can incorrectly assign the item to that launcher. When the launcher is disabled under Allow in the Menu Bar, BLEUnlock is hidden as well and has no separate Settings row.

1. Quit BLEUnlock.
2. Open System Settings > Menu Bar, scroll to the bottom, and choose Reset Control Center. This resets the menu bar and Control Center arrangement.
3. In Finder, open Applications and launch BLEUnlock directly. Do not use Terminal or a development tool for this first launch.
4. Return to System Settings > Menu Bar > Allow in the Menu Bar and confirm that BLEUnlock is enabled.

The current installation script avoids auto-launching BLEUnlock on macOS 26 so the incorrect ownership is not recreated. Pass `--launch` explicitly only when automatic launch is required.

### Can't find my device in the list

If your BLE device is not from Apple, BLEUnlock may not able to find the device name.
If that is the case, your device is displayed as a UUID (long hexadecimal numbers and hyphens).
To identify the device, try moving the device closer to or farther away from the Mac and see if the RSSI (dB value) changes accordingly.

If you don't see *any* device in the list, try resetting the Bluetooth module as described below.

### Device scanning after switching macOS users

BLEUnlock relies on macOS CoreBluetooth scanning. When multiple macOS users are logged in at the same time, especially when using Fast User Switching, macOS may keep Bluetooth scanning resources tied to the previous user's BLEUnlock process. In that state, another user's BLEUnlock instance may show no devices even though Bluetooth permission is granted and Bluetooth is powered on.

If you need to use BLEUnlock across multiple macOS user accounts, quit BLEUnlock in the current user before switching to another user, then start BLEUnlock in the target user account. This fully releases the previous user's Bluetooth scanning session and is more reliable than leaving BLEUnlock running in the background.

BLEUnlock does not try to automate this workaround. A reliable automatic solution would require a helper or launch agent that keeps tracking user-session state, quits BLEUnlock when a user becomes inactive, and relaunches it when that user becomes active again. That would be a large and intrusive lifecycle-management change, and the behavior would be too close to a program that keeps reviving itself in the background. For that reason, this fork documents the limitation instead of adding such a helper.

### It fails to unlock

Make sure BLEUnlock is turned on in *System Preferences* > *Security & Privacy* > *Privacy* > *Accessibility*.
If it is already on, try turning it off and on again.

If it asks for permission to access its own password in Keychain, you must choose *Always Allow*, because it is needed while the screen is locked.

### "Signal is lost" occurs frequently

Increase *No-Signal Timeout*.
Or try *Passive Mode*.

### My Bluetooth keyboard, mouse, Personal Hotspot, or whatever Bluetooth, went nuts!

Firstly, Shift + Option + Click the Bluetooth icon in the menubar or Control Center, then click *Reset the Bluetooth module*.

In macOS 12 Monterey, this option is no longer available.
Instead, type the command below in Terminal to reset the Bluetooth module:

```
sudo pkill bluetoothd
```

This command will ask your login password.

If the problem persists, turn on *Passive Mode*.

## Notes on MAC address

Unlike classic Bluetooth, Bluetooth Low Energy devices can use *private* MAC address.
That private address can be random, and can be changed from time to time.

Recent smart devices, both iOS and Android, tend to use private addresses that change every 15 minutes or so. This is probably to prevent tracking.

On the other hand, in order for BLEUnlock to track your device, its MAC address must be static.

Fortunately, on Apple devices, if you are signed in with the same Apple ID as your Mac, the MAC address is resolved to the true (public) address.

### Using a paired device

If a device uses rotating private addresses, pair it with your Mac once in *System Settings* > *Bluetooth*. After pairing, BLEUnlock can read the device's MAC address from the system and display it in the device list. This enables:

- **Reliable identification**: the MAC address is shown next to the device name, so you always know which device is which.
- **Automatic re-tracking**: if the device's BLE UUID changes after a disconnect or system reboot, BLEUnlock will automatically remap tracking to the new UUID via MAC address matching — no manual reconfiguration needed.

Pairing itself usually has little effect on battery life. The bigger battery impact comes from frequent active Bluetooth connections or polling, not from the one-time pairing step.

## Run script on lock/unlock

On locking and unlocking, BLEUnlock runs a script located here:

```
~/Library/Application Scripts/com.bifrost-proxy.BLEUnlock/event
```

An argument is passed depending on the type of event:

|Event|Argument|
|-----|--------|
|Locked by BLEUnlock because of low RSSI|`away`|
|Locked by BLEUnlock because of no signal|`lost`|
|Unlocked by BLEUnlock|`unlocked`|
|Unlocked manually|`intruded`|

> NOTE: for `intruded` event works properly, you have to set *Require password **immediately** after sleep* in *Security & Privacy* preference pane.

### Example

Here is an example script which sends a LINE Notify message, with a photo of the person in front of the Mac when it is unlocked manually.

```sh
#!/bin/bash

set -eo pipefail

LINE_TOKEN=xxxxx

notify() {
    local message=$1
    local image=$2
    if [ "$image" ]; then
        img_arg="-F imageFile=@$image"
    else
        img_arg=""
    fi
    curl -X POST -H "Authorization: Bearer $LINE_TOKEN" -F "message=$message" \
        $img_arg https://notify-api.line.me/api/notify
}

capture() {
    open -Wa SnapshotUnlocker
    ls -t /tmp/unlock-*.jpg | head -1
}

case $1 in
    away)
        notify "$(hostname -s) is locked by BLEUnlock because iPhone is away."
        ;;
    lost)
        notify "$(hostname -s) is locked by BLEUnlock because signal is lost."
        ;;
    unlocked)
        #notify "$(hostname -s) is unlocked by BLEUnlock."
        ;;
    intruded)
        notify "$(hostname -s) is manually unlocked." $(capture)
        ;;
esac
```

`SnapshotUnlocker` is an .app created with Script Editor with this script:

```
do shell script "/usr/local/bin/ffmpeg -f avfoundation -r 30 -i 0 -frames:v 1 -y /tmp/unlock-$(date +%Y%m%d_%H%M%S).jpg"
```

This app is required because BLEUnlock does not have Camera permission.
Giving permission to this app resolves the problem.

## Development and releases

Changes are developed on feature branches and merged into `master` through pull requests. Before committing, run the local compile, launch, and DMG packaging gate:

```sh
source ~/.zshrc
scripts/build-local.sh --verify
```

This command only requires macOS Command Line Tools. It uses an isolated bundle identifier to compile and briefly launch the app, verify its signature, create a DMG and SHA-256 checksum, and validate a read-only mount without triggering automatic locking or unlocking. Formal releases are still built with full Xcode in GitHub Actions.

- See [agents.md](agents.md) for the complete development, testing, review, PR, and CI workflow.
- See [docs/RELEASING.md](docs/RELEASING.md) for tag, GitHub Release, and Homebrew publishing procedures.
- User documentation is maintained only in this English README and the [Simplified Chinese README](README.md). Keep both files synchronized when features, installation, or security guidance changes.

## Project origin and technical credits

This Bifrost Proxy fork is based on the original [ts1/BLEUnlock](https://github.com/ts1/BLEUnlock) by Takeshi Sone and continues development in this repository for its own releases and changes.

- [Takeshi Sone](https://github.com/ts1): Original BLEUnlock author and project foundation
- [wenmin-wu](https://github.com/wenmin-wu): Minimum RSSI and moving average
- [stephengroat](https://github.com/stephengroat): CI
- [joeyhoer](https://github.com/joeyhoer): Homebrew Cask
- [wernjie](https://github.com/wernjie): Wake without Unlocking


Icons are based on SVGs downloaded from materialdesignicons.com.
They are originally designed by Google LLC and licensed under Apache License version 2.0.

## License

MIT

Copyright © 2019-2022 Takeshi Sone. MIT Licensed.<br>Copyright © 2026 Skyearn. MIT Licensed.
