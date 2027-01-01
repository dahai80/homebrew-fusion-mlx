class FusionCode < Formula
    desc "Local-first AI coding agent — Anthropic-compatible CLI over any endpoint or local MLX"
    homepage "https://github.com/dahai80/fusion-code"
    version "0.8.115"
    license "Apache-2.0"

    base_url = "https://github.com/dahai80/fusion-code/releases/download/v#{version}"

    on_macos do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-darwin-arm64.tar.gz"
            sha256 "caaa95f262e24fdc98768d89d45a244458034edadc659055b75a2b30cd420546"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-darwin-x64.tar.gz"
            sha256 "33ef6959bf06fabae5974699d362d2312e6507e3d49ece998b22fbbbd3d7b708"
        end
    end
    on_linux do
        on_arm do
            url "#{base_url}/fusion-code-#{version}-linux-arm64.tar.gz"
            sha256 "01a18f1cd6f3b3261a8039c1dc3efd4dad25b1fb57c0afab8e454c481b1c65c9"
        end
        on_intel do
            url "#{base_url}/fusion-code-#{version}-linux-x64.tar.gz"
            sha256 "dfef3cf67517185b281b5739afb2e438e8f1f90ba9a76dce80eed1861a8cc0e2"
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
