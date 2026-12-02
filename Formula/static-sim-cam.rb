class StaticSimCam < Formula
  desc "Command-line camera for the iOS Simulator, built for CI and AI agents"
  homepage "https://github.com/adcaudill/static-sim-cam"
  url "https://github.com/adcaudill/static-sim-cam/releases/download/v0.1.0/static-sim-cam-0.1.0-macos.tar.gz"
  sha256 "9c3274b90621b64f56bbac116e33fc61f91d07af2c4503cc542d87de6648a070"
  license "MIT"

  livecheck do
    url :stable
    strategy :github_latest
  end

  depends_on :macos
  depends_on xcode: "26.0"

  # The release binaries are signed with the project's Developer ID and
  # notarized. Without this, Homebrew rewrites the simulator dylib's @rpath
  # install name and re-signs it ad hoc, dropping that signature.
  preserve_rpath

  def install
    bin.install "bin/static-sim-cam"
    (lib/"static-sim-cam").install "lib/static-sim-cam/libStaticSimCam.dylib"
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/static-sim-cam --version").strip
    system bin/"static-sim-cam", "render", "pattern:grid", "-o", testpath/"frame.png"
    assert_path_exists testpath/"frame.png"
    # The CLI finds its simulator dylib through the bin/ symlink. (doctor's
    # exit status also covers Xcode and simulators, so only this check counts.)
    assert_match '"name":"dylib","ok":true', shell_output("#{bin}/static-sim-cam doctor --json || true")
  end
end
