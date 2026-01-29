# Realtime Remote Config POC

A Flutter proof of concept demonstrating Firebase Realtime Remote Config for dynamic theme customization.

## Features

- Real-time theme updates without app restart
- Configurable app bar (title, background color or image)
- Configurable main text
- Configurable FAB icon and colors
- Full theme color customization

## Setup

1. Configure Firebase: `flutterfire configure`
2. Get dependencies: `flutter pub get`
3. Run the app: `flutter run`

## Remote Config Parameter

Create a parameter called `theme_config` in Firebase Console with this JSON:

```json
{
  "app_bar_title": "My App",
  "main_text": "Hello World!",
  "fab_icon_name": "add",
  "app_bar_background_type": "color",
  "app_bar_background_color": "#6200EE",
  "app_bar_background_image": "https://example.com/image.jpg",
  "primary_color": "#6200EE",
  "secondary_color": "#03DAC6",
  "background_color": "#FFFFFF",
  "text_color": "#000000",
  "app_bar_text_color": "#FFFFFF",
  "fab_color": "#03DAC6",
  "fab_icon_color": "#000000"
}
```

### Parameters

| Parameter | Description |
|-----------|-------------|
| `app_bar_title` | Title displayed in the app bar |
| `main_text` | Text displayed in the center of the screen |
| `fab_icon_name` | Floating action button icon name |
| `app_bar_background_type` | `color` or `image` |
| `app_bar_background_color` | Hex color for app bar (used when type is `color`) |
| `app_bar_background_image` | URL for app bar image (used when type is `image`) |
| `primary_color` | Primary theme color |
| `secondary_color` | Secondary/accent color |
| `background_color` | Screen background color |
| `text_color` | Main text color |
| `app_bar_text_color` | App bar title color |
| `fab_color` | FAB background color |
| `fab_icon_color` | FAB icon color |

### Available FAB Icons

`add`, `star`, `favorite`, `home`, `settings`, `person`, `notifications`, `cloud`, `rocket`, `fire`, `diamond`, `bolt`, `celebration`, `emoji`, `thumb_up`, `check`, `edit`, `delete`, `share`, `send`, `refresh`

## Platforms

- Android
- Web
