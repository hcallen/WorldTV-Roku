' Stream fixes of 2026-12-27, after what the Roku's players were seen to do (a Streaming Stick Plus): told "mp3" the
' sound player plays MP3 alone, told "hls" the picture player plays playlists alone, told nothing both go by what the
' stream sends; a failure is told twice, "error" then "finished".
sub checkStreamFixes()
    ' What a link ends with: its path's, never the server's name or a query.
    check(linkEnding("https://e.example/a/b.MP3?x=1.m3u8") = "mp3" and linkEnding("http://e.example/live.m3u8#t") = "m3u8", "a link's ending, without its query")
    check(linkEnding("https://example.mov") = "" and linkEnding("https://e.example/dir.d/name") = "" and linkEnding("https://e.example/") = "", "a server's name or a folder's isn't an ending")

    ' A station's kind: the address's ending, then the directory's codec, else none (the Roku tells by what is sent).
    check(guessAudioFormat("http://radio.example/hls") = "" and guessAudioFormat("https://r.example:8000/stream", "UNKNOWN") = "", "a station nothing is known of is told as no kind")
    check(guessAudioFormat("https://r.example:8000/stream", invalid) = "" and guessAudioFormat("https://r.example/a.m4a") = "", "nor is one without a codec, or an MP4 sound file")
    check(guessAudioFormat("https://r.example:8000/stream", "MP3") = "mp3" and guessAudioFormat("https://r.example/x", "AAC+") = "aac" and guessAudioFormat("https://r.example/x", "FLAC") = "flac", "the directory's codec says the kind")
    check(guessAudioFormat("https://r.example/live.m3u8?x=1", "AAC") = "hls" and guessAudioFormat("https://r.example/a.AAC", "MP3") = "aac", "the address's ending comes first")
    check(guessAudioFormat("https://stream.aac.example/live.mp3") = "mp3", "a server's name with .aac in it doesn't make an MP3 stream AAC")
    check(guessAudioFormat("https://r.example/live?codec=.flac") = "" and guessAudioFormat("https://r.example/play?file=a.m3u8", "MP3") = "mp3", "nor does a query")

    ' Every picture file the app knows as a file is told as one: "hls" would be turned down.
    for each e in ["mp4", "m4v", "mov", "mkv", "webm"]
        u = "https://films.example/a/film." + e
        check(isFileLink(u) and guessVideoFormat(u) <> "hls", "a ." + e + " file isn't told as a playlist")
    end for
    check(guessVideoFormat("https://e.example/a.M4V?t=1") = "mp4" and guessVideoFormat("https://e.example/a.mov") = "mp4" and guessVideoFormat("https://e.example/a.webm") = "mkv", "QuickTime and MPEG-4 files are mp4, WebM is mkv")
    check(guessVideoFormat("https://tv.example/play/a01") = "hls" and guessVideoFormat("https://e.example/live.m3u8") = "hls", "a stream is a playlist until it shows otherwise")

    saved = { current: m.current, video: m.videoPlayer, audio: m.audioPlayer, started: m.started, restarts: m.restarts }
    m.untold = NewKeySet()
    m.failureTold = {}
    m.gaveUp = false
    m.loaded = invalid
    m.playRecorded = false
    m.streamFailed = false
    m.sleepEnded = false
    m.randomMode = false
    m.failed = NewFailed()
    m.reloads = []
    m.restarts = 0
    m.started = []
    m.quality = { url: "", kbps: 0 }
    m.loadTimer = {}
    resetPlaylistLinks()
    m.videoPlayer = streamPlayer()
    m.audioPlayer = streamPlayer()

    ' A station of your own behind an address that doesn't say what it is: no kind is told, so a playlist plays.
    m.current = { id: "own", name: "Own", url: "http://radio.example/hls", isRadio: true, codec: "" }
    real_startCurrentStream()
    check(m.audioPlayer.content.url = "http://radio.example/hls" and m.audioPlayer.content.streamFormat = "", "an own station with nothing known is handed over with no kind told")
    check(m.loaded.link = "http://radio.example/hls" and m.audioPlayer.control = "play", "and is what the player now holds")

    ' A station listed as MP3 that isn't: the Roku ends it at once without an error. Loaded again with no kind told.
    m.current = { id: "st", name: "Station", url: "http://radio.example/live", isRadio: true, codec: "MP3" }
    real_startCurrentStream()
    check(m.audioPlayer.content.streamFormat = "mp3", "a station listed as MP3 is told as MP3 first")
    ' An end with no error has no code of its own: the one the player still holds from before says nothing.
    m.audioPlayer.state = "finished"
    m.audioPlayer.errorCode = -1
    onAudioState()
    check(m.restarts = 1 and not m.streamFailed and not m.failed.urls.DoesExist("http://radio.example/live"), "turned down as MP3 before it played: loaded again, not failed")
    m.audioPlayer.errorCode = 0
    real_startCurrentStream()
    check(m.audioPlayer.content.streamFormat = "", "this time with no kind told")
    m.audioPlayer.state = "playing"
    onAudioState()
    m.playRecorded = false
    real_startCurrentStream()
    check(m.audioPlayer.content.streamFormat = "", "and so at once the next time it is tuned in")
    ' Turned down with no kind told too: it has failed, and is no longer remembered.
    m.audioPlayer.state = "error"
    m.audioPlayer.errorCode = -5
    onAudioState()
    check(m.restarts = 1 and m.streamFailed and m.failed.urls.DoesExist("http://radio.example/live"), "turned down with no kind told as well: failed")
    m.audioPlayer.state = "finished"
    onAudioState()
    m.streamFailed = false
    real_startCurrentStream()
    check(m.audioPlayer.content.streamFormat = "mp3", "and told as the directory says again the next time")

    ' Turned down with an error instead: the failure's second report, which comes after the new start, is left out.
    m.failed = NewFailed()
    m.restarts = 0
    m.untold = NewKeySet()
    real_startCurrentStream()
    m.audioPlayer.state = "error"
    m.audioPlayer.errorCode = -5
    onAudioState()
    real_startCurrentStream()
    m.audioPlayer.state = "finished"
    onAudioState()
    check(m.restarts = 1 and not m.streamFailed and m.untold.DoesExist("http://radio.example/live") and m.audioPlayer.content.streamFormat = "", "a station's failure told twice doesn't undo its second start")
    ' Given up on while loading with no kind told (nothing came): no longer remembered either.
    waitForStream(true)
    onLoadTimeout()
    check(m.streamFailed and m.untold.Count() = 0, "whatever ends the start with no kind told, the address is forgotten")
    m.streamFailed = false
    m.failed = NewFailed()
    ' FLAC has to be told: telling none can't help, so it isn't tried.
    m.current = { id: "fl", name: "Lossless", url: "http://radio.example/lossless", isRadio: true, codec: "FLAC" }
    real_startCurrentStream()
    m.audioPlayer.state = "error"
    m.audioPlayer.errorCode = -5
    onAudioState()
    check(m.audioPlayer.content.streamFormat = "flac" and m.restarts = 1 and m.streamFailed and m.untold.Count() = 0, "a kind the Roku has to be told isn't tried as none")
    m.audioPlayer.state = "finished"
    onAudioState()
    m.streamFailed = false
    m.failed = NewFailed()

    ' TV: a file behind an address that doesn't say so is turned down as a playlist, then plays with no kind told.
    m.failed = NewFailed()
    m.restarts = 0
    m.current = { id: "T.us", name: "T", url: "http://tv.example/play/a01", isRadio: false }
    real_startCurrentStream()
    check(m.videoPlayer.content.streamFormat = "hls" and m.videoPlayer.agent = "http://tv.example/play/a01", "a channel is a playlist first")
    m.videoPlayer.state = "error"
    m.videoPlayer.errorCode = -3
    onVideoState()
    check(m.restarts = 1 and not m.streamFailed, "not a playlist after all: loaded again")
    real_startCurrentStream()
    check(m.videoPlayer.content.streamFormat = "", "with no kind told")
    ' The failure's second report, which comes after that start, isn't taken for the new start.
    m.videoPlayer.state = "finished"
    onVideoState()
    check(m.restarts = 1 and not m.streamFailed and m.untold.DoesExist("http://tv.example/play/a01"), "the first failure's second report leaves the new start alone")
    ' What no kind would help: the server's own refusal, a timeout, WorldTV's own giving up, an address that says HLS,
    ' and a stream that has played.
    for each code in [-1, -2]
        m.untold = NewKeySet()
        m.streamFailed = false
        m.restarts = 0
        real_startCurrentStream()
        m.videoPlayer.state = "error"
        m.videoPlayer.errorCode = code
        onVideoState()
        check(m.restarts = 0 and m.streamFailed and m.untold.Count() = 0, "the Roku's error " + code.ToStr() + " isn't about the kind: failed at once")
        m.videoPlayer.state = "finished"
        onVideoState()
    end for
    m.streamFailed = false
    real_startCurrentStream()
    m.videoPlayer.errorCode = -3
    waitForStream(true)
    onLoadTimeout()
    check(m.restarts = 0 and m.streamFailed and m.untold.Count() = 0 and not m.gaveUp, "a stream WorldTV gave up on itself isn't tried as another kind")
    m.streamFailed = false
    m.failed = NewFailed()
    m.current = { id: "H.us", name: "H", url: "http://tv.example/live/index.m3u8?t=1", isRadio: false }
    real_startCurrentStream()
    m.videoPlayer.state = "error"
    onVideoState()
    check(m.restarts = 0 and m.streamFailed and m.loaded.sure, "an address that says it is HLS is taken at its word")
    m.videoPlayer.state = "finished"
    onVideoState()
    m.streamFailed = false
    m.current = { id: "P.us", name: "P", url: "http://tv.example/play/p", isRadio: false }
    real_startCurrentStream()
    m.playRecorded = true
    m.reloads = [nowEpoch(), nowEpoch(), nowEpoch()]
    m.videoPlayer.state = "error"
    onVideoState()
    check(m.restarts = 0 and m.streamFailed and m.untold.Count() = 0, "a stream that has played isn't guessed about")
    m.videoPlayer.state = "finished"
    onVideoState()

    ' A failure told twice: another stream of the channel is started on the first report, and the second, which
    ' comes after that start, must not pass it over.
    trio = { id: "Trio.us", name: "Trio", url: "http://t.example/1.m3u8", isRadio: false, streams: [{ url: "http://t.example/1.m3u8" }, { url: "http://t.example/2.m3u8" }, { url: "http://t.example/3.m3u8" }] }
    m.failed = NewFailed()
    m.reloads = []
    m.playRecorded = false
    m.playCounted = false
    m.streamFailed = false
    m.restarts = 0
    m.triedStreams = NewKeySet()
    m.playingSince = invalid
    m.current = withStream(trio, 0)
    m.triedStreams[m.current.url] = true
    real_startCurrentStream()
    m.videoPlayer.state = "error"
    m.videoPlayer.errorCode = -1
    onVideoState()
    check(m.current.url = "http://t.example/2.m3u8" and m.restarts = 1, "a failing stream moves on to the channel's next one")
    m.videoPlayer.state = "finished"
    onVideoState()
    check(m.current.url = "http://t.example/2.m3u8" and m.restarts = 1, "the failure's second report doesn't pass that stream over")
    check(not m.failed.urls.DoesExist("http://t.example/2.m3u8") and m.failed.urls.DoesExist("http://t.example/1.m3u8"), "nor mark it as failing: only the first is")
    m.videoPlayer.state = "buffering"
    onVideoState()
    m.videoPlayer.state = "finished"
    onVideoState()
    check(m.current.url = "http://t.example/3.m3u8", "an end the Roku tells alone, after loading, is that stream's own")
    ' Read a moment late, the player's state says "finished" both times: the reports themselves tell them apart.
    m.failed = NewFailed()
    m.triedStreams = NewKeySet()
    m.streamFailed = false
    m.current = withStream(trio, 0)
    m.triedStreams[m.current.url] = true
    real_startCurrentStream()
    m.videoPlayer.state = "buffering"
    onVideoState(reportOf("buffering"))
    m.videoPlayer.state = "finished"
    m.videoPlayer.errorCode = -1
    onVideoState(reportOf("error"))
    onVideoState(reportOf("finished"))
    check(m.current.url = "http://t.example/2.m3u8" and not m.failed.urls.DoesExist("http://t.example/2.m3u8"), "both reports read late still count as one failure")
    check(not toldTwice("audio", "finished") and not toldTwice("audio", "error") and toldTwice("audio", "finished") and not toldTwice("audio", "finished"), "only a finished right after an error is the same failure again")
    ' Read a moment late, the second report can still say "error": the same failure all the same, and the one after it isn't.
    check(not toldTwice("audio", "error") and toldTwice("audio", "error") and not toldTwice("audio", "error") and toldTwice("audio", "finished"), "nor is it handled twice when it reads as an error again")
    check(not toldTwice("audio", "error") and not toldTwice("audio", "buffering") and not toldTwice("audio", "finished"), "a failure after loading is the next stream's own")
    check(not toldTwice("video", "error") and not toldTwice("audio", "finished") and toldTwice("video", "finished"), "each player's reports are its own")

    ' A playlist link (.m3u, .pls) is read before anything is handed to the player: the time a stream gets to load
    ' doesn't run meanwhile (reading has its own, longer limit), and the player holds nothing of this station.
    m.current = { id: "L", name: "Linked", url: "http://r.example/list.m3u", isRadio: true, codec: "" }
    m.started = []
    m.streamFailed = false
    real_startCurrentStream()
    check(m.started.Count() = 1 and m.started[0].req = "resolve" and m.started[0].param = "http://r.example/list.m3u", "a playlist link is read first")
    check(not m.waiting and m.loadTimer.control = "stop", "the stream's time to load doesn't run while its link is read")
    check(m.loaded = invalid, "and the player holds nothing of this station yet")
    ' What the player tells meanwhile is about the station before.
    for each st in ["error", "buffering", "playing"]
        m.audioPlayer.state = st
        onAudioState()
    end for
    check(not m.streamFailed and not m.waiting and not m.playRecorded, "a report while the link is read isn't taken for this station")
    m.audioPlayer.state = "stopped"
    onAudioState()
    real_startCurrentStream({ hls: true, url: "http://r.example/inner" })
    check(m.waiting and m.loadTimer.control = "start" and m.loaded.link = "http://r.example/inner", "it starts once the stream in it is handed over")
    check(m.audioPlayer.content.streamFormat = "hls" and m.loaded.sure, "a link read as HLS is told as HLS")
    ' A link that couldn't be read is tried as it is, once: not read a second time when the player turns it down.
    m.current = { id: "L2", name: "Unread", url: "http://r.example/gone.m3u", isRadio: true, codec: "MP3" }
    m.restarts = 0
    real_startCurrentStream({ hls: false, url: "" })
    check(m.audioPlayer.content.url = "http://r.example/gone.m3u" and m.audioPlayer.content.streamFormat = "mp3", "a link that couldn't be read is handed over as it is")
    m.audioPlayer.state = "finished"
    onAudioState()
    check(m.restarts = 0 and m.streamFailed and m.untold.Count() = 0, "and has failed when the player turns it down")

    waitForStream(false)
    m.current = saved.current
    m.videoPlayer = saved.video
    m.audioPlayer = saved.audio
    m.started = saved.started
    m.restarts = saved.restarts
    m.loaded = invalid
    m.untold = NewKeySet()
    m.failureTold = {}
    m.streamFailed = false
    m.playRecorded = false
    m.playCounted = false
    m.reloads = []
    m.failed = NewFailed()
    m.stats = NewStats()
    m.recents = []
    m.pendingSaves = {}
end sub

'' A report as the Roku hands it to the scene.
function reportOf(st as String) as Object
    return { told: st, getData: function() as String
            return m.told
        end function }
end function

' A player: it keeps what it is handed and told.
function streamPlayer() as Object
    return { state: "none", errorCode: 0, agent: "", setHttpAgent: sub(agent as Object)
            m.agent = agent.for
        end sub }
end function

' The headers a stream is asked with aren't looked at here: only whose they are.
function streamAgent(c as Object) as Object
    return { for: c.url }
end function
