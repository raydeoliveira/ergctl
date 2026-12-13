class Ergctl < Formula
  desc "Read rowing workouts on Concept2 PM5 and FTMS trainers via CLI or MCP"
  homepage "https://github.com/raydeoliveira/ergctl"
  version "0.3.1"
  license :cannot_represent

  on_macos do
    depends_on arch: :arm64
    depends_on macos: :sonoma
    url "https://github.com/raydeoliveira/ergctl/releases/download/v0.3.1/ergctl-0.3.1-macos-arm64.tar.gz"
    sha256 "3f7d1288d65d0798285779eac2e7544e0f95893bbaf82974464270ec168336d1"
  end

  on_linux do
    depends_on arch: :x86_64
    url "https://github.com/raydeoliveira/ergctl/releases/download/v0.3.1/ergctl-0.3.1-linux-x86_64.tar.gz"
    sha256 "609c0269e3099c9475c1b1319f53ae9f3a31b73bab33e1f20d1c59d36e38cf66"
  end

  def install
    bin.install "ergctl"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "ergctl 0.3.1", shell_output("#{bin}/ergctl --version")
    describe_json = shell_output("#{bin}/ergctl --describe")
    assert_match "\"schema_version\":1", describe_json
    probe_json = shell_output("#{bin}/ergctl probe --sim --json")
    assert_match "\"sim-ftms-bike-1\"", probe_json
  end
end
