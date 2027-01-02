class FusionCode < Formula
    desc "Local-first AI coding agent — Anthropic-compatible CLI over any endpoint or local MLX"
    homepage "https://github.com/dahai80/fusion-code"
    version "0.8.117"
    license "Apache-2.0"

    base_url = "https://github.com/dahai80/fusion-code/releases/download/v#{version}"

    on_macos do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-darwin-arm64.tar.gz"
            sha256 "1f5f41cefc6225a6d28f5b9b400b0fe7a192f98c12869d299dac998797ea0d2d"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-darwin-x64.tar.gz"
            sha256 "ae3ac5294cde384d212079cdae585a4b465e3f30bc96572b97724c609a53a768"
        end
    end
    on_linux do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-linux-arm64.tar.gz"
            sha256 "5944b39101e2b74dba88a65c903b669a63e5f81445e0c3c60c515752d399f361"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-linux-x64.tar.gz"
            sha256 "6c8ec1747c2a41a2cc6f488c314af018480a7163328b88ae961ed016b79fbeae"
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
