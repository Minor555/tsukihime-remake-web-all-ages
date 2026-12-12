"""Build the offline iOS app from the repository root."""
import argparse
import hashlib
import json
from pathlib import Path
import re
import shutil
import subprocess
import sys
import zipfile

IOS = Path(__file__).resolve().parent
BUILD = IOS / "build"
WEB = BUILD / "web"
MEDIA = re.compile(r"(?:^|/)((?:remake-assets|remake-config|remake-voice|bilingual|static/jp|res/flowchart-spritesheets)/.+)$")
VENDOR = "https://codeload.github.com/swisspol/GCDWebServer/tar.gz/refs/tags/3.5.4"
DIGEST = "5da4668b3b274ceff5d47f4c9ae22c3d7078932071a52ed8f607513642c969a7"


def run(*args, cwd=IOS):
    subprocess.run(args, cwd=cwd, check=True)


def merge_media(archive, web):
    with zipfile.ZipFile(archive) as source:
        for entry in source.infolist():
            match = MEDIA.search(entry.filename.replace(chr(92), "/"))
            if entry.is_dir() or not match:
                continue
            parts = match[1].split("/")
            if any(p in ("", ".", "..") or ":" in p or p.endswith((" ", ".")) for p in parts):
                raise ValueError(entry.filename)
            target = web.joinpath(*parts)
            target.parent.mkdir(parents=True, exist_ok=True)
            with source.open(entry) as data, target.open("wb") as output:
                shutil.copyfileobj(data, output)
    for sample in ("remake-assets/bg/ima_02.webp", "static/jp/bgm/track09.webm"):
        if not (web / sample).is_file():
            raise ValueError(f"Portable ZIP missing {sample}")


def prepare(portable):
    if WEB.exists():
        shutil.rmtree(WEB)
    shutil.copytree(IOS.parent / "dist", WEB)
    if portable:
        merge_media(portable, WEB)

    archive = BUILD / "vendor.tar.gz"
    if not archive.exists():
        run("curl", "-fLsS", "--retry", "3", VENDOR, "-o", archive)
    if hashlib.sha256(archive.read_bytes()).hexdigest() != DIGEST:
        raise ValueError("GCDWebServer checksum mismatch. Remove ios/build/vendor.tar.gz and retry.")
    vendor = BUILD / "vendor"
    vendor.mkdir(exist_ok=True)
    run("tar", "-xzf", archive, "--strip-components=1", "-C", vendor,
        "GCDWebServer-3.5.4/GCDWebServer", "GCDWebServer-3.5.4/LICENSE")
    shutil.copyfile(vendor / "LICENSE", BUILD / "GCDWebServer-License.txt")


def build(portable):
    icons = BUILD / "Assets.xcassets/AppIcon.appiconset"
    icons.mkdir(parents=True, exist_ok=True)
    info = {"info": {"author": "xcode", "version": 1}}
    (icons.parent / "Contents.json").write_text(json.dumps(info))
    run("sips", "-z", "1024", "1024", "../public/icons/icon_512.png", "--out", icons / "icon.png")
    info["images"] = [dict(filename="icon.png", idiom="universal", platform="ios", size="1024x1024")]
    (icons / "Contents.json").write_text(json.dumps(info))
    run("xcodegen", "generate")
    payload = BUILD / "Payload"
    if payload.exists():
        shutil.rmtree(payload)
    payload.mkdir()
    run("xcodebuild", "-project", "Tsuki.xcodeproj", "-scheme", "Tsuki",
        "-configuration", "Release", "-destination", "generic/platform=iOS",
        "-derivedDataPath", BUILD / "DerivedData", "CODE_SIGNING_ALLOWED=NO", "build")
    app = payload / "Tsuki.app"
    shutil.copytree(BUILD / "DerivedData/Build/Products/Release-iphoneos/Tsuki.app", app)
    for file in ("Tsuki", "Info.plist", "web/index.html", "web/static"):
        if not (app / file).exists():
            raise ValueError(f"Missing {file}")
    output = BUILD / ("Tsuki-offline-unsigned.ipa" if portable else "Tsuki-unsigned.ipa")
    run("ditto", "-c", "-k", "--keepParent", payload, output)
    with zipfile.ZipFile(output) as ipa:
        ipa.getinfo("Payload/Tsuki.app/Tsuki")
        if ipa.testzip():
            raise ValueError("IPA failed CRC check")
    print(output)


if __name__ == "__main__":
    parser = argparse.ArgumentParser()
    parser.add_argument("--portable", type=Path)
    parser.add_argument("--prepare-only", action="store_true", help="Stage existing dist and dependencies only")
    args = parser.parse_args()
    if not args.prepare_only:
        if sys.platform != "darwin":
            parser.error("IPA compilation requires macOS and Xcode")
        run("npm", "run", "build", cwd=IOS.parent)
    prepare(args.portable)
    if not args.prepare_only:
        build(args.portable)
