class WarpBeacon < Formula
  desc "Minimal TLS beacon for Cloudflare WARP managed networks"
  homepage "https://github.com/guocity/cloudflare_warp_tls_beacon"
  version "0.1.3"
  url "https://github.com/guocity/homebrew-warp-beacon/releases/download/v0.1.3/warp-beacon-v0.1.3-arm64-apple-darwin.tar.gz"
  # Placeholder — release.sh recomputes and substitutes the real sha256.
  sha256 "3ef93b88d3282d5aa45af7ea4d2c25a9051926893cb6b051ef8535df2b69ca60"

  depends_on arch: :arm64
  depends_on :macos

  def install
    bin.install "warp-beacon"
  end

  service do
    # No address argument: the beacon binds 0.0.0.0:18443 (so startup never
    # fails with "address not available"), auto-adds the <subnet>.250 alias to
    # the LAN interface, and advertises that as the dashboard endpoint.
    # require_root so the service can add the alias (needs root).
    run [opt_bin/"warp-beacon"]
    require_root true
    keep_alive true
    working_dir var/"warp-beacon"
    log_path var/"warp-beacon/beacon.log"
    error_log_path var/"warp-beacon/beacon.log"
  end

  def caveats
    <<~EOS
      Start it as a root background service (root is required so it can add the
      <subnet>.250 alias to your LAN interface):
        sudo brew services start warp-beacon

      The beacon binds 0.0.0.0:18443, adds <your-LAN-subnet>.250 (e.g.
      192.168.18.250) as an alias, and advertises that as the endpoint — so it
      is never this machine's primary IP, and other hosts can reach it. Read the
      exact line to register in Cloudflare Zero Trust
      (Settings > WARP Client > Managed networks) from the log:
        grep -A2 "Host and Port" #{var}/warp-beacon/beacon.log

      Paste the 64-hex SHA-256 (NOT the colon-separated form). To reprint it:
        cd #{var}/warp-beacon && warp-beacon fingerprint
    EOS
  end

  test do
    assert_match "TLS Cert SHA-256", shell_output("#{bin}/warp-beacon fingerprint 2>&1", 0)
  end
end
