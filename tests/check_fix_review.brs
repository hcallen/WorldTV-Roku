
' Fixes from the review of 2026-12-28 (streamPlayer and reportOf are check_fix_streams.brs's, freshGroups and groupTv
' check_feat_groups.brs's, asciiBytes check_fetch.brs's).
sub checkReviewOf28()
    checkTimesTranslated()
    checkCountryGenre()
    checkLateReports()
    checkEndingBeforeCodec()
    checkRemovedWhilePlaying()
    checkSearchHidesFailed()
    checkCutTitles()
    checkOldLanguageList()
    checkWatchShares()
    checkHealthWords()
    checkSwitchedMarker()
    checkDayLetters()
    checkSearchHighlight()
    checkCountsKnown()
    checkEmptyInPrime()
    checkPickerOnCountry()
    checkExpiredSaved()
    checkMessageLanguage()
    checkOnlyWhatChanged()
end sub

sub freshPlayers()
    m.failed = NewFailed()
    m.untold = NewKeySet()
    m.triedStreams = NewKeySet()
    m.failureTold = {}
    m.reloads = []
    m.restarts = 0
    m.gaveUp = false
    m.streamFailed = false
    m.playRecorded = false
    m.playCounted = false
    m.sleepEnded = false
    m.randomMode = false
    m.playingSince = invalid
    m.quality = { url: "", kbps: 0 }
    m.loadTimer = {}
    m.videoPlayer = streamPlayer()
    m.audioPlayer = streamPlayer()
end sub

' The Roku's reports read late, all at once: the player's state already says "finished" for each of them.
sub checkLateReports()
    saved = { current: m.current, video: m.videoPlayer, audio: m.audioPlayer, started: m.started, restarts: m.restarts }
    trio = { id: "Trio.us", name: "Trio", url: "http://t.example/1.m3u8", isRadio: false, streams: [{ url: "http://t.example/1.m3u8" }, { url: "http://t.example/2.m3u8" }, { url: "http://t.example/3.m3u8" }] }
    freshPlayers()
    m.current = withStream(trio, 0)
    m.triedStreams[m.current.url] = true
    m.freezeTimer.control = "start"
    real_startCurrentStream()
    check(m.freezeTimer.control = "stop", "a stream that stood still isn't watched on under the next one's name")
    m.videoPlayer.state = "finished"
    m.videoPlayer.errorCode = -1
    for each told in ["buffering", "error", "finished"]
        onVideoState(reportOf(told))
    end for
    check(m.current.url = "http://t.example/2.m3u8" and m.restarts = 1, "loading, failure and its second report, all read late, are one failure: " + m.current.url)
    check(m.failed.urls.DoesExist("http://t.example/1.m3u8") and not m.failed.urls.DoesExist("http://t.example/2.m3u8"), "of the first stream, not of the next one")

    ' The server's refusal and a timeout aren't about the kind of stream, however late they are read.
    for each code in [-1, -2]
        freshPlayers()
        m.current = { id: "Q.us", name: "Q", url: "http://tv.example/play/q", isRadio: false }
        real_startCurrentStream()
        m.videoPlayer.state = "finished"
        m.videoPlayer.errorCode = code
        onVideoState(reportOf("error"))
        check(m.restarts = 0 and m.streamFailed and m.untold.Count() = 0, "error " + code.ToStr() + " read late isn't tried as another kind")
    end for
    freshPlayers()
    m.current = { id: "st", name: "Station", url: "http://radio.example/live", isRadio: true, codec: "MP3" }
    real_startCurrentStream()
    m.audioPlayer.state = "finished"
    m.audioPlayer.errorCode = -1
    onAudioState(reportOf("error"))
    check(m.restarts = 0 and m.streamFailed, "nor for a station")

    ' A channel changed while the last one's failure still waits to be read: the player loads the new one already.
    freshPlayers()
    m.current = { id: "N.us", name: "N", url: "http://tv.example/new.m3u8", isRadio: false }
    real_startCurrentStream()
    m.videoPlayer.state = "buffering"
    onVideoState(reportOf("error"))
    onVideoState(reportOf("finished"))
    check(not m.streamFailed and m.restarts = 0 and not m.failed.urls.DoesExist("http://tv.example/new.m3u8"), "an old failure isn't taken for a channel that loads")
    onVideoState(reportOf("playing"))
    check(not m.playRecorded, "nor is an old start")

    waitForStream(false)
    freshPlayers()
    m.current = saved.current
    m.videoPlayer = saved.video
    m.audioPlayer = saved.audio
    m.started = saved.started
    m.restarts = saved.restarts
    m.loaded = invalid
    m.stats = NewStats()
    m.recents = []
    m.pendingSaves = {}
