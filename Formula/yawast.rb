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
      sha256 "c1e9adee72090fff6fb8481a9ad90dc41bcc09ca6c36adafef89431aed8a8f33"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.14.0/yawast_0.14.0_darwin_amd64.tar.gz"
      sha256 "e566163408e18f6d65bc0f0a054dc15b3bc0f8fd4b956523faa430a14872c81d"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.14.0/yawast_0.14.0_linux_arm64.tar.gz"
      sha256 "5f4d875b5df7bd826a33c726160a48301804c4abadaa776939da6ce7bc474f63"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.14.0/yawast_0.14.0_linux_amd64.tar.gz"
      sha256 "cc23d400f31dcceda61eeb122f3701be6f74eb90f2388c960cb50fb95d2848d9"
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
