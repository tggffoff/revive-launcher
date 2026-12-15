# Revive launcher setup notes

## Discord OAuth through Supabase

The launcher uses the existing Supabase project and Discord OAuth provider. It starts a temporary loopback HTTP callback on `127.0.0.1` and uses PKCE; the Discord Gate/Tailscale authentication flow remains separate and unchanged.

In Supabase Dashboard → Authentication → URL Configuration

they are not embedded in the launcher.

The publishable Supabase key is used by the desktop client. No `service_role` key is included. Access and refresh tokens are stored using Windows secure storage.

## Languages

The launcher is in French by default. English / Français can be switched in Settings > Appearance. Translations live in `revive_link_flutter/lib/revive_i18n_fr.dart` (exact strings and `{}` templates); `revive_i18n.dart` contains the translating `Text` / `Tooltip` widgets.

## Discord Rich Presence

The launcher keeps the existing Discord Application ID and the existing Windows IPC Rich Presence implementation. The large image key is now `revive-logo`. Upload the Revive emblem to the same Discord Developer Portal application under Rich Presence → Art Assets using the exact asset key `revive-logo` for the image to appear. Until that asset exists, Discord may omit the large image; text presence remains available.

The presence invite button points to `https://discord.gg/jgAxnBrP9`.

## Revive release feed

Self-update checks read the latest GitHub Release of `tggffoff/revive-launcher` and look for an asset whose name contains `revive` (e.g. `Revive-Setup.exe`). The GitHub Actions workflow `build-installer.yml` builds `Revive-Setup.exe` and a portable `Revive-Windows.zip` (with `Revive.exe`) on every push to `main` and publishes them in a Release tagged `v<version>` (the version comes from `revive_link_flutter/pubspec.yaml`, currently 2.1.0). To ship an update, bump `version:` in `pubspec.yaml` and `_launcherVersion` in `lib/main.dart`, then push.

## Build

Run `flutter pub get` after opening `revive_link_flutter`, then build with the Windows Flutter toolchain. This environment did not have Flutter/Dart installed, so a Windows compile could not be run here.

## Branding assets

`revive_link_flutter/assets/images/revive_logo.png` is the Revive emblem used for the app icon and compact logo placements. `revive_link_flutter/assets/images/revive_wordmark.png` is the supplied Revive wordmark with its black background removed; it is used only for the launcher startup brand text. The rest of the launcher typography and interface styling are intentionally unchanged.
