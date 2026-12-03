cask "phosphor-notes" do
  arch arm: "arm64", intel: "x64"

  version "0.1.0"
  sha256 arm:   "74433d25fade6f98d54f58b40e0a3f4873786e0a33ed977f8492e54eb2ed05a9",
         intel: "e9ff255c82b30e4dfeb1a91b2b5359ff4c0eb448a064b1004834548d2ae96774"

  url "https://github.com/adcaudill/phosphor-notes/releases/download/v#{version}/phosphor-notes-#{version}-#{arch}.dmg",
      verified: "github.com/adcaudill/phosphor-notes/"
  name "Phosphor Notes"
  desc "Minimal, secure, and focused knowledge studio"
  homepage "https://phosphornotes.org/"

  livecheck do
    url :url
    strategy :github_latest
  end

  # From 0.2.0 the app updates itself from GitHub releases.
  auto_updates true
  depends_on macos: ">= :ventura"

  app "Phosphor Notes.app"

  zap trash: [
    "~/Library/Application Support/phosphor-notes",
    "~/Library/Caches/phosphor-notes-updater",
    "~/Library/Preferences/com.adamcaudill.phosphor-notes.plist",
    "~/Library/Saved Application State/com.adamcaudill.phosphor-notes.savedState",
  ]
end
