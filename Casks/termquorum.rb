cask "termquorum" do
  version "0.1.1"
  sha256 "3f6bd7f28904dca8a64228f7ebd287410d160b6dab17334c5fa8c00d3f594c9b"

  url "https://github.com/sunilgentyala/termquorum/releases/download/v#{version}/TermQuorum_#{version}_aarch64.dmg"
  name "TermQuorum"
  desc "Terminal and session manager that gates AI agent commands"
  homepage "https://sunilgentyala.com/termquorum/"

  # Every 0.x release is marked as a pre-release, so :github_latest finds nothing.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)+)$/i)
    strategy :github_releases do |json, regex|
      json.filter_map do |release|
        next if release["draft"]

        match = release["tag_name"]&.match(regex)
        next if match.blank?

        match[1]
      end
    end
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
