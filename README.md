# Weather App setup
1. flutter create --org com.example weather_app   (in a temp folder)
2. Copy this project's lib/ and pubspec.yaml over the generated ones.
3. flutter pub upgrade --major-versions   (pulls the newest package versions)
4. Android: add to android/app/src/main/AndroidManifest.xml, inside <manifest>:
   <uses-permission android:name="android.permission.INTERNET"/>
   <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION"/>
   <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION"/>
   iOS: add NSLocationWhenInUseUsageDescription to ios/Runner/Info.plist.
5. flutter run

6. Android 11+: so the GitHub link can open, add inside <manifest> in AndroidManifest.xml:
   <queries><intent><action android:name="android.intent.action.VIEW"/><data android:scheme="https"/></intent></queries>
