# macOS-style Animated Dock in Flutter

![Flutter](https://img.shields.io/badge/Flutter-02569B?logo=flutter&logoColor=white)
![Dart](https://img.shields.io/badge/Dart-0175C2?logo=dart&logoColor=white)
![Live demo](https://img.shields.io/badge/demo-live-brightgreen)

A reusable, generic `Dock<T>` widget that recreates the macOS dock interaction. Items magnify on hover, and you can drag them to reorder with smooth animations.

**▶ Live demo:** https://engr-furqan-dev.github.io/movable_dock/

## Features

- **Hover magnification**: the hovered item scales up and its neighbours respond
- **Drag-and-drop reordering** with animated repositioning
- **Generic API**: `Dock<T>` takes any item type plus a `builder`, so it works with icons, images or custom widgets
- No third-party packages, only the Flutter SDK

## Usage

```dart
Dock<IconData>(
  items: const [Icons.person, Icons.message, Icons.call, Icons.camera, Icons.photo],
  builder: (icon) => Container(
    constraints: const BoxConstraints(minWidth: 48),
    height: 48,
    margin: const EdgeInsets.all(8),
    decoration: BoxDecoration(
      borderRadius: BorderRadius.circular(8),
      color: Colors.primaries[icon.hashCode % Colors.primaries.length],
    ),
    child: Center(child: Icon(icon, color: Colors.white)),
  ),
)
```

## Run locally

```bash
git clone https://github.com/engr-furqan-dev/movable-dock-assignment.git
cd movable-dock-assignment
flutter pub get
flutter run -d chrome
```

The deployed web build is in [movable_dock](https://github.com/engr-furqan-dev/movable_dock).
