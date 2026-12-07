# typed: false
# frozen_string_literal: true

# karukan-server, the HTTP server of karukan (togatoga/karukan) that converts
# kana to kanji with a small language model run by llama.cpp. Upstream has
# released only v0.1.0 (2026-02), so this formula pins a commit of master.
class KarukanServer < Formula
  desc "Neural kana-kanji conversion server of karukan"
  homepage "https://github.com/togatoga/karukan"
  # pinned commit: 9e98d966d2481d2aefe9910416ce78778462fca6 (2026-12-06)
  url "https://github.com/togatoga/karukan/archive/9e98d966d2481d2aefe9910416ce78778462fca6.tar.gz"
  # The version of karukan-cli in Cargo.toml, then the date of the commit:
  # the Cargo version stays 0.1.0 while master moves.
  version "0.1.0.20261206"
  sha256 "7b350e081ab67abf87e28753acd068d8be4959364fedb18bebc57297f801b9d3"
  license any_of: ["MIT", "Apache-2.0"]
  head "https://github.com/togatoga/karukan.git", branch: "main"

  depends_on "cmake" => :build
  depends_on "rust" => :build

  def install
    # karukan-cli has other binaries (karukan-dict, sudachi-dict, ajimee-bench);
    # only the server is wanted.
    system "cargo", "install", "--bin", "karukan-server", *std_cargo_args(path: "karukan-cli")
  end

  def caveats
    <<~EOS
      karukan-server listens on http://127.0.0.1:3000 (--host / --port).

      When it starts for the first time, it downloads its models from Hugging
      Face into ~/.cache/huggingface; until they are loaded, it answers 503.
      It loads every model of the [models] table of karukan's config.toml
      (six by default), which takes about 900 MB of memory.
    EOS
  end

  service do
    run opt_bin/"karukan-server"
    keep_alive true
    process_type :interactive
    log_path var/"log/karukan-server.log"
    error_log_path var/"log/karukan-server.log"
  end

  test do
    assert_match "kana-kanji conversion server", shell_output("#{bin}/karukan-server --help")
  end
end