end sub

sub checkEndingBeforeCodec()
    check(guessAudioFormat("http://r.example/live.mp3", "FLAC") = "mp3" and guessAudioFormat("http://r.example/live.mp3", "HLS") = "mp3", "an MP3 link listed as something else")
    check(guessAudioFormat("http://r.example/live.flac", "AAC") = "flac" and guessAudioFormat("http://r.example/live.flac", "HLS") = "flac" and guessAudioFormat("http://r.example/live.wma", "MP3") = "wma", "a FLAC or WMA link too")
    ' Told "aac" the Roku plays MP3 as well, told "mp3" it waits for good on AAC.
    check(guessAudioFormat("http://r.example/live.mp3", "AAC+") = "aac", "an MP3 link listed as AAC plays either way")
    check(guessAudioFormat("http://r.example/live", "HLS") = "hls" and guessAudioFormat("http://r.example/live", "WMA") = "wma", "without an ending the directory says it")
end sub

' A channel taken out of the group that plays: surfing passes it over.
sub checkRemovedWhilePlaying()
    freshGroups([tvGroup("Mix", [groupTv("A"), groupTv("B"), groupTv("C")]), tvGroup("Other", [groupTv("A"), groupTv("B"), groupTv("C")])])
    openSavedGroup(0)
    m.playlist = m.shownChannels
    m.playIndex = 0
    m.current = m.shownChannels[0]
    toggleFavorite(groupTv("B"), 0)
    check(nameList(m.playlist) = "A,C" and m.playIndex = 0, "a channel taken out isn't surfed to: " + nameList(m.playlist))
    ' What plays taken out itself: it keeps its place, so what comes next stays the same.
    m.playIndex = 1
    m.current = m.playlist[1]
    toggleFavorite(groupTv("C"), 0)
    check(nameList(m.shownChannels) = "A" and nameList(m.playlist) = "A,C" and m.playIndex = 1, "what plays keeps its place: " + nameList(m.playlist))
    toggleFavorite(groupTv("D"), 0)
    check(nameList(m.playlist) = nameList(m.shownChannels).Replace("A", "A,C") and m.playlist[m.playIndex].name = "C", "and a channel added after that joins: " + nameList(m.playlist))
    checkSurfedOnAfter()
    ' The same channels from another group stay as they are.
    freshGroups([tvGroup("Mix", [groupTv("A")]), tvGroup("Other", [groupTv("A"), groupTv("B"), groupTv("C")])])
    openSavedGroup(0)
    m.playlist = [groupTv("A"), groupTv("C"), groupTv("D")]
    m.playIndex = 1
    m.surfGone = invalid
    openSavedGroup(1)
    toggleFavorite(groupTv("A"), 1)
    check(m.playlist.Count() = 3 and m.playlist[m.playIndex].name = "C", "another group's change is its own")
    m.current = invalid
    m.playlist = []
    m.playIndex = -1
end sub

' playChannel, as far as the list surfed in goes (suite_playing.brs has the real one).
sub surfTo(list as Object, idx as Integer)
    m.playlist = list
    m.playIndex = idx
    m.current = list[idx]
