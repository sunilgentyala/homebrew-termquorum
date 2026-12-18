cask "termquorum" do
  version "0.1.0"
  sha256 "8f56bf56f059e4f4c114db62a38befd20f8476f7d1ad5a9964e385093372e266"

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
