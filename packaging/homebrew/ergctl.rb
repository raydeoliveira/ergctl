class Ergctl < Formula
  desc "Read rowing workouts on Concept2 PM5 and FTMS trainers via CLI or MCP"
  homepage "https://github.com/raydeoliveira/ergctl"
  url "https://github.com/raydeoliveira/ergctl/releases/download/v0.3.0/ergctl-0.3.0-macos-arm64.tar.gz"
  sha256 "97ba5f89db787de6a2f434777c838115581c6af9e11be62484e67133e821a683"
  license :cannot_represent

  depends_on arch: :arm64
  depends_on macos: :sonoma

  def install
    bin.install "ergctl"
    doc.install "README.md", "LICENSE", "SECURITY.md", "SKILL.md", "server.json"
  end

  test do
    assert_match "ergctl 0.3.0", shell_output("#{bin}/ergctl --version")
    describe_json = shell_output("#{bin}/ergctl --describe")
    assert_match "\"schema_version\":1", describe_json
    probe_json = shell_output("#{bin}/ergctl probe --sim --json")
    assert_match "\"sim-ftms-bike-1\"", probe_json
  end
end
