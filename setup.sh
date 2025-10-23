#!/bin/bash

echo "🚀 Alpha School Language - Setup Script"
echo "========================================"
echo ""

# Check if Flutter is installed
if ! command -v flutter &> /dev/null
then
    echo "❌ Flutter is not installed. Please install Flutter first:"
    echo "   https://docs.flutter.dev/get-started/install"
    exit 1
fi

echo "✓ Flutter found: $(flutter --version | head -n 1)"
echo ""

# Check if Firebase CLI is installed
if ! command -v firebase &> /dev/null
then
    echo "⚠️  Firebase CLI not found. Installing..."
    npm install -g firebase-tools
fi

echo "✓ Firebase CLI found"
echo ""

# Install Flutter dependencies
echo "📦 Installing Flutter dependencies..."
flutter pub get
echo "✓ Flutter dependencies installed"
echo ""

# Install Functions dependencies
echo "📦 Installing Cloud Functions dependencies..."
cd functions
npm install
cd ..
echo "✓ Functions dependencies installed"
echo ""

# Create .env file if it doesn't exist
if [ ! -f .env ]; then
    echo "📝 Creating .env file..."
    cp .env.example .env
    echo "✓ .env file created - PLEASE EDIT IT WITH YOUR API KEYS"
    echo ""
fi

# Run FlutterFire configure
echo "🔥 Setting up Firebase configuration..."
echo "   This will prompt you to select/create a Firebase project"
echo ""
read -p "Do you want to configure Firebase now? (y/n) " -n 1 -r
echo
if [[ $REPLY =~ ^[Yy]$ ]]
then
    # Check if flutterfire CLI is installed
    if ! command -v flutterfire &> /dev/null
    then
        echo "Installing FlutterFire CLI..."
        dart pub global activate flutterfire_cli
    fi

    flutterfire configure
    echo "✓ Firebase configured"
else
    echo "⚠️  Skipped Firebase configuration. Run 'flutterfire configure' manually later."
fi
echo ""

# Generate code
echo "🔨 Generating code (Freezed, JSON serialization)..."
flutter pub run build_runner build --delete-conflicting-outputs
echo "✓ Code generated"
echo ""

echo "✅ Setup Complete!"
echo ""
echo "Next steps:"
echo "1. Edit .env with your API keys (OPENAI_API_KEY, etc.)"
echo "2. Enable Firebase services (Auth, Firestore, Storage, Functions)"
echo "3. Deploy Firebase rules: firebase deploy --only firestore:rules,storage"
echo "4. Deploy Cloud Functions: firebase deploy --only functions"
echo "5. Run the app: flutter run"
echo ""
echo "For detailed instructions, see QUICKSTART.md and README.md"
echo ""