end sub

' What played was taken out of its group, then the next one surfed to: the group's list is still the one surfed in.
sub checkSurfedOnAfter()
    freshGroups([tvGroup("Mix", [groupTv("A"), groupTv("P"), groupTv("B"), groupTv("C")])])
    freshPlayers()
    openSavedGroup(0)
    m.surfGone = invalid
    surfTo(m.shownChannels, 1)
    toggleFavorite(groupTv("P"), 0)
    check(nameList(m.playlist) = "A,P,B,C" and nameList(m.shownChannels) = "A,B,C", "P keeps its place while it plays: " + nameList(m.playlist))
    surfTo(m.playlist, 2)
    check(m.current.name = "B" and m.playIndex = 2, "B comes next")
    m.channelList.jumpToItem = -1
    showPlayingRow()
    check(m.channelList.jumpToItem = 1 + rowsAbove(), "back in the list, B is highlighted where it is there")
    toggleFavorite(groupTv("E"), 0)
    check(nameList(m.playlist) = nameList(m.shownChannels) and FavoriteIn(m.playlist, groupTv("E")) and not FavoriteIn(m.playlist, groupTv("P")), "one added is surfed to, P no more: " + nameList(m.playlist))
    check(m.playlist[m.playIndex].name = "B" and m.surfGone = invalid, "from B on")
    ' P again, then B, each taken out while it plays: only B's place is kept.
    freshGroups([tvGroup("Mix", [groupTv("A"), groupTv("P"), groupTv("B"), groupTv("C")])])
    openSavedGroup(0)
    m.surfGone = invalid
    surfTo(m.shownChannels, 1)
    toggleFavorite(groupTv("P"), 0)
    surfTo(m.playlist, 2)
    toggleFavorite(groupTv("B"), 0)
    check(nameList(m.playlist) = "A,B,C" and m.playIndex = 1, "B between A and C: " + nameList(m.playlist))
    ' Only P was in it: another group opened with P in it is surfed in from then on, as it is.
    m.playlist = [groupTv("P")]
    m.playIndex = 0
    m.current = m.playlist[0]
    m.surfGone = m.current
    m.shownChannels = [groupTv("A"), groupTv("P")]
    joinList()
    check(m.playIndex = 1 and m.surfGone = invalid and nameList(groupInPlaylist()) = "A,P", "the whole of the other group: " + nameList(groupInPlaylist()))
    ' A channel saved whole, then one of its streams in its place.
    q = groupTv("Q")
    q.tied = true
    check(placeInGroup([groupTv("A"), q], groupTv("Q")) = 1, "the stream saved is the channel that plays")
    check(placeInGroup([groupTv("A"), groupTv("Q")], { id: q.id, name: "Q", url: "http://other.example/", isRadio: false, tied: true }) = -1, "but one stream isn't another")
    m.current = invalid
end sub

' Hide failed: of a channel's saved streams, search shows one that works.
sub checkSearchHidesFailed()
    freshGroups([])
    m.failed = NewFailed()
    MarkFailed(m.failed, "http://s.example/1", true)
    m.favorites = []
    for i = 1 to 2
        m.favorites.Push({ id: "Saved.us", name: "Saved", url: "http://s.example/" + i.ToStr(), tied: true, meta: "US", group: "", country: "US", isRadio: false })
    end for
    m.recents = []
    m.customs = []
    m.countryAllChannels = []
    m.radioMode = false
    m.lastTvCountry = "ALL"
    SaveSetting("hideFailed", "off")
    runSearch("saved")
    check(m.shownChannels.Count() = 1 and m.shownChannels[0].url = "http://s.example/1", "one row for a channel's saved streams")
    SaveSetting("hideFailed", "on")
    reapplyCurrentListSettings()
    check(m.shownChannels.Count() = 1 and m.shownChannels[0].url = "http://s.example/2", "with Hide failed, the one that works")
    MarkFailed(m.failed, "http://s.example/2", true)
    reapplyCurrentListSettings()
    check(m.shownChannels.Count() = 0, "none when none works")
    SaveSetting("hideFailed", "off")
    m.failed = NewFailed()
    m.favorites = []
