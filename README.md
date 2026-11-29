# Porthole Defaults

A small Mac app that makes [Porthole](https://apps.apple.com/app/id6839563579) the default app for links and text files, and
restores the app you used before.

Apps from the App Store run in the App Sandbox, which doesn't let them change default apps. That's why this is a
separate app.

## What it does

- **Links:** `sftp://`, `ssh://`, `ftp://` and `ftps://`
- **Text files:** plain text, JSON, YAML, XML, shell scripts and logs
- You choose each link and file type individually. When macOS asks, confirm the change.
- It remembers the previous app, so you can go back with one click.

It doesn't use the network and can't see your servers, passwords or keys. Your choices stay when you delete it, but
you need it to restore the previous apps.

## Requirements

- macOS 15 or later
- Porthole from the App Store

## Installation

1. Download the disk image from [Releases](../../releases/latest) and open it.
2. Drag **Porthole Defaults** to **Applications** and open it from there.

Releases are signed with Developer ID and notarized by Apple. If macOS says the app is damaged or can't be verified,
don't open it. Download it again from this page.

## Building

You need Xcode and [XcodeGen](https://github.com/yonaskolb/XcodeGen).

```sh
make build   # build without signing
make test    # run the tests
```

### Release

Releases are signed with Developer ID and notarized by Apple. You need a Developer ID Application certificate.

1. Create `Config/Local.xcconfig` with your team ID. Git ignores the file.

   ```
   DEVELOPMENT_TEAM = ABCDE12345
   CODE_SIGN_IDENTITY = Apple Development
   ```

2. Save the credentials for Apple's notary service in your keychain:

   ```sh
   xcrun notarytool store-credentials porthole-defaults
   ```

3. Run `make dmg`. The disk image ends up in `.build/release`.

## License

The code is available under the [MIT License](LICENSE). The Porthole name and icon, including the files in
`Resources/Assets.xcassets`, are not covered by it. All rights to them are reserved. If you publish your own version,
use a different name and icon.
