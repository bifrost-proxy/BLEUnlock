# macOS 26 Menu Bar Registration

## Observed failure baseline

On macOS 26.5, a read-only decode of Control Center's `trackedApplications` showed `com.bifrost-proxy.BLEUnlock` inside the `menuItemLocations` array owned by `com.openai.codex`, whose `isAllowed` value was `false`. BLEUnlock had no independent row in System Settings, its process remained running, and its menu bar icon was hidden. This confirms incorrect launch-source attribution rather than an app crash or the `runInBackground` preference.

## MB-01: First launch registration

- Goal: Verify that macOS registers BLEUnlock as a named third-party menu bar item.
- Environment: macOS 26.5 on Apple silicon; release-style app installed in `/Applications`.
- Preconditions: Automatic lock/unlock disabled, launch at login disabled, and background hiding disabled.
- Steps:
  1. Reset Control Center to clear stale ownership, then launch the app directly from Finder.
  2. Open System Settings > Menu Bar.
  3. Scroll to Allow in the Menu Bar.
  4. Locate BLEUnlock and verify that its switch is enabled.
  5. Verify that the BLEUnlock status icon is present and opens its menu.
- Expected: BLEUnlock is listed, enabled, and its status icon is usable.
- Actual: Pending user approval because Reset Control Center changes the user's menu bar arrangement.
- Cleanup: Quit the test app and restore the preferred menu bar arrangement.

## MB-02: Hide and restore

- Goal: Verify that BLEUnlock can intentionally hide its menu bar icon and restore it by reopening the app.
- Environment: Same as MB-01.
- Preconditions: BLEUnlock is running with its menu bar icon visible.
- Steps:
  1. Enable Run in Background (Hide Menu Bar Icon) and confirm the warning.
  2. Verify that the icon disappears while the process remains running.
  3. Open BLEUnlock Local again.
  4. Verify that the icon returns and the background-hiding option is disabled.
- Expected: Hiding is intentional and reversible; reopening restores the named status item.
- Actual: Pending until MB-01 can be completed.
- Cleanup: Quit BLEUnlock and restore any changed preference.

## MB-03: Installer ownership guard

- Goal: Verify that the installation script does not auto-launch BLEUnlock on macOS 26 unless explicitly requested.
- Environment: macOS 26.5 on Apple silicon; installer uses a temporary install directory and does not replace the installed app.
- Preconditions: None.
- Steps:
  1. Run the installer argument/static checks.
  2. Inspect the macOS-major-version branch for default, `--launch`, and `--no-launch` modes.
  3. Confirm release automation continues to pass `--no-launch`.
- Expected: Default is no launch on macOS 26; `--launch` opts in; macOS 25 and earlier retain automatic launch.
- Actual: Passed on macOS 26.5 using `v1.15.1` and a temporary install directory. Download, checksum, signature verification, copy, and post-install verification completed; no test app process launched, and the installer printed the Finder launch instruction.
- Cleanup: None.