end sub

' A read that ended before a title was whole says nothing: it failed, and the station is asked again.
sub checkCutTitles()
    nl = Chr(13) + Chr(10)
    titles = ReplyHead(asciiBytes("HTTP/1.0 200 OK" + nl + "Icy-MetaInt: 16000" + nl + nl))
    none = ReplyHead(asciiBytes("HTTP/1.0 200 OK" + nl + "Content-Type: audio/mpeg" + nl + nl))
    check(titles.ok and titles.titles and not none.titles, "a stream says in its answer that it sends titles")
    check(SocketAnswer(titles, "", false).cut and not SocketAnswer(titles, "Demo", true).cut, "cut short before its title, or read whole")
    check(not SocketAnswer(none, "", false).cut, "a stream without titles has nothing to wait for")
    check(SocketAnswer(invalid, "", false) = invalid, "no answer at all")
    m.plainRequests = 0
    m.cutTitle = true
    m.rangeUrl = ""
    r = fetchAs("now_playing", "http://ice.example/a", NewKeySet())
    check(r.failed = true and r.items[0] = "" and m.rangeUrl = "", "a title cut short is a failed read, not a station without titles")
    m.cutTitle = false
end sub

' The language's list couldn't be updated: the saved one filters, says so, and is asked for again.
sub checkOldLanguageList()
    freshGroups([])
    SaveSetting("broadcastLang", "es")
    resetTvLangIndex()
    m.radioMode = false
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    m.rawCountryItems = [{ name: "Uno", url: "u1", country: "US", meta: "" }, { name: "Dos", url: "u2", country: "US", meta: "" }]
    m.started = []
    ensureTvLangIndex()
    m.langToken = 90
    m.message = ""
    acceptResult({ token: 90, requestType: "tv_lang_index", ok: true, old: true, items: ["u1"] }, false)
    check(nameList(m.shownChannels) = "Uno" and m.message = "Couldn't update this list. Showing the saved one.", "the saved list filters, and a message says so")
    ensureTvLangIndex()
    check(m.started.Count() = 2 and m.tvLangUrls <> invalid, "the next list opened asks again, still filtered meanwhile")
    m.langToken = 91
    m.shownChannels = []
    acceptResult({ token: 91, requestType: "tv_lang_index", ok: true, old: true, items: ["u1"] }, false)
    check(m.shownChannels.Count() = 0, "the same saved list again changes nothing on screen")
    ' No answer at all: the saved list goes on filtering, in a search too.
    m.langToken = 93
    acceptResult({ token: 93, requestType: "tv_lang_index", ok: false, error: "No answer", items: [] }, false)
    m.activeGroupType = "search"
    m.searchLanguageFailed = false
    m.langToken = 94
    acceptResult({ token: 94, requestType: "tv_lang_index", ok: false, error: "No answer", items: [] }, false)
    check(m.tvLangUrls <> invalid and m.searchLanguageFailed = false and m.message = "No answer", "a search stays as it is, and says why")
    m.activeGroupType = "tv_country"
    m.langToken = 92
    acceptResult({ token: 92, requestType: "tv_lang_index", ok: true, items: ["u1", "u2"] }, false)
    check(nameList(m.shownChannels) = "Dos,Uno", "the new one filters when it comes: " + nameList(m.shownChannels))
    ensureTvLangIndex()
    check(m.started.Count() = 2, "and isn't asked for again")
    SaveSetting("broadcastLang", "any")
    resetTvLangIndex()
    m.rawCountryItems = []
end sub

