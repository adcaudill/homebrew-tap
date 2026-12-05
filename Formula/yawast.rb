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
      url "https://github.com/adcaudill/yawast2/releases/download/v0.15.0/yawast_0.15.0_darwin_arm64.tar.gz"
      sha256 "39cd9e233f64ee0cf4875fcc6eda053e62ca756012682936e5e042ff813703b4"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.15.0/yawast_0.15.0_darwin_amd64.tar.gz"
      sha256 "c0186b3c0184b937fc65e1d4959f4fb01f1f401b0f5211988a5bbe198e23092a"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.15.0/yawast_0.15.0_linux_arm64.tar.gz"
      sha256 "27c195bf8df899d0be95e5a91a17f0f53811c0a556a50fb1d23153b5a248a540"
    end
    on_intel do
      url "https://github.com/adcaudill/yawast2/releases/download/v0.15.0/yawast_0.15.0_linux_amd64.tar.gz"
      sha256 "43be87d9a89d1dc43c2f36b0113c16442d79ed9919dcfc94946315d3954e201e"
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
