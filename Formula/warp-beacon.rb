class WarpBeacon < Formula
  desc "Minimal TLS beacon for Cloudflare WARP managed networks"
  homepage "https://github.com/guocity/cloudflare_warp_tls_beacon"
  version "0.1.2"
  url "https://github.com/guocity/homebrew-warp-beacon/releases/download/v0.1.2/warp-beacon-v0.1.2-arm64-apple-darwin.tar.gz"
  sha256 "f583bda11ba3950d1ee8245643fcc5dfa95951d47c401ae82cb4bfdd2005e294"

  depends_on arch: :arm64
  depends_on :macos

  def install
    bin.install "warp-beacon"
  end

  service do
    # No address argument: the beacon binds 0.0.0.0:18443 (so startup never
    # fails with "address not available") and auto-derives the dashboard
    # endpoint <lan-subnet>.250 on its own. Nothing to configure.
    run [opt_bin/"warp-beacon"]
    keep_alive true
    working_dir var/"warp-beacon"
    log_path var/"warp-beacon/beacon.log"
    error_log_path var/"warp-beacon/beacon.log"
  end

  def caveats
    <<~EOS
      Start it as a background service (restarts at login):
        brew services start warp-beacon

      The beacon binds 0.0.0.0:18443 and prints the exact line to register in
      Cloudflare Zero Trust (Settings > WARP Client > Managed networks). Read it
      from the log after starting:
        grep -A2 "Host and Port" #{var}/warp-beacon/beacon.log

      It auto-advertises <your-LAN-subnet>.250 (e.g. 192.168.18.250:18443) so the
      endpoint is never this machine's primary IP. For WARP to actually reach
      that .250 address, it must exist on your interface. Add it (root) with the
      helper from the source repo, which also re-adds it at boot:
        https://github.com/guocity/cloudflare_warp_tls_beacon  (alias-beacon.sh)

      Paste the 64-hex SHA-256 (NOT the colon-separated form). To reprint it:
        cd #{var}/warp-beacon && warp-beacon fingerprint
    EOS
  end

  test do
    assert_match "TLS Cert SHA-256", shell_output("#{bin}/warp-beacon fingerprint 2>&1", 0)
  end
end