' 59 seconds of one channel, then one of another, again and again: the minutes are the first one's.
sub checkWatchShares()
    m.watchClock = invalid
    m.watchDirtyMins = 0
    m.stats = NewStats()
    resetWatchTime()
    a = { id: "A.us", name: "A", url: "a", isRadio: false }
    b = { id: "B.us", name: "B", url: "b", isRadio: false }
    RecordChannelPlay(m.stats, a)
    RecordChannelPlay(m.stats, b)
    for i = 1 to 4
        for each c in [a, b]
            m.current = c
            trackWatch(true)
            m.watchClock = { ms: iifInt(c.id = "A.us", 59000, 1000), TotalMilliseconds: testElapsed, Mark: testMark }
            trackWatch(false)
        end for
    end for
    ea = StatEntry(m.stats, ChannelKey(a))
    eb = StatEntry(m.stats, ChannelKey(b))
    check(m.stats.tvMins = 4 and ea.mins = 3 and (eb.mins = invalid or eb.mins = 0), "4 minutes of TV: 3 of A's 3:56, none of B's 0:04")
    m.current = invalid
    m.stats = NewStats()
    resetWatchTime()
end sub

' Stream health's word while a link is read, and at the end of a film.
sub checkHealthWords()
    saved = { video: m.videoPlayer, current: m.current }
    m.healthClock = { TotalMilliseconds: function() as Integer
            return 0
        end function }
    for each c in [[invalid, "finished", false, "loading"], [{ link: "x" }, "finished", true, "ended"], [{ link: "x" }, "finished", false, "error"]]
        m.health = newHealth()
        m.current = { id: "F", name: "Film", url: "http://f.example/film.mp4", isRadio: false }
        m.videoPlayer = { state: c[1], content: { url: "http://f.example/film.mp4" }, duration: 100, position: iifInt(c[2], 99, 0) }
        m.loaded = c[0]
        m.waiting = false
        m.streamFailed = (c[0] <> invalid)
        m.playRecorded = c[2]
        check(healthNow(m.videoPlayer) = c[3], "stream health says " + c[3] + ", not " + healthNow(m.videoPlayer))
    end for
    m.streamFailed = false
    m.playRecorded = false
    m.loaded = invalid
    m.videoPlayer = saved.video
    m.current = saved.current
end sub

' Another stream of the channel: the row marked as playing is that stream's.
sub checkSwitchedMarker()
    freshGroups([])
    freshPlayers()
    duo = { id: "Duo.us", name: "Duo", url: "http://d.example/1", isRadio: false, streams: [{ url: "http://d.example/1" }, { url: "http://d.example/2" }] }
    m.current = withStream(duo, 0)
    refreshPlayingMarker()
    check(m.markedUrl = "http://d.example/1", "the first stream's row is marked")
    switchStream(1)
    check(m.markedUrl = "http://d.example/2", "then the one switched to")
    m.current = invalid
    refreshPlayingMarker()
end sub

' The bars' letters, also with a clock not set yet (January 1970).
sub checkDayLetters()
    none = []
    for i = 0 to 27
        none.Push(0)
    end for
    m.statBars = { kids: [], getChildCount: function() as Integer
            return m.kids.Count()
        end function, getChild: testBarAt }
    for i = 0 to 13
        m.statBars.kids.Push({ parts: [{ text: "" }, { translation: [0, 0], height: 0, visible: false }, { translation: [0, 0], height: 0, visible: false }], getChild: testBarPart })
    end for
    m.statMarkMid = { text: "" }
    m.statMarkTop = { text: "" }
    ' Day 0 was a Thursday, and so was day 20804 (17 December 2026).
    for each day in [0, 20804]
        showDayBars(none, day)
        check(m.statBars.kids[13].parts[0].text = "T" and m.statBars.kids[12].parts[0].text = "W" and m.statBars.kids[0].parts[0].text = "F", "a Thursday last, a Friday first: day " + day.ToStr())
    end for
end sub

