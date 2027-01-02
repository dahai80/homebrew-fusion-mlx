class FusionCode < Formula
    desc "Local-first AI coding agent — Anthropic-compatible CLI over any endpoint or local MLX"
    homepage "https://github.com/dahai80/fusion-code"
    version "0.8.116"
    license "Apache-2.0"

    base_url = "https://github.com/dahai80/fusion-code/releases/download/v#{version}"

    on_macos do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-darwin-arm64.tar.gz"
            sha256 "1d7878c4dcc633d7183db21e26c048a5861db71e13b49890872eeee7acf2c789"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-darwin-x64.tar.gz"
            sha256 "fb6f6ed996a59d73a56c04d9b0b606133e5b826674ad8a23a14f441309f8bed9"
        end
    end
    on_linux do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-linux-arm64.tar.gz"
            sha256 "dc7cf62821419bd1d22012355d1c998f2439da08021c7a2583e8d8e35c549149"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-linux-x64.tar.gz"
            sha256 "fe87185b499a7ae4b0d5fbcaa9f8e96654699f13742d9d831721bacaaba2bc85"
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
