# Hooty — the macOS host daemon, in the menu bar.
#
# This is `cask.rb.in`: `server/release.sh` fills in the version, the url and the sha256 and
# writes the result to `server/dist/hooty.rb`, which is what goes into `Casks/hooty.rb` in the
# tap. It is templated *here*, beside the app, because the
# caveats and the `zap` list describe what this app does to the machine, and they have to
# change in the commit that changes it, not in another repository afterwards.
#
# The stanza order below is Homebrew's, not a preference: `brew style`'s Cask/StanzaOrder cop
# rejects any other, and `livecheck` in particular belongs above `depends_on`.
cask "hooty" do
  version "0.0.48"
  sha256 "7ef6a0a32b35cdaf357110c537da0189c8e7b0ce5783f568f3dca77256c7a37f"

  # `#{version}` rather than the whole URL spelled out: `brew audit` reads a url that does not
  # mention the version as an *unversioned* one and asks for `sha256 :no_check`, which would
  # mean shipping an image nothing checks. The tag is substituted whole because a few old
  # releases carry a packaging suffix on it (`v0.0.1-3`).
  url "https://github.com/KQAR/homebrew-hooty/releases/download/v0.0.48/hooty-#{version}.dmg"
  name "Hooty"
  # No platform in a cask's description — `brew style`'s Cask/Desc cop rejects "Mac".
  desc "Drive your coding agents from your phone"
  homepage "https://hooty.kqar.cc/"

  # Some old tags carry a packaging suffix (`v0.0.1-3`). Homebrew's default check reads a tag
  # literally and would report `0.0.1` as out of date against it; this regex drops the suffix.
  livecheck do
    url :url
    regex(/^v?(\d+(?:\.\d+)*)(?:-\d+)?$/i)
  end

  # Package.swift's floor. Network.framework's QUIC is what carries the wire, and the daemon
  # is macOS-only by measurement rather than preference (ARCHITECTURE.md). A bare symbol
  # means "this or newer"; the `">= :tahoe"` string form is deprecated and Homebrew says so.
  #
  # Apple silicon, because the image carries one slice: an x86_64 one that nothing here can
  # execute would be a claim rather than support (`server/release.sh`). Without this, an Intel
  # Mac installs an app that will not launch.
  # The app updates itself (Sparkle, `Updater`), so `brew upgrade` leaves it alone unless asked
  # with `--greedy` — otherwise the two would take turns replacing one bundle, and Homebrew's
  # idea of the installed version would be whichever of them went last.
  auto_updates true
  depends_on arch: :arm64
  depends_on macos: :tahoe

  app "Hooty.app"

  # Quit it before the bundle is replaced. A running copy holds udp/51820 and the keychain
  # its TLS key lives in; swapping the bundle underneath leaves a process whose code is no
  # longer on disk. And the login item is the app's own **Start at Login** switch
  # (`SMAppService.mainApp`), which would otherwise be left pointing at an app that is gone.
  uninstall quit:       "tech.kqar.coda.server",
            login_item: "Hooty"

  # `~/.hooty` is the host key, the phones' enrolments and the tunnel key — everything a
  # paired phone pinned. It is in `zap`, which is opt-in (`brew uninstall --zap`), and not in
  # `uninstall`, precisely because throwing it away means pairing every phone again.
  zap trash: [
    "~/.hooty",
    "~/Library/Preferences/tech.kqar.coda.server.plist",
  ]

  caveats do
    <<~EOS
      Open it. It lives in the menu bar and has no Dock icon; use **Pairing code…** in
      its menu and scan that with Hooty on your phone.

      It serves udp/51820 and attaches to the Herdr and Orca sessions you already run — it
      never starts one of its own. Its state, including the host key, is in ~/.hooty.

      This app is the daemon: there is nothing else to install or run.
    EOS
  end
end
