# Security Policy

## Supported versions

Only the [latest release](https://github.com/donbytyqi/xconvertx/releases/latest) receives security fixes.

## Reporting a vulnerability

Please do not open a public issue for security problems.

Report privately through GitHub: open the [Security tab](https://github.com/donbytyqi/xconvertx/security) and choose **Report a vulnerability**.

Include the macOS version, the XConvertX version, and steps to reproduce. You can expect a first reply within 7 days.

## Scope

XConvertX runs entirely on your Mac and makes no network connections. Reports are most useful when they concern:

- Files being read, written or overwritten outside the folder of the file being converted.
- The `xconvertx://` URL scheme being used to trigger unintended behaviour.
- A crafted image or video causing code execution or a crash.

Vulnerabilities in the bundled FFmpeg itself should be reported to the [FFmpeg project](https://ffmpeg.org/security.html). If one affects XConvertX, report it here too so the bundled build can be updated.
