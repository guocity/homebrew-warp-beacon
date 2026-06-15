class WarpBeacon < Formula
  desc "Minimal TLS beacon for Cloudflare WARP managed networks"
  homepage "https://github.com/guocity/cloudflare_warp_tls_beacon"
  version "0.1.1"
  url "https://github.com/guocity/homebrew-warp-beacon/releases/download/v0.1.1/warp-beacon-v0.1.1-arm64-apple-darwin.tar.gz"
  sha256 "d674a3976f8e349743c3ad8fc710217f10e77ec7170d8d22121fe6c62d7cce7f"

  depends_on arch: :arm64
  depends_on :macos

  def install
    bin.install "warp-beacon"
  end

  service do
    run [opt_bin/"warp-beacon", "0.0.0.0:18443"]
    keep_alive true
    working_dir var/"warp-beacon"
    log_path var/"warp-beacon/beacon.log"
    error_log_path var/"warp-beacon/beacon.log"
  end

  def caveats
    <<~EOS
      warp-beacon listens on 0.0.0.0:18443 by default.

      Start it as a background service (restarts at login):
        brew services start warp-beacon

      Print the certificate fingerprint to paste into Cloudflare Zero Trust
      (Settings > WARP Client > Managed networks > TLS Cert SHA-256 — use the
      64-hex value, NOT the colon-separated one):
        cd #{var}/warp-beacon && warp-beacon fingerprint

      Dashboard "Host and Port" = <this Mac's LAN IP>:18443
    EOS
  end

  test do
    assert_match "TLS Cert SHA-256", shell_output("#{bin}/warp-beacon fingerprint 2>&1", 0)
  end
end
