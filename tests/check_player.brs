sub checkPlayerFixes()
    m.frozen = { pos: 100.0, secs: 6.0 }
    check(frozenFor(2.0, 2) = 0 and frozenFor(4.0, 2) = 0, "timeline reset followed by progress avoids a false reload")

    m.current = { url: "https://example.org/show.m3u8", isRadio: false }
    m.started = []
    m.levels = { url: m.current.url, items: invalid }
    m.levelsTask = { token: 71 }
    m.optionsOverlay = { visible: false }
    acceptResult({ requestType: "levels", token: 71, param: m.current.url, ok: false, items: [] }, false)
    qualityChoices()
    qualityChoices()
    check(m.started.Count() = 1 and m.started[0].req = "levels", "reopening quality retries failed requests only once while pending")

    m.fullscreen = false
    m.healthTile = { visible: false }
    m.infoBar = { visible: false }
    m.sleepEnded = true
    m.restarts = 0
    m.videoPlayer = {}
    restartVideo()
    check(not m.sleepEnded and m.restarts = 1, "changing stream or quality wakes playback after sleep")

    m.current = { url: "https://example.org/jazz.mp3", isRadio: true }
    m.songTimer = {}
    m.songTask = invalid
    m.started = []
    m.song = { url: m.current.url, title: "First track" }
    m.audioPlayer = { state: "stopped" }
    askSong()
    m.audioPlayer.state = "playing"
    startSong()
    check(m.started.Count() = 1 and m.songTimer.control = "start" and m.song.title = "First track", "resume restarts title polling without clearing the previous song")

    resetPlaylistLinks()
    m.current = { url: "https://example.org/A.pls", isRadio: true }
    m.restarts = 0
    m.resolveTask = { token: 72 }
    acceptResult({ requestType: "resolve", token: 72, param: m.current.url, ok: true, items: [PlaylistStream("")] }, false)
    check(m.restarts = 1 and m.playlistLinks.Count() = 0, "empty playlist falls back once and can resolve again")
    rememberPlaylist(m.current.url, PlaylistStream("https://example.org/one"))
    rememberPlaylist("https://example.org/a.pls", PlaylistStream("https://example.org/two"))
    check(songUrl(m.current) = "https://example.org/one", "case-sensitive playlist paths keep distinct stations")
    for i = 1 to 40
        rememberPlaylist(i.ToStr(), { hls: true, url: "" })
    end for
    check(m.playlistLinks.Count() <= 32 and not m.playlistLinks.DoesExist(m.current.url) and m.playlistLinks.DoesExist("40"), "playlist cache evicts oldest and keeps newest")
end sub
