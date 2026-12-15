"""Adjust Flutter-created Android files for the Jashu video player."""
from pathlib import Path

root = Path(__file__).resolve().parents[1]
files = [
    root / 'android/app/build.gradle.kts',
    root / 'android/app/build.gradle',
]
for path in files:
    if not path.exists():
        continue
    text = path.read_text(encoding='utf-8')
    text = text.replace('minSdk = flutter.minSdkVersion', 'minSdk = 24')
    text = text.replace('minSdkVersion flutter.minSdkVersion', 'minSdkVersion 24')
    path.write_text(text, encoding='utf-8')
    print('Configured Android minimum SDK in', path.relative_to(root))

manifest = root / 'android/app/src/main/AndroidManifest.xml'
if not manifest.exists():
    raise SystemExit('AndroidManifest.xml not generated; flutter create failed')
text = manifest.read_text(encoding='utf-8')
if 'android.permission.INTERNET' not in text:
    text = text.replace('<application',
        '<uses-permission android:name="android.permission.INTERNET" />\n    <application', 1)
text = text.replace('android:label="jashus_little_world"',
    'android:label="Jashu Little World"')
manifest.write_text(text, encoding='utf-8')
print('Android manifest checked; Internet permission present')
