# XConvertX

Convert images and videos from the Finder right-click menu.

Right click one or more files, choose **Convert to**, pick a format. The converted file appears next to the original.

| | Formats |
|---|---|
| Images | PNG, JPEG, HEIC, WebP, AVIF, TIFF, GIF, BMP |
| Videos | MP4, MOV, MKV, WebM, AVI, GIF |

## Requirements

- macOS 15 or later
- Xcode 16 or later
- An ffmpeg binary (see step 1)

## Install

1. Put a static `ffmpeg` binary at `Vendor/ffmpeg`. It is bundled into the app when you build. If you skip this, the app uses a Homebrew ffmpeg (`brew install ffmpeg`) when one is installed.
2. Open `XConvertX.xcodeproj` and select your own team under **Signing & Capabilities** for both the `XConvertX` and `FinderSync` targets.
3. Build the app in Release:

   ```sh
   xcodebuild -project XConvertX.xcodeproj -scheme XConvertX -configuration Release -derivedDataPath build build
   ```

4. Copy `build/Build/Products/Release/XConvertX.app` to `/Applications` and delete the `build` folder.
5. Open XConvertX once. It opens System Settings so you can turn on its Finder extension, then quits.

## Use

- Select images or videos in Finder, right click, choose **Convert to** and a format.
- If the selection has both images and videos, you get **Convert Images to** and **Convert Videos to**. Each one converts only its own kind.
- Conversions that take a moment show a small progress window in the top-right corner with the file name, a percentage and a cancel button.
- The app has no Dock icon and no window of its own. It starts when you pick a format and quits when it is done.

## Troubleshooting

- **No "Convert to" in the menu:** turn the extension on in System Settings > General > Login Items & Extensions > Finder.
- **"Convert to" appears twice:** two copies of the app are registered, usually one in `/Applications` and one in a build folder. Delete the build copy.
- **Videos or WebP fail:** ffmpeg is missing. See step 1.
