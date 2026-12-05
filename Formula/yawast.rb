class Yawast < Formula
  desc "Security scanner for web applications, TLS, DNS, and mail, built for automation"
  homepage "https://github.com/adcaudill/yawast2"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  # Release builds for each platform. The macOS binaries are signed with the
  # project's Developer ID and notarized.
  on_macos do
    on_arm do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.14.0/yawast_0.14.0_darwin_arm64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.14.0/yawast_0.14.0_darwin_amd64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.14.0/yawast_0.14.0_linux_arm64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.14.0/yawast_0.14.0_linux_amd64.tar.gz"
      sha256 "0000000000000000000000000000000000000000000000000000000000000000"
    end
  end

  def install
    bin.install "yawast"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/yawast version").strip
    assert_match "tls.certificate", shell_output("#{bin}/yawast checks list")
    assert_match "mail.spf", shell_output("#{bin}/yawast rules list")
  end
end
