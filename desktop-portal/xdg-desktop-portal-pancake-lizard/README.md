# xdg-desktop-portal-pancake-lizard

Minimal xdg-desktop-portal backend for **Pancake Lizard** (dwm/X11).
Implements `org.freedesktop.impl.portal.OpenURI` only.

## Why C (not Rust)

C was chosen because:

- GLib/GIO is already the foundation of xdg-desktop-portal itself — every
  system with xdg-desktop-portal already has `libgio` and `libglib`.
- A single ~550-line C file with GDBus produces a binary under 30 KB
  (stripped). No codegen step, no build-time dependencies beyond a C
  compiler and pkg-config.
- Rust would add `cargo`, the crate registry, and 50+ MB of build
  dependencies for no gain at this scale.

## Building

```sh
CC=clang meson setup _build
ninja -C _build
```

Or with gcc:

```sh
meson setup _build
ninja -C _build
```

## Installation

System-wide (Alpine/Gentoo convention):

```sh
DESTDIR=/ meson install -C _build --prefix /usr
```

This installs three files:

| File | Path |
|------|------|
| Binary | `/usr/libexec/xdg-desktop-portal-pancake-lizard` |
| D-Bus service | `/usr/share/dbus-1/services/org.freedesktop.impl.portal.desktop.pancake-lizard.service` |
| Portal metadata | `/usr/share/xdg-desktop-portal/portals/pancake-lizard.portal` |

The binary goes under `libexec` because it is a D-Bus-activated service
daemon, not a user-facing command.

## Configuration

### 1. Select Pancake Lizard as the preferred backend

Create `~/.config/xdg-desktop-portal/portals.conf`:

```ini
[preferred]
default=pancake-lizard
```

This tells xdg-desktop-portal to route **all** portal interface requests
to the `pancake-lizard` backend. If you also have `gtk` or `wlr`
installed, you can list fallbacks:

```ini
[preferred]
default=pancake-lizard;gtk
```

### 2. Environment variables

Make sure your session sets:

```
XDG_CURRENT_DESKTOP=Pancake Lizard
XDG_SESSION_DESKTOP=pancake-lizard
XDG_SESSION_TYPE=x11
```

In your `~/.xinitrc`, `~/.xsession`, or dwm startup:

```sh
export XDG_CURRENT_DESKTOP="Pancake Lizard"
export XDG_SESSION_DESKTOP="pancake-lizard"
export XDG_SESSION_TYPE="x11"
```

### 3. D-Bus session

The backend requires a running D-Bus session bus. On OpenRC without
systemd, ensure `dbus` is started and that your session has
`DBUS_SESSION_BUS_ADDRESS` set. Typical startup:

```sh
eval $(dbus-launch --sh-syntax)
export DBUS_SESSION_BUS_ADDRESS
```

## How it works

### D-Bus architecture

```
Application
   │  (calls org.freedesktop.portal.OpenURI)
   ▼
xdg-desktop-portal          ← frontend; owns org.freedesktop.portal.Desktop
   │  (forwards to impl)
   ▼
xdg-desktop-portal-pancake-lizard
                              ← this backend;
                                owns org.freedesktop.impl.portal.desktop.pancake-lizard
                                exports org.freedesktop.impl.portal.OpenURI
                                at /org/freedesktop/portal/desktop
```

The frontend (`xdg-desktop-portal`) and backend communicate over the
session bus. Applications only ever talk to the frontend.

### Method signatures (backend impl)

```
OpenURI      (s app_id, s parent_window, s uri,      a{sv} options) → o handle
OpenFile     (s app_id, s parent_window, h fd,        a{sv} options) → o handle
OpenDirectory(s app_id, s parent_window, h fd,        a{sv} options) → o handle
SchemeSupported(s app_id, s parent_window, s scheme,  a{sv} options) → b supported
```

The backend also exports `org.freedesktop.impl.portal.Request` at each
handle path, and emits its `Response` signal (with `u response, a{sv}
results`) when the operation completes.

### URI opening strategy

1. **file:// URIs**: Guess content type with `g_content_type_guess`, find
   the default app for that type via `g_app_info_get_default_for_type`,
   launch it.
2. **Other schemes**: Find the default handler for the scheme via
   `g_app_info_get_default_for_uri_scheme`, launch it.
