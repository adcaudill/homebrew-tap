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
      url "https://github.com/adcaudill/yawast2/releases/download/v0.16.0/yawast_0.16.0_darwin_arm64.tar.gz"
      sha256 "9f760f4bb624f593e1186df3f4e0f785e8787862fab1bb10cad0dd1eb0cdc6d8"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.16.0/yawast_0.16.0_darwin_amd64.tar.gz"
      sha256 "921516b2eca30e297db5d8fdb26e90f846967a5901ae67b5671302b52a733577"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.16.0/yawast_0.16.0_linux_arm64.tar.gz"
      sha256 "9ce81eb5f0b98a0a0bffa6ee7d65a1b2d82ada868b1265a997ad6052aec53470"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.16.0/yawast_0.16.0_linux_amd64.tar.gz"
      sha256 "ba8790f39103a334dd69c6c2cd1b8a4df3d5c519666b131f7b735212e419ad28"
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
