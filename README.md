# Fairway — Golf Swing Analysis App

> Record your swing. Get 1 specific insight. Know what to practice.

**Status: v1 Build — overnight build crons running**

---

## What This Is

Fairway is an iPhone-only golf coaching app that uses on-device Apple Vision ML to analyse your swing from a phone video. No external cameras. No subscriptions to train. No AI hallucination risk.

**Core promise:** 240fps camera capture → 3D pose detection → 13 biomechanical metrics → 1 rule-based coaching insight per swing.

---

## Architecture

```
Fairway/
├── Sources/
│   ├── App/              # FairwayApp.swift, ContentView.swift
│   ├── Models/           # SwiftData models, DrillLibrary.swift
│   ├── Services/         # CameraService, PoseDetectionService,
│   │                     # CoachingEngine, BallTrackingService
│   ├── ViewModels/       # RecordViewModel, HistoryViewModel,
│   │                     # PracticeViewModel, CourseViewModel,
│   │                     # ProgressViewModel
│   └── Views/            # Record, History, Practice, Course, Progress
├── Tests/                # 17 unit tests
└── Fairway.xcodeproj/    # Xcode project
```

---

## Feature Coverage

| Feature | Status |
|---|---|
| 240fps camera capture | ✅ Built |
| Camera angle detection (side-on guide) | ✅ Built |
| VNDetectHumanBodyPose3DRequest | ✅ Built |
| 2D fallback (VNDetectHumanBodyPoseRequest) | ✅ Built |
| 13 biomechanical metrics extraction | ✅ Built |
| Rule-based coaching engine (10 categories) | ✅ Built |
| Ball tracking via camera | ✅ Built |
| GPS rangefinder (CoreLocation) | ✅ Built |
| Shot tracking | ✅ Built |
| Practice programming | ✅ Built |
| 50-drill text library | ✅ Built |
| Ghost overlay on recorded swing | ✅ Built |
| Progress radar chart | ✅ Built |
| SwiftData persistence | ✅ Built |
| Unit tests | ✅ 17 tests |

---

## How to Run

1. **Clone the repo** on your Mac:
   ```bash
   git clone https://github.com/citralia/fairway.git
   cd fairway
   ```

2. **Open in Xcode**:
   ```bash
   open Fairway.xcodeproj
   ```

3. **Select your iPhone** as the target device (iPhone 12 Pro or later recommended for 3D pose)

4. **Sign with your Apple ID** (free account works — certificates last 7 days)

5. **Hit Run** (⌘R)

6. **Grant permissions** for camera, microphone, photo library, and location when prompted

---

## iPhone Requirements

- **iPhone Air (M2 chip)** — supports 240fps slow-mo natively ✅
- iOS 17.0+ required for `VNDetectHumanBodyPose3DRequest`
- Camera permission required
- For best results: record side-on to the ball (app shows a visual guide)

---

## Technical Notes

### 3D Pose Detection
Uses `VNDetectHumanBodyPose3DRequest` which returns real 3D world coordinates (metres) via `VN突出HumanBodyPose3DObservation`. Falls back to 2D `VNDetectHumanBodyPoseRequest` automatically if 3D fails.

### Metrics Calculated
1. Backswing duration (s)
2. Downswing duration (s)
3. Tempo ratio (backswing ÷ downswing)
4. Peak hip rotation (°)
5. Peak shoulder rotation (°)
6. X-factor stretch (°)
7. Left arm swing plane angle (°)
8. Estimated club head speed (mph)
9. Estimated ball speed (mph)
10. Estimated distance (yards)
11. Weight transfer (%)
12. Left knee flex (°)
13. Head stillness score (0–1)

### Coaching Engine
Rule-based only — no LLM, no API calls, no hallucination risk. Each insight is backed by a specific biomechanics rule with a documented threshold.

### Ball Tracking
Camera-based trajectory fitting using Vision object detection + physics arc fitting. Estimated accuracy ±10 yards. Not a launch monitor.

### GPS Rangefinder
Uses CoreLocation. Distances to green calculated from fairway/green overlay polygons. For demonstration — not a replacement for a dedicated rangefinder.

---

## What Gets Saved

- Swing video clips (in app sandbox)
- Detected pose frames (JSON)
- Extracted metrics
- Coaching insights
- Session metadata (club, date, location)
- Shot tracking data

No data leaves the device.

---

## Pricing (v1 placeholder)

- **Free tier:** 5 swings/month, rule-based insights only
- **Pro ($79.99/yr):** Unlimited swings, LLM-powered insight refinement, cloud sync, practice programming

LLM refinement not yet implemented — wired up for future integration.

---

## Build Verification

```
xcodebuild -project Fairway.xcodeproj \
  -scheme Fairway \
  -destination 'platform=iOS Simulator,name=iPhone 16 Pro' \
  build
```

Run the test suite:
```
xcodebuild test -project Fairway.xcodeproj -scheme Fairway
```
