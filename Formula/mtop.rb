class Mtop < Formula
  desc "Compact terminal dashboard for system, throughput, GPU and Docker"
  homepage "https://github.com/michaljach/mtop"
  url "https://github.com/michaljach/mtop/archive/refs/tags/v0.2.0.tar.gz"
  sha256 "b1ea94a063a2ec746348afaf46764907fad7fbeb19e9b3c5ae2791fee31ec51d"
  license "MIT"
  head "https://github.com/michaljach/mtop.git", branch: "main"

  depends_on "go" => :build

  def install
    system "go", "build", *std_go_args(ldflags: "-X main.version=v#{version}"), "./cmd/mtop"
  end

  test do
    assert_match "mtop v#{version}", shell_output("#{bin}/mtop -version")
    assert_match "SYSTEM", shell_output("#{bin}/mtop -once -demo")
  end
end
