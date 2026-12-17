cask "termquorum" do
  version "0.1.0"
  sha256 "8f56bf56f059e4f4c114db62a38befd20f8476f7d1ad5a9964e385093372e266"

  url "https://github.com/sunilgentyala/termquorum/releases/download/v#{version}/TermQuorum_#{version}_aarch64.dmg"
  name "TermQuorum"
  desc "Terminal and session manager that gates AI agent commands"
  homepage "https://sunilgentyala.com/termquorum/"

  livecheck do
    url :url
    strategy :github_latest
  end

  depends_on arch: :arm64
  depends_on :macos

  app "TermQuorum.app"
  binary "#{appdir}/TermQuorum.app/Contents/MacOS/termquorum"
  binary "#{appdir}/TermQuorum.app/Contents/MacOS/termquorumd"

  zap trash: [
    "~/Library/Application Support/TermQuorum",
    "~/Library/Caches/io.github.sunilgentyala.termquorum",
    "~/Library/WebKit/io.github.sunilgentyala.termquorum",
  ]

  caveats <<~EOS
    This build is signed ad hoc and is not notarized by Apple, so macOS blocks the
    first launch. Open System Settings, Privacy & Security, choose Open Anyway, or run:
      xattr -dr com.apple.quarantine "#{appdir}/TermQuorum.app"
  EOS
end
