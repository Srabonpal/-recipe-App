# Recipe App

A Flutter recipe application using the Spoonacular API.

## Features

- Browse popular recipes
- Search recipes
- Filter recipes by category
- View recipe details
- View ingredients and cooking instructions
- Open YouTube search inside the app using WebView

## Setup

1. Install Flutter and Android Studio.
2. Extract this project.
3. Open the project folder in VS Code or Android Studio.
4. Open `lib/services/api_service.dart`.
5. Replace `YOUR_SPOONACULAR_API_KEY` with your Spoonacular API key.
6. Run the following commands:

```bash
flutter pub get
flutter run
```

## Android Internet Permission

Open `android/app/src/main/AndroidManifest.xml` and make sure this permission exists directly inside the `manifest` element:

```xml
<uses-permission android:name="android.permission.INTERNET" />
```

## GitHub Submission

Create a new repository on GitHub, then run these commands from the project folder:

```bash
git init
git add .
git commit -m "Initial recipe app"
git branch -M main
git remote add origin https://github.com/YOUR_USERNAME/recipe-app.git
git push -u origin main
```

Replace `YOUR_USERNAME` with your GitHub username.
