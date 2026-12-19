# HeadTracker — AirPods head tracking → UDP

Tiny Mac app that reads AirPods head rotation (Core Motion `CMHeadphoneMotionManager`)
and sends it as a quaternion `x,y,z,w` (plain text) over UDP to `127.0.0.1:9000`.
Unity (FloodVR) listens on that port and rotates the camera.

## Hackathon quick start
1. `git clone` this repo, open `HeadTracker.xcodeproj` in Xcode 27+.
2. Pair AirPods Pro / AirPods 3 / 4 / Max **to the demo Mac** (not a phone). Put them in.
3. Pick **My Mac** as the run destination, press Run (⌘R).
4. First run: macOS asks for Motion & Fitness access → Allow.
5. Turn your head. The window's yaw/pitch/roll and the Xcode console should change.

## Requirements
- macOS 14+ (headphone motion on Mac started in macOS 14). Tested on macOS 27.
- Headphones with Spatial Audio head tracking (AirPods Pro, 3, 4, Max; some Beats).

## Settings that must stay (already set in the project)
- `INFOPLIST_KEY_NSMotionUsageDescription` — without it the app **crashes** on start.
- `ENABLE_APP_SANDBOX = NO` — this is a local dev tool, sandbox only adds permission trouble.

## Files
- `HeadTracker/HeadTracker.swift` — motion reading + UDP sending (the important file).
- `HeadTracker/ContentView.swift` — small window showing status and angles.
- `HeadTracker/MyApp.swift` — app entry point.

## Troubleshooting
| Symptom | Fix |
|---|---|
| "Headphone motion not available" | Wrong headphone model, or AirPods connected to a phone instead of this Mac. |
| Status stuck on "Waiting for AirPods…" | Take AirPods out and put them back in; check Bluetooth shows them connected to the Mac. |
| Authorization status prints 2 (denied) | System Settings → Privacy & Security → Motion & Fitness → enable HeadTracker. |
| Crash on launch mentioning NSMotionUsageDescription | The Info.plist key got lost — re-add it in Target → Info. |
| Yaw slowly drifts | Normal for AirPods. Unity side has a Recenter button. |

## Packet format
One UDP datagram per motion update (~25–50 per second):
```
0.0123,-0.0456,0.0789,0.9951
```
x, y, z, w of Apple's attitude quaternion. Apple's axes differ from Unity's, so
the Unity script may need to flip signs.
