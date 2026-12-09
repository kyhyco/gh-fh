class GhFh < Formula
  desc "Interactive Git and GitHub workflows"
  homepage "https://github.com/kyhyco/gh-fh"
  url "https://github.com/kyhyco/gh-fh/archive/refs/tags/v1.2.5.tar.gz"
  sha256 "fcf1c957ee6c4bb9982a908b4c4982abb7884b936e0c9ef02f458c314831d745"
  license "MIT"

  depends_on :macos
  depends_on "bat"
  depends_on "fzf"
  depends_on "gh"

  def install
    libexec.install "gh-fh", "VERSION", "commands"
    bin.write_exec_script libexec/"gh-fh"
  end

  def caveats
    <<~EOS
      Run gh-fh to list available commands. To use the shorter name, add
      this alias to your shell startup file:

        alias fh="gh-fh"

      Run gh auth login if you haven't signed in to GitHub CLI.
      Use brew upgrade gh-fh to update this installation.
    EOS
  end

  test do
    assert_match "Fuzzyhub v#{version}", shell_output("#{bin}/gh-fh")
    system "git", "init", "-q"
    assert_equal "v#{version}", shell_output("#{bin}/gh-fh version").strip
  end
end
