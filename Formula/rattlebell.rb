class Rattlebell < Formula
  desc "Package manager of the language Rattle"
  homepage "https://rattlebell.com"
  url "https://registry.npmjs.org/rattlebell/-/rattlebell-0.8.0.tgz"
  sha256 "9e516aae6a611c6ea2ec00abb5e7967b697e89d7385fc70b391a845195230e42"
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
