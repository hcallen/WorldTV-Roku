sub Main()
    items = []
    for i = 1 to 40
        items.Push({ id: i.ToStr(), name: "Station", url: "https://example.org/" + i.ToStr(), isRadio: false })
    end for
    restored = ParseJson(StoredList(items))
    check(restored.Count() = 40, "saved lists retain all entries")
    check(ChannelKey(restored[39]) = "tv:40", "preserve channel identity")
    ExpandChannel(restored[0])
    check(restored[0].meta = "", "expand missing fields")
    index = FavoriteIndex(items)
    check(index.DoesExist("tv:40"), "favorite index")
    m.registry = { data: {}, full: false, fail: false, flushes: 0, exists: regExists, read: regRead, write: regWrite, flush: regFlush }
    check(SaveChannelList("favorites", items), "save favorites")
    check(LoadChannelList("favorites").Count() = 40, "favorite round trip")
    check(SaveChannelList("customs", items), "save custom links")
    check(LoadChannelList("customs").Count() = 40, "custom round trip")
    m.registry.full = true
    check(ToggleFavoriteList(items, items[0]) = invalid, "quota error returned")
    m.registry.full = false
    m.registry.fail = true
    check(not SaveChannelList("customs", []), "flush error returned")
    m.registry.fail = false
    check(LoadChannelList("customs").Count() = 40, "rollback failed write")

    m.stats = { tvMins: 0, radioMins: 0, countries: {}, top: [] }
    m.current = restored[0]
    m.failedUrls = {}
    m.recents = []
    m.sleepEnded = false
    m.playRecorded = false
    m.playerStatus = {}
    m.loadTimer = {}
    m.waiting = false
    m.reloads = []
    before = m.registry.flushes
    handlePlayerState("playing")
    handlePlayerState("buffering")
    handlePlayerState("playing")
    check(m.stats.top[0].plays = 1, "one play per tune")
    check(m.registry.flushes = before + 1, "one playback flush")
    check(LoadLastChannel().url = m.current.url, "resume channel")

    m.markedKey = "tv:2"
    m.favoriteKeys = index
    m.rowIndex = { "tv:1": [{}, {}], "tv:2": [{}], "tv:3": [{}] }
    refreshPlayingMarker()
    check(m.rowIndex["tv:1"][1].shortDescriptionLine2 = "fav|play", "duplicate row markers")
    check(m.rowIndex["tv:2"][0].shortDescriptionLine2 = "fav", "previous marker")
    check(m.rowIndex["tv:3"][0].shortDescriptionLine2 = invalid, "unrelated row untouched")

    check(SaveSetting("tvCategory", "sports"), "category setting")
    check(SaveSetting("tvCategory", "any"), "category setting")
    m.radioMode = false
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    m.tvLangCode = ""
    m.listToken = 3
    m.picked = []
    m.directoryCache = []
    pool = [{id: "a", name: "A", group: "Movies", url: "a"}, {id: "b", name: "B", group: "Sports, News", url: "b"}, {id: "c", name: "C", group: "Sports", url: "c"}]
    res = { token: 2, requestType: "tv_country", param: "CA", ok: true, items: pool }
    m.rawCountryItems = []
    acceptResult(res, false)
    check(m.rawCountryItems.Count() = 0, "ignore a list that was left")
    res.token = 3
    acceptResult(res, false)
    check(m.rawCountryItems.Count() = 3 and m.shownChannels.Count() = 3, "list shown")
    check(m.directoryCache.Count() = 1, "cache directory")

    ' Random picks from the list on screen, and tries each channel once.
    m.failedUrls = { a: true }
    triggerRandom()
    playRandomFromList(m.playlist)
    playRandomFromList(m.playlist)
    check(m.picked.Count() = 2 and m.picked[0] <> m.picked[1], "random tries each channel once")
    check(m.picked[0] <> "a" and m.picked[1] <> "a", "random skips failed streams")
    m.randomMode = true
    m.sleepEndEpoch = 1
    m.watchDirtyMins = 0
    m.videoPlayer = {}
    m.audioPlayer = {}
    m.sleepTimer = {}
    onSleepTick()
    check(m.sleepEnded and not m.randomMode, "the sleep timer ends random")
    m.sleepEnded = false
    m.failedUrls = {}

    checkCache()
    checkFilters(pool)
    checkSettings()
    m.langToken = 8
    m.tvLangUrls = { active: true }
    acceptResult({ token: 7, requestType: "tv_lang_index", items: [], ok: true }, false)
    check(m.tvLangUrls.active = true, "ignore stale language")

    checkMostPlayed()
    checkPlaylist()
    checkLongList()
    checkStuckStream()
    print "Checks passed"
end sub

