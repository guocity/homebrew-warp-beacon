class WarpBeacon < Formula
  desc "Minimal TLS beacon for Cloudflare WARP managed networks"
  homepage "https://github.com/guocity/cloudflare_warp_tls_beacon"
  version "0.1.0"
  url "https://github.com/guocity/cloudflare_warp_tls_beacon/releases/download/v0.1.0/warp-beacon-v0.1.0-arm64-apple-darwin.tar.gz"
  sha256 "a535fdd7faced50d624c18957d97c01ccd5301f05d0b0567febc758673b8ec48"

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
    assert_match "fingerprint", shell_output("#{bin}/warp-beacon fingerprint 2>&1", 0)
  end
end
