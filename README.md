# Porthole Defaults

A small Mac app that makes [Porthole](https://wiki.nevercold.eu) the default app for links and text files, and
restores the app you used before.

Apps from the App Store run in the App Sandbox, which doesn't let them change default apps. That's why this is a
separate app.

## What it does

- **Links:** `sftp://`, `ssh://`, `ftp://` and `ftps://`
- **Text files:** plain text, JSON, YAML, XML, shell scripts and logs
- You choose each link and file type individually. macOS may ask you to confirm a change.
- It remembers the previous app, so you can go back with one click.

It doesn't use the network and can't see your servers, passwords or keys. Your choices stay when you delete it, but
you need it to restore the previous apps.

## Requirements

- macOS 15 or later
- Porthole from the App Store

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
