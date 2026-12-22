class Rattlebell < Formula
  desc "Package manager of the language Rattle"
  homepage "https://rattlebell.com"
  url "https://registry.npmjs.org/rattlebell/-/rattlebell-0.4.0.tgz"
  sha256 "d8ec6d08163b9270895231c0bf6811af5ac0fc87ef951d1382a7533562dd4c03"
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
