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
  version "0.0.3"
  license "MIT"

  on_macos do
    on_arm do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-darwin-arm64"
      sha256 "0f687b5a0cb3f11c289268b1edd204e088753eebe56dfcd532b9933bee109e99"
    end
    on_intel do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-darwin-x64"
      sha256 "895f4278a2905b5a4aca030e6500713a719b985222d51d8c9e45e7a93a8f83ee"
    end
  end

  on_linux do
    on_arm do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-linux-arm64"
      sha256 "d9a591812c4aaab18eff067a1ad146a63049b2834d854c2967393ec41ea8e7a9"
    end
    on_intel do
      url "https://github.com/gentityapp/cli/releases/download/v#{version}/gentity-linux-x64"
      sha256 "300b8dbfe782dc7ebf4e4efdf30ecf2e079c9222456ebaf7a1083be76a308edd"
    end
  end

  def install
    # The downloaded asset is the bare binary (no archive). Homebrew puts
    # it at the resource root under its url-derived name; rename to
    # `gentity` so $PATH lookup just works.
    binary = Dir["*"].find { |f| File.file?(f) && File.executable?(f) }
    binary ||= Dir["*"].first
    bin.install binary => "gentity"

    # Shell completions. `gentity completion <shell>` prints the script;
    # this helper invokes it for each supported shell and drops the output
    # into Homebrew's standard completion paths so they get picked up
    # automatically on bash-completion / zsh / fish sessions.
    # See https://docs.brew.sh/Formula-Cookbook#shell-completions
    generate_completions_from_executable(bin/"gentity", "completion")
  end

  test do
    assert_match "gentity #{version}", shell_output("#{bin}/gentity --version")
  end
end