function testBarAt(i as Integer) as Object
    return m.kids[i]
end function

function testBarPart(i as Integer) as Object
    return m.parts[i]
end function

' A search's rows made again: the highlight stays on its row, and leaves a list left empty.
sub checkSearchHighlight()
    freshGroups([])
    m.radioMode = true
    m.lastRadioCountry = "ALL"
    m.activeGroupType = "search"
    m.searchCountriesMatched = []
    m.searchLanguageFailed = false
    m.focusListWhenLoaded = false
    m.listError = ""
    m.searchWait = ""
    fav = { id: "z", name: "Zed", url: "z", isRadio: true, country: "US", meta: "" }
    m.searchLocalMatches = [{ id: "y", name: "Yes", url: "y", isRadio: true, country: "US", meta: "" }, fav]
    m.directoryResults = []
    renderDirectoryResults()
    m.channelList = { itemFocused: 1, jumpToItem: -1, hasFocus: listFocused, setFocus: sub(on as Boolean)
        end sub }
    m.directoryCache = []
    m.listToken = 70
    m.listTask = {}
    m.searchLocalMatches.Unshift({ id: "a", name: "Abe", url: "a", isRadio: true, country: "US", meta: "" })
    acceptResult({ token: 70, requestType: "radio_search", param: "q", ok: true, items: [] }, false)
    check(nameList(m.shownChannels) = "Abe,Yes,Zed" and m.channelList.jumpToItem = 2, "a row that moved down keeps the highlight")
    m.focusedMenu = false
    m.searchLocalMatches = []
    m.channelList.itemFocused = 0
    m.listToken = 71
    m.listTask = {}
    acceptResult({ token: 71, requestType: "radio_search", param: "q", ok: true, items: [] }, false)
    check(m.shownChannels.Count() = 0 and m.focusedMenu, "an empty list gives the highlight to the menu")
    check(m.emptyMsg = "No stations found.", "a radio search without results speaks of stations")
    m.radioMode = false
    m.listTask = invalid
end sub

' A country whose filters leave nothing: 0, not "unknown". While the language's addresses load, unknown.
sub checkCountsKnown()
    freshGroups([])
    m.radioMode = false
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    m.lastTvCountry = "US"
    categories = m.tvCategories
    m.tvCategories = [{ id: "news", name: "News" }, { id: "music", name: "Music" }]
    m.keptCounts = {}
    m.tvLangUrls = invalid
    m.tvLangCode = ""
    m.rawCountryItems = [{ id: "G.us", name: "G", url: "g", country: "US", meta: "", group: "News", geoBlocked: true, isRadio: false }]
    SaveSetting("hideGeo", "on")
    m.countryPickerItems = []
    addCategoryItems("any")
    check(m.countryPickerItems.Count() = 1 and m.countryPickerItems[0].meta = "0", "nothing left by the filters: only All, with 0")
    SaveSetting("hideGeo", "off")
    for each kind in ["tv_country", "search"]
        m.activeGroupType = kind
        m.tvLangCode = "es"
        m.tvLangUrls = invalid
        m.countryPickerItems = []
        addCategoryItems("any")
        check(m.countryPickerItems.Count() > 1 and m.countryPickerItems[0].meta = "", "unknown until the language's addresses come: " + kind)
    end for
    m.tvLangCode = ""

    ' A failed stream whose time is over counts again, also with counts kept.
    m.activeGroupType = "tv_country"
    m.rawCountryItems[0].geoBlocked = false
    SaveSetting("hideFailed", "on")
    SaveSetting("skipFailedDays", "7")
    m.failed = NewFailed()
    MarkFailed(m.failed, "g", true)
    check(categoryCounts().all = 0, "a failed stream isn't counted")
    m.failed.urls["g"] = FailedHour() - 8 * 24
    check(categoryCounts().all = 1, "a week later it is")
    m.failed = NewFailed()
    SaveSetting("hideFailed", "off")
    m.rawCountryItems = []
    m.keptCounts = {}
    m.tvCategories = categories