sub checkCache()
    check(cacheable("tv_language") and cacheable("radio_genre") and not cacheable("tv_countries") and not cacheable("radio_search"), "what is cached")
    m.activeGroupType = "search"
    m.fullscreen = true
    m.searchCountriesMatched = []
    for n = 1 to 5
        items = []
        items[999] = invalid
        for i = 0 to 999
            items[i] = { id: i.ToStr(), url: i.ToStr(), name: "N" }
        end for
        m.listToken = n
        acceptResult({ token: n, requestType: "tv_country", param: n.ToStr(), ok: true, items: items }, false)
    end for
    check(m.directoryCache.Count() = 3 and m.directoryCache[0].param = "5", "keep the newest lists")
    m.channelList = { jumpToItem: -1 }
    m.rowsBuilt = 1000
    m.showAddRow = false
    m.playIndex = 7
    savedCurrent = m.current
    m.shownCountries = [{}, {}]
    m.current = m.shownChannels[7]
    showPlayingRow()
    check(m.channelList.jumpToItem = 9, "back in the list at the channel playing")
    m.current = { id: "other", url: "other", name: "N" }
    m.channelList.jumpToItem = -1
    showPlayingRow()
    check(m.channelList.jumpToItem = -1, "stay where the list was for a channel from elsewhere")
    m.randomMode = false
    m.current = { id: "x", url: "5", name: "N" }
    m.playlist = [m.current]
    m.playIndex = 0
    joinList()
    check(m.playlist.Count() = 1000 and m.playIndex = 5, "a resumed channel joins its list")
    m.playIndex = 3
    joinList()
    check(m.playIndex = 3, "a list that is playing stays as it is")
    m.current = savedCurrent
    big = []
    for i = 0 to 3500
        big.Push({ id: i.ToStr(), url: i.ToStr(), name: "N" })
    end for
    m.listToken = 9
    acceptResult({ token: 9, requestType: "tv_category", param: "general", ok: true, items: big }, false)
    check(m.directoryCache.Count() = 1 and m.directoryCache[0].param = "general", "a big list is kept alone")
    m.directoryCache = []
    m.activeGroupType = "tv_country"
end sub

sub checkFilters(pool as Object)
    check(inCategory({ isRadio: true, tags: "news,rock,jazz" }, "jazz"), "any genre of a station")
    check(inCategory(pool[1], "news") and not inCategory(pool[0], "sports"), "any category of a channel")
    m.lastRadioCountry = "US"
    m.tvCategories = [{ id: "kids", name: "Kids" }, { id: "movies", name: "Movies" }, { id: "news", name: "News" }, { id: "sports", name: "Sports" }]
    m.radioGenres = [{ id: "jazz", name: "Jazz" }]
    m.rawCountryItems = pool
    SaveSetting("tvCategory", "sports")
    reapplyCurrentCountryFilter()
    check(m.shownChannels.Count() = 2 and m.countryAllChannels.Count() = 3, "category filter")
    m.lastTvCountry = "CA"
    m.countryPickerItems = []
    addCategoryItems("sports")
    list = ""
    for each it in m.countryPickerItems
        list = list + it.id + "=" + it.meta + " "
    end for
    check(list = "any=3 movies=1 news=1 sports=2 ", "categories with their counts: " + list)

    want = browseRequest()
    check(want[0] = "tv_country" and want[1] = "CA", "a country's list")
    m.lastTvCountry = "ALL"
    check(browseRequest()[0] = "tv_category" and browseRequest()[1] = "sports", "a category from every country")
    SaveSetting("tvCategory", "any")
    check(browseRequest()[0] = "", "never the whole TV catalog")
    SaveSetting("broadcastLang", "es")
    check(browseRequest()[0] = "tv_language" and browseRequest()[1] = "spa", "a language from every country")
    m.radioMode = true
    m.lastRadioCountry = "ALL"
    check(browseRequest()[0] = "radio_language", "stations in a language")
    SaveSetting("broadcastLang", "any")
    check(browseRequest()[0] = "radio_popular", "popular stations worldwide")
    SaveSetting("radioGenre", "jazz")
    check(browseRequest()[0] = "radio_genre", "a genre worldwide")
    SaveSetting("radioGenre", "any")
    m.radioMode = false

    m.stats = { tvMins: 0, radioMins: 0, countries: {}, top: [{ key: "tv:c", plays: 5 }], more: [{ key: "tv:b", plays: 2 }] }
    sorted = sortChannels(pool, true)
    check(sorted[0].id = "c" and sorted[1].id = "b" and sorted[2].id = "a", "TV starts with what is played most")
    check(sortChannels(pool)[0].id = "a", "favorites keep their order")
    check(pool[0].id = "a", "sorting leaves the source alone")
