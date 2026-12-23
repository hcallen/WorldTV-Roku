' Playback fixes of 2026-12-22 whose logic runs without tuning a channel; tests/suite_playing.brs has the others.
sub checkPlayerFixes2()
    m.fullscreen = false
    m.sleepEnded = false
    m.streamFailed = false
    m.randomMode = false
    m.infoBar = { visible: false }
    m.playerStatus = { visible: false }
    m.radioStage = { visible: false }
    m.healthTile = { visible: false }
    stubMetaLines()

    ' Song titles: only an answer without a title from a station that never sent one ends the questions.
    m.current = { url: "https://example.org/songs.mp3", isRadio: true }
    m.audioPlayer = { state: "playing" }
    m.videoPlayer = { state: "none" }
    m.songTask = invalid
    m.songTimer = {}
    ' Where the title shows isn't looked at here.
    m.songBase = invalid
    m.nowSong = {}
    m.radioStageSong = {}
    m.nowDivider = { id: "nowDivider", translation: [0, 0] }
    m.listKeys = { id: "listKeys", translation: [0, 0] }
    m.radioStageMetaRow = { id: "radioStageMetaRow", translation: [0, 0] }
    m.radioStageClock = { id: "radioStageClock", translation: [0, 0], visible: false }
    m.started = []
    m.song = { url: "", title: "" }
    startSong()
    onSong({ param: m.current.url, ok: false, failed: true, items: [] })
    check(m.songTimer.control = "start", "a failed first read: the station is asked again")
    onSong({ param: m.current.url, ok: true, items: ["Blue Train"] })
    onSong({ param: m.current.url, ok: false, failed: true, items: [] })
    check(m.song.title = "Blue Train" and m.songTimer.control = "start", "a failed read keeps the title and the questions")
    for i = 1 to 3
        onSong({ param: m.current.url, ok: true, items: [""] })
    end for
    check(m.song.title = "" and m.songTimer.control = "start", "blank titles between songs: still asked")
    onSong({ param: m.current.url, ok: true, items: ["Naima"] })
    check(m.song.title = "Naima", "so the next song shows")
    m.song = { url: "", title: "" }
    startSong()
    onSong({ param: m.current.url, ok: true, items: [] })
    check(m.songTimer.control = "stop", "a station that answers its first question without a title isn't asked again")
    ' A stream that can't be read at all: two failed reads are still asked again, the third ends it; one answer
    ' in between starts the count again, and a station that has sent a title is asked for as long as it plays.
    m.song = { url: "", title: "" }
    startSong()
    onSong({ param: m.current.url, ok: true, failed: true, items: [""] })
    onSong({ param: m.current.url, ok: true, failed: true, items: [""] })
    check(m.songTimer.control = "start", "two failed reads: still asked")
    onSong({ param: m.current.url, ok: true, failed: true, items: [""] })
    check(m.songTimer.control = "stop", "three failed reads in a row and never a title: no longer asked")
    m.song = { url: "", title: "" }
    startSong()
    onSong({ param: m.current.url, ok: true, items: ["So What"] })
    for i = 1 to 2
        onSong({ param: m.current.url, ok: true, failed: true, items: [""] })
    end for
    onSong({ param: m.current.url, ok: true, items: ["So What"] })
    for i = 1 to 5
        onSong({ param: m.current.url, ok: true, failed: true, items: [""] })
    end for
    check(m.songTimer.control = "start" and m.song.title = "So What", "a station that sent a title is asked whatever fails")

    ' A stream that was playing and breaks off or ends is loaded again, three times with the stalls counted.
    m.current = { id: "E.us", name: "E", url: "e", isRadio: false }
    m.failed = NewFailed()
    m.reloads = []
    m.playRecorded = false
    m.restarts = 0
    handlePlayerState("error")
    check(m.restarts = 0 and m.streamFailed and m.failed.urls.DoesExist("e"), "a stream that never started fails at once")
    handlePlayerState("playing")
    handlePlayerState("error")
    check(m.restarts = 1 and not m.streamFailed and not m.failed.urls.DoesExist("e"), "an error while playing: loaded again, not failed")
    handlePlayerState("playing")
    handlePlayerState("finished")
    check(m.restarts = 2 and not m.streamFailed, "so is a stream that ended")
    ' A file of a known length that played to its end has ended: not loaded again (it would repeat for good), not
    ' marked as failed, and OK plays it again. Broken off in the middle, it is loaded again like any stream.
    before = m.restarts
    m.videoPlayer.content = { url: "https://example.org/film.mp4" }
    m.videoPlayer.duration = 240
    m.videoPlayer.position = 120
    handlePlayerState("playing")
    handlePlayerState("finished")
    check(m.restarts = before + 1 and not m.streamFailed, "a file that broke off half way is loaded again")
    m.videoPlayer.position = 238
    handlePlayerState("playing")
    handlePlayerState("finished")
    check(m.restarts = before + 1 and m.playerStatus.text = "The stream has ended.", "a file that played to its end has ended")
    check(m.streamFailed and not m.failed.urls.DoesExist("e"), "OK plays it again, and it isn't marked as failed")
    ' A live stream can have a length too, which moves, with the position near its end: loaded again when it ends.
    m.reloads.Pop()
    m.streamFailed = false
    m.videoPlayer.content = { url: "https://example.org/live/film.mp4/index.m3u8" }
    handlePlayerState("playing")
    handlePlayerState("finished")
    check(m.restarts = before + 2 and not m.streamFailed, "a live HLS stream that ends is loaded again")
    for each u in ["https://example.org/a.MP3?x=1.m3u8", "http://example.org/b.m4a#t=5", "https://example.org/c/d.webm"]
        check(isFileLink(u), "a file: " + u)
    end for
    for each u in ["https://example.org/live.m3u8", "https://example.org/live.mpd", "https://example.org/live?file=a.mp3", "https://example.org/mp3", "https://example.org/a.mp3/live", "https://example.mov", "https://example.org/a.ts"]
        check(not isFileLink(u), "not known to be a file: " + u)
    end for
    m.videoPlayer.duration = 0
    m.videoPlayer.position = 0
    ' The live stream's reload is taken back too, for the count below.
    m.restarts = before
    m.reloads.Pop()
    m.streamFailed = false
    handlePlayerState("playing")
    waitForStream(true)
    onLoadTimeout()
    check(m.restarts = 3 and not m.streamFailed, "a stall is the third reload")
    handlePlayerState("error")
    check(m.restarts = 3 and m.streamFailed and m.playerStatus.text = "This stream isn't working right now.", "then it has failed")

    ' Another stream of the channel: Recent follows it, the play isn't counted again.
    duo = { id: "Duo.us", name: "Duo", url: "d1", isRadio: false, streams: [{ url: "d1" }, { url: "d2" }] }
    m.stats = NewStats()
    m.recents = []
    m.reloads = []
    m.playRecorded = false
    m.playCounted = false
    m.triedStreams = NewKeySet()
    m.current = withStream(duo, 0)
    m.playingSince = invalid
    handlePlayerState("playing")
    switchStream(1)
    handlePlayerState("playing")
    check(m.recents.Count() = 1 and m.recents[0].url = "d2" and m.savedPlay.url = "d2", "Recent has the stream now playing")
    check(m.stats.top.Count() = 1 and m.stats.top[0].plays = 1, "switching streams is one play")
    check(m.stats.top[0].url = "d2", "Most played opens the stream now playing")
    m.playRecorded = false
    m.playCounted = false
    handlePlayerState("playing")
    check(m.stats.top[0].plays = 2, "tuning in again is another play")
    m.current = { id: "gone", name: "Gone", url: "g", isRadio: false }
    RecordChannelPlay(m.stats, m.current, false)
    check(m.stats.top.Count() = 1, "a switch after the stats were cleared adds no entry")
    m.stats = NewStats()
    m.recents = []
    m.pendingSaves = {}
    m.failed = NewFailed()
end sub