end sub

' Prime time on, and the country is in it: what empties its list is something else.
sub checkEmptyInPrime()
    freshGroups([])
    saved = m.prime
    m.radioMode = false
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    m.lastTvCountry = "US"
    m.tvLangCode = ""
    m.tvLangUrls = invalid
    m.rawCountryItems = [{ id: "G.us", name: "G", url: "g", country: "US", meta: "", group: "News", geoBlocked: true, isRadio: false }]
    SaveSetting("primeOnly", "on")
    SaveSetting("hideGeo", "on")
    m.prime = { codes: { US: true }, key: "US", until: 2147483647 }
    reapplyCurrentCountryFilter()
    check(m.emptyMsg = "No channels found.", "in prime time, prime time isn't the reason: " + m.emptyMsg)
    m.prime = { codes: {}, key: "", until: 2147483647 }
    reapplyCurrentCountryFilter()
    check(m.emptyMsg = "No channels from countries in prime time now.", "out of it, it is")
    ' The categories' counts follow prime time while their list is open.
    m.countryOverlay = { visible: true }
    m.pickerLetters = true
    m.countryPickerMode = "category"
    check(primeShows(), "an open list of categories follows prime time")
    m.pickerLetters = false
    m.countryPickerMode = "lang"
    check(not primeShows(), "a list of choices doesn't")
    SaveSetting("primeOnly", "off")
    m.pickerLetters = true
    m.countryPickerMode = "category"
    check(not primeShows(), "nor do categories with Prime time off")
    m.countryOverlay = { visible: false }
    SaveSetting("hideGeo", "off")
    m.prime = saved
    m.rawCountryItems = []
end sub

' The countries come while their list is open with one row: the highlight is on the country in use.
sub checkPickerOnCountry()
    freshBrowse()
    top = m.top
    m.top = { dialog: invalid, nodes: {}, findNode: function(id as String) as Object
            if m.nodes[id] = invalid then m.nodes[id] = {}
            return m.nodes[id]
        end function }
    m.radioMode = false
    m.lastTvCountry = "PE"
    m.tvCountries = []
    m.tvCounts = invalid
    m.tvCountriesTask = invalid
    m.countryOverlay = { visible: false }
    m.countryPickerList = { itemFocused: 0, jumpToItem: -1, setFocus: sub(on as Boolean)
        end sub }
    openCountryPicker("browse")
    m.tvCountries = [{ code: "FR", name: "France" }, { code: "PE", name: "Peru" }]
    fillCountryPicker(false)
    check(m.countryPickerItems.Count() = 3 and m.countryPickerList.jumpToItem = 2, "on the country in use, not on All countries")
    m.countryOverlay.visible = false
    m.tvCountries = []
    m.lastTvCountry = "ALL"
    m.top = top
end sub

' Failed streams whose time is over are saved as such: a longer time chosen later doesn't bring them back.
sub checkExpiredSaved()
    freshGroups([])
    m.saveTimer = {}
    m.pendingSaves = {}
    m.failed = NewFailed()
    MarkFailed(m.failed, "old", true)
    m.failed.urls["old"] = FailedHour() - 48
    SaveFailed(m.failed)
    SaveSetting("skipFailedDays", "1")
    check(dropExpiredFailed() and m.pendingSaves.failed = true, "one whose time is over is dropped, to be saved")
    m.savedPlay = invalid
    flushSaves()
    check(LoadFailed().list.Count() = 0, "and is gone from what was saved")
    check(not dropExpiredFailed() and m.pendingSaves.failed <> true, "nothing dropped, nothing saved")
    SaveSetting("skipFailedDays", "7")
end sub

