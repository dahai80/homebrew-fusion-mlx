class FusionCode < Formula
    desc "Local-first AI coding agent — Anthropic-compatible CLI over any endpoint or local MLX"
    homepage "https://github.com/dahai80/fusion-code"
    version "0.8.113"
    license "Apache-2.0"

    base_url = "https://github.com/dahai80/fusion-code/releases/download/v#{version}"

    on_macos do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-darwin-arm64.tar.gz"
            sha256 "9b75a97b11aefef3132e56bb037c4c5c8e37c7fd90f0e57ee84ab4425257dd8b"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-darwin-x64.tar.gz"
            sha256 "8368d88cf8bc489d5f83ead5741a81925e60b8df358996f5962369cab8dd0c1e"
        end
    end
    on_linux do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-linux-arm64.tar.gz"
            sha256 "9e2a853110bb04a27e24c1df57a0041b5879b95d991092d67cfcdafe4af296bb"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-linux-x64.tar.gz"
            sha256 "0fb6a181bde339eaee1497cda91199f9284f9be33aacd445c8330e1d4cbafd88"
        end
    end

    def install
        # package-release.sh ships the binary as fusion-code-<os>-<arch> at
        # the archive root (plus FUSION.rules.example); install as plain
        # fusion-code.
        os = OS.mac? ? "darwin" : "linux"
        arch = Hardware::CPU.arm? ? "arm64" : "x64"
        bin.install "fusion-code-#{os}-#{arch}" => "fusion-code"
    end

    post_install do
        # Homebrew strips the binary, invalidating the linker-signed adhoc
        # signature; macOS then kills the process on first exec (SIGKILL,
        # Code Signature Invalid). Re-sign adhoc after strip.
        on_macos do
            system "codesign", "--force", "--sign", "-", "#{bin}/fusion-code"
        end
    end

    def caveats
        <<~EOS
            Configure an Anthropic-compatible endpoint + key (the only required setup):
              export FUSION_BASE_URL="https://api.anthropic.com"
              export FUSION_CLIENT_KEY="sk-..."

            Local MLX inference is opt-in:
              export FUSION_MLX_ENABLED=1
        EOS
    end

    test do
        assert_match version.to_s, shell_output("#{bin}/fusion-code --version")
    end
end