end sub

sub checkSettings()
    check(shortTime(45) = "45m" and shortTime(1534) = "25h", "short times")
    m.tvCountries = [{ code: "BO", name: "Bolivia" }]
    m.radioCountries = [{ code: "BO", name: "Bolivia (Plurinational State)" }, { code: "XK", name: "Kosovo" }]
    check(countryName("BO", true) = "Bolivia" and countryName("xk", true) = "Kosovo" and countryName("GB", true) = "United Kingdom", "short country names")
    check(countryName("ZZ", false) = "ZZ" and countryName("ALL", false) = "All countries", "country name fallback")
    m.favorites = []
    m.customs = []
    m.confirmKey = ""
    m.updateState = ""
    m.sleepEndEpoch = 0
    rows = 0
    for each sec in settingsSections()
        for each key in sec.rows
            rows = rows + 1
            check(settingTitle(key) <> "" and settingAbout(key) <> "", "texts of " + key)
            choices = settingChoices(key)
            known = (choices.Count() = 0)
            for each v in choices
                if v[0] = settingValue(key) then known = true
            end for
            check(known, "the default of " + key + " can be chosen")
            check(choices.Count() <> 1, "choices of " + key)
        end for
    end for
    check(rows = 18, "every setting is listed")
    check(settingLabel("hideGeo") = "Off" and settingLabel("startMode") = "Where you left off  >", "setting labels")
    SaveSetting("infoSecs", "8")
    check(settingLabel("infoSecs") = "8 s  >", "a value from an older version")
    SaveSetting("infoSecs", "5")
    check(settingLabel("clearFavs") = "", "nothing to clear")
    m.favorites = [{}]
    check(settingLabel("clearFavs") = "Clear", "something to clear")
    m.confirmKey = "clearFavs"
    check(settingLabel("clearFavs") = "Press OK again", "clearing asks first")
    m.confirmKey = ""
    check(isNewerVersion("1.1.10", "1.1.9") and isNewerVersion("0.5", "0.4.9"), "newer version")
    check(not isNewerVersion("0.4.2", "0.4.2") and not isNewerVersion("0.4", "0.4.2") and not isNewerVersion("", "0.4.2"), "not newer")
    SaveSetting("updateVersion", "0.9")
    check(settingLabel("update") = "Update available", "offer the update")
    SaveSetting("updateVersion", "0.4.2")
    check(settingLabel("update") = "Check", "no update")
end sub

sub checkMostPlayed()
    stats = { tvMins: 0, radioMins: 0, countries: {}, top: [] }
    for round = 1 to 2
        for i = 1 to 10
            RecordChannelPlay(stats, { id: "old" + i.ToStr(), name: "Old", url: "u", isRadio: false })
        end for
    end for
    for i = 1 to 3
        RecordChannelPlay(stats, { id: "new", name: "New", url: "n", isRadio: false, userAgent: "UA" })
        RecordChannelPlay(stats, { id: "other" + i.ToStr(), name: "Other", url: "o", isRadio: false })
    end for
    check(stats.top.Count() = 10 and stats.top[0].key = "tv:new" and stats.top[0].plays = 3, "a new channel can reach Most played")
    check(stats.top[0].userAgent = "UA", "Most played keeps stream headers")
    for i = 1 to 60
        RecordChannelPlay(stats, { id: "once" + i.ToStr(), name: "Once", url: "x", isRadio: false })
    end for
    check(stats.top.Count() = 10 and stats.more.Count() = 30, "play counts stay within limits")
    check(stats.more[29].key = "tv:once60", "the latest channel is still counted")
end sub

sub checkPlaylist()
    nl = Chr(10)
    q = Chr(34)
    body = "#EXTM3U" + nl
    body = body + "#EXTINF:-1 tvg-id=" + q + "A.us@SD" + q + " group-title=" + q + "News;Kids" + q + ",A, with comma (720p)" + nl
    body = body + "#EXTVLCOPT:http-referrer=https://site.example/" + nl + "#EXTVLCOPT:http-user-agent=Browser/1.0 (X; Y)" + nl
    body = body + "https://example.org/a.m3u8" + nl
    for i = 1 to 1540
        body = body + "#EXTINF:-1 tvg-id=" + q + "C" + i.ToStr() + q + ",Channel " + i.ToStr() + nl + "https://example.org/" + i.ToStr() + nl
    end for
    list = ParseM3u(body, "US")
    check(list.Count() = 1541, "long playlists are read to the end")
    check(list[0].name = "A, with comma" and list[0].group = "News, Kids", "channel details")
    check(list[0].userAgent = "Browser/1.0 (X; Y)" and list[0].referrer = "https://site.example/", "stream headers")
    sent = streamHeaders(list[0])
    check(sent.Count() = 2 and sent["User-Agent"] = "Browser/1.0 (X; Y)" and sent["Referer"] = "https://site.example/", "headers sent to the player")
    check(streamHeaders(list[1]).Count() = 0, "no headers for other streams")
    check(list[1].userAgent = invalid and list[1].referrer = invalid, "headers stay with their stream")
    kept = ParseJson(StoredList(list))[0]
    check(kept.userAgent = list[0].userAgent and kept.referrer = list[0].referrer, "saved channels keep their headers")