3. **Fallback**: `g_app_info_launch_default_for_uri` (delegates to
   `xdg-open` / `gio open` under the hood).

### SchemeSupported

Returns `true` for:

- `http`, `https`, `ftp`, `ftps`, `file`, `mailto`, `tel`, `ssh`,
  `sftp`, `xmpp`, `irc`, `sms`, `geo`, `market`
- Any scheme that has a registered default handler in the system's MIME
  database (`/usr/share/applications` or `~/.local/share/applications`).

### OpenFile / OpenDirectory

Both resolve the file descriptor via `/proc/self/fd/<N>` (Linux) to get
the filesystem path, then:

- **OpenFile**: Opens the file with its default handler.
- **OpenDirectory**: Opens the parent directory (or the directory itself
  if the fd refers to a directory).

## Testing

### Verify the portal is exposed

```sh
dbus-send --session --dest=org.freedesktop.portal.Desktop \
  --type=method_call --print-reply \
  /org/freedesktop/portal/desktop \
  org.freedesktop.DBus.Properties.Get \
  string:org.freedesktop.portal.OpenURI \
  string:version
```

Expected: `uint32 5`

Or with gdbus:

```sh
gdbus call --session \
  --dest org.freedesktop.portal.Desktop \
  --object-path /org/freedesktop/portal/desktop \
  --method org.freedesktop.DBus.Properties.Get \
  org.freedesktop.portal.OpenURI version
```

### List all interfaces on Desktop

```sh
dbus-send --session --dest=org.freedesktop.portal.Desktop \
  --type=method_call --print-reply \
  /org/freedesktop/portal/desktop \
  org.freedesktop.DBus.Introspectable.Introspect
```

Verify that `org.freedesktop.portal.OpenURI` appears in the output.

### Open a URI

```sh
gdbus call --session \
  --dest org.freedesktop.portal.Desktop \
  --object-path /org/freedesktop/portal/desktop \
  --method org.freedesktop.portal.OpenURI.OpenURI \
  "" "https://example.com" '{"handle_token": <"test1">}'
```

### Check scheme support

```sh
gdbus call --session \
  --dest org.freedesktop.portal.Desktop \
  --object-path /org/freedesktop/portal/desktop \
  --method org.freedesktop.portal.OpenURI.SchemeSupported \
  "https" '{}'
```

Expected: `(true)`

### Direct backend testing (bypassing frontend)

```sh
gdbus call --session \
  --dest org.freedesktop.impl.portal.desktop.pancake-lizard \
  --object-path /org/freedesktop/portal/desktop \
  --method org.freedesktop.impl.portal.OpenURI.OpenURI \
  "" "" "https://example.com" '{}'
```

### Run with debug output

```sh
/usr/libexec/xdg-desktop-portal-pancake-lizard --verbose
```

## Troubleshooting

### Portal not appearing in Desktop

1. Check `pancake-lizard.portal` is installed:
   ```sh
   ls /usr/share/xdg-desktop-portal/portals/pancake-lizard.portal
   ```

2. Check D-Bus service is found:
   ```sh
   dbus-send --session --dest=org.freedesktop.DBus \
     --type=method_call --print-reply \
     /org/freedesktop/DBus \
     org.freedesktop.DBus.ListNames | grep pancake
   ```

3. Check `portals.conf`:
   ```sh
   cat ~/.config/xdg-desktop-portal/portals.conf
   ```

4. Restart xdg-desktop-portal after installing:
   ```sh
   pkill xdg-desktop-portal
   # it will be re-activated on next portal call
   ```

### "Name lost" on startup

Another backend (e.g. `-gtk`) already owns the name. Pass `--replace`
to force replacement, or stop the other backend first.

### No default URI handler

Install a `.desktop` file in `/usr/share/applications` or
`~/.local/share/applications` that declares `MimeType=` for the
schemes you want to handle. For `https`:

```ini
[Desktop Entry]
Type=Application
Name=Firefox
Exec=firefox %u
MimeType=x-scheme-handler/https;x-scheme-handler/http;
NoDisplay=true
```

Then update the MIME database:

```sh
update-desktop-database ~/.local/share/applications
```

## License

BSD 2-Clause. Copyright (c) 2026 Aubrey.
