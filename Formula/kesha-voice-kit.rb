class KeshaVoiceKit < Formula
  desc "Local speech-to-text, text-to-speech, and language detection toolkit"
  homepage "https://github.com/drakulavich/kesha-voice-kit"
  # Release rewrites this pin; CI's homebrew-formula lane instead builds a git-archive of HEAD,
  # so `install` must stage only paths that exist at HEAD (#924).
  url "https://github.com/drakulavich/kesha-voice-kit/archive/refs/tags/v2.10.0.tar.gz"
  sha256 "8e1e3f90f92fc90ecb0b60d0563dc1ccdd67d3a04117095727c144b0ad996ea3"
  license "MIT"

  depends_on "bun"

  def install
    libexec.install "bin", "src", "completions", "man", "model-plan.json", "package.json", "bun.lock", "tsconfig.json"
    libexec.install "openclaw.plugin.json", "openclaw-plugin.cjs"
    libexec.install "LICENSE", "NOTICES.md", "README.md"

    cd libexec do
      system "bun", "install", "--production", "--frozen-lockfile", "--ignore-scripts"
    end

    (bin/"kesha").write <<~EOS
      #!/bin/bash
      exec "#{formula_opt_bin("bun")}/bun" "#{libexec}/bin/kesha.js" "$@"
    EOS
  end

  test do
    assert_match version.to_s, shell_output("#{bin}/kesha --version")
    # The commands that read staged assets — a payload missing them still passes --version (#914).
    assert_match "complete -c kesha", shell_output("#{bin}/kesha completions fish")
    assert_match ".TH KESHA 1", shell_output("#{bin}/kesha manpage")
    assert_match "Kesha install plan", shell_output("#{bin}/kesha install --plan")
  end
end
