# XConvertX

Convert images and videos from the Finder right-click menu. Free and open source.

Right click one or more files, choose **Convert to**, pick a format. The converted file appears next to the original.

![The Convert to menu in Finder](screenshot.png)

| | Formats |
|---|---|
| Images | PNG, JPEG, HEIC, WebP, AVIF, TIFF, GIF, BMP |
| Videos | MP4, MOV, MKV, WebM, AVI, GIF |

## Install

You need a Mac with Apple Silicon (M1 or newer) running macOS 15 or later.

1. Open the [latest release](https://github.com/donbytyqi/xconvertx/releases/latest) and click **XConvertX.zip** to download it.
2. Open your **Downloads** folder and double click **XConvertX.zip**. An app called **XConvertX** appears next to it.
3. Open a second Finder window and click **Applications** in the sidebar. Drag **XConvertX** from Downloads into Applications.
4. In Applications, double click **XConvertX**. If your Mac asks whether you want to open an app downloaded from the internet, click **Open**.
5. System Settings opens. Turn on the switch for **XConvertX** under Finder extensions. You only do this once.

Nothing else appears to happen, and that is normal. XConvertX has no window and no Dock icon. It lives in the right-click menu.

## Use

1. In Finder, select one or more images or videos.
2. Right click, move to **Convert to**, and click the format you want.
3. The new file appears in the same folder, next to the original. Your original is never changed.

Good to know:

- If you select images and videos together, you get **Convert Images to** and **Convert Videos to**. Each one converts only its own kind.
- Long conversions show a small progress window in the top-right corner of the screen with the file name, a percentage and a cancel button.

## Troubleshooting

- **No "Convert to" in the menu:** open System Settings > General > Login Items & Extensions > Finder and turn XConvertX on.
- **"Convert to" appears twice:** there are two copies of XConvertX on your Mac. Keep the one in Applications and delete the other.

## Build from source

For developers. Requires Xcode 16 or later.

1. Put a static `ffmpeg` binary at `Vendor/ffmpeg`. It is bundled into the app when you build. Without it, the app uses a Homebrew ffmpeg (`brew install ffmpeg`) when one is installed.
2. Open `XConvertX.xcodeproj` and select your own team under **Signing & Capabilities** for both the `XConvertX` and `FinderSync` targets.
3. Build in Release and copy the app to `/Applications`:

   ```sh
   xcodebuild -project XConvertX.xcodeproj -scheme XConvertX -configuration Release -derivedDataPath build build
   cp -R build/Build/Products/Release/XConvertX.app /Applications/
   rm -rf build
   ```

4. Open XConvertX once and turn on its Finder extension.

## License

XConvertX is free and open source under the [MIT License](LICENSE).

The app bundles an unmodified [FFmpeg](https://ffmpeg.org) binary for video conversion, built by [Martin Riedl](https://ffmpeg.martin-riedl.de). FFmpeg is a separate program licensed under the [GPLv3](https://www.gnu.org/licenses/gpl-3.0.html); its source code is available from ffmpeg.org.
