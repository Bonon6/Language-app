# Fonts

This directory should contain the Poppins font family files.

## Installation

1. Download Poppins from Google Fonts:
   https://fonts.google.com/specimen/Poppins

2. Extract and copy these files here:
   - `Poppins-Regular.ttf`
   - `Poppins-Medium.ttf`
   - `Poppins-SemiBold.ttf`
   - `Poppins-Bold.ttf`

## Alternative

If you prefer a different font, update `pubspec.yaml`:

```yaml
fonts:
  - family: YourFont
    fonts:
      - asset: assets/fonts/YourFont-Regular.ttf
      - asset: assets/fonts/YourFont-Bold.ttf
        weight: 700
```

Then update `lib/core/theme/app_theme.dart` to use your font:

```dart
fontFamily: 'YourFont',
```