' A station's genre "country" is the music, not a land.
sub checkCountryGenre()
    m.i18nMap = { "Country": "Land", "Country music": "Country-Musik", "Rock": "Rock" }
    check(LocMeta("US  ·  rock / country  ·  MP3") = "United States  ·  Rock / Country-Musik  ·  MP3", "country is the music: " + LocMeta("US  ·  rock / country  ·  MP3"))
    m.i18nMap = invalid
    check(LocMeta("US  ·  country  ·  MP3") = "United States  ·  country  ·  MP3", "in English as the directory has it")
end sub

' Minutes, hours and seconds are written as the menu language does.
sub checkTimesTranslated()
    m.i18nMap = { "{0} min": "{0} mnt", "{0}m": "{0}m", "{0}h": "{0}j", "{0} s": "{0} dtk" }
    check(settingChoices("sleep")[1][1] = "15 mnt" and settingChoices("sleep")[5][0] = "90", "the sleep timer's times: " + settingChoices("sleep")[1][1])
    check(settingChoices("infoSecs")[2][1] = "10 dtk" and settingChoices("stallSecs")[3][1] = "40 dtk" and settingChoices("stallSecs")[3][0] = "40", "seconds in Settings")
    check(longTime(45) = "45 mnt" and longTime(1565) = "26j 5m", "and the times in Stats: " + longTime(1565))
    m.i18nMap = invalid
end sub

' Another menu language: the message where the picture is changes with it.
sub checkMessageLanguage()
    freshBrowse()
    was = m.playerStatus
    m.playerStatus = { text: "", visible: false }
    m.radioStage = { visible: false }
    m.current = { id: "A.us", name: "A", url: "a", isRadio: false, country: "US", meta: "" }
    showPlayerStatus("Paused")
    check(m.playerStatus.text = "Paused", "in English")
    m.i18nMap = { "Paused": "In pausa" }
    refreshLocalizedUi()
    check(m.playerStatus.text = "In pausa", "in the new language: " + m.playerStatus.text)
    m.i18nMap = invalid
    m.current = invalid
    m.playerStatus = was
end sub

' What already is so isn't written, laid out or drawn again.
sub checkOnlyWhatChanged()
    freshGroups([])
    m.radioMode = false
    SaveSetting("lastTvCountry", "US")
    m.lastTvCountry = "US"
    m.registry.flushes = 0
    clearFilters()
    check(m.registry.flushes = 1 and m.lastTvCountry = "ALL" and Setting("lastTvCountry") = "ALL", "Clear is one write")
    check(not m.registry.data.DoesExist("set_broadcastLang") and not m.registry.data.DoesExist("set_primeOnly"), "of what was chosen only")
    clearFilters()
    check(m.registry.flushes = 1, "and none when nothing was")

    ' A redirect without a scheme that has an address in its query is still a relative one.
    u = UrlParts("http://ice.example/a/b")
    check(ResolveLink(u, "live?from=http://x.example/") = "http://ice.example/a/live?from=http://x.example/" and ResolveLink(u, "HTTPS://y.example/z") = "HTTPS://y.example/z", "an address in a query isn't the link's own")

    ' No country of the catalog in prime time: its streams aren't gone through.
    check(CatalogRows({ keys: invalid }, [0], { cat: "any", geo: false, failed: {}, prime: {} }, []).Count() = 0, "nothing in prime time counts nothing")

    ' The filters and the list take the highlight from each other: nothing is laid out again.
    m.laidOut = 0
    m.chipNodes = []
    m.playerStatus = { height: 90, text: "", visible: false }
    m.fullscreen = false
    m.browseLayout = invalid
    for each where in ["list", "chips", "list", "menu", "list"]
        m.listColumn = { translation: "as it was" }
        focusArea(where, { setFocus: sub(on as Boolean)
            end sub })
        if type(m.listColumn.translation) = "roArray" then m.laidOut = m.laidOut + 1
    end for
    check(m.laidOut = 3, "laid out at first and as the menu comes and goes: " + m.laidOut.ToStr())
end sub
