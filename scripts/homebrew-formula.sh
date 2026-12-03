#!/bin/bash
# Print the Homebrew formula for mkasa/homebrew-tap (Formula/editty.rb).
# Usage: scripts/homebrew-formula.sh <tag> <SHA256SUMS file>
set -euo pipefail

tag="$1"
sums="$2"
base="https://github.com/mkasa/editty/releases/download/${tag}"

sha() {
  local s
  s="$(awk -v f="$1" '$2 == f || $2 == "*" f { print $1 }' "$sums")"
  if [ -z "$s" ]; then
    echo "homebrew-formula.sh: no checksum for $1 in $sums" >&2
    exit 1
  fi
  echo "$s"
}

darwin_arm64="$(sha editty-darwin-arm64.tar.gz)"
darwin_amd64="$(sha editty-darwin-amd64.tar.gz)"
linux_arm64="$(sha editty-linux-arm64.tar.gz)"
linux_amd64="$(sha editty-linux-amd64.tar.gz)"

cat <<RUBY
class Editty < Formula
  desc "Terminal video editor using the kitty graphics protocol"
  homepage "https://github.com/mkasa/editty"
  version "${tag#v}"
  license "MIT"

  on_macos do
    on_arm do
      url "${base}/editty-darwin-arm64.tar.gz"
      sha256 "${darwin_arm64}"
    end
    on_intel do
      url "${base}/editty-darwin-amd64.tar.gz"
      sha256 "${darwin_amd64}"
    end
  end

  on_linux do
    on_arm do
      url "${base}/editty-linux-arm64.tar.gz"
      sha256 "${linux_arm64}"
    end
    on_intel do
      url "${base}/editty-linux-amd64.tar.gz"
      sha256 "${linux_amd64}"
    end
  end

  # ffmpeg, ffprobe and ffplay are run at runtime (probe, frames, cuts, audio)
  depends_on "ffmpeg"

  def install
    bin.install "editty"
  end

  def caveats
    <<~EOS
      editty draws video with the kitty graphics protocol, so run it in a
      terminal that supports it (kitty, Ghostty, WezTerm, Konsole) and not
      inside tmux/screen. Subtitle generation (key G) optionally uses conda.
    EOS
  end

  test do
    assert_match "editty #{version}", shell_output("#{bin}/editty --version")
  end
end
RUBY