end sub

sub checkLongList()
    m.shownChannels = []
    for i = 1 to 200
        m.shownChannels.Push({ id: i.ToStr(), name: "N" + i.ToStr(), meta: "", url: "u" + i.ToStr() })
    end for
    m.shownCountries = []
    m.showAddRow = false
    m.rowIndex = {}
    m.markedKey = ""
    m.rowsRoot = { rows: [], getChild: testGetChild }
    for i = 1 to 200
        m.rowsRoot.rows.Push({})
    end for
    m.rowsBuilt = 0
    addListRows(80)
    check(m.rowsRoot.rows[79].title = "N80" and m.rowsRoot.rows[80].title = invalid, "a long list opens with its first rows")
    m.channelList = { currFocusRow: 30.0 }
    onChannelFocused()
    check(m.rowsBuilt = 80, "no rows are added far from the end")
    for i = 41 to 199
        m.channelList.currFocusRow = i
        onChannelFocused()
        check(m.rowsBuilt > i, "rows are ready ahead of the highlight")
    end for
    check(m.rowsBuilt = 200 and m.rowsRoot.rows[80].title = "N81" and m.rowsRoot.rows[199].title = "N200", "every row is filled in")
    m.rowsBuilt = 0
    m.channelList.currFocusRow = 150
    onChannelFocused()
    check(m.rowsBuilt > 150, "rows are ready after a jump")
end sub

function testGetChild(i as Integer) as Object
    return m.rows[i]
end function

sub checkStuckStream()
    m.videoPlayer = {}
    m.audioPlayer = {}
    m.fullscreen = false
    m.randomMode = false
    m.sleepEnded = false
    m.current = { id: "s", name: "Stuck", url: "stuck", isRadio: false }
    m.playRecorded = false
    m.reloads = []
    m.restarts = 0
    waitForStream(true)
    onLoadTimeout()
    check(m.streamFailed and m.restarts = 0 and not m.waiting, "give up on a stream that never starts")
    check(m.failedUrls.DoesExist("stuck"), "remember the failed stream")
    onLoadTimeout()
    check(m.restarts = 0, "a late timer does nothing")
    m.streamFailed = false
    m.playRecorded = true
    for i = 1 to 3
        waitForStream(true)
        onLoadTimeout()
    end for
    check(m.restarts = 3 and not m.streamFailed, "reload a stream that stalls")
    waitForStream(true)
    onLoadTimeout()
    check(m.restarts = 3 and m.streamFailed, "stop reloading after three times")
    check(takeReload(nowEpoch() + 200), "reloads are allowed again later")
    waitForStream(true)
    handlePlayerState("playing")
    check(not m.waiting, "playing ends the wait")
end sub

sub startCurrentStream()
    m.restarts = m.restarts + 1
end sub

function LocMeta(meta as Dynamic) as String
    return ""
end function

sub check(condition as Boolean, label as String)
    if not condition
        print "FAILED " + label
        stop
    end if
end sub

function regExists(k as String) as Boolean
    return m.data.DoesExist(k)
end function

function regRead(k as String) as String
    return m.data[k]
end function

function regWrite(k as String, v as String) as Boolean
    if m.full then return false
    m.data[k] = v
    return true
end function

function regFlush() as Boolean
    m.flushes = m.flushes + 1
    return not m.fail
end function

sub showToast(text as String)
    m.message = text
end sub

function Loc(text as String) as String
    return text
end function

function nowEpoch() as Integer
    return 100
end function

function LocF(text as String, args as Object) as String
    return text.Replace("{0}", args[0].ToStr())
end function

function appVersion() as String
    return "0.4.2"
end function

function sleepMinutesLeft() as Integer
    return 0
end function

sub setListRows(countries as Object, channels as Object, showAdd as Boolean, emptyMsg as String)
    m.shownCountries = countries
    m.shownChannels = channels
end sub

sub focusLoadedItems(items as Object)
end sub

function filterChannels(items as Object, req = "" as String) as Object
    return items
end function

sub playChannel(items as Object, idx as Integer, full as Boolean, randomPick as Boolean)
    m.picked.Push(items[idx].url)
    m.playlist = items
end sub
