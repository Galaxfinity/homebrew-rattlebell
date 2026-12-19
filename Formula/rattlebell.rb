class Rattlebell < Formula
  desc "Package manager of the language Rattle"
  homepage "https://rattlebell.com"
  url "https://registry.npmjs.org/rattlebell/-/rattlebell-0.1.0.tgz"
  sha256 "e67c98f938011ce21c4c6f9314b855ad41b0413a9a0cc6994a0ae93516aa7d86"
  license "Apache-2.0"

  depends_on "node"

  def install
    system "npm", "install", *std_npm_args
    bin.install_symlink libexec.glob("bin/*")
  end

  test do
    assert_equal version.to_s, shell_output("#{bin}/bell --version").strip
    assert_equal version.to_s, shell_output("#{bin}/b --version").strip
    assert_equal version.to_s, shell_output("#{bin}/rattlebell --version").strip
  end
end
