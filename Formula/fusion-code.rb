class FusionCode < Formula
    desc "Local-first AI coding agent — Anthropic-compatible CLI over any endpoint or local MLX"
    homepage "https://github.com/dahai80/fusion-code"
    version "0.8.114"
    license "Apache-2.0"

    base_url = "https://github.com/dahai80/fusion-code/releases/download/v#{version}"

    on_macos do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-darwin-arm64.tar.gz"
            sha256 "7b7aff126797932cfd5542f7e466602d5327ba6858457398a83e71e7418a6d45"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-darwin-x64.tar.gz"
            sha256 "5c924e65bda83a4db66ffaf28c432bc019498beb6ad76fb2e9ff81e38128e5b8"
        end
    end
    on_linux do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-linux-arm64.tar.gz"
            sha256 "ddf799eb1276cce43688d93b17abeedb61b2ce54c8996b1d80e7a95a22cc0d2c"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-linux-x64.tar.gz"
            sha256 "1caefc8c0ac7e3e95581a714daf3dc013be0e175667a55613d4660b823af5ee8"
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

    # Homebrew strips the binary, invalidating the linker-signed adhoc
    # signature; macOS then kills the process on first exec (SIGKILL,
    # Code Signature Invalid). Re-sign adhoc after strip.
    # (Homebrew 7 removed the `post_install do ... end` block DSL; the
    # instance-method override is the supported form.)
    def post_install
        system "codesign", "--force", "--sign", "-", "#{bin}/fusion-code" if OS.mac?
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
