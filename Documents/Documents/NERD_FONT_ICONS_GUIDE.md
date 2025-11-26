# Nerd Font Icons Reference Guide

## 🔍 Where to Find Icons

### **1. Official Nerd Fonts Cheat Sheet**
🔗 **https://www.nerdfonts.com/cheat-sheet**
- Search by name (e.g., "battery", "volume", "wifi")
- Click icon to copy to clipboard
- Shows the actual character you can paste

### **2. Interactive Icon Picker**
🔗 **https://github.com/ryanoasis/nerd-fonts#-icon-picker**
- Browser-based picker
- Filter by category
- Copy icon directly

### **3. Local Font Viewer**
```bash
# Install font-manager (if not installed)
yay -S font-manager

# Or use kitty's unicode input
# Press Ctrl+Shift+U in kitty, then type the hex code
```

---

## 🔋 Battery Icons Reference

### **Battery Levels (Discharging)**
```bash
󰂃  # 0-10%   (empty)     - U+F0083
󰁻  # 10-20%              - U+F007B  
󰁼  # 20-30%              - U+F007C
󰁽  # 30-40%              - U+F007D
󰁾  # 40-50%              - U+F007E
󰁿  # 50-60%              - U+F007F
󰂀  # 60-70%              - U+F0080
󰂁  # 70-80%              - U+F0081
󰂂  # 80-90%              - U+F0082
󰁹  # 90-100% (full)      - U+F0079
```

### **Battery Charging**
```bash
󰂄  # Charging bolt       - U+F0084
  # Alternative charging - U+F0085
󰢝  # Charging full       - U+F089D
```

### **Battery Alert**
```bash
  # Battery alert       - U+F0086
󰂃  # Battery empty       - U+F0083
```

---

## 🎵 Audio/Volume Icons
```bash
  # Volume high         - U+F057E
  # Volume medium       - U+F057F
  # Volume low          - U+F0580
  # Volume muted        - U+F0581
󰝚  # Microphone          - U+F075A
󰍭  # Mic muted           - U+F036D
```

---

## 📡 Network Icons
```bash
  # WiFi                - U+F1EB
󰤮  # WiFi full           - U+F092E
󰤯  # WiFi medium         - U+F092F
󰤟  # WiFi low            - U+F091F
󰤠  # WiFi none           - U+F0920
󰈀  # Ethernet            - U+F0200
󰖪  # Network off         - U+F05AA
```

---

## 💡 Brightness Icons
```bash
󰃞  # Brightness high     - U+F00DE
󰃟  # Brightness medium   - U+F00DF
󰃠  # Brightness low      - U+F00E0
```

---

## 📱 System Icons
```bash
  # Power/Shutdown      - U+F011
  # Restart             - U+F01E4
  # Sleep/Suspend       - U+F186
  # Lock                - U+F023
󰌾  # Settings            - U+F033E
  # Notifications       - U+F0F3
󰂚  # Notification off    - U+F009A
```

---

## 📁 File/Folder Icons
```bash
  # Folder              - U+F07B
  # Folder open         - U+F07C
  # File                - U+F15B
󰈙  # Home                - U+F0219
```

---

## 🎨 How to Use Icons in Your Scripts

### **Method 1: Copy-Paste Directly**
```bash
ICON="󰂄"  # Just paste the icon
notify-send "Title" "$ICON Message"
```

### **Method 2: Use Unicode Escape**
```bash
# Using printf with unicode
ICON=$(printf '\uf0084')  # Charging icon
```

### **Method 3: Echo with -e flag**
```bash
ICON=$(echo -e '\uf0084')
```

### **Method 4: Define in Variables**
```bash
# At top of script
BATTERY_FULL="󰁹"
BATTERY_CHARGING="󰂄"
BATTERY_LOW="󰁻"
BATTERY_EMPTY="󰂃"

# Use later
notify-send "Battery" "$BATTERY_CHARGING Now charging"
```

---

## 🔧 Testing Icons

### **Test in Terminal**
```bash
# Display icon
echo "󰂄"

# Test with notify-send
notify-send "Test" "󰂄 Charging icon test"

# Check if font supports icon
fc-list | grep -i "nerd"
```

### **Find Icon by Hex Code**
If you have the hex code (e.g., `F0084`):
```bash
# In kitty terminal
# Press Ctrl+Shift+U, type: f0084, press Enter
```

---

## 📚 Common Icon Categories

### **Weather**
```bash
  # Sun
  # Cloud
  # Rain
  # Snow
  # Thunderstorm
```

### **Media**
```bash
  # Play
  # Pause
  # Stop
  # Next
  # Previous
```

### **Status**
```bash
  # Check (success)
  # X (error)
  # Info
  # Warning
```

---

## 🎯 Pro Tips

1. **Use JetBrains Mono Nerd Font** (you already have it!)
   - Includes all Nerd Font icons
   - Great for terminals and notifications

2. **Search Icons Quickly**
   ```bash
   # Open cheat sheet and Ctrl+F to search
   firefox https://www.nerdfonts.com/cheat-sheet
   ```

3. **Create Icon Library**
   Make a file with your commonly used icons:
   ```bash
   # ~/.config/scripts/icons.sh
   BATTERY_ICONS=("󰂃" "󰁻" "󰁼" "󰁽" "󰁾" "󰁿" "󰂀" "󰂁" "󰂂" "󰁹")
   VOLUME_ICONS=("" "" "" "")
   ```

4. **Test Before Using**
   Always test new icons in your notification system first!

---

## 🌐 Additional Resources

- **Nerd Fonts GitHub**: https://github.com/ryanoasis/nerd-fonts
- **Icon Search**: https://www.nerdfonts.com/cheat-sheet
- **Font Awesome**: https://fontawesome.com/icons (many icons included in Nerd Fonts)
- **Material Design Icons**: https://pictogrammers.com/library/mdi/

---

**Your Current Setup:**
- Font: `JetBrains Mono Nerd Font` ✅
- Icons working in: Waybar, Rofi, Swaync, Terminal ✅
- Just copy-paste icons from the cheat sheet! 🎉
