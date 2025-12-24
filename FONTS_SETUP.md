# Fonts Setup Guide

## Required Fonts

MarketMate uses the **Poppins** font family from Google Fonts.

## Download Instructions

### Option 1: Download from Google Fonts (Recommended)

1. Go to: https://fonts.google.com/specimen/Poppins
2. Click "Download family"
3. Extract the ZIP file
4. Copy these files to `assets/fonts/`:
   - `Poppins-Regular.ttf`
   - `Poppins-Medium.ttf`
   - `Poppins-SemiBold.ttf`
   - `Poppins-Bold.ttf`

### Option 2: Download Direct Links

Download these files individually and place in `assets/fonts/`:

- [Poppins-Regular.ttf](https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Regular.ttf)
- [Poppins-Medium.ttf](https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Medium.ttf)
- [Poppins-SemiBold.ttf](https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-SemiBold.ttf)
- [Poppins-Bold.ttf](https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Bold.ttf)

### Using Terminal (Quick Method)

```bash
# From project root directory
cd assets/fonts

# Download all required fonts
curl -L -o Poppins-Regular.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Regular.ttf"
curl -L -o Poppins-Medium.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Medium.ttf"
curl -L -o Poppins-SemiBold.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-SemiBold.ttf"
curl -L -o Poppins-Bold.ttf "https://github.com/google/fonts/raw/main/ofl/poppins/Poppins-Bold.ttf"

cd ../..
```

## Verify Installation

After placing the fonts, your directory structure should look like:

```
assets/
  fonts/
    Poppins-Regular.ttf
    Poppins-Medium.ttf
    Poppins-SemiBold.ttf
    Poppins-Bold.ttf
```

## Note

The fonts are already configured in `pubspec.yaml`. After placing the font files, run:

```bash
flutter pub get
```

Then restart your app to see the fonts applied.
