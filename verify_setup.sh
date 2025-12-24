#!/bin/bash

# MarketMate Setup Verification Script
# This script checks if all required setup steps are completed

echo "🔍 MarketMate Setup Verification"
echo "=================================="
echo ""

# Check Flutter
echo "✓ Checking Flutter installation..."
if command -v flutter &> /dev/null; then
    flutter --version | head -n 1
else
    echo "❌ Flutter not found. Please install Flutter SDK."
    exit 1
fi

echo ""

# Check if google-services.json exists
echo "✓ Checking google-services.json..."
if [ -f "android/app/google-services.json" ]; then
    echo "✅ google-services.json found"
else
    echo "❌ google-services.json NOT found"
    echo "   Download from Firebase Console and place in android/app/"
fi

echo ""

# Check if dependencies are installed
echo "✓ Checking dependencies..."
if [ -f "pubspec.lock" ]; then
    echo "✅ Dependencies installed"
else
    echo "⚠️  Dependencies not installed. Run: flutter pub get"
fi

echo ""

# Check AndroidManifest.xml for Google Maps API key
echo "✓ Checking Google Maps API key..."
if grep -q "YOUR_GOOGLE_MAPS_API_KEY" android/app/src/main/AndroidManifest.xml; then
    echo "❌ Google Maps API key not configured"
    echo "   Replace YOUR_GOOGLE_MAPS_API_KEY in AndroidManifest.xml"
else
    echo "✅ Google Maps API key configured"
fi

echo ""

# Check env_config.dart
echo "✓ Checking Firebase configuration..."
if grep -q "YOUR_PROJECT_ID" lib/src/core/config/env_config.dart; then
    echo "❌ Firebase configuration not updated"
    echo "   Update env_config.dart with your Firebase credentials"
else
    echo "✅ Firebase configuration updated"
fi

echo ""

# Check fonts directory
echo "✓ Checking fonts..."
if [ -d "assets/fonts" ]; then
    font_count=$(ls -1 assets/fonts/*.ttf 2>/dev/null | wc -l)
    if [ $font_count -gt 0 ]; then
        echo "✅ Fonts found ($font_count files)"
    else
        echo "⚠️  No font files found"
        echo "   Download Poppins fonts and place in assets/fonts/"
    fi
else
    echo "❌ Fonts directory not found"
fi

echo ""
echo "=================================="
echo "Setup Status Summary"
echo "=================================="
echo ""
echo "Next steps:"
echo "1. Complete any missing steps marked with ❌"
echo "2. Run: flutter pub get"
echo "3. Run: flutter run"
echo ""
