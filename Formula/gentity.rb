# typed: false
# frozen_string_literal: true

# Homebrew formula for the gentity CLI.
#
# Install:
#   brew install gentityapp/tap/gentity
#
# Source / issues / releases: https://github.com/gentityapp/cli
#
# The CLI ships as a single statically compiled Bun binary per OS/arch.
# We point at the GitHub Release asset directly (no local build step,
# no Ruby dependencies) and verify the sha256 against the .sha256
# sidecar each release publishes. Bumping a version touches three things
# per platform: `version`, the four `url`s, and the four `sha256`s.
# `scripts/bump-version.sh` in this repo automates that.
class Gentity < Formula
  desc "Spin up isolated AI agent compute from your terminal"
  homepage "https://gentity.ai"
  version "0.0.2"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-darwin-arm64"
      sha256 "a866e08c111583b1e9913dac6e356e62670fba74b44d7257eed630555d8f38ec"
    end
    on_intel do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-darwin-x64"
      sha256 "43f9bcb0423efeb519be288e536cf41ff7384048c5253c838bc17180236db665"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-linux-arm64"
      sha256 "eb980831d727f73007782dc2d7ef70af40df60d20017351c4959f99ff3612ef2"
    end
    on_intel do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-linux-x64"
      sha256 "534334c2522f442a04feb6e2e3f827dd10311d4f23f2d854fa41b01c0ffea5e1"
    end
  end

  def install
    # The downloaded asset is the bare binary (no archive). Homebrew puts
    # it at the resource root under its url-derived name; rename to
    # `gentity` so $PATH lookup just works.
    binary = Dir["*"].find { |f| File.file?(f) && File.executable?(f) }
    binary ||= Dir["*"].first
    bin.install binary => "gentity"
  end

  test do
    assert_match "gentity #{version}", shell_output("#{bin}/gentity --version")
  end
end
