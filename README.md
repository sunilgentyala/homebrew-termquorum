# Homebrew tap for TermQuorum

Install the TermQuorum desktop app and command line tools on an Apple silicon Mac:

```sh
brew tap sunilgentyala/termquorum
brew trust sunilgentyala/termquorum
brew install --cask termquorum
```

Homebrew refuses to load casks from a third-party tap until you trust it, which is the `brew trust` line.

This tap is a convenience. The app is signed ad hoc and is not notarized by Apple, and Homebrew marks downloaded apps as quarantined, so macOS blocks the first launch. Open System Settings, then Privacy & Security, and choose **Open Anyway**, or run:

```sh
xattr -dr com.apple.quarantine /Applications/TermQuorum.app
```

The cask checks the DMG against a pinned SHA-256 that matches the release's `SHA256SUMS.txt`. Source and documentation: https://github.com/sunilgentyala/termquorum
