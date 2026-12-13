#!/usr/bin/env bash
set -euo pipefail

# Generate the platform shells when this source is used in a clean repository.
if [[ ! -d android || ! -f web/manifest.json ]]; then
  flutter create --platforms=android,web --org com.lunestudio --project-name lune_studio .
fi

# Let Android request access to the address book and schedule reminders.
python3 - <<'PY'
from pathlib import Path
p = Path("android/app/src/main/AndroidManifest.xml")
if p.exists():
    s = p.read_text(encoding="utf-8")
    permissions = [
        "android.permission.POST_NOTIFICATIONS",
        "android.permission.SCHEDULE_EXACT_ALARM",
        "android.permission.READ_CONTACTS",
        "android.permission.INTERNET",
    ]
    lines = "\n".join(f'    <uses-permission android:name="{name}" />' for name in permissions if name not in s)
    if lines and "<application" in s:
        s = s.replace("<application", lines + "\n\n    <application", 1)
        p.write_text(s, encoding="utf-8")
PY

flutter pub get

# Scheduled notifications on Android need Java API desugaring.
if [[ -f android/app/build.gradle.kts ]]; then
  python3 - <<'PY'
from pathlib import Path
p = Path("android/app/build.gradle.kts")
s = p.read_text(encoding="utf-8")
if "isCoreLibraryDesugaringEnabled" not in s:
    s = s.replace("compileOptions {", "compileOptions {\n        isCoreLibraryDesugaringEnabled = true", 1)
if "coreLibraryDesugaring(" not in s:
    s += '\ndependencies {\n    coreLibraryDesugaring("com.android.tools:desugar_jdk_libs:2.1.4")\n}\n'
p.write_text(s, encoding="utf-8")
PY
elif [[ -f android/app/build.gradle ]]; then
  python3 - <<'PY'
from pathlib import Path
p = Path("android/app/build.gradle")
s = p.read_text(encoding="utf-8")
if "coreLibraryDesugaringEnabled true" not in s:
    s = s.replace("compileOptions {", "compileOptions {\n        coreLibraryDesugaringEnabled true", 1)
if "coreLibraryDesugaring(" not in s:
    s += '\ndependencies {\n    coreLibraryDesugaring "com.android.tools:desugar_jdk_libs:2.1.4"\n}\n'
p.write_text(s, encoding="utf-8")
PY
fi

flutter build apk --release
flutter build web --release
