## Worst Volume Control

## How It Works
This app taps into macOS's `IOKit` to read the hidden raw hardware data from the MacBook's Hall effect lid angle sensor. It continuously monitors the hinge position and maps the angle (from 0° closed to 126° fully open) directly to the system volume (0% to 100%).

- **Lid Closed (0°):** Muted
- **Lid Halfway (63°):** 50% Volume
- **Lid Fully Open (126°):** 100% Volume

## Requirements
- Apple Silicon MacBook (Tested on MacBook Air M2).
- The App Sandbox must be disabled to read raw HID sensors.
- macOS Accessibility/Automation permissions are required to let AppleScript actually change the system volume.

## Disclaimer
I am not responsible for any broken MacBook hinges resulting from aggressively trying to turn down loud music. Use at your own risk.
