#!/usr/bin/env bash
# Unified Package / Bundle / Application ID updater for HomeoCare Pro
# Usage: bash scripts/set_package_id.sh [com.shibaji.homeocarepro] [project_root]
set -euo pipefail

PKG_ID="${1:-com.shibaji.homeocarepro}"
PROJECT_ROOT="${2:-$(cd "$(dirname "${BASH_SOURCE[0]}")/.." && pwd)}"
PKG_PATH="${PKG_ID//./\/}"

echo ">>> Applying unified package ID: $PKG_ID (root: $PROJECT_ROOT)"

python3 - "$PKG_ID" "$PKG_PATH" "$PROJECT_ROOT" << 'PY'
import re
import sys
from pathlib import Path

pkg_id = sys.argv[1]
pkg_path = sys.argv[2]
root = Path(sys.argv[3]).resolve()

def replace_in_file(path: Path, patterns):
    if not path.exists():
        return False
    text = path.read_text(encoding="utf-8")
    updated = text
    for pattern, repl in patterns:
        updated = re.sub(pattern, repl, updated)
    if updated != text:
        path.write_text(updated, encoding="utf-8")
        print(f"  [updated] {path}")
        return True
    print(f"  [ok]      {path}")
    return False

# 1. Android: build.gradle & build.gradle.kts
for gradle in [root / "android/app/build.gradle.kts", root / "android/app/build.gradle"]:
    replace_in_file(gradle, [
        (r'namespace\s*=\s*"[^"]+"', f'namespace = "{pkg_id}"'),
        (r"namespace\s+'[^']+'", f"namespace '{pkg_id}'"),
        (r'namespace\s+"[^"]+"', f'namespace "{pkg_id}"'),
        (r'applicationId\s*=\s*"[^"]+"', f'applicationId = "{pkg_id}"'),
        (r"applicationId\s+'[^']+'", f"applicationId '{pkg_id}'"),
        (r'applicationId\s+"[^"]+"', f'applicationId "{pkg_id}"'),
    ])

# 2. Android: AndroidManifest.xml (use relative .MainActivity so it always matches namespace)
for manifest in [
    root / "android/app/src/main/AndroidManifest.xml",
    root / "android/app/src/debug/AndroidManifest.xml",
    root / "android/app/src/profile/AndroidManifest.xml",
]:
    replace_in_file(manifest, [
        (r'package="[^"]+"', f'package="{pkg_id}"'),
        (r'android:name="[^"]*\.MainActivity"', 'android:name=".MainActivity"'),
    ])

# 3. Android: Move & update MainActivity.kt / MainActivity.java
for src_root_name, ext in [("kotlin", "kt"), ("java", "java")]:
    src_root = root / f"android/app/src/main/{src_root_name}"
    if not src_root.exists():
        continue
    matches = list(src_root.rglob(f"MainActivity.{ext}"))
    if not matches:
        continue
    target_dir = src_root / pkg_path
    target_dir.mkdir(parents=True, exist_ok=True)
    target_file = target_dir / f"MainActivity.{ext}"
    old_file = matches[0]
    content = old_file.read_text(encoding="utf-8")
    if ext == "kt":
        content = re.sub(r'^package\s+[A-Za-z0-9_.]+', f'package {pkg_id}', content, flags=re.MULTILINE)
    else:
        content = re.sub(r'^package\s+[A-Za-z0-9_.]+;', f'package {pkg_id};', content, flags=re.MULTILINE)
    target_file.write_text(content, encoding="utf-8")
    if old_file.resolve() != target_file.resolve():
        old_file.unlink()
        parent = old_file.parent
        while parent != src_root:
            try:
                parent.rmdir()
            except OSError:
                break
            parent = parent.parent
        print(f"  [moved]   {old_file} -> {target_file}")
    else:
        print(f"  [updated] {target_file}")

# 4. iOS: PRODUCT_BUNDLE_IDENTIFIER
replace_in_file(root / "ios/Runner.xcodeproj/project.pbxproj", [
    (r'PRODUCT_BUNDLE_IDENTIFIER = [^;]+RunnerTests;', f'PRODUCT_BUNDLE_IDENTIFIER = {pkg_id}.RunnerTests;'),
    (r'PRODUCT_BUNDLE_IDENTIFIER = (?![^;]*RunnerTests;)[^;]+;', f'PRODUCT_BUNDLE_IDENTIFIER = {pkg_id};'),
])

# 5. macOS: AppInfo.xcconfig & project.pbxproj
replace_in_file(root / "macos/Runner/Configs/AppInfo.xcconfig", [
    (r'PRODUCT_BUNDLE_IDENTIFIER\s*=\s*.*', f'PRODUCT_BUNDLE_IDENTIFIER = {pkg_id}'),
])
replace_in_file(root / "macos/Runner.xcodeproj/project.pbxproj", [
    (r'PRODUCT_BUNDLE_IDENTIFIER = [^;]+RunnerTests;', f'PRODUCT_BUNDLE_IDENTIFIER = {pkg_id}.RunnerTests;'),
    (r'PRODUCT_BUNDLE_IDENTIFIER = (?![^;]*RunnerTests;)[^;]+;', f'PRODUCT_BUNDLE_IDENTIFIER = {pkg_id};'),
])

# 6. Linux: APPLICATION_ID
replace_in_file(root / "linux/CMakeLists.txt", [
    (r'set\(APPLICATION_ID\s+"[^"]+"\)', f'set(APPLICATION_ID "{pkg_id}")'),
])

# 7. Windows: Runner.rc company metadata
replace_in_file(root / "windows/runner/Runner.rc", [
    (r'"CompanyName",\s*"[^"]*"', f'"CompanyName", "{pkg_id}"'),
])

print(f">>> Done! All existing platform folders updated to {pkg_id}")
PY
