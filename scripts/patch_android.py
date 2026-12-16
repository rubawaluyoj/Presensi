from pathlib import Path

root = Path(__file__).resolve().parents[1]
manifest = root / "android/app/src/main/AndroidManifest.xml"
gradle = root / "android/app/build.gradle.kts"

if not manifest.exists() or not gradle.exists():
    raise SystemExit("Android scaffold is incomplete. Run scripts/bootstrap_android.sh first.")

text = manifest.read_text(encoding="utf-8")
text = text.replace('android:label="tendikmodern"', 'android:label="Tendik UAD Modern"')
text = text.replace('android:label="${applicationName}"', 'android:label="Tendik UAD Modern"')
permissions = [
    '    <uses-permission android:name="android.permission.INTERNET" />',
    '    <uses-permission android:name="android.permission.ACCESS_FINE_LOCATION" />',
    '    <uses-permission android:name="android.permission.ACCESS_COARSE_LOCATION" />',
]
for permission in permissions:
    name = permission.split('"')[1]
    if name not in text:
        text = text.replace('<application', permission + '\n\n    <application', 1)
manifest.write_text(text, encoding="utf-8")

gradle_text = gradle.read_text(encoding="utf-8")
gradle_text = gradle_text.replace('minSdk = flutter.minSdkVersion', 'minSdk = 24')
gradle.write_text(gradle_text, encoding="utf-8")
print("Manifest permissions, app label, and minSdk configured.")
