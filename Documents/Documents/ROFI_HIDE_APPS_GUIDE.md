# Hiding / Showing Apps in Rofi

## How it works

Every app in Rofi comes from a `.desktop` file, usually in `/usr/share/applications/`.  
Adding `NoDisplay=true` to that file tells every XDG-compliant launcher (Rofi, GNOME, KDE, etc.) to hide it.

---

## Hiding an app

### Option A — Edit the system file directly (requires sudo)

Best when `XDG_DATA_DIRS` might not be set, or when you want it hidden globally.

```bash
sudo sed -i '/^\[Desktop Entry\]/a NoDisplay=true' /usr/share/applications/<name>.desktop
```

**Example** — hide mpv:
```bash
sudo sed -i '/^\[Desktop Entry\]/a NoDisplay=true' /usr/share/applications/mpv.desktop
```

---

### Option B — User-level override (no sudo needed)

Creates a local override in `~/.local/share/applications/` that shadows the system file.  
Requires `XDG_DATA_DIRS` to include `~/.local/share` (already set in `~/.zshenv`).

```bash
printf '[Desktop Entry]\nType=Application\nNoDisplay=true\n' \
  > ~/.local/share/applications/<name>.desktop
```

**Example** — hide mpv without sudo:
```bash
printf '[Desktop Entry]\nType=Application\nNoDisplay=true\n' \
  > ~/.local/share/applications/mpv.desktop
```

---

## Showing an app again

### If you used Option A (system file edit):

```bash
sudo sed -i '/^NoDisplay=true/d' /usr/share/applications/<name>.desktop
```

**Example** — unhide mpv:
```bash
sudo sed -i '/^NoDisplay=true/d' /usr/share/applications/mpv.desktop
```

---

### If you used Option B (user override):

Just delete the override file:

```bash
rm ~/.local/share/applications/<name>.desktop
```

---

## Finding the correct filename

If you don't know the exact `.desktop` filename for an app:

```bash
grep -ril "Name=<AppName>" /usr/share/applications/
```

**Example** — find the desktop file for "Disk Utility":
```bash
grep -ril "Name=Disk Utility" /usr/share/applications/
```

---

## Checking what's currently hidden

```bash
# System files with NoDisplay=true
grep -rl "NoDisplay=true" /usr/share/applications/

# User overrides
ls ~/.local/share/applications/
```

---

## Notes

- Changes take effect immediately — no need to restart Rofi.
- System file edits (`/usr/share/applications/`) will be **overwritten on package updates**.
  Use Option B (user overrides) if you want changes that survive updates.
- The `.desktop` filename is usually the app's package name, e.g. `org.gnome.FileRoller.desktop`,
  `mpv.desktop`, `org.kde.ark.desktop`.
