sub Main()
    ' No country in prime time, whatever time these run at (checkPrimeTime has its own).
    m.prime = { codes: {}, key: "", until: 2147483647 }
    m.primeTimer = {}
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
    m.registry = { data: {}, full: false, fail: false, flushes: 0, exists: regExists, read: regRead, write: regWrite, delete: regDelete, flush: regFlush }
    m.radioArt = { uri: "", visible: false }
    check(SaveChannelList("favorites", items), "save favorites")
    check(LoadChannelList("favorites").Count() = 40, "favorite round trip")
    check(SaveChannelList("customs", items), "save custom links")
    check(LoadChannelList("customs").Count() = 40, "custom round trip")
    m.registry.full = true
    check(not SaveGroups([{ name: "G", radio: false, sort: "own", items: items }]), "quota error returned")
    m.registry.full = false
    m.registry.fail = true
    check(not SaveChannelList("customs", []), "flush error returned")
    m.registry.fail = false
    check(LoadChannelList("customs").Count() = 40, "rollback failed write")

    ' Stations saved by 0.5 began with radio-browser's long country name.
    old = { name: "Classic Vinyl HD", url: "http://example.com/a", isRadio: true, country: "US", meta: "The United States Of America  ·  1930 / 1940  ·  MP3 320 kbps" }
    tvOld = { name: "Tele", url: "http://example.com/t", country: "US", meta: "Somewhere  ·  General" }
    m.registry.data["recent"] = FormatJson([old, tvOld, { name: "R", url: "http://example.com/r", isRadio: true, country: "", meta: "Ruritania  ·  pop" }])
    loaded = LoadChannelList("recent")
    check(loaded[0].meta = "US  ·  1930 / 1940  ·  MP3 320 kbps", "an old saved station's country name becomes its code")
    check(loaded[1].meta = "Somewhere  ·  General" and loaded[2].meta = "Ruritania  ·  pop", "TV channels and stations without a code keep their details")
    ExpandChannel(loaded[0])
    check(loaded[0].meta = "US  ·  1930 / 1940  ·  MP3 320 kbps", "a station with its code already stays as it is")
    st = MergeStatKeys([{ key: "radio:x", plays: 2, isRadio: true, country: "fi", meta: "Finland  ·  pop" }])
    check(st[0].meta = "FI  ·  pop", "so does an old station in the stats")

    m.focusListWhenLoaded = false
    m.channelList = { itemFocused: 0, hasFocus: listUnfocused }
    resetTestOverlays()
    m.browseGroup = { visible: true }
    m.rootBg = { visible: true }
    m.rawFrom = { req: "", param: "" }
    m.keptCounts = {}
    m.healthTile = { visible: false }
    m.health = newHealth()
    m.fullscreen = false
    m.searchLocalMatches = []
    m.stats = { tvMins: 0, radioMins: 0, countries: {}, top: [] }
    m.current = restored[0]
    m.failed = NewFailed()
    m.recents = []
    m.sleepEnded = false
    m.playRecorded = false
    m.radioStage = { visible: false }
    m.playerStatus = {}
    m.loadTimer = {}
    m.watchTimer = {}
    resetWatchTime()
    m.watchDirtyMins = 0
    m.freezeTimer = { duration: 2 }
    m.waiting = false
    m.reloads = []
    m.saveTimer = {}
    m.pendingSaves = {}
    before = m.registry.flushes
    handlePlayerState("playing")
    handlePlayerState("buffering")
    handlePlayerState("playing")
    check(m.stats.top[0].plays = 1, "one play per tune")
    check(m.registry.flushes = before and m.saveTimer.control = "start", "the play is saved a moment later")
    flushSaves()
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
    m.tvLangOld = false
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

    ' Popular worldwide: a Radio menu row (TV has no ranking), its stations in radio-browser.info's order.
    m.radioMode = false
    types = []
    for each it in menuDefs()
        types.Push(it.type)
    end for
    check(types.Join(",") = "browse,recent,favorites,customs,stats,settings,refresh", "TV's menu has no Popular worldwide")
    m.radioMode = true
    types = []
    for each it in menuDefs()
        types.Push(it.type)
    end for
    check(types.Join(",") = "browse,popular,recent,favorites,customs,stats,settings,refresh" and menuDefs()[1].title = "Popular worldwide", "Radio's has it under Search & browse")
    savedGroup = m.activeGroupType
    m.activeGroupType = "popular"
    m.listToken = 4
    ranked = [{ id: "z", name: "Zed FM", url: "z", isRadio: true }, { id: "a", name: "Alpha FM", url: "a2", isRadio: true }]
    acceptResult({ token: 4, requestType: "radio_popular", param: "", ok: true, items: ranked }, false)
    check(m.shownChannels.Count() = 2 and m.shownChannels[0].name = "Zed FM", "the most listened to first, even with A-Z")
    ' It has no filters: the language chosen in Search & browse doesn't apply (owner, 2026-12-16); hiding streams
    ' that failed, a setting, does.
    SaveSetting("broadcastLang", "fr")
    m.listToken = 5
    acceptResult({ token: 5, requestType: "radio_popular", param: "", ok: true, items: ranked }, false)
    check(m.shownChannels.Count() = 2, "the browse language filter doesn't hide popular stations")
    SaveSetting("broadcastLang", "any")
    SaveSetting("hideFailed", "on")
    savedFailed = m.failed
    m.failed = NewFailed()
    MarkFailed(m.failed, "z", true)
    m.listToken = 6
    acceptResult({ token: 6, requestType: "radio_popular", param: "", ok: true, items: ranked }, false)
    check(m.shownChannels.Count() = 1 and m.shownChannels[0].name = "Alpha FM", "but Hide streams that failed does")
    SaveSetting("hideFailed", "off")
    m.failed = savedFailed
    m.listToken = 7
    acceptResult({ token: 7, requestType: "radio_popular", param: "", ok: true, items: ranked }, false)
    m.activeGroupType = savedGroup
    m.radioMode = false

    ' Random picks from the list on screen, and tries each channel once.
    m.failed = NewFailed()
    MarkFailed(m.failed, "a", true)
    triggerRandom()
    playRandomFromList(m.playlist)
    playRandomFromList(m.playlist)
    check(m.picked.Count() = 2 and m.picked[0] <> m.picked[1], "random tries each channel once")
    check(m.picked[0] <> "a" and m.picked[1] <> "a", "random skips failed streams")
    m.randomMode = true
    m.sleepEndEpoch = 1
    m.watchDirtyMins = 0
    m.failureTold = {}
    m.videoPlayer = { state: "none" }
    m.audioPlayer = { state: "none" }
    m.sleepTimer = {}
    onSleepTick()
    check(m.sleepEnded and not m.randomMode, "the sleep timer ends random")
    m.sleepEnded = false
    m.failed = NewFailed()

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
    checkChannelRow()
    checkCountryInDetails()
    checkFlags()
    checkScrollingText()
    checkHoldJump()
    checkLetterRun()
    checkHeldRowStyle()
    check(pillUri(true, false) = "pkg:/images/ui/pill_blue.9.png" and pillUri(true, true) = "pkg:/images/ui/pill_blue_focus.9.png", "a chosen pill is blue, brighter with the highlight")
    check(pillUri(false, true) = "pkg:/images/ui/pill_dark_focus.9.png" and pillUri(false, false) = "", "the highlight alone is dark; otherwise no pill")
    checkLogoWaits()
    ' The radio page's logo: the radio icon until the logo has loaded (one that never loads left an empty card).
    m.radioLogo = { uri: "http://example.com/logo.png", loadStatus: "loading", visible: true }
    m.radioFallbackIcon = { visible: false }
    m.radioLogoCard = {}
    m.playerStatus = { visible: false }
    m.fullscreen = false
    showRadioLogo()
    check(not m.radioLogo.visible and m.radioFallbackIcon.visible, "a station logo still loading: the radio icon meanwhile")
    m.radioLogo.loadStatus = "ready"
    showRadioLogo()
    check(m.radioLogo.visible and not m.radioFallbackIcon.visible, "the logo once it has loaded")
    ' A message in the preview was drawn over the logo, where nobody could read it.
    m.radioStage = { visible: true }
    showPlayerStatus("Paused")
    check(not m.radioLogo.visible and not m.radioLogoCard.visible and not m.radioFallbackIcon.visible, "a message in the preview takes the logo's place")
    m.fullscreen = true
    showRadioLogo()
    check(m.radioLogo.visible and m.radioLogoCard.visible, "full screen has room for both")
    m.fullscreen = false
    m.playerStatus.visible = false
    showRadioLogo()
    check(m.radioLogo.visible and m.radioLogoCard.visible, "and the logo is back when the message goes")
    m.radioStage = { visible: false }
    m.radioLogo.uri = ""
    showRadioLogo()
    check(not m.radioLogo.visible and m.radioFallbackIcon.visible, "no logo: the radio icon")
    m.textEnd = 814
    label = {}
    placeText(label, 240, 12)
    check(label.translation[0] = 240 and label.width = 574, "a row's text moved right still ends at the same place")
    nums = holdItems("24/7 Music,30A Music,48 Hours,60 Days In,Ant")
    check(letterOf(nums[0]) = "#" and JumpByLetterIndex(nums, 0, 1) = 4, "names starting with a digit are one group")
    checkLateCountryNames()
    check(rowNumberFont("157") = "font:SmallBoldSystemFont" and rowNumberFont("1376") = "font:SmallestBoldSystemFont", "row numbers up to 999 in the usual font, four digits smaller")
    checkStuckStream()
    checkReviewFixes()
    checkMoreFixes()
    checkSearchFilters()
    checkKeyHintsBeforeHints()
    checkFetch()
    checkStorageFixes()
    checkPlayerFixes()
    checkBrowseFixes()
    checkDataFixes2()
    checkPerfFixes2()
    checkPlayerFixes2()
    checkStreamFixes()
    checkReviewOf28()
    checkBrowseFixes2()
    checkStatsFeatures()
    checkPrimeTime()
    checkSmallFeatures()
    checkGroups()
    print "Checks passed"
end sub

sub checkCache()
    check(cacheable("tv_language") and cacheable("radio_genre") and not cacheable("tv_countries") and not cacheable("radio_search"), "what is cached")
    m.activeGroupType = "search"
    m.fullscreen = true
    m.searchCountriesMatched = []
    m.shownCountries = []
    m.lastTvCountry = "ALL"
    m.lastRadioCountry = "ALL"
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
    m.channelList = { itemFocused: 0, jumpToItem: -1, hasFocus: listUnfocused }
    m.blocksLeft = 0
    m.showAddRow = false
    m.playIndex = 7
    savedCurrent = m.current
    m.shownCountries = [{ code: "FR" }, { code: "PE" }]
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

    ' Lists are always A-Z, whatever plays most and whatever an older version's Sort lists was left on.
    m.stats = { tvMins: 0, radioMins: 0, countries: {}, top: [{ key: "tv:z", plays: 5 }], more: [] }
    m.registry.data["set_sortOrder"] = "played"
    m.rawCountryItems = [{ id: "z", name: "Zebra", url: "z" }, { id: "a", name: "Apple", url: "a" }]
    reapplyCurrentCountryFilter()
    check(nameList(m.shownChannels) = "Apple,Zebra", "lists are A-Z: " + nameList(m.shownChannels))
    check(m.rawCountryItems[0].id = "z", "sorting leaves the source alone")
    m.registry.data.Delete("set_sortOrder")
    m.rawCountryItems = pool
end sub

sub checkSettings()
    SaveSetting("infoSecs", "10")
    check(Setting("infoSecs") = "10", "a saved setting reads back")
    m.registry.data["set_infoSecs"] = "3"
    check(Setting("infoSecs") = "10", "a setting is read from the registry once, then from memory")
    m.registry.fail = true
    check(not SaveSetting("infoSecs", "5") and Setting("infoSecs") = "3", "a write that fails leaves what the registry holds")
    m.registry.fail = false
    check(SaveSetting("infoSecs", "5") and Setting("infoSecs") = "5", "a written setting is read again")
    check(shortTime(45) = "45m" and shortTime(1534) = "25h", "short times")
    m.countryNames = { "BO": "Bolivia", "TZ": "Tanzania" }
    m.radioCountries = [{ code: "BO", name: "Bolivia (Plurinational State)" }, { code: "XK", name: "Kosovo" }]
    check(countryName("BO", true) = "Bolivia" and countryName("xk", true) = "Kosovo" and countryName("GB", true) = "United Kingdom", "short country names")
    check(countryName("ZZ", false) = "ZZ" and countryName("ALL", false) = "All countries", "country name fallback")
    ' The radio list takes the short names (also of countries without TV channels) and sorts by them.
    m.radioCountries = [{ code: "TZ", name: "United Republic Of Tanzania" }, { code: "US", name: "The United States Of America" }, { code: "GB", name: "The United Kingdom Of Great Britain And Northern Ireland" }, { code: "XK", name: "Kosovo" }]
    useShortRadioNames()
    check(nameList(m.radioCountries) = "Kosovo,Tanzania,United Kingdom,United States", "radio countries listed by their short names")
    useGroups([])
    m.customs = []
    m.confirmKey = ""
    m.updateState = ""
    m.sleepEndEpoch = 0
    ' With stream health shown, or its position isn't there to set (checkCornerRow).
    SaveSetting("health", "on")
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
    check(rows = 23, "every setting is listed")
    SaveSetting("health", "off")
    check(settingLabel("hideGeo") = "Off" and settingLabel("startMode") = "Where you left off  >", "setting labels")

    ' Opens with: the menu unless What was playing is chosen; then what was on, in its own mode or Where you left off.
    tvCh = { name: "Nature", url: "https://example.org/n.m3u8", isRadio: false }
    radioCh = { name: "Jazz", url: "https://example.org/j.mp3", isRadio: true }
    check(Setting("opensWith") = "menu" and settingLabel("opensWith") = "The menu", "WorldTV opens with the menu by default")
    check(not playsOnStart(tvCh, "last", false) and not playsOnStart(radioCh, "radio", true), "nothing plays then")
    check(settingAbout("startMode") = "Which mode WorldTV opens in", "Where you left off doesn't promise the channel then")
    SaveSetting("opensWith", "last")
    check(playsOnStart(tvCh, "last", false) and playsOnStart(radioCh, "last", false), "What was playing: Where you left off plays it in either mode")
    check(playsOnStart(tvCh, "tv", false) and not playsOnStart(radioCh, "tv", false), "starting in TV plays only a TV channel")
    check(not playsOnStart(invalid, "last", false), "nothing to play the first time")
    check(settingAbout("startMode") = "The same list, channel and full screen as when you left", "and Where you left off says it comes back")
    SaveSetting("opensWith", "menu")

    ' OK on a setting of two values switches to the other one, and back (0.6.1 saved "on" and "off" for all of them).
    m.settingsSectionIdx = 0
    m.settingKeys = ["opensWith", "autoUpdate", "previewSound"]
    was = ["menu", "on", "on"]
    other = ["last", "off", "off"]
    for i = 0 to 2
        m.settingsList = { itemFocused: i }
        onSettingSelected()
        check(Setting(m.settingKeys[i]) = other[i], "OK switches " + m.settingKeys[i] + " to " + other[i] + ": " + Setting(m.settingKeys[i]))
        onSettingSelected()
        check(Setting(m.settingKeys[i]) = was[i], "OK again switches " + m.settingKeys[i] + " back: " + Setting(m.settingKeys[i]))
    end for
    SaveSetting("opensWith", "on")
    check(settingLabel("opensWith") = "The menu", "what 0.6.1 saved shows as The menu: " + settingLabel("opensWith"))
    m.settingsList = { itemFocused: 0 }
    onSettingSelected()
    check(Setting("opensWith") = "last", "and OK then chooses What was playing")
    SaveSetting("opensWith", "menu")
    SaveSetting("infoSecs", "8")
    check(settingLabel("infoSecs") = "8 s  >", "a value from an older version")
    SaveSetting("infoSecs", "5")
    check(settingLabel("clearFavs") = "", "nothing to clear")
    m.savedGroups = [{}]
    check(settingLabel("clearFavs") = "Clear", "something to clear")
    m.savedGroups = []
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
    ' Playing from Stats plays the stats entry itself: counting that play must not drop its headers.
    entry = stats.top[0]
    RecordChannelPlay(stats, entry)
    check(entry.userAgent = "UA" and entry.plays = 4, "a play from Stats keeps its stream headers")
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
    check(list[0].name = "A, with comma" and list[0].group = "News / Kids", "channel details")
    check(list[0].userAgent = "Browser/1.0 (X; Y)" and list[0].referrer = "https://site.example/", "stream headers")
    sent = streamHeaders(list[0])
    check(sent.Count() = 2 and sent["User-Agent"] = "Browser/1.0 (X; Y)" and sent["Referer"] = "https://site.example/", "headers sent to the player")
    check(streamHeaders(list[1]).Count() = 0, "no headers for other streams")
    check(list[1].userAgent = invalid and list[1].referrer = invalid, "headers stay with their stream")
    kept = ParseJson(StoredList(list))[0]
    check(kept.userAgent = list[0].userAgent and kept.referrer = list[0].referrer, "saved channels keep their headers")
end sub

sub checkLongList()
    ' A second between rows: separate presses, no letter jumps here.
    m.holdClock = { now: 0, TotalMilliseconds: function() as Integer
        m.now = m.now + 1000
        return m.now
    end function }
    m.listHold = newHold()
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
    resetRows()
    ensureRows(0)
    check(m.rowsRoot.rows[39].title = "N40" and m.rowsRoot.rows[40].title = invalid, "a long list opens with its first block of rows only")
    m.channelList = { currFocusRow: 30.0, hasFocus: listUnfocused }
    onChannelFocused()
    check(m.rowsRoot.rows[160].title = invalid, "no rows are added far from the end")
    for i = 41 to 199
        m.channelList.currFocusRow = i
        onChannelFocused()
        last = i + 15
        if last > 199 then last = 199
        check(m.rowsRoot.rows[last].title <> invalid, "rows are ready ahead of the highlight")
    end for
    check(m.rowsRoot.rows[80].title = "N81" and m.rowsRoot.rows[199].title = "N200", "every row is filled in")
    ' A jump far down (back from full screen) fills the rows around it, not every row above.
    for each r in m.rowsRoot.rows
        r.Clear()
    end for
    resetRows()
    m.channelList.currFocusRow = 150
    onChannelFocused()
    check(m.rowsRoot.rows[135].title = "N136" and m.rowsRoot.rows[165].title = "N166", "rows are ready after a jump")
    check(m.rowsRoot.rows[50].title = invalid, "rows far above a jump stay empty")
    ' A letter run fills only what a step shows; the rows around it once it stops.
    for each r in m.rowsRoot.rows
        r.Clear()
    end for
    resetRows()
    m.letterRun = {}
    ensureRows(81)
    check(m.rowsRoot.rows[81].title = "N82" and m.rowsRoot.rows[70].title = invalid, "a letter run fills only the rows a step shows")
    m.letterRun = invalid
    ensureRows(81)
    check(m.rowsRoot.rows[70].title = "N71", "the rows around fill once it stops")
end sub

' The list and the Stats screen draw a channel row the same way.
sub checkChannelRow()
    row = { setFields: testSetFields }
    setChannelRow(row, { name: "BBC", logo: "http://x/l.png" }, 7, "UK  ·  General", "fav|play")
    check(row.title = "BBC" and row.description = "UK  ·  General" and row.shortDescriptionLine1 = "7", "a row shows the name, its details and its number")
    check(row.HDPosterUrl = "http://x/l.png" and row.shortDescriptionLine2 = "fav|play", "a row shows the logo and its marks")
    setChannelRow(row, { name: "BBC", meta: "UK  ·  General" }, 7, "United Kingdom  ·  General", "")
    check(row.SDPosterUrl = "pkg:/images/flags/gb.png", "a row has the flag of the country its details start with")
    setChannelRow(row, { name: "BBC", meta: "UK  ·  General" }, 7, "UK  ·  General", "")
    check(row.SDPosterUrl = "pkg:/images/flags/gb.png", "also while the details still start with the code")
    setChannelRow(row, { name: "BBC", meta: "UK  ·  General" }, 7, "TV  ·  9 plays  ·  United Kingdom  ·  General", "")
    check(row.SDPosterUrl = "", "no flag where the details start with something else (Stats)")
    countryRow(row, { code: "PA", name: "Panama" })
    check(row.title = "Panama" and row.shortDescriptionLine2 = "country" and row.SDPosterUrl = "pkg:/images/flags/pa.png", "a country found by a search has its flag")
    setChannelRow(row, { name: "No logo" }, 1, "", "")
    check(row.HDPosterUrl = "" and row.shortDescriptionLine2 = "" and row.SDPosterUrl = "", "a row without a logo or country forgets the last ones")
end sub

' A list of channels from every country (by category or language) names no country: rows, the details line under
' the name and Stats show it all the same, from the channel's id.
sub checkCountryInDetails()
    m.countryNames = { DE: "Germany" }
    world = { id: "Musik.de@SD", name: "Musik", url: "m1", isRadio: false, meta: "Music  ·  720p", country: "", plays: 3 }
    own = { id: "custom:my.tv", name: "Mine", url: "c1", isRadio: false, meta: "My channel" }
    check(metaOf(world) = "DE  ·  Music  ·  720p", "the country goes first: " + metaOf(world))
    check(metaOf({ id: "Musik.de", name: "M", url: "m" }) = "DE", "alone when there are no other details")
    check(metaOf({ id: "A.us", meta: "FR  ·  News", country: "FR" }) = "FR  ·  News", "details that say the country stay as they are")
    check(metaOf(own) = "My channel" and metaOf({ id: "abc.fm", isRadio: true, meta: "jazz" }) = "jazz" and metaOf({ id: "https://x/a.de", meta: "Music" }) = "Music" and metaOf({ name: "N" }) = "", "none made up for own channels, stations and ids that name no country")
    check(metaOf({ id: "uuid", isRadio: true, meta: "jazz", country: "fr" }) = "FR  ·  jazz", "a station's own country counts")
    check(LocMeta(metaOf({ id: "BBC.uk", meta: "General" })) = "United Kingdom  ·  General", "the United Kingdom by iptv-org's code")

    m.shownChannels = [world, own]
    m.shownCountries = []
    m.showAddRow = false
    m.rowIndex = {}
    m.markedKey = ""
    m.rowsRoot = { rows: [{}, {}], getChild: testGetChild }
    resetRows()
    ensureRows(0)
    rows = m.rowsRoot.rows
    check(rows[0].description = "Germany  ·  Music  ·  720p" and rows[0].SDPosterUrl = "pkg:/images/flags/de.png", "a row names the country, with its flag: " + rows[0].description)
    check(rows[1].description = "My channel" and rows[1].SDPosterUrl = "", "an own channel's row is as it was")

    stubMetaLines()
    showMetaLine(m.nowMeta, world)
    line = m.metaLines.nowMeta
    check(m.nowMeta.text = "Germany  ·  Music  ·  720p" and line.flag.visible and line.flag.uri = "pkg:/images/flags/de.png", "so does the line under the name while it plays: " + m.nowMeta.text)
    both = { id: "Musik.de", name: "Musik", url: "m1", isRadio: false, group: "Music", meta: "Music  ·  2 streams", streams: [{ url: "m1", label: "Nord" }, { url: "m2" }], streamAt: 0 }
    showMetaLine(m.nowMeta, both)
    check(m.nowMeta.text = "Germany  ·  Stream 1 of 2  ·  Nord" and line.flag.uri = "pkg:/images/flags/de.png", "and for one stream of several: " + m.nowMeta.text)
    saved = favoriteEntry(withStream(both, 1))
    check(saved.meta = "DE  ·  Music  ·  Stream 2 of 2", "a stream saved on its own keeps the country: " + saved.meta)

    check(statDetails(world) = "TV  ·  3 plays  ·  Germany  ·  Music  ·  720p", "Stats: " + statDetails(world))
    check(statDetails({ name: "R", isRadio: true, plays: 1 }) = "Radio  ·  1 play", "Stats, nothing more known")

    ' Countries explored: by the id too, and one country however its code is written.
    stats = { tvMins: 0, radioMins: 0, countries: {}, top: [] }
    RecordChannelPlay(stats, world)
    check(stats.countries.Count() = 1 and stats.countries.DoesExist("DE"), "a channel from a list of every country counts its country")
    RecordChannelPlay(stats, { id: "BBC.uk", name: "BBC", url: "b", isRadio: false, country: "UK" })
    RecordChannelPlay(stats, { id: "uuid", name: "R", url: "r", isRadio: true, country: "GB" })
    RecordChannelPlay(stats, own)
    check(stats.countries.Count() = 2 and stats.countries.DoesExist("GB"), "the United Kingdom once, an own channel nowhere: " + stats.countries.Count().ToStr())
end sub

function testGetChild(i as Integer) as Object
    ' A row takes its fields in one go, as a node does.
    row = m.rows[i]
    row.setFields = testSetFields
    return row
end function

sub testSetFields(fields as Object)
    for each k in fields
        m[k] = fields[k]
    end for
end sub

sub checkStuckStream()
    m.videoPlayer = { state: "none" }
    m.audioPlayer = { state: "none" }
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
    check(m.failed.urls.DoesExist("stuck"), "remember the failed stream")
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

sub startCurrentStream(info = invalid as Dynamic)
    m.restarts = m.restarts + 1
end sub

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

function regDelete(k as String) as Boolean
    return m.data.Delete(k)
end function

function regFlush() as Boolean
    m.flushes = m.flushes + 1
    return not m.fail
end function

sub showToast(text as String)
    m.message = text
end sub

function appVersion() as String
    return "0.4.2"
end function

function sleepMinutesLeft() as Integer
    return 0
end function

sub setListRows(countries as Object, channels as Object, showAdd as Boolean, emptyMsg as String)
    m.showAddRow = showAdd
    m.shownCountries = countries
    m.shownChannels = channels
    m.emptyMsg = emptyMsg
end sub

' The names in a list of channels or countries, "," between them.
function nameList(list as Object) as String
    out = []
    for each c in list
        out.Push(c.name)
    end for
    return out.Join(",")
end function

sub focusChannelList()
    m.focusedList = true
end sub

sub enterFullscreen()
    m.entered = true
end sub

sub applyPreviewAudioState()
end sub

sub focusMenuList()
    m.focusedMenu = true
end sub

sub showUpdateNotice()
end sub

sub playChannel(items as Object, idx as Integer, full as Boolean, randomPick = false as Boolean, streamAt = -1 as Integer)
    m.picked.Push(items[idx].url)
    m.pickedStream = streamAt
    m.playlist = items
end sub

' Bugs found in the review of 2026-12-16; each check failed before its fix.
sub checkReviewFixes()
    ' A list that arrives doesn't take the highlight from a panel or a keyboard.
    m.top = { dialog: invalid }
    m.fullscreen = false
    m.settingsOverlay = { visible: false }
    m.optionsOverlay = { visible: false }
    m.statsOverlay = { visible: false }
    m.countryOverlay = { visible: true }
    m.focusedList = false
    m.focusListWhenLoaded = true
    focusLoadedItems([{}])
    check(not m.focusedList and m.focusListWhenLoaded, "a loaded list leaves the country list alone")
    m.countryOverlay.visible = false
    m.top.dialog = {}
    focusLoadedItems([{}])
    check(not m.focusedList, "a loaded list leaves a keyboard alone")
    m.top.dialog = invalid
    focusLoadedItems([{}])
    check(m.focusedList and not m.focusListWhenLoaded, "a loaded list takes the highlight otherwise")

    ' BACK from full screen ends Random, so it can't bring full screen back.
    m.holdOkTimer = {}
    m.infoBar = {}
    m.infoTimer = {}
    m.browseGroup = {}
    m.saveTimer = {}
    m.pendingSaves = {}
    m.fullscreen = true
    m.randomMode = true
    m.randomCandidates = [1, 2]
    exitFullscreen()
    check(not m.randomMode and m.randomCandidates.Count() = 0 and not m.fullscreen, "full screen closed ends Random")

    ' OK on another stream of the playing channel plays that stream.
    m.shownCountries = []
    m.showAddRow = false
    m.shownChannels = [{ id: "x", name: "X", url: "a" }, { id: "x", name: "X 1080p", url: "b" }]
    m.current = m.shownChannels[0]
    m.channelList = { itemSelected: 1, hasFocus: listUnfocused }
    m.picked = []
    m.entered = false
    onChannelSelected()
    check(m.picked.Count() = 1 and m.picked[0] = "b" and not m.entered, "another stream of the channel plays")
    m.channelList.itemSelected = 0
    onChannelSelected()
    check(m.entered and m.picked.Count() = 1, "the stream playing opens full screen")

    ' A-Z ignores upper and lower case.
    sorted = SortedByName([{ name: "beta" }, { name: "Alpha" }, { name: "Zed" }], "name")
    check(sorted[0].name = "Alpha" and sorted[1].name = "beta" and sorted[2].name = "Zed", "A-Z ignores case")
    sorted = SortedByName([{ name: "Zed" }, { name: "Éire" }, { name: "Echo", id: "1" }, { name: "echo", id: "2" }, { name: "Dart" }], "name")
    check(nameList(sorted) = "Dart,Echo,echo,Éire,Zed", "A-Z reads accents as the letters jump does, the same names in their order: " + nameList(sorted))

    ' Taking a channel out of a group keeps the highlight in place.
    m.radioMode = false
    m.activeGroupType = "favorites"
    m.openedGroup = 0
    useGroups([{ name: "G", radio: false, sort: "own", items: [] }])
    for i = 1 to 9
        m.savedGroups[0].items.Push({ id: i.ToStr(), name: "F", url: "f" + i.ToStr(), isRadio: false })
    end for
    m.blocksLeft = 0
    m.channelList = { itemFocused: 9, jumpToItem: -1, hasFocus: listUnfocused }
    reapplyCurrentListSettings()
    check(m.channelList.jumpToItem = 8, "the highlight stays on the last row left")
    m.channelList = { itemFocused: 4, jumpToItem: -1, hasFocus: listUnfocused }
    reapplyCurrentListSettings()
    check(m.channelList.jumpToItem = 4, "the highlight stays on its row")
    ' The last channel taken out of the group: nothing there is left to highlight.
    m.savedGroups[0].items = []
    m.channelList = { itemFocused: 0, jumpToItem: -1, hasFocus: function() as Boolean
            return true
        end function }
    m.focusedMenu = false
    reapplyCurrentListSettings()
    check(m.focusedMenu, "an emptied list gives the highlight to the menu")
    m.channelList = { itemFocused: 0, jumpToItem: -1, hasFocus: listUnfocused }
    m.focusedMenu = false
    reapplyCurrentListSettings()
    check(not m.focusedMenu, "but takes it from nothing else")
    m.openedGroup = -1
    useGroups([])

    ' The TV language index failing says nothing in Radio.
    m.radioMode = true
    m.activeGroupType = "radio_country"
    m.langToken = 5
    m.message = ""
    acceptResult({ token: 5, requestType: "tv_lang_index", ok: false, error: "Couldn't load channels for this language", items: [] }, false)
    check(m.message = "", "no TV language message in Radio")
    m.radioMode = false

    ' A TV search that matches a category keeps the channels found by name.
    m.activeGroupType = "search"
    m.lastTvCountry = "ALL"
    m.lastRadioCountry = "ALL"
    m.searchCountriesMatched = []
    m.searchLocalMatches = [{ id: "l", name: "Local News", url: "l" }]
    m.shownCountries = []
    m.listToken = 20
    m.directoryCache = []
    acceptResult({ token: 20, requestType: "tv_category", param: "news", ok: true, items: [{ id: "n", name: "News 1", url: "n" }, { id: "l", name: "Local News", url: "l" }] }, false)
    check(m.shownChannels.Count() = 2 and m.shownChannels[0].url = "l" and m.shownChannels[1].url = "n", "search keeps name matches with the category")
    m.listToken = 21
    acceptResult({ token: 21, requestType: "tv_category", param: "news", ok: false, error: "x", items: [] }, false)
    check(m.shownChannels.Count() = 1 and m.shownChannels[0].url = "l", "search keeps name matches when the category fails")
    m.directoryCache = []
    m.activeGroupType = "tv_country"

    ' My channels: only the https:// given to start with is no link.
    check(customLink("https://") = "" and customLink(" HTTP:// ") = "" and customLink("") = "", "no link typed")
    check(customLink("example.org/live.m3u8") = "https://example.org/live.m3u8", "a link without https:// gets it")
    check(customLink("http://a.example/s") = "http://a.example/s", "a link with its scheme stays as typed")
end sub

sub buildFilters()
end sub

sub updateMenuActiveState()
end sub

sub focusBrowse()
end sub

' Search keeps to the filters in use: with United States chosen, nothing from other countries; while a country or
' category is chosen, no countries and no whole category found by name.
sub checkSearchFilters()
    saved = { country: m.lastTvCountry, radioCountry: m.lastRadioCountry, fav: m.favorites, rec: m.recents, cus: m.customs, all: m.countryAllChannels, cats: m.tvCategories, tvc: m.tvCountries, radio: m.radioMode, group: m.activeGroupType }
    SaveSetting("tvCategory", "any")
    SaveSetting("radioGenre", "any")
    SaveSetting("broadcastLang", "any")
    SaveSetting("hideGeo", "off")
    SaveSetting("hideFailed", "off")
    m.radioMode = false
    m.lastRadioCountry = "ALL"
    m.fetchToken = 100
    m.listTitle = {}
    m.tvCountries = [{ code: "PA", name: "Panama" }, { code: "US", name: "United States" }, { code: "UK", name: "United Kingdom" }]
    m.tvCategories = [{ id: "music", name: "Music" }, { id: "travel", name: "Travel" }]
    m.countryAllChannels = [{ name: "Beach TV Panama City", url: "u1", meta: "US  ·  Travel", country: "US", group: "Travel" }]
    m.favorites = [{ name: "Panama Music", url: "p1", meta: "PA  ·  Music", country: "PA", group: "Music" }]
    m.recents = [{ name: "Panama Jazz", url: "r1", meta: "Music", group: "Music" }, { name: "Panama Coast", url: "r2", meta: "US  ·  Music", group: "Music" }]
    m.customs = [{ name: "Panama webcam", url: "c1", meta: "My channel" }]

    m.lastTvCountry = "US"
    m.started = []
    runSearch("panama")
    check(m.shownCountries.Count() = 0, "with a country chosen, search shows no countries")
    check(nameList(m.shownChannels) = "Beach TV Panama City,Panama Coast", "with United States chosen, only US channels are found (a saved one by its details)")
    m.started = []
    runSearch("travel")
    check(m.started.Count() = 0, "with a country chosen, a category's name doesn't load the whole category")
    chips = filterChips()
    check(chips[0].chosen and chips[1].id = "country" and chips[1].chosen, "while searching, the country chosen shows in the filters")
    check(searchTitle() = "Search TV channels", "the search box says countries aren't searched while one is chosen")

    m.lastTvCountry = "UK"
    m.favorites = [{ name: "Panama Music", url: "p1", meta: "GB  ·  Music", group: "Music" }]
    runSearch("panama")
    check(nameList(m.shownChannels) = "Panama Music", "iptv-org's UK and ISO's GB are one country")

    m.lastTvCountry = "ALL"
    SaveSetting("tvCategory", "music")
    m.started = []
    runSearch("panama")
    check(m.shownCountries.Count() = 0, "with a category chosen, search shows no countries")
    check(nameList(m.shownChannels) = "Panama Coast,Panama Jazz,Panama Music", "with Music chosen, only music channels are found")
    runSearch("travel")
    check(m.started.Count() = 0, "with a category chosen, another category's name doesn't load it")

    SaveSetting("tvCategory", "any")
    m.lastTvCountry = "US"
    runSearch("zzz")
    check(m.emptyMsg = "No matching channels found", "nothing found with a country chosen: no word of countries, which weren't searched")

    ' Saved from a list by category or language, a channel's details don't name its country; its iptv-org id does.
    ' A link (a channel without an id) isn't one, whatever it ends in.
    m.favorites = [{ name: "Panama News", id: "PanamaNews.us@HD", url: "p2", meta: "News", group: "News" }, { name: "Panama Stream", id: "https://panama.example.us", url: "https://panama.example.us", meta: "News", group: "News" }]
    runSearch("panama")
    check(nameList(m.shownChannels) = "Beach TV Panama City,Panama Coast,Panama News", "a channel's id tells its country, a link doesn't")
    m.favorites = [{ name: "Panama Music", url: "p1", meta: "GB  ·  Music", group: "Music" }]

    ' Saved channels in another broadcast language are left out once the language's addresses come; until then
    ' every one shows (none can be told apart), and the addresses are asked for.
    m.lastTvCountry = "ALL"
    SaveSetting("broadcastLang", "es")
    resetTvLangIndex()
    m.started = []
    runSearch("panama")
    check(m.started.Count() = 1 and m.started[0].req = "tv_lang_index" and m.started[0].param = "spa", "a search asks for the language's addresses")
    check(m.shownChannels.Count() = 5, "until they come, nothing is left out")
    m.langToken = 50
    m.channelList = { itemFocused: 0, jumpToItem: -1, hasFocus: listUnfocused }
    m.rowsRoot = { rows: [], getChild: testGetChild }
    acceptResult({ token: 50, requestType: "tv_lang_index", ok: true, items: ["u1", "r1"] }, false)
    check(nameList(m.shownChannels) = "Beach TV Panama City,Panama Jazz", "when they come, the search keeps only channels in that language")

    ' A category search still loading when the addresses come: it keeps saying it's loading, and the saved
    ' channels it adds the category to keep to the language too.
    resetTvLangIndex()
    m.started = []
    runSearch("music")
    check(m.started.Count() = 2 and m.started[1].req = "tv_category", "a category's name loads it, with the language's addresses")
    m.listTask = {}
    m.langToken = 51
    acceptResult({ token: 51, requestType: "tv_lang_index", ok: true, items: ["x1"] }, false)
    check(m.shownChannels.Count() = 0 and m.emptyMsg = "Loading music channels...", "none of them in the language yet, still loading the category: " + m.emptyMsg)
    resetTvLangIndex()
    m.listTask = invalid
    runSearch("music")
    m.listTask = {}
    m.langToken = 52
    acceptResult({ token: 52, requestType: "tv_lang_index", ok: true, items: ["r1", "x1"] }, false)
    m.listToken = 41
    m.directoryCache = []
    acceptResult({ token: 41, requestType: "tv_category", param: "music", ok: true, items: [{ name: "Music One", url: "x1", group: "Music" }, { name: "Music Two", url: "x2", group: "Music" }] }, false)
    check(nameList(m.shownChannels) = "Panama Jazz,Music One", "the category's channels join only saved ones in the language: " + nameList(m.shownChannels))
    m.listTask = invalid
    SaveSetting("broadcastLang", "any")
    resetTvLangIndex()

    m.lastTvCountry = "ALL"
    m.started = []
    runSearch("panama")
    check(m.shownCountries.Count() = 1 and m.shownCountries[0].code = "PA", "without filters, search finds the country")
    check(m.shownChannels.Count() = 5, "without filters, every channel found by name")
    runSearch("zzz")
    check(m.emptyMsg = "No countries or channels match 'zzz'.", "nothing found without filters")
    m.started = []
    runSearch("travel")
    check(m.started.Count() = 1 and m.started[0].req = "tv_category" and m.started[0].param = "travel", "without filters, a category's name loads it")
    chips = filterChips()
    check(not chips[1].chosen and not chips[2].chosen, "no filter shows as chosen when none is")
    check(searchTitle() = "Search countries & TV channels", "the search box without filters")

    ' Radio: the directory is asked for the country chosen, and what comes back keeps to the filters.
    m.radioMode = true
    m.radioCountries = [{ code: "US", name: "United States" }]
    m.lastRadioCountry = "US"
    m.started = []
    runSearch("jazz")
    check(m.shownCountries.Count() = 0 and m.started[0].req = "radio_search" and m.started[0].param = "jazz" + Chr(10) + "US", "a station search asks for the country chosen")
    check(searchTitle() = "Search radio stations", "Radio's search box with a country chosen")
    m.listToken = 40
    m.directoryCache = []
    acceptResult({ token: 40, requestType: "radio_search", param: "jazz", ok: true, items: [{ name: "Jazz US", url: "j1", country: "US", tags: "jazz", isRadio: true }, { name: "Jazz DE", url: "j2", country: "DE", tags: "jazz", isRadio: true }] }, false)
    check(nameList(m.shownChannels) = "Jazz US", "stations from other countries are left out")
    m.lastRadioCountry = "ALL"
    SaveSetting("radioGenre", "rock")
    m.started = []
    runSearch("jazz")
    check(m.started[0].param = "jazz", "no country asked for without one chosen")
    m.listToken = 41
    acceptResult({ token: 41, requestType: "radio_search", param: "jazz", ok: true, items: [{ name: "Jazz US", url: "j1", country: "US", tags: "jazz", isRadio: true }, { name: "Jazz Rock", url: "j3", country: "DE", tags: "jazz,rock", isRadio: true }] }, false)
    check(nameList(m.shownChannels) = "Jazz Rock", "with a genre chosen, only stations of that genre")
    SaveSetting("radioGenre", "any")

    ' Nothing playing: the preview asks for a station in Radio, a channel on TV.
    savedNodes = { name: m.nowName, status: m.playerStatus, cur: m.current }
    m.nowName = {}
    m.playerStatus = {}
    m.current = invalid
    m.radioMode = true
    showNothingPlaying()
    check(m.playerStatus.text = "Pick a station to start listening" and m.nowName.text = "Nothing playing", "Radio's preview with nothing playing")
    m.radioMode = false
    showNothingPlaying()
    check(m.playerStatus.text = "Pick a channel to start watching", "TV's preview with nothing playing")
    m.current = { name: "Nature", url: "n" }
    m.playerStatus.text = "Loading..."
    showNothingPlaying()
    check(m.playerStatus.text = "Loading...", "left alone while something plays")
    m.nowName = savedNodes.name
    m.playerStatus = savedNodes.status
    m.current = savedNodes.cur

    m.lastTvCountry = saved.country
    m.lastRadioCountry = saved.radioCountry
    m.favorites = saved.fav
    m.recents = saved.rec
    m.customs = saved.cus
    m.countryAllChannels = saved.all
    m.tvCategories = saved.cats
    m.tvCountries = saved.tvc
    m.radioMode = saved.radio
    m.activeGroupType = saved.group
    m.directoryCache = []
end sub

sub checkMoreFixes()
    ' The failed list keeps the newest 25, in order, and forgets a stream that works again.
    f = NewFailed()
    for i = 1 to 30
        MarkFailed(f, "s" + i.ToStr(), true)
    end for
    check(f.list.Count() = 25 and f.list[0] = "s6" and f.list[24] = "s30", "the newest 25 failed streams are kept")
    check(not f.urls.DoesExist("s5") and f.urls.DoesExist("s6"), "an old failure is forgotten")
    check(not MarkFailed(f, "s30", true), "a failure counted once")
    check(MarkFailed(f, "s10", false) and f.list.Count() = 24 and not f.urls.DoesExist("s10"), "a stream that works again")
    check(SaveFailed(f) and LoadFailed().list[23] = "s30", "the failed list keeps its order when saved")

    ' A failed flush leaves the saved playback as it was.
    m.registry.data["recents"] = "[]"
    m.registry.data.Delete("last_ch")
    m.registry.fail = true
    check(not SavePlayback({ id: "p", name: "P", url: "p" }, [{ id: "p", name: "P", url: "p" }], NewStats()), "a failed playback save says so")
    m.registry.fail = false
    check(m.registry.data["recents"] = "[]" and not m.registry.data.DoesExist("last_ch"), "a failed playback save is undone")

    ' Saving on its own says a full registry once.
    m.saveWarned = false
    m.message = ""
    autoSaved(false)
    first = m.message
    m.message = ""
    autoSaved(false)
    check(first <> "" and m.message = "", "a full registry is said once")

    ' The radio clock.
    check(clockText(0, 5, false) = "12:05 AM" and clockText(12, 0, false) = "12:00 PM" and clockText(23, 59, false) = "11:59 PM", "12-hour clock")
    check(clockText(9, 5, true) = "09:05" and clockText(21, 30, true) = "21:30", "24-hour clock")

    ' A genre takes in the words its name promises.
    m.genreWords = invalid
    m.radioGenres = [{ id: "hip hop", name: "Hip-hop & rap", words: ["hip hop", "hip-hop", "hiphop", "rap"] }, { id: "jazz", name: "Jazz" }]
    check(inCategory({ isRadio: true, tags: "hip-hop,urban" }, "hip hop") and inCategory({ isRadio: true, tags: "rap" }, "hip hop"), "hip-hop and rap stations")
    check(inCategory({ isRadio: true, tags: "smooth jazz" }, "jazz") and not inCategory({ isRadio: true, tags: "rock" }, "jazz"), "a genre without more words")
    m.genreWords = invalid

    ' Stats play the channel as today's list has it, keeping the same stream when it is still listed.
    m.directoryCache = []
    m.rawCountryItems = [{ id: "x", name: "X", url: "new", isRadio: false }]
    moved = todaysCopy({ id: "x", name: "X", url: "old", isRadio: false })
    check(moved.url = "new", "a channel that moved plays from its new stream")
    m.rawCountryItems.Push({ id: "x", name: "X", url: "old", isRadio: false })
    check(todaysCopy({ id: "x", name: "X", url: "old", isRadio: false }).url = "old", "a stream still listed stays")
    check(todaysCopy({ id: "y", name: "Y", url: "gone", isRadio: false }).url = "gone", "a channel no longer listed plays as saved")
    m.rawCountryItems = []

    ' Timer settings fall back to their default when too short.
    t = {}
    SaveSetting("stallSecs", "4")
    applyTimerSetting(t, "stallSecs", 10)
    check(t.duration = 15, "a give-up time that is too short")
    SaveSetting("stallSecs", "25")
    applyTimerSetting(t, "stallSecs", 10)
    check(t.duration = 25, "the give-up time chosen")
    SaveSetting("stallSecs", "15")

    ' Clear empties the search and every filter, the country too.
    m.radioMode = false
    m.searchQuery = "news"
    m.searchLocalMatches = [{}]
    SaveSetting("tvCategory", "news")
    SaveSetting("broadcastLang", "es")
    m.lastTvCountry = "FR"
    clearFilters()
    check(m.searchQuery = "" and m.searchLocalMatches.Count() = 0, "Clear empties the search")
    check(Setting("tvCategory") = "any" and Setting("broadcastLang") = "any", "Clear resets category and language")
    check(m.lastTvCountry = "ALL" and Setting("lastTvCountry") = "ALL", "Clear goes back to all countries")
    m.lastTvCountry = "US"

    checkLayout()
    checkStreamPlay()
    checkFreezeAndPlaylists()
    checkFilterCounts()
    checkTvCounts()
    checkKeyHints()
    checkHealth()
    checkSong()
    checkMonogram()
    checkVideoFormat()
    checkLangLookup()
    checkShowIcon()
    checkStopPlayer()
    checkAddHeaders()
    checkListKeys()
end sub

' Counts next to a filter's entries match what choosing it would list, with every other filter applied.
sub checkFilterCounts()
    m.radioMode = true
    m.lastRadioCountry = "DE"
    m.browseReq = "radio_country"
    m.genreWords = invalid
    m.radioGenres = [{ id: "jazz", name: "Jazz" }, { id: "rock", name: "Rock" }]
    m.failed = NewFailed()
    m.rawCountryItems = [{ url: "1", isRadio: true, lang: "german", tags: "jazz" }, { url: "2", isRadio: true, lang: "german,english", tags: "rock" }, { url: "3", isRadio: true, lang: "english", tags: "jazz" }, { url: "4", isRadio: true, lang: "french", tags: "jazz" }]
    SaveSetting("radioGenre", "jazz")
    SaveSetting("broadcastLang", "fr")
    MarkFailed(m.failed, "4", true)
    SaveSetting("hideFailed", "on")
    counts = languageCounts()
    check(counts.any = 2 and counts.de = 1 and counts.en = 1 and counts.fr = invalid, "stations per language: genre and hidden failures count, the language chosen doesn't")
    SaveSetting("hideFailed", "off")
    check(languageCounts().fr = 1, "failed stations count when they show")
    m.lastRadioCountry = "ALL"
    check(languageCounts() = invalid, "worldwide the counts aren't known")
    m.lastRadioCountry = "DE"
    m.radioMode = true

    ' The language list: counts, without the empty ones (the one chosen stays).
    m.countryOverlayTitle = {}
    m.countryLetterBadge = {}
    m.countryOverlay = {}
    m.countryPickerList = { setFocus: sub(on as Boolean)
        end sub }
    m.top = { dialog: invalid, findNode: function(id as String) as Object
            return {}
        end function }
    openCountryPicker("broadcastLang")
    ids = []
    for each it in m.countryPickerItems
        ids.Push(it.id + "=" + it.meta)
    end for
    ' Station 2 is rock, so the jazz filter leaves its English out; station 4 is French (chosen, and shown again).
    check(ids.Join(",") = "any=3,en=1,fr=1,de=1", "languages with stations, and how many")

    ' A station that failed and then played again counts straight away, as the list will show it once chosen.
    SaveSetting("broadcastLang", "any")
    SaveSetting("hideFailed", "on")
    MarkFailed(m.failed, "4", true)
    m.activeGroupType = "radio_country"
    reapplyCurrentCountryFilter()
    MarkFailed(m.failed, "4", false)
    m.countryPickerItems = []
    addCategoryItems("jazz")
    jazz = ""
    for each it in m.countryPickerItems
        if it.id = "jazz" then jazz = it.meta
    end for
    check(jazz = "3", "genre counts follow failures since the list was drawn: " + jazz)
    SaveSetting("hideFailed", "off")
    m.activeGroupType = "tv_country"
    SaveSetting("radioGenre", "any")
    SaveSetting("broadcastLang", "any")
    m.rawCountryItems = []
    m.radioMode = false
end sub

' TV counts come from the background task: asked once per set of filters, used when they come, and the open
' list filled again with them, keeping its place.
' The rows above a list's A-Z part are one stop for a held key; the instructions follow what each place can do.
' A stand-in for a Label or group: its size follows its text (10 a letter) or its children.
function fakeLabel() as Object
    return { text: "", visible: true, kids: [], translation: [0, 0]
        boundingRect: function() as Object
            w = Len(m.text) * 10
            for each k in m.kids
                if k.visible and Len(k.text) * 10 > w then w = Len(k.text) * 10
            end for
            return { width: w, height: 40 }
        end function
        createChild: function(kind as String) as Object
            k = fakeLabel()
            m.kids.Push(k)
            return k
        end function
        getChildCount: function() as Integer
            return m.kids.Count()
        end function
        getChild: function(i as Integer) as Object
            return m.kids[i]
        end function
    }
end function

'' A player that plays or loads is stopped; one already idle isn't asked again (stopping holds the screen).
sub checkStopPlayer()
    for each st in ["playing", "buffering", "paused"]
        p = { state: st }
        stopPlayer(p)
        check(p.control = "stop", "a player that is " + st + " is stopped")
    end for
    for each st in ["none", "stopped", "finished", "error"]
        p = { state: st }
        stopPlayer(p)
        check(p.control = invalid, "a player that is " + st + " is left alone")
    end for
end sub

' Headers go on a transfer or a player's agent as given.
sub checkAddHeaders()
    target = { sent: {}, AddHeader: sub(name as String, value as String)
            m.sent[name] = value
        end sub }
    AddHeaders(target, { "User-Agent": "A/1", "Referer": "https://r.example/" })
    check(target.sent["User-Agent"] = "A/1" and target.sent["Referer"] = "https://r.example/" and target.sent.Count() = 2, "headers are added as given")
end sub

' The song a station plays: asked as it starts playing and every 30 seconds, shown under its name.
sub checkSong()
    saved = { cur: m.current, audio: m.audioPlayer, fs: m.fullscreen, links: m.playlistLinks }
    ' Where MainScene.xml puts them.
    m.songBase = invalid
    m.nowSong = { id: "nowSong" }
    m.nowDivider = { id: "nowDivider", translation: [0, 106] }
    m.listKeys = { id: "listKeys", translation: [0, 128] }
    m.radioStageSong = { id: "radioStageSong" }
    m.radioStageMetaRow = { id: "radioStageMetaRow", translation: [960, 608] }
    m.radioStageClock = { id: "radioStageClock", translation: [260, 650] }
    m.songTimer = {}
    m.song = { url: "", title: "" }
    m.songTask = invalid
    m.playlistLinks = {}
    m.fullscreen = false
    m.sleepEnded = false
    m.audioPlayer = { state: "playing" }
    m.started = []
    m.current = { name: "Jazz", url: "https://ice.example/jazz.mp3", isRadio: true, codec: "MP3", userAgent: "Agent/2" }
    startSong()
    check(m.started.Count() = 1 and m.started[0].req = "now_playing" and m.started[0].param = "https://ice.example/jazz.mp3" and m.started[0].query.headers["User-Agent"] = "Agent/2", "a station is asked for its song as it plays, with its headers")
    check(m.songTimer.control = "start", "and again every 30 seconds")
    startSong()
    check(m.started.Count() = 1, "once: playing again after buffering doesn't ask again")

    m.songTask = { token: 7 }
    acceptResult({ requestType: "now_playing", param: "https://ice.example/jazz.mp3", token: 7, ok: true, items: ["Miles Davis - So What"] }, false)
    check(m.songTask = invalid and m.nowSong.text = "Miles Davis - So What" and m.nowSong.visible, "the song shows under the station's name")
    check(m.nowDivider.translation[1] = 146 and m.listKeys.translation[1] = 168, "the lines below move down for it")
    check(not m.radioStageSong.visible and m.radioStageMetaRow.translation[1] = 672 and m.radioStageClock.translation[1] = 714, "on the full-screen stage only in full screen, the details below it")
    m.fullscreen = true
    placeStageSong()
    check(m.radioStageSong.visible and m.radioStageSong.text = "Miles Davis - So What", "in full screen too")
    m.fullscreen = false

    ' The tick asks one question at a time, and only while the station plays.
    m.songTask = { token: 8 }
    askSong()
    check(m.started.Count() = 1, "no second question while one is going on")
    m.songTask = invalid
    askSong()
    check(m.started.Count() = 2, "the next tick asks again")
    m.audioPlayer.state = "paused"
    m.songTimer.control = "start"
    askSong()
    check(m.started.Count() = 2 and m.songTimer.control = "stop", "nothing is asked while it doesn't play")
    m.audioPlayer.state = "playing"

    ' An answer for another station is left out; a new channel forgets the song.
    m.songTask = { token: 9 }
    acceptResult({ requestType: "now_playing", param: "https://other.example/", token: 9, ok: true, items: ["Other"] }, false)
    check(m.nowSong.text = "Miles Davis - So What", "an answer for another station is left out")
    forgetSong()
    check(m.nowSong.text = "" and not m.nowSong.visible and m.nowDivider.translation[1] = 106 and m.listKeys.translation[1] = 128 and m.songTimer.control = "stop", "a new channel takes the song away")
    check(m.radioStageMetaRow.translation[0] = 960 and m.radioStageMetaRow.translation[1] = 608 and m.radioStageClock.translation[1] = 650 and m.nowDivider.translation[1] = 106, "everything back where it was, not further down each time")

    ' A station that sends no title isn't asked again.
    startSong()
    m.songTask = { token: 10 }
    acceptResult({ requestType: "now_playing", param: "https://ice.example/jazz.mp3", token: 10, ok: true, items: [""] }, false)
    check(m.songTimer.control = "stop" and not m.nowSong.visible, "a station without titles isn't asked again")

    ' HLS streams carry none; a playlist link is read through to its stream.
    check(songUrl({ url: "https://x.example/live.m3u8", isRadio: true }) = "" and songUrl({ url: "https://x.example/a", isRadio: true, codec: "HLS" }) = "", "HLS stations aren't asked")
    check(songUrl({ url: "https://x.example/tv.mp4", isRadio: false }) = "", "nor TV channels")
    m.playlistLinks["https://x.example/s.pls"] = { hls: false, url: "https://ice.example/s.mp3" }
    check(songUrl({ url: "https://x.example/s.pls", isRadio: true }) = "https://ice.example/s.mp3" and songUrl({ url: "https://x.example/t.pls", isRadio: true }) = "", "a playlist link is asked through its stream, once read")

    m.current = saved.cur
    m.audioPlayer = saved.audio
    m.fullscreen = saved.fs
    m.playlistLinks = saved.links
    m.song = { url: "", title: "" }
end sub

' An icon or flag shows when there is one, and isn't loaded again when it's the same.
sub checkShowIcon()
    same = CreateObject("roString")
    same.SetString("pkg:/images/flags/fr.png")
    icon = { uri: same, visible: false }
    check(showIcon(icon, "pkg:/images/flags/fr.png") and icon.visible and type(icon.uri) = "roString", "the same picture isn't set again")
    check(showIcon(icon, "pkg:/images/flags/de.png") and icon.uri = "pkg:/images/flags/de.png", "another one is")
    check(not showIcon(icon, "") and not icon.visible and not showIcon(icon, invalid), "none: hidden")
end sub

' A broadcast language by its code: the filter's two letters, or an audio track's three.
sub checkLangLookup()
    check(BroadcastLangInfo("fr").label = "French" and BroadcastLangInfo("zz").code = "any" and BroadcastLangInfo("").label = "Any", "the filter's language, or Any")
    check(BroadcastLangByCode("eng").code = "en" and BroadcastLangByCode("es").label = "Spanish" and BroadcastLangByCode("any") = invalid and BroadcastLangByCode("zz") = invalid, "a track's language by either code; none for Any or an unknown one")
end sub

' The format the player is told comes from what the link ends with.
sub checkVideoFormat()
    check(guessVideoFormat("https://live.example/galaeast/galaeast.isml/hls/galaeast.m3u8") = "hls", "HLS from a Smooth Streaming folder is HLS (told Smooth, the Roku's player crashed)")
    check(guessVideoFormat("https://live.example/ch/ch.ism/manifest(format=m3u8-aapl)") = "hls" and guessVideoFormat("https://live.example/ch/ch.ism/manifest(format=mpd-time-csf)") = "dash", "a Smooth server's HLS and DASH versions")
    check(guessVideoFormat("https://live.example/ch/ch.ism/Manifest") = "ism" and guessVideoFormat("https://live.example/ch.isml/manifest?t=1") = "ism", "Smooth Streaming itself")
    check(guessVideoFormat("https://e.example/a.mpd") = "dash" and guessVideoFormat("https://e.example/a.MP4") = "mp4" and guessVideoFormat("https://e.example/live/index.m3u8?token=x") = "hls" and guessVideoFormat("https://e.example/live") = "hls", "DASH, MP4, HLS, and HLS when it doesn't say")
end sub

' A row without a logo shows the first letters of its first two words, signs left out.
sub checkMonogram()
    check(makeMonogram(".977 Hitz") = "9H" and makeMonogram("'80s Mixed") = "8M" and makeMonogram(".100 Hip hop") = "1H", "signs before a name are left out")
    check(makeMonogram("jazz") = "JA" and makeMonogram("BBC One") = "BO" and makeMonogram("  ") = "TV" and makeMonogram("- - -") = "TV", "letters, one word, or none")
end sub

' Stream health: the readings in full screen, from what the player reports, turned on and off from Options.
sub checkHealth()
    m.loaded = { link: "http://h.example/x" }
    check(healthState("playing", false) = "playing" and healthState("buffering", false) = "buffering" and healthState("paused", false) = "paused", "the player's states keep their names")
    check(healthState("playing", true) = "error" and healthState("error", false) = "error" and healthState("finished", false) = "ended" and healthState("none", false) = "loading" and healthState("stopped", false) = "loading", "a failed stream is an error, the rest load")

    h = newHealth()
    trackHealth(h, "buffering", 1000)
    trackHealth(h, "buffering", 2000)
    check(trackHealth(h, "playing", 2500) = 1500, "time spent buffering adds up")
    trackHealth(h, "buffering", 3000)
    check(trackHealth(h, "playing", 6000) = 1500, "a gap of more than 2.5 s isn't counted")
    check(trackHealth(h, "playing", 7000) = 1500, "nor is time playing")

    check(mbpsText(4200000) = "4.20 Mbps" and mbpsText(4204999) = "4.20 Mbps" and mbpsText(950000) = "0.95 Mbps" and mbpsText(12345678) = "12.35 Mbps", "bits a second read as Mbps with two decimals")
    check(DecimalText(0, 1) = "0.0" and DecimalText(3.47, 1) = "3.5" and DecimalText(12.04, 1) = "12.0" and DecimalText(2.6, 2) = "2.60" and DecimalText(0.05, 2) = "0.05", "rounded, with every decimal shown")
    check(Pad2(7) = "07" and Pad2(0) = "00" and Pad2(12) = "12", "clock parts have two digits")
    check(formatName("mpeg4_10b") = "H.264" and formatName("hevc") = "HEVC" and formatName("aac_adts") = "AAC" and formatName("MPEG4_10B") = "H.264" and formatName("mpg123") = "MP3" and formatName("none") = "" and formatName(invalid) = "" and formatName("xyz") = "XYZ", "the Roku's formats get the names people know")

    rows = healthRows({ width: 1920, height: 1080, bitrate: 4200000, videoFormat: "mpeg4_10b", audioFormat: "aac", measured: 25000000, bufferedMs: 1500 })
    check(FormatJson(rows) = FormatJson([["Video", "1920×1080" + MetaSep() + "4.20 Mbps"], ["Codec", "H.264"], ["Audio", "AAC"], ["Connection speed", "25.00 Mbps"], ["Time buffering", "1.5 s"]]), "a video's readings")
    rows = healthRows({ width: 0, height: 0, bitrate: 0, videoFormat: invalid, audioFormat: "mp3", measured: 0, bufferedMs: 0 })
    check(FormatJson(rows) = FormatJson([["Audio", "MP3"], ["Time buffering", "0.0 s"]]), "only what the player reported (a station)")

    saved = { fs: m.fullscreen, cur: m.current, sleep: m.sleepEnded, failed: m.streamFailed, video: m.videoPlayer }
    tile = fakeLabel()
    tile.visible = false
    tile.parts = { healthTitle: fakeLabel(), healthState: fakeLabel(), healthNames: fakeLabel(), healthValues: fakeLabel(), healthBg: fakeLabel() }
    tile.findNode = function(id as String) as Object
        return m.parts[id]
    end function
    m.healthTile = tile
    m.healthTimer = {}
    m.healthClock = CreateObject("roTimespan")
    m.health = newHealth()
    m.fullscreen = true
    m.current = { name: "Nature", url: "https://example.org/n.m3u8", isRadio: false }
    m.sleepEnded = false
    m.streamFailed = false
    ' As a Roku reported a real stream: its playlist says 128 kbps, its segments come at 2 Mbps.
    m.videoPlayer = { state: "playing", streamingSegment: { width: 1280, height: 720 }, streamInfo: { streamBitrate: 128000, measuredBitrate: 0 }, videoFormat: "hevc", audioFormat: "aac" }
    SaveSetting("health", "off")
    syncHealth()
    check(not tile.visible and m.healthTimer.control = invalid, "off by default: nothing shown or read")
    SaveSetting("health", "on")
    syncHealth()
    check(tile.visible and m.healthTimer.control = "start", "turned on: shown in full screen and read every second")
    check(tile.parts.healthValues.kids[0].text = "1280×720" + MetaSep() + "0.13 Mbps", "before a segment came: the bitrate the playlist declares")
    m.videoPlayer.downloadedSegment = { segSize: 1000000, segDuration: 4000, segType: 0 }
    syncHealth()
    check(tile.parts.healthState.text = "Playing" and tile.parts.healthNames.kids[0].text = "Video" and tile.parts.healthValues.kids[0].text = "1280×720" + MetaSep() + "2.00 Mbps", "the state and readings show")
    ' Another channel loads: the player still holds the last one's readings, so none show until it plays.
    m.health = newHealth()
    m.videoPlayer.state = "buffering"
    syncHealth()
    check(tile.parts.healthState.text = "Buffering" and tile.parts.healthNames.kids[0].text = "Time buffering" and tile.parts.healthValues.kids[0].text = "0.0 s", "the next channel shows no readings of the last one")
    m.videoPlayer.state = "playing"
    syncHealth()
    check(tile.parts.healthNames.kids[0].text = "Video" and tile.parts.healthValues.kids[0].text = "1280×720" + MetaSep() + "2.00 Mbps", "its own once it plays")
    tile.parts.healthState.text = "drawn"
    syncHealth()
    check(tile.parts.healthState.text = "drawn", "the same readings aren't drawn again")
    ' An audio segment (no size) keeps the picture's size and bitrate.
    m.videoPlayer.streamingSegment = { width: 0, height: 0 }
    m.videoPlayer.downloadedSegment = { segSize: 64000, segDuration: 4000, segType: 1 }
    syncHealth()
    check(tile.parts.healthValues.kids[0].text = "1280×720" + MetaSep() + "2.00 Mbps", "an audio segment doesn't change the video row")
    names = tile.parts.healthNames
    wide = tile.parts.healthBg.width
    check(names.kids.Count() = 4 and wide = 56 + Len("Time buffering") * 10 + 24 + Len("1280×720" + MetaSep() + "2.00 Mbps") * 10, "the tile fits its widest row")
    check(tile.translation[0] = 1848 - wide and tile.translation[1] = 54, "in the top right corner")
    m.videoPlayer.streamingSegment = { width: 640, height: 360 }
    m.videoPlayer.downloadedSegment = { segSize: 400000, segDuration: 4000, segType: 2 }
    syncHealth()
    check(tile.parts.healthBg.width = wide, "the tile doesn't shrink while shown")
    m.streamFailed = true
    syncHealth()
    check(tile.parts.healthState.text = "Playback error", "a failed stream says so")
    m.streamFailed = false
    ' A station: its stream's declared bitrate isn't shown (its details have the real one).
    m.current = { name: "Jazz", url: "https://ice.example/j.mp3", isRadio: true }
    savedAudio = m.audioPlayer
    m.audioPlayer = { state: "playing", streamInfo: { streamBitrate: 128000, measuredBitrate: 0 }, audioFormat: "mpg123" }
    m.health = newHealth()
    m.health.width = 0
    syncHealth()
    check(tile.parts.healthNames.kids[0].text = "Audio" and tile.parts.healthValues.kids[0].text = "MP3" and not tile.parts.healthNames.kids[1].text = "Video", "a station shows its format, no declared bitrate")
    m.audioPlayer = savedAudio
    m.current = { name: "Nature", url: "https://example.org/n.m3u8", isRadio: false }
    m.sleepEnded = true
    syncHealth()
    check(not tile.visible and m.healthTimer.control = "stop", "hidden once the sleep timer ended playback")
    m.sleepEnded = false
    m.fullscreen = false
    syncHealth()
    check(not tile.visible, "and outside full screen")
    m.fullscreen = true
    syncHealth()
    check(tile.parts.healthBg.width < wide, "measured afresh when shown again")

    SaveSetting("health", "off")
    m.healthTile = { visible: false }
    m.health = newHealth()
    m.fullscreen = saved.fs
    m.current = saved.cur
    m.sleepEnded = saved.sleep
    m.streamFailed = saved.failed
    m.videoPlayer = saved.video
    m.loaded = invalid
end sub

sub checkKeyHints()
    items = holdItems("Cow,Bat,Ant,Ape,Bee,Cod")
    check(letterStep(items, 4, -1, 2) = 2 and letterStep(items, 2, -1, 2) = 0, "up: to the A-Z part's start, then the rows above it, at the top")
    check(letterStep(items, 1, 1, 2) = 2 and letterStep(items, 1, -1, 2) = 0 and letterStep(items, 0, -1, 2) = -1, "inside the rows above: down to the letters, up to the top, then no further")
    check(letterStep(items, 3, 1, 6) = -1 and letterStep(items, 0, 1, 6) = -1, "a list without an A-Z part never jumps")

    node = {}
    m.browseGroup = { visible: true } ' the lists show: no panel covers them
    m.listKeys = node
    m.current = invalid
    m.showAddRow = false
    m.chipBar = { visible: true }
    m.shownChannels = holdItems("Ant,Ape,Bat,Bee,Cat,Cod,Cow,Dog,Eel,Elk")
    m.listAlphaStart = invalid
    updateHints("list")
    texts = []
    for each h in node.hints
        texts.Push(h.keys + "=" + h.text)
    end for
    check(texts.Join(",") = "ok=Play, then full screen,star=Add to or remove from a group,hold updown=Jump by letter,replay=Filters,left or back=Show menu", "the channel list's keys: " + texts.Join(","))
    check(node.words.or = "or" and node.words.hold = "Hold", "the joining words come along, translated")
    ' The menu's keys say what the list holds.
    updateHints("menu")
    check(node.hints[1].text = "Go into channel list", "TV's menu goes into the channel list")
    m.radioMode = true
    updateHints("menu")
    check(node.hints[1].text = "Go into station list", "Radio's into the station list")
    m.radioMode = false
    ' What OK, RIGHT and * do depends on the row highlighted: only what works there is shown.
    savedList = m.channelList
    savedCountries = m.shownCountries
    m.current = { name: "Nature", url: "https://example.org/n.m3u8" }
    m.channelList = { itemFocused: 0, hasFocus: listUnfocused }
    m.showAddRow = true
    m.shownCountries = []
    updateHints("list")
    check(node.hints[0].keys = "ok" and node.hints[0].text = "Add a channel" and node.hints[1].keys <> "right" and node.hints[1].keys <> "star", "on Add a channel: OK adds one, nothing to play or put in a group")
    m.channelList.itemFocused = 1
    updateHints("list")
    check(node.hints[0].text = "Play, then full screen" and node.hints[1].text = "Full screen" and node.hints[2].text = "Groups or delete", "on one of my channels")
    m.showAddRow = false
    m.shownCountries = [{ code: "PA", name: "Panama" }]
    m.channelList = { itemFocused: 0, currFocusRow: 0, hasFocus: function() as Boolean
            return true
        end function }
    updateHints("list")
    check(node.hints[0].text = "Open" and node.hints[1].keys <> "right" and node.hints[1].keys <> "star", "on a country found by search: OK opens it")
    m.channelList.itemFocused = 1
    onChannelItemFocused()
    check(node.hints[0].text = "Play, then full screen" and node.hints[2].text = "Add to or remove from a group", "moving down to a channel shows its keys")
    ' While a station plays the Roku takes * for its own panel: no hint for it until the sound stops.
    savedAudio = m.audioPlayer
    m.current = { name: "Jazz", url: "https://example.org/j.mp3", isRadio: true }
    m.sleepEnded = true ' only the hints: handlePlayerState leaves a stopped player alone
    m.loaded = { link: m.current.url, kind: "mp3", sure: false } ' the player holds it
    for each st in ["buffering", "playing", "stopped"]
        m.audioPlayer = { state: st }
        onAudioState()
        stars = 0
        for each h in node.hints
            if h.keys = "star" then stars = stars + 1
        end for
        check(stars = iifInt(st = "stopped", 1, 0), "the * hint while a station is " + st + ": " + stars.ToStr())
    end for
    m.sleepEnded = false
    m.loaded = invalid
    m.audioPlayer = savedAudio
    m.channelList = savedList
    m.shownCountries = savedCountries
    m.current = invalid
    m.shownChannels = holdItems("Cow,Ant,Dog,Bat,Eel,Ape,Cat,Bee,Fox,Asp")
    m.listAlphaStart = invalid
    updateHints("list")
    check(node.hints.Count() = 4, "no letter jumps in a ranked list, so no such hint")
    node.hints = invalid
    updateHints("list")
    check(node.hints = invalid, "the same keys again aren't laid out again")

    m.playlist = [{ url: "a" }]
    m.current = { url: "a", isRadio: true }
    m.prevChannel = invalid
    m.streamFailed = false
    m.sleepEnded = false
    keys = []
    for each h in fullscreenKeys()
        keys.Push(h.keys)
    end for
    check(keys.Join(",") = "hold ok,ok or back,left,playpause", "full screen with nothing to change to: " + keys.Join(","))
    m.playlist.Push({ url: "b" })
    m.prevChannel = { url: "c", isRadio: true }
    m.streamFailed = true
    texts = []
    for each h in fullscreenKeys()
        texts.Push(h.keys + "=" + h.text)
    end for
    check(texts.Join(",") = "updown=Change station,hold ok=Options,replay=Previous,ok=Try again,back=Close,left=List,playpause=Pause", "full screen after a stream stopped: " + texts.Join(","))
    ' A TV channel played before switching to Radio is no previous station: no key for it.
    m.prevChannel = { url: "c", name: "00s Replay" }
    keys = []
    for each h in fullscreenKeys()
        keys.Push(h.keys)
    end for
    check(keys.Join(",").Instr("replay") < 0, "no Previous key for a channel of the other kind")
    ' Radio mode still playing a TV channel, after a station: the message is about channels.
    wasRadio = m.radioMode
    m.radioMode = true
    m.current = { url: "a", isRadio: false }
    m.prevChannel = { url: "c", isRadio: true }
    m.message = ""
    switchToPrevious()
    check(m.message = "No previous channel yet", "no previous channel: worded for the TV channel playing, not the mode")
    m.radioMode = wasRadio
    m.streamFailed = false
    m.current = invalid
    m.prevChannel = invalid
    m.playlist = []
    m.chipBar = invalid
end sub

sub checkTvCounts()
    m.radioMode = false
    m.lastTvCountry = "US"
    m.failed = NewFailed()
    m.countryNames = {}
    m.tvCountries = [{ code: "FR", name: "France" }, { code: "IN", name: "India" }, { code: "US", name: "United States" }]
    m.tvCategories = [{ id: "music", name: "Music" }, { id: "news", name: "News" }, { id: "kids", name: "Kids" }]
    m.tvCounts = invalid
    m.tvCountsAsked = ""
    m.started = []
    SaveSetting("hideGeo", "on")
    SaveSetting("broadcastLang", "es")
    check(languageCounts() = invalid and m.started.Count() = 1 and m.started[0].req = "tv_counts", "TV language counts are asked of the task")
    q = m.started[0].query
    check(q.picker = "broadcastLang" and q.country = "US" and q.lang = "Spanish" and q.geo = true and q.failed.Count() = 0 and q.langs.Count() = BroadcastLanguages().Count() - 1, "the question names the list and every filter in use")
    check(m.started[0].param = q.key, "the request carries its key")
    languageCounts()
    check(m.started.Count() = 1, "asked once while the answer is on its way")

    ' Failed streams are part of the question only while they're hidden.
    MarkFailed(m.failed, "http://x/1", true)
    check(tvCountQuery("browse").key = tvCountQuery("browse").key and tvCountQuery("browse").failed.Count() = 0, "failures shown: not in the question")
    SaveSetting("hideFailed", "on")
    hidden = tvCountQuery("browse")
    check(hidden.failed.DoesExist("http://x/1"), "failures hidden: in the question")
    MarkFailed(m.failed, "http://x/2", true)
    check(tvCountQuery("browse").key <> hidden.key, "another failure asks again")
    SaveSetting("hideFailed", "off")

    ' An answer for older filters is dropped; a failed one is asked again next time.
    acceptResult({ requestType: "tv_counts", param: "old", ok: true, counts: { counts: { English: 9 }, all: 9 } }, false)
    check(m.tvCounts = invalid, "an answer for other filters isn't used")
    acceptResult({ requestType: "tv_counts", param: q.key, ok: false }, false)
    check(m.tvCounts = invalid and m.tvCountsAsked = "", "no answer: asked again")
    languageCounts()
    check(m.started.Count() = 2, "asked again after no answer")

    m.countryOverlayTitle = {}
    m.countryLetterBadge = {}
    m.countryOverlay = { visible: false }
    m.countryPickerList = { itemFocused: 0, currFocusRow: 0.0, setFocus: sub(on as Boolean)
        end sub }
    ' The same stand-in for a node each time it is looked up, so what was put on it can be read back.
    m.top = { dialog: invalid, nodes: {}, findNode: function(id as String) as Object
            if m.nodes[id] = invalid then m.nodes[id] = {}
            return m.nodes[id]
        end function }
    m.holdTimer = {}
    m.global = { heldRow: invalid }
    ' A count still going on isn't stopped (it may be building the catalog): the latest one asked waits for it.
    savedAsked = m.tvCountsAsked
    started = m.started.Count()
    m.countsTask = { state: "run" }
    m.tvCountsAsked = "older"
    tvCounts("broadcastLang")
    check(m.started.Count() = started and m.countsQueued <> invalid, "a new count waits while one is going on")
    acceptResult({ requestType: "tv_counts", param: "older", ok: true, counts: { counts: {}, all: 1 } }, false)
    check(m.started.Count() = started + 1 and m.started[started].param = m.tvCountsAsked and m.countsQueued = invalid, "then starts once that one is done")
    check(m.tvCounts = invalid or m.tvCounts.key <> "older", "the older answer isn't used")
    m.countsTask = invalid
    m.tvCountsAsked = savedAsked
    ' Keys: only what changes that list's counts.
    browseKey = tvCountQuery("browse").key
    m.lastTvCountry = "FR"
    check(tvCountQuery("browse").key = browseKey and tvCountQuery("broadcastLang").key <> q.key, "the country list's counts don't depend on the country chosen; the languages' do")
    m.lastTvCountry = "US"
    SaveSetting("broadcastLang", "fr")
    check(tvCountQuery("broadcastLang").key = q.key and tvCountQuery("browse").key <> browseKey, "the language list's counts don't depend on the language chosen; the countries' do")
    SaveSetting("broadcastLang", "es")
    ' The language list open while the counts come: filled again in place.
    openCountryPicker("broadcastLang")
    check(m.countryPickerItems.Count() = BroadcastLanguages().Count() and m.countryPickerItems[1].meta = "", "without counts every language shows, no numbers")
    m.countryOverlay.visible = true
    m.countryPickerMode = "broadcastLang"
    answer = { requestType: "tv_counts", param: m.tvCountsAsked, ok: true, counts: { counts: { English: 40, French: 0, Spanish: 0, German: 3 }, all: 54 } }
    ' Radio's picker open: a TV answer is kept but changes nothing on screen.
    m.radioMode = true
    acceptResult(answer, false)
    check(m.tvCounts <> invalid and m.countryPickerItems[1].meta = "", "radio's picker isn't filled again with TV counts")
    m.radioMode = false
    m.tvCounts = invalid
    ' A letter run going on: filled in only once it ends.
    m.letterRun = { list: m.countryPickerList, picker: true }
    acceptResult(answer, false)
    check(m.countryPickerItems[1].meta = "", "no new rows under a letter run")
    ' A-Z (All languages first): Arabic … English (7), Finnish, French (9), German. Passing French (the list still
    ' gliding from English), which has no channels: on to German, next shown.
    m.countryPickerList.itemFocused = 1
    check(m.countryPickerItems[7].id = "en" and m.countryPickerItems[9].id = "fr", "languages A-Z under All languages")
    m.countryPickerList.currFocusRow = 9.0
    endLetterRun()
    ids = []
    for each it in m.countryPickerItems
        ids.Push(it.id + "=" + it.meta)
    end for
    check(ids.Join(",") = "any=54,en=40,de=3,es=0", "languages with their counts, the chosen one kept: " + ids.Join(","))
    check(m.countryPickerList.jumpToItem = 2 and m.countryPickerItems[2].id = "de", "on the nearest language still shown")
    m.countryPickerList.currFocusRow = 1.0
    refreshPickerCounts()
    check(m.countryPickerList.jumpToItem = 2, "filled once: a picker with its counts isn't redone")
    SaveSetting("broadcastLang", "any")

    ' Countries: a count each, those with none left out (the one chosen stays); All countries when known.
    m.countryOverlay.visible = false
    m.tvCounts = { key: tvCountQuery("browse").key, counts: { FR: 0, US: 12, IN: 5 }, all: -1 }
    openCountryPicker("browse")
    ids = []
    for each it in m.countryPickerItems
        ids.Push(it.id + "=" + it.meta)
    end for
    check(ids.Join(",") = "ALL=" + Loc("Worldwide") + ",IN=5,US=12", "countries with channels and how many: " + ids.Join(","))
    m.tvCounts.all = 30
    openCountryPicker("browse")
    check(m.countryPickerItems[0].meta = "30", "All countries with its count")
    m.radioMode = true
    m.radioCountries = [{ code: "FR", name: "France" }]
    openCountryPicker("browse")
    check(m.countryPickerItems.Count() = 2 and m.countryPickerItems[1].meta = "", "radio countries: no counts")
    m.radioMode = false

    ' Categories worldwide from the catalog; in a country from the list there.
    m.lastTvCountry = "ALL"
    SaveSetting("tvCategory", "kids")
    m.tvCounts = { key: tvCountQuery("category").key, counts: { music: 7, news: 0, kids: 0 }, all: -1 }
    m.countryPickerItems = []
    addCategoryItems("kids")
    ids = []
    for each it in m.countryPickerItems
        ids.Push(it.id + "=" + it.meta)
    end for
    check(ids.Join(",") = "any=,music=7,kids=0", "categories worldwide with their counts: " + ids.Join(","))
    ' The category list A-Z under All categories, with letter jumps; a setting's choices in their order, without.
    m.countryOverlay.visible = false
    openCountryPicker("category")
    ids = []
    for each it in m.countryPickerItems
        ids.Push(it.id)
    end for
    check(ids.Join(",") = "any,kids,music" and m.pickerLetters and m.countryPickerMinIdx = 1, "categories A-Z with letter jumps: " + ids.Join(","))
    check(m.top.findNode("pickerKeys").hints[0].keys = "leftright or hold updown", "its keys say so")
    openCountryPicker("startMode")
    ids = []
    for each it in m.countryPickerItems
        ids.Push(it.id)
    end for
    keys = m.top.findNode("pickerKeys").hints
    check(ids.Join(",") = "last,tv,radio" and not m.pickerLetters and m.countryPickerMinIdx = 3, "a setting's choices keep their order, no letter jumps")
    check(keys.Count() = 2 and keys[0].keys = "ok" and keys[1].keys = "left or back", "and its keys: select, LEFT or BACK close")
    m.countryOverlay.visible = false
    SaveSetting("tvCategory", "any")
    SaveSetting("hideGeo", "off")
    m.lastTvCountry = "US"
    m.tvCounts = invalid
    m.tvCountsAsked = ""
end sub

sub startFetch(reqType as String, param as String, query = invalid as Dynamic)
    m.started.Push({ req: reqType, param: param, query: query })
end sub

' A picture that froze is reloaded, then fails over; a playlist link plays the stream in it.
sub checkFreezeAndPlaylists()
    m.frozen = { pos: -1.0, secs: 0.0 }
    check(frozenFor(10.0, 2) = 0 and frozenFor(12.5, 2) = 0, "a moving position isn't frozen")
    check(frozenFor(12.5, 2) = 2 and frozenFor(12.6, 2) = 4 and frozenFor(12.6, 2) = 6, "a position that stands still")
    check(frozenFor(30.0, 2) = 0, "moving again starts over")

    ' Eight seconds still while playing: reload, three times, then on to the next stream.
    m.audioPlayer = { state: "none" }
    m.videoPlayer = { state: "playing", position: 50.0 }
    m.sleepEnded = false
    m.current = { id: "D.us", name: "D", url: "d", isRadio: false }
    m.playRecorded = true
    m.reloads = []
    m.restarts = 0
    m.frozen = { pos: -1.0, secs: 0.0 }
    for i = 1 to 5
        onFreezeTick()
    end for
    check(m.restarts = 1 and m.freezeTimer.control = "stop", "a frozen picture is reloaded")
    m.videoPlayer.state = "buffering"
    m.freezeTimer.control = "start"
    onFreezeTick()
    check(m.freezeTimer.control = "stop" and m.restarts = 1, "the watch stops when the player isn't playing")
    m.waiting = false
    m.failed = NewFailed()
    m.playRecorded = true
    handlePlayerState("playing")
    check(m.freezeTimer.control = "start", "the watch starts when a stream plays")

    check(isPlaylistLink("http://r.example/live.M3U?x=1") and isPlaylistLink("http://r.example/a.pls") and not isPlaylistLink("http://r.example/a.m3u8"), "playlist links")
    nl = Chr(10)
    check(PlaylistStream(nl + nl + "  " + nl + "#EXTM3U" + nl + "#EXTINF:-1,Radio" + nl + "http://s.example/a.mp3" + nl).url = "http://s.example/a.mp3", "blank lines before a playlist")
    check(PlaylistStream(nl + "  " + nl + "#EXTM3U" + nl + "#EXT-X-VERSION:3" + nl + "seg.m3u8").hls, "an HLS stream behind a .m3u link, blank lines first")
    pls = "[playlist]" + nl + "NumberOfEntries=1" + nl + "File1=https://s.example/b" + nl + "Title1=B"
    check(PlaylistStream(pls).url = "https://s.example/b" and not PlaylistStream(pls).hls, "a PLS playlist")
    check(PlaylistStream("").url = "" and PlaylistStream("garbage").url = "", "nothing to play")

    ' Qualities from a master playlist: by height, or by bitrate when a level gives no size (Pluto TV).
    q = Chr(34)
    master = "#EXTM3U" + nl + "#EXT-X-STREAM-INF:BANDWIDTH=3000000,RESOLUTION=1280x720,CODECS=" + q + "avc1,mp4a" + q + nl + "a.m3u8" + nl
    master = master + "#EXT-X-STREAM-INF:RESOLUTION=854x480,BANDWIDTH=1200000" + nl + "d.m3u8" + nl
    master = master + "#EXT-X-STREAM-INF:RESOLUTION=1920x1080,BANDWIDTH=5540000" + nl + "b.m3u8" + nl
    master = master + "#EXT-X-STREAM-INF:BANDWIDTH=2650000,RESOLUTION=1280x720" + nl + "c.m3u8" + nl
    levels = StreamLevels(master)
    check(levels.Count() = 3 and levels[0].label = "1080p" and levels[1].label = "720p" and levels[2].label = "480p", "qualities by height, best first, once each")
    check(levels[0].kbps = 5540 and levels[1].kbps = 3000, "a height caps at its best level")
    mixed = StreamLevels(master + "#EXT-X-STREAM-INF:BANDWIDTH=400000" + nl + "e.m3u8" + nl)
    check(mixed.Count() = 5 and mixed[4].label = "0.40 Mbps", "by bitrate when one level gives no size")
    pluto = "#EXTM3U" + nl + "#EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH=720000" + nl + "1.m3u8" + nl + "#EXT-X-STREAM-INF:PROGRAM-ID=1,BANDWIDTH=2650000" + nl + "2.m3u8" + nl
    rates = StreamLevels(pluto)
    check(rates.Count() = 2 and rates[0].label = "2.65 Mbps" and rates[1].label = "0.72 Mbps" and rates[1].kbps = 720, "qualities by bitrate without sizes")
    check(StreamLevels("#EXTM3U" + nl + "#EXTINF:6," + nl + "seg.ts").Count() = 0, "a stream with one quality has nothing to choose")

    ' The Quality row and its page.
    m.current = { id: "P.us", name: "P", url: "http://p.example/m.m3u8", isRadio: false }
    m.levels = { url: m.current.url, items: levels }
    m.quality = { url: "", kbps: 0 }
    ' The levels are read with the stream's own headers, as the player sends them.
    m.levels = invalid
    m.started = []
    m.current = { id: "P.us", name: "P", url: "http://p.example/m.m3u8", isRadio: false, userAgent: "Agent/1", referrer: "https://ref.example/" }
    qualityChoices()
    check(m.started.Count() = 1 and m.started[0].req = "levels" and m.started[0].query.headers["User-Agent"] = "Agent/1" and m.started[0].query.headers["Referer"] = "https://ref.example/", "the levels are read with the stream's headers")
    ' Levels that come while the options are open add the Quality row: the highlight stays on its row.
    m.levelsTask = { token: 41 }
    m.optionsOverlay = { visible: true }
    m.optionsSub = ""
    m.optionActions = ["change", "captions", "quality", "sleep"]
    m.optionsList = { itemFocused: 1 }
    acceptResult({ requestType: "levels", param: m.current.url, token: 41, ok: true, items: levels }, false)
    check(m.optionsList.jumpToItem = 1, "levels coming in keep the options' highlight on its row")
    m.current = { id: "P.us", name: "P", url: "http://p.example/m.m3u8", isRadio: false }
    m.levels = { url: m.current.url, items: levels }
    choices = qualityChoices()
    check(choices.Count() = 4 and choices[0].label = "Automatic" and qualityIndex(choices) = 0, "Automatic first, chosen until another is")
    m.optionsOverlay = { visible: true }
    m.optionsSub = "quality"
    m.optionsFromList = invalid
    m.optionActions = ["0", "1", "2"]
    m.optionsList = { itemSelected: 2, setFocus: sub(on as Boolean)
        end sub }
    m.restarts = 0
    onOptionSelected()
    check(m.quality.kbps = 3000 and m.restarts = 1 and qualityIndex(qualityChoices()) = 2, "a quality chosen restarts the stream at that level")
    ' Audio tracks: named by language, else by name, else numbered; two switch with OK.
    m.videoPlayer = { state: "none", availableAudioTracks: [{ Track: "a1", Language: "eng" }, { Track: "a2", Language: "spa" }], currentAudioTrack: "a1" }
    tracks = audioTracks()
    check(tracks.Count() = 2 and tracks[0].label = "English" and tracks[1].label = "Spanish" and currentAudioIndex(tracks) = 0, "audio tracks by language")
    chooseAudioTrack()
    check(m.videoPlayer.audioTrack = "a2", "two tracks switch with OK")
    m.videoPlayer.availableAudioTracks.Push({ Track: "a3", Language: "xx", Name: "Commentary" })
    m.videoPlayer.availableAudioTracks.Push({ Track: "a4" })
    m.videoPlayer.currentAudioTrack = "a3"
    tracks = audioTracks()
    check(tracks[2].label = "Commentary" and tracks[3].label = "Track 4" and currentAudioIndex(tracks) = 2, "a track without a known language")
    chooseAudioTrack()
    check(m.optionsSub = "audio" and m.optionActions.Count() = 4, "more tracks open a list")
    m.optionsList.itemSelected = 3
    onOptionSelected()
    check(m.videoPlayer.audioTrack = "a4", "the track chosen in the list")
    m.current = { id: "R", name: "R", url: "http://r.example/x.mp3", isRadio: true }
    check(qualityChoices().Count() = 0, "radio has no quality")
    m.current = invalid
    m.current = invalid
end sub

' A channel with several streams: where it starts, how it moves on when one fails, and what counts as failed.
sub checkStreamPlay()
    cbs = { id: "CBS.us", name: "CBS", url: "s1", isRadio: false, meta: "US  ·  4 streams", streams: [{ url: "s1", label: "KBZK", quality: "720p" }, { url: "s2", label: "", quality: "1080p" }, { url: "s3", label: "KIRO", quality: "", referrer: "https://r.example/" }, { url: "s4", label: "", quality: "" }] }
    m.rawCountryItems = [cbs]
    m.directoryCache = []
    m.groups = invalid
    m.recents = []
    m.favorites = []
    m.failed = NewFailed()

    check(ChannelKey({ id: "CBS.us@KBZK", url: "x", isRadio: false }) = "tv:CBS.us" and ChannelKey({ id: "a@b", url: "x", isRadio: true }) = "radio:a@b", "a TV channel's key leaves out the feed")
    check(ChannelKey({ id: "https://u@h/s", url: "x", isRadio: false }) = "tv:https://u@h/s", "a link stays whole")
    check(chosenStream(cbs, -1).streamAt = 0, "a new channel starts on its first stream")
    MarkFailed(m.failed, "s1", true)
    check(chosenStream(cbs, -1).streamAt = 1, "a stream that failed last time is passed over")
    m.recents = [{ id: "CBS.us@KIRO", name: "CBS KIRO", url: "s3", isRadio: false }]
    check(chosenStream(cbs, -1).streamAt = 2, "the stream played last comes first")
    saved = chosenStream({ id: "CBS.us@SD", name: "CBS", url: "s4", isRadio: false }, -1)
    check(saved.streamAt = 3 and saved.streams.Count() = 4, "a saved channel plays its own stream, with today's others")
    picked = chosenStream(cbs, 0)
    check(picked.streamAt = 0 and picked.url = "s1", "the stream chosen in the list")
    third = withStream(cbs, 2)
    check(third.url = "s3" and third.referrer = "https://r.example/" and cbs.url = "s1", "a stream's own headers, the list left alone")
    check(sameChannel(third, cbs) and sameChannel(cbs, third) and not sameChannel(third, { id: "X.us", url: "s3x", isRadio: false }), "every stream is the same channel")

    ' Failing over: round from the one playing, the untried ones that didn't fail last time first, then the others.
    m.videoPlayer = { state: "none" }
    stubMetaLines()
    m.infoBar = { visible: false }
    m.playerStatus = {}
    m.restarts = 0
    m.current = withStream(cbs, 1)
    m.triedStreams = NewKeySet()
    m.triedStreams["s2"] = true
    m.playingSince = invalid
    MarkFailed(m.failed, "s3", true)
    check(tryNextStream() and m.current.streamAt = 3 and m.restarts = 1, "on to the next stream that didn't fail")
    check(m.playerStatus.text = "Trying backup stream 4 of 4..." and m.nowMeta.text = "United States  ·  Stream 4 of 4  ·  Stream 4", "says which stream it tries")
    check(tryNextStream() and m.current.streamAt = 0, "then those that failed before")
    check(tryNextStream() and m.current.streamAt = 2, "every stream once")
    check(not tryNextStream() and m.restarts = 3, "no stream left: give up")
    m.playingSince = nowEpoch() - 61
    check(tryNextStream() and m.current.streamAt = 3, "a stream that played a minute makes the others worth trying again")
    m.current = { id: "One.us", name: "One", url: "o", isRadio: false }
    check(not tryNextStream(), "a channel with one stream has nothing to fail over to")

    ' Hide failed, Random and surfing: a channel has failed when all of its streams have.
    check(not channelFailed(cbs), "a channel with a working stream hasn't failed")
    for each u in ["s2", "s4"]
        MarkFailed(m.failed, u, true)
    end for
    check(channelFailed(cbs) and channelFailed({ url: "s1" }) and not channelFailed({ url: "zz" }), "every stream failed")
    check(anyStreamIn(cbs, { s3: true }) and not anyStreamIn(cbs, { zz: true }), "the language filter looks at every stream")

    ' Details: counted streams, " / " between values, saved ones with ", " too.
    check(LocMeta("US  ·  News, Kids  ·  4 streams  ·  1080p / 720p") = "United States  ·  News / Kids  ·  4 streams  ·  1080p / 720p", "row details")
    ' The country at the start shows by name (the short one); other parts and unknown codes stay as they are.
    m.countryNames = { "BA": "Bosnia and Herzegovina" }
    check(LocMeta("BA  ·  General") = "Bosnia and Herzegovina  ·  General", "the country's full name in the details")
    check(LocMeta("ZZ  ·  General") = "ZZ  ·  General" and LocMeta("General  ·  BA") = "General  ·  BA", "only a known country code at the start becomes a name")
    check(playingMeta(withStream(cbs, 0)) = "United States  ·  Stream 1 of 4  ·  KBZK  ·  720p" and playingMeta({ meta: "US" }) = "United States", "details while playing")
    check(groupParts({ group: "News, Kids" }).Count() = 2 and groupParts({ group: "News / Kids" })[1] = "kids", "categories saved either way")

    ' Stats saved per stream count for the channel.
    merged = MergeStatKeys([{ key: "tv:CBS.us@KBZK", plays: 2 }, { key: "tv:CBS.us@KIRO", plays: 3 }, { key: "radio:r@x", plays: 1 }])
    check(merged.Count() = 2 and merged[0].key = "tv:CBS.us" and merged[0].plays = 5 and merged[1].key = "radio:r@x", "stats of a channel's streams add up")

    ' OK on a row with several streams asks which; choosing one plays it.
    m.optionsList = { itemSelected: 2, setFocus: sub(on as Boolean)
        end sub }
    m.optionsOverlay = { visible: false }
    m.optionsTitle = {}
    m.optionsHint = {}
    m.optionsKeys = {}
    m.picked = []
    m.failed = NewFailed()
    m.recents = []
    openStreamChoices([cbs], 0)
    check(m.optionsOverlay.visible and m.optionsSub = "stream" and m.optionActions.Count() = 4 and m.optionsTitle.text = "CBS", "the streams to choose from")
    check(m.optionsHint.text = "4 streams. They can show different programs.", "the note above them")
    onOptionSelected()
    check(m.picked.Count() = 1 and m.pickedStream = 2 and not m.optionsOverlay.visible, "the stream chosen plays")

    ' Groups keep streams, not channels: any number of a channel's streams, each with its own details.
    savedType = m.activeGroupType
    m.activeGroupType = "country"
    useGroups([{ name: "Mix", radio: false, sort: "own", items: [] }])
    m.rowIndex = NewKeySet()
    m.current = withStream(cbs, 1)
    toggleFavorite(favoriteEntry(m.current), 0)
    fav = m.favorites[0]
    check(m.favorites.Count() = 1 and fav.url = "s2" and fav.tied = true and fav.streams = invalid, "full screen adds the stream playing")
    check(fav.meta = "US  ·  Stream 2 of 4  ·  1080p", "with that stream's details: " + fav.meta)
    check(isFavorited(m.current) and not isFavorited(withStream(cbs, 0)) and favMark(m.current) = "   ★", "only that stream is in a group")
    loaded = LoadGroups("x")[0].items
    check(loaded.Count() = 1 and loaded[0].tied = true and loaded[0].url = "s2" and FavoriteIn(loaded, favoriteEntry(m.current)), "saved as that stream, still after loading")
    ' * on the channel's row asks which stream, stars on those saved; OK adds one and the page stays for more.
    m.shownCountries = []
    m.showAddRow = false
    m.shownChannels = [cbs]
    m.channelList = { itemFocused: 0, hasFocus: listUnfocused }
    m.optionsOverlay.visible = false
    channelListKey("options")
    check(m.optionsOverlay.visible and m.optionsSub = "stream" and m.optionsHint.text = "Add to or remove from a group", "* on a channel with several streams asks which")
    rows = m.optionsList.content
    check(rows.getChild(1).title = "2  ·  1080p   ★" and rows.getChild(0).title = "1  ·  KBZK  ·  720p", "the stream saved has its star: " + rows.getChild(1).title)
    m.optionsList.itemSelected = 0
    onOptionSelected()
    check(m.optionsSub = "groups" and m.optionsTitle.text = "CBS KBZK" and m.optionsList.content.getChild(0).title = "Mix", "OK on a stream shows its groups")
    onOptionSelected()
    check(m.favorites.Count() = 2 and m.favorites[0].url = "s2" and m.favorites[1].url = "s1" and m.optionsOverlay.visible and m.optionsSub = "groups", "a second stream of the channel is saved too, and the page stays")
    backInOptions()
    check(m.optionsSub = "stream" and m.optionsList.jumpToItem = 0 and m.optionsList.content.getChild(0).title = "1  ·  KBZK  ·  720p   ★", "BACK: the streams again, on the one chosen, with its star")
    m.optionsList.itemSelected = 1
    onOptionSelected()
    m.optionsList.itemSelected = 0
    onOptionSelected()
    check(m.favorites.Count() = 1 and m.favorites[0].url = "s1", "OK on a group the stream is in takes only that one out")
    backInOptions()
    check(m.optionsList.jumpToItem = 1, "the page stays on the stream chosen")
    backInOptions()
    check(not m.optionsOverlay.visible, "and BACK there closes it")
    ' A channel saved whole (before streams could be) becomes the stream added.
    useGroups([{ name: "Mix", radio: false, sort: "own", items: [{ id: "CBS.us", name: "CBS", url: "s1", isRadio: false }] }])
    toggleFavorite(favoriteEntry(withStream(cbs, 2)), 0)
    check(m.favorites.Count() = 1 and m.favorites[0].url = "s3" and m.favorites[0].tied = true, "the stream takes the place of its channel saved whole")
    ' Played before its channel's list came (resumed, from Recent): saved as its stream once the list is there;
    ' a channel saved whole is still that favorite, so it can be taken out.
    resumed = { id: "CBS.us@KIRO", name: "CBS", url: "s3", meta: "US  ·  4 streams", isRadio: false }
    entry = favoriteEntry(resumed)
    check(entry.tied = true and entry.url = "s3" and entry.name = "CBS KIRO", "what plays without its streams known is saved as its stream")
    whole = { id: "CBS.us", name: "CBS", url: "s1", meta: "US  ·  4 streams", isRadio: false }
    savedFavs = m.favorites
    m.favorites = [whole]
    check(favoriteEntry(whole).tied <> true, "a channel saved whole stays itself")
    m.favorites = savedFavs
    ' A saved stream playing is its channel's row, but not another of its streams playing.
    check(sameChannel(m.favorites[0], cbs) and sameChannel(cbs, m.favorites[0]), "a saved stream is its channel's row")
    check(not sameChannel(m.favorites[0], withStream(cbs, 0)) and not sameChannel(m.favorites[0], { id: "CBS.us", url: "s9", streams: [{ url: "s9" }] }), "but not another stream, or a row without it")
    check(m.favorites[0].name = "CBS KIRO" and favoriteEntry(withStream(cbs, 1)).name = "CBS" and favoriteEntry(withStream({ name: "PBS", meta: "US", streams: [{ url: "p1", label: "PBS KQED" }, { url: "p2" }] }, 0)).name = "PBS KQED", "a saved stream is named as in the stream list")
    ' OK on a saved stream plays it without asking, unless it's gone from the channel; the playing mark is on its row.
    second = favoriteEntry(withStream(cbs, 3))
    m.shownChannels = [m.favorites[0], second]
    m.current = withStream(cbs, 3)
    m.optionsOverlay.visible = false
    m.optionsSub = ""
    m.channelList = { itemSelected: 0, hasFocus: listUnfocused }
    m.picked = []
    m.entered = false
    onChannelSelected()
    check(m.picked.Count() = 1 and m.picked[0] = "s3" and not m.entered, "a saved stream plays, though another stream of its channel plays")
    gone = favoriteEntry(withStream(cbs, 0))
    gone.url = "s9"
    m.shownChannels = [gone]
    m.picked = []
    onChannelSelected()
    check(m.picked.Count() = 0 and m.optionsSub = "stream", "a saved stream no longer in the channel: it asks which")
    markPlaying()
    check(markerFlags("tv:CBS.us", "s4") = "fav|play" and markerFlags("tv:CBS.us", "s3") = "fav", "only the row of the stream playing is marked playing")
    check(streamOf("Stream 2 of 4")[1] = 4 and streamOf("Stream 2") = invalid and streamOf("Stream x of 4") = invalid, "a stream's place in its details")
    m.activeGroupType = savedType
    useGroups([])
    m.current = invalid
    m.optionsFromList = invalid
    m.optionsOverlay.visible = false
    m.optionsSub = ""

    ' Change channel opens Search & browse as the menu does: from another list it opens it, and an open one is
    ' only shown again.
    savedGroup = m.activeGroupType
    m.activeGroupType = "favorites"
    m.browseOpens = 0
    m.focusedList = false
    m.optionsSub = ""
    m.optionActions = ["change"]
    m.optionsList.itemSelected = 0
    m.current = withStream(cbs, 0)
    m.fullscreen = true
    onOptionSelected()
    check(m.browseOpens = 1 and not m.fullscreen and m.browseLoading, "Change channel from Groups opens Search & browse")
    check(m.focusedList and not m.focusListWhenLoaded, "and its list takes the highlight")
    m.fullscreen = true
    m.focusListWhenLoaded = false
    onOptionSelected()
    check(m.browseOpens = 1 and m.focusedList and not m.focusListWhenLoaded, "Search & browse already open is shown where it was")
    m.activeGroupType = "favorites"
    showBrowse()
    check(m.browseOpens = 2, "the menu's Search & browse does the same")
    m.activeGroupType = savedGroup

    ' An error in the player moves on to the next stream before anything else (Random, surfing, the message).
    m.failed = NewFailed()
    m.current = withStream(cbs, 0)
    m.triedStreams = NewKeySet()
    m.triedStreams["s1"] = true
    m.sleepEnded = false
    m.randomMode = true
    m.randomAttempts = 0
    handlePlayerState("error")
    check(m.current.streamAt = 1 and m.playerStatus.text = "Trying backup stream 2 of 4...", "a failing stream moves on to the next by itself")
    m.randomMode = false

    ' "4 streams" in the menu language.
    m.i18nMap = { "{0} streams": "{0} flussi" }
    check(LocMeta("US  ·  4 streams") = "United States  ·  4 flussi", "the number of streams is translated")
    m.i18nMap = { "Stream {0} of {1}": "Flusso {0} di {1}" }
    check(LocMeta("US  ·  Stream 2 of 4  ·  East") = "United States  ·  Flusso 2 di 4  ·  East", "a saved stream's place is translated")
    m.i18nMap = invalid

    ' OK on a channel with several streams asks which one first.
    m.optionsOverlay = { visible: false }
    m.current = invalid
    m.showAddRow = false
    m.shownCountries = []
    m.shownChannels = [cbs]
    m.channelList = { itemSelected: 0, hasFocus: listUnfocused }
    m.picked = []
    onChannelSelected()
    check(m.optionsOverlay.visible and m.optionsSub = "stream" and m.picked.Count() = 0, "OK asks which stream")
    m.optionsOverlay.visible = false
    m.rawCountryItems = []
    m.groups = invalid
    m.current = invalid
    m.failed = NewFailed()
end sub

' The bigger menu and list: nothing overlaps, the preview stays 16:9 and on screen, whole rows show below the filters.
sub checkLayout()
    saved = { fs: m.fullscreen, cur: m.current, exp: m.menuExpanded }
    for each id in ["menuColumn", "listColumn", "previewFrame", "playerBox", "playerBg", "videoPlayer", "playerStatus", "nowPanel", "nowDivider", "nowMeta", "nowSong", "nowName", "listKeys", "channelList", "radioStage"]
        m[id] = { translation: [0, 0], width: 0, height: 0, visible: true }
    end for
    m.playerStatus.height = 100 ' as in MainScene.xml: two lines
    savedLines = m.metaLines
    m.metaLines = { nowMeta: { x: 0, w: 920 } }
    m.nowMeta.translation = [52, 56] ' moved right for a flag
    m.fullscreen = false
    m.current = invalid
    m.chipBar = { translation: [0, 88], clippingRect: [0, 0, 880, 52] }
    m.clockTimer = {}
    listW = 880
    menuRight = 48 + 440
    for each expanded in [true, false]
        m.menuExpanded = expanded
        applyBrowseLayout()
        x = m.listColumn.translation[0]
        check(not expanded or x >= menuRight + 16, "the list starts right of the menu")
        check(x + listW + 16 <= m.previewFrame.translation[0], "the preview starts right of the list")
        check(m.previewFrame.translation[0] + m.previewFrame.width <= 1872, "the preview stays inside the screen")
        check(Abs(m.videoPlayer.width * 9 - m.videoPlayer.height * 16) < 16, "the preview is 16:9")
        check(m.nowPanel.translation[1] > m.previewFrame.translation[1] + m.previewFrame.height, "the now-playing panel is below the preview")
        check(Abs(m.playerStatus.translation[1] * 2 + m.playerStatus.height - m.videoPlayer.height) <= 1, "the preview's message is centred in it")
        check(m.nowSong.width = m.videoPlayer.width and m.nowMeta.translation[0] + m.nowMeta.width = m.videoPlayer.width, "the song and details lines end with the preview (cut short there, not at the screen's edge)")
        check(m.metaLines.nowMeta.w = m.videoPlayer.width, "the details line's width with a flag is worked out from the preview's")
        check(m.listKeys.maxWidth = m.videoPlayer.width, "the keys below the preview wrap at its edge")
    end for
    for each chips in [false, true]
        placeChannelList(chips)
        top = m.channelList.translation[1]
        check(not chips or top >= m.chipBar.translation[1] + m.chipBar.clippingRect[3], "the list starts below the filters")
        check(top + m.channelList.clippingRect[3] <= 1050 and m.channelList.numRows >= 8, "at least eight rows, inside the screen")
        check(m.channelList.clippingRect[3] = m.channelList.numRows * 104 - 6, "whole rows only: the highlight is never cut")
        check(m.channelList.clippingRect[2] = listW, "the list keeps its width")
    end for
    m.metaLines = savedLines
    m.fullscreen = saved.fs
    m.current = saved.cur
    m.menuExpanded = saved.exp
end sub

' Opening Search & browse downloads its list: here it's only counted, and the list on screen stands in for it.
sub openBrowse()
    m.browseOpens = m.browseOpens + 1
    m.activeGroupType = "tv_country"
    m.browseLoading = true
end sub

' The options drawer itself is a SceneGraph list, which brs can't build.
sub openOptions()
    m.optionsSub = ""
    m.optionsOpened = true
end sub

sub focusChipBar()
    m.chipsFocused = true
end sub

' REPLAY (or REWIND at the top) in a long channel list goes back to its top and the filters.
sub checkListKeys()
    m.channelList = { itemFocused: 900, hasFocus: listUnfocused }
    m.chipBar = { visible: true }
    m.chipsFocused = false
    check(channelListKey("replay") and m.channelList.jumpToItem = 0 and m.chipsFocused, "REPLAY goes to the top and the filters")
    m.chipsFocused = false
    m.channelList = { itemFocused: 0, hasFocus: listUnfocused }
    check(channelListKey("rewind") and m.chipsFocused, "REWIND at the top too")
    m.chipsFocused = false
    m.channelList = { itemFocused: 5, hasFocus: listUnfocused }
    check(not channelListKey("up") and not m.chipsFocused, "UP inside the list stays in it")
end sub

' Rows: long text scrolls (twice, in the ScrollingLabel) only on the highlighted row.
function newScroller(label as Object) as Object
    m.made = m.made + 1
    return { visible: false }
end function

sub checkScrollingText()
    m.made = 0
    m.scrollers = invalid
    bg = {}
    name = { id: "nameLabel", text: "A very long channel name that does not fit", visible: true, opacity: 1, translation: [214, 12], width: 600, height: 42, horizAlign: "left" }
    meta = { id: "metaLabel", text: "", visible: true, opacity: 1, translation: [214, 58], width: 600, height: 32, horizAlign: "left" }
    paintCard(2, bg, name, meta, invalid)
    s = m.scrollers["nameLabel"]
    check(m.made = 1 and s <> invalid and s.visible and s.text = name.text, "the highlighted row scrolls its text")
    check(s.repeatCount = 2 and s.maxWidth = 600 and s.translation[0] = 214 and s.color = name.color and name.opacity = 0, "twice, in the label's place and colour, the label hidden")
    check(m.scrollers["metaLabel"] = invalid and meta.opacity = 1, "an empty line gets no scrolling copy")
    paintCard(0, bg, name, meta, invalid)
    check(not s.visible and name.opacity = 1, "the row loses the highlight: the label is back, nothing moves")
    name.text = "Another long name"
    name.width = 574
    paintCard(2, bg, name, meta, invalid)
    check(m.made = 1 and s.visible and s.text = "Another long name" and s.maxWidth = 574, "the copy is made once and follows the label")
    name.visible = false
    paintCard(2, bg, name, meta, invalid)
    check(not s.visible, "a hidden label doesn't scroll")
end sub

function holdItems(names as String) as Object
    items = []
    for each n in names.Split(",")
        items.Push({ name: n })
    end for
    return items
end function

' Feeds the rows a held key moves through (100 ms apart) and returns where each one jumped (-1: no jump);
' a jump's own focus change follows it, as the list reports it.
function holdSteps(st as Object, items as Object, offset as Integer, rows as Object, gap as Integer) as Object
    out = []
    for each r in rows
        m.holdNow = m.holdNow + gap
        t = holdJump(st, r, m.holdNow, items, offset)
        out.Push(t)
        if t >= 0 then holdJump(st, t, m.holdNow + 5, items, offset)
    end for
    return out
end function

sub checkHoldJump()
    m.holdNow = 0
    ' Two rows above the channels; channels A x7, B x2, C x2, D, E.
    items = holdItems("Alpha,Apple,Arc,Avo,Axe,Ayo,Azz,Bat,Bee,Cat,Cod,Dog,Eel,Emu")
    st = newHold()
    got = holdSteps(st, items, 2, [2, 3, 4, 5, 6], 100)
    check(got[3] = -1 and got[4] = 9, "holding DOWN: four rows one by one, then to the next letter (B)")
    got = holdSteps(st, items, 2, [10, 12, 14, 15], 100)
    check(got[0] = 11 and got[1] = 13 and got[2] = -1 and got[3] = -1, "each further step goes a letter on (C, D), and stops at the end, no wrap to the top")
    ' Tapping, however many times, never jumps.
    st = newHold()
    got = holdSteps(st, items, 2, [2, 3, 4, 5, 6, 7, 8, 9, 10, 11, 12], 500)
    jumps = 0
    for each t in got
        if t >= 0 then jumps = jumps + 1
    end for
    check(got.Count() = 11 and jumps = 0, "separate presses move one row at a time")
    ' Holding UP: to the start of the letter it is in first, then a letter back each step, stopping at the top.
    items = holdItems("Ant,Ape,Bat,Bee,Cat,Cod,Cow,Cub,Cup,Cut,Cry,Cue,Cyan,Dog,Duck")
    st = newHold()
    got = holdSteps(st, items, 0, [14, 13, 12, 11, 10], 100)
    check(got[3] = -1 and got[4] = 4, "holding UP: to the start of C first")
    got = holdSteps(st, items, 0, [3, 1], 100)
    check(got[0] = 2 and got[1] = 0, "then B, then A, no wrap to the end")
    ' Up from the first channel onto a row above the channels (a country or add row): it stays there.
    st = newHold()
    got = holdSteps(st, items, 1, [15, 14, 13, 12, 11], 100)
    check(got[4] = 5, "up to the start of C")
    got = holdSteps(st, items, 1, [4, 2, 0], 100)
    check(got[0] = 3 and got[1] = 1 and got[2] = -1, "up from the first channel to the row above: no bounce, no wrap")
    ' The list reports a row several times as it glides past (currFocusRow 3.2, 3.6, ...): still one step.
    items = holdItems("Ant,Ape,Arc,Ash,Awe,Axe,Aye,Bat,Bee,Bud,Cat")
    st = newHold()
    jumpedTo = -1
    now = 0
    for row = 0 to 9
        for part = 1 to 4
            now = now + 40
            t = holdJump(st, row, now, items, 0)
            if t >= 0 and jumpedTo < 0 then jumpedTo = t
        end for
    end for
    check(passedRow({ currFocusRow: 3.6 }) = 4 and passedRow({ currFocusRow: 3.4 }) = 3, "the row being passed")
    check(jumpedTo = 7, "a held key still jumps when each row is reported several times (from the As to Bat)")
    ' Slow taps a second apart, each row reported several times as the list glides to it: never a hold.
    st = newHold()
    jumps = 0
    now = 0
    for row = 0 to 9
        now = now + 1000
        for part = 1 to 4
            t = holdJump(st, row, now + part * 40, items, 0)
            if t >= 0 then jumps = jumps + 1
        end for
    end for
    check(jumps = 0, "slow taps with the row reported several times never jump")
    ' Turning round starts over.
    st = newHold()
    got = holdSteps(st, items, 0, [0, 1, 2, 3, 4, 5, 6, 7, 6, 5], 100)
    check(got[8] = -1 and got[9] = -1, "a change of direction moves row by row again")
end sub

' The country names can come in after the list and the playing channel are on screen.
sub checkLateCountryNames()
    m.countryNames = {}
    m.shownChannels = []
    for i = 1 to 40
        m.shownChannels.Push({ id: i.ToStr(), name: "N" + i.ToStr(), meta: "BA  ·  General", url: "u" + i.ToStr() })
    end for
    m.shownCountries = []
    m.showAddRow = false
    m.rowIndex = {}
    m.markedKey = ""
    m.rowsRoot = { rows: [], getChild: testGetChild }
    for i = 1 to 40
        m.rowsRoot.rows.Push({})
    end for
    resetRows()
    ensureRows(0)
    m.current = m.shownChannels[0]
    stubMetaLines()
    check(m.rowsRoot.rows[39].description = "BA  ·  General", "drawn before the names came")
    m.countryNames = { "BA": "Bosnia and Herzegovina" }
    showCountryNames()
    check(m.rowsRoot.rows[0].description = "Bosnia and Herzegovina  ·  General" and m.rowsRoot.rows[39].description = "Bosnia and Herzegovina  ·  General", "the rows show the names once they come")
    check(m.nowMeta.text = "Bosnia and Herzegovina  ·  General" and m.infoMeta.text = m.nowMeta.text and m.radioStageMeta.text = m.nowMeta.text, "so does what is playing")
    m.current = invalid
end sub

' After the hold is seen, the app steps the list a letter at a time until the key is let go.
sub checkLetterRun()
    m.letterRun = invalid
    m.holdKeys = { focused: false, setFocus: sub(on as Boolean)
        m.focused = on
    end sub }
    m.holdTimer = {}
    m.listLetterBadge = {}
    m.letterTimer = {}
    m.global = { heldRow: invalid }
    rowNodes = []
    for i = 0 to 9
        rowNodes.Push({ row: i })
    end for
    list = { focused: false, content: { rows: rowNodes, getChild: function(i as Integer) as Object
        return m.rows[i]
    end function }, setFocus: sub(on as Boolean)
        m.focused = on
    end sub }
    ' One row above the channels: A x2, B, C x3, D, E.
    items = holdItems("Ant,Ape,Bat,Cat,Cod,Cow,Dog,Eel")
    startLetterRun(list, items, 1, 0, 4, 1, false)
    check(m.holdKeys.focused and list.jumpToItem = 4 and m.holdTimer.control = "start" and m.listLetterBadge.letter = "C", "the run takes the keys and shows the letter")
    check(m.global.heldRow.row = 4, "the row reached is named, so it lights itself while the list has no focus")
    onHoldTick()
    check(list.jumpToItem = 7 and m.listLetterBadge.letter = "D" and m.global.heldRow.row = 7, "each tick a letter on")
    check(letterRunKey("down", true) and m.letterRun <> invalid, "the held key itself doesn't stop it")
    onHoldTick()
    onHoldTick()
    check(m.letterRun = invalid and list.focused and m.holdTimer.control = "stop" and list.jumpToItem = 8, "it stops at the end and gives the list back its highlight")
    check(m.global.heldRow = invalid, "no row is named once the list has its highlight back")
    ' Letting go stops it where it is.
    list.focused = false
    startLetterRun(list, items, 1, 0, 8, -1, false)
    onHoldTick()
    check(list.jumpToItem = 7, "up a letter")
    check(letterRunKey("up", false) and m.letterRun = invalid and list.focused and list.jumpToItem = 7, "letting go ends it on the letter reached")
    check(not letterRunKey("down", false), "keys go on as usual when no run goes on")
    ' The country picker shows the letter in its own badge.
    m.countryPickerMode = "browse"
    m.pickerLetters = true
    m.countryPickerItems = items
    m.countryPickerMinIdx = 0
    m.countryLetterBadge = {}
    startLetterRun(list, items, 0, 0, 2, 1, true)
    check(m.countryLetterBadge.letter = "B", "the picker's badge follows")
    endLetterRun()

    ' Rows a tenth of a second apart start a run while the list glides (itemFocused stays where the key went
    ' down), and not once it has stopped (the key was let go before the rows were seen).
    savedClock = m.holdClock
    m.holdClock = { now: 0, TotalMilliseconds: function() as Integer
        m.now = m.now + 100
        return m.now
    end function }
    long = holdItems("Ant,Ape,Asp,Auk,Bat,Bee,Boa,Bug,Cat,Cod,Cow,Dog,Eel")
    list.focused = false
    for each settled in [false, true]
        m.listHold = newHold()
        list.itemFocused = 0
        for r = 0 to 10
            list.currFocusRow = r
            if settled then list.itemFocused = r
            rowPassed(list, m.listHold, long, 0, 0, false)
        end for
        if settled
            check(m.letterRun = invalid and not m.holdKeys.focused, "a list that has stopped starts no run")
        else
            check(m.letterRun <> invalid and list.jumpToItem = 8, "a gliding list steps by letter (from the Bs to Cat)")
            endLetterRun()
            m.holdKeys.focused = false
        end if
    end for
    m.holdClock = savedClock
end sub

' A row looks highlighted when it has the focus or is the row a letter run reached, and only then.
sub checkHeldRowStyle()
    savedTop = m.top
    sameNode = function(other as Object) as Boolean
        return other <> invalid and m.row = other.row
    end function
    mine = { row: 3, isSameNode: sameNode }
    other = { row: 5, isSameNode: sameNode }
    m.top = { itemHasFocus: false, itemContent: mine }
    m.global = { heldRow: invalid }
    m.lastStyleState = -1
    check(nextStyleState(false) = 0, "an idle row")
    m.global.heldRow = other
    check(nextStyleState(false) = -1, "another row reached: unchanged")
    m.global.heldRow = mine
    check(nextStyleState(false) = 2, "the row reached looks highlighted")
    m.global.heldRow = invalid
    check(nextStyleState(true) = 1, "after the run, back to its usual look")
    m.top = savedTop
end sub

' Rows that go by during a letter run don't download their logo; it loads once the run stops.
sub checkLogoWaits()
    m.logoImg = { uri: "", loadStatus: "none", visible: false }
    m.logoFallback = { visible: false }
    m.global = { heldRow: { row: 1 } }
    m.styled = 0
    showLogo("http://logos.example/a.png")
    check(m.logoImg.uri = "" and m.logoFallback.visible and not m.logoImg.visible, "no logo download while a run goes on")
    onHeldRow()
    check(m.logoImg.uri = "" and m.styled = 1, "still running: still waiting, the row redrawn")
    m.global.heldRow = invalid
    onHeldRow()
    check(m.logoImg.uri = "http://logos.example/a.png" and m.logoFallback.visible, "the run stopped: the logo loads, initials until then")
    m.logoImg.uri = ""
    onHeldRow()
    check(m.logoImg.uri = "", "a logo already asked for isn't asked for again")
    showLogo("http://logos.example/b.png")
    check(m.logoImg.uri = "http://logos.example/b.png", "outside a run a logo loads at once")
    m.logoImg.loadStatus = "ready"
    showLogo("http://logos.example/b.png")
    check(m.logoImg.visible and not m.logoFallback.visible, "a loaded logo shows")
    showLogo("")
    check(m.logoImg.uri = "" and m.logoFallback.visible, "no logo: initials")
end sub

sub updateStyle()
    m.styled = m.styled + 1
end sub

' Flags: bundled images by country code, before the details that start with that country.
sub checkFlags()
    m.flagCodes = invalid
    check(flagUri("US") = "pkg:/images/flags/us.png" and flagUri("fi") = "pkg:/images/flags/fi.png", "a country's flag")
    check(flagUri("UK") = "pkg:/images/flags/gb.png", "iptv-org's UK is the British flag")
    check(flagUri("ZZ") = "" and flagUri("USA") = "" and flagUri(invalid) = "" and flagUri("") = "", "no flag for what isn't a country")
    check(metaFlag("US  ·  Music  ·  720p") = "pkg:/images/flags/us.png", "details starting with a country")
    check(metaFlag("Music  ·  US") = "" and metaFlag("tv  ·  Music") = "" and metaFlag("") = "" and metaFlag(invalid) = "", "details that don't start with one")

    stubMetaLines()
    m.countryNames = { FI: "Finland" }
    one = { name: "Radio", meta: "FI  ·  Pop" }
    showMetaLine(m.nowMeta, one)
    line = m.metaLines.nowMeta
    check(m.nowMeta.text = "Finland  ·  Pop" and line.flag.uri = "pkg:/images/flags/fi.png" and line.flag.visible, "the details line shows the flag")
    check(m.nowMeta.translation[0] = 52 and m.nowMeta.width = 868, "the text moves over to make room")
    several = { name: "CBS", meta: "US  ·  General", streams: [{ url: "a" }, { url: "b" }], streamAt: 1 }
    showMetaLine(m.nowMeta, several)
    check(line.flag.visible and line.flag.uri = "pkg:/images/flags/us.png" and m.nowMeta.text = "United States  ·  Stream 2 of 2  ·  Stream 2", "the stream played comes after the country and its flag: " + m.nowMeta.text)
    several.meta = "General"
    showMetaLine(m.nowMeta, several)
    check(not line.flag.visible and m.nowMeta.translation[0] = 0 and m.nowMeta.width = 920 and Left(m.nowMeta.text, 6) = "Stream", "no flag when nothing says the country")
    showMetaLine(m.nowMeta, invalid)
    check(m.nowMeta.text = "" and not line.flag.visible, "nothing playing: an empty line")

    stage = m.metaLines.radioStageMeta
    showMetaLine(m.radioStageMeta, one)
    check(m.radioStageMeta.text = "Finland  ·  Pop" and stage.flag.visible and stage.flag.uri = "pkg:/images/flags/fi.png" and m.radioStageMeta.width = 0, "the radio page's line: flag, and as wide as its text")
    long = { name: "Long", meta: "FI  ·  " + String(80, "a") }
    showMetaLine(m.radioStageMeta, long)
    check(m.radioStageMeta.width = 1400 - 52, "a line too long for the page is cut short, the flag included")
    showMetaLine(m.radioStageMeta, one)
    check(m.radioStageMeta.width = 0, "the next station's line is as wide as its own text again")
    ' Its row keeps a hidden flag's room and the gap after it (and a picture with no width is as wide as its file):
    ' without a flag there is neither, nor a file, so the text alone is centred.
    check(stage.flag.width = 40 and stage.row.itemSpacings[0] = 12, "with a flag: its width and the gap after it")
    showMetaLine(m.radioStageMeta, { name: "Own", meta: "My station" })
    check(m.radioStageMeta.text = "My station" and not stage.flag.visible, "a station of your own has no flag")
    check(stage.flag.width = 0 and stage.flag.uri = "" and stage.row.itemSpacings[0] = 0, "a hidden flag takes no room in the centred row")
    ' A mark on the gap the row was given: a gap set again would be a new one, without it.
    stage.row.itemSpacings.Push(-1)
    showMetaLine(m.radioStageMeta, { name: "Other", meta: "My station" })
    check(stage.row.itemSpacings.Count() = 2, "the row isn't laid out again for the next station without a flag")
    showMetaLine(m.radioStageMeta, one)
    check(stage.flag.visible and stage.flag.width = 40 and stage.flag.uri = "pkg:/images/flags/fi.png" and stage.row.itemSpacings[0] = 12, "and it is all back with the next flag")
    showMetaLine(m.radioStageMeta, long)
    check(m.radioStageMeta.width = 1400 - 52, "a long line still leaves the flag its room")
end sub

' The preview's and full screen's details lines, each with its flag (showMetaLine).
sub stubMetaLines()
    m.nowMeta = { id: "nowMeta", text: "", translation: [0, 56], width: 920 }
    m.infoMeta = { id: "infoMeta", text: "", translation: [72, 180], width: 1776 }
    ' The radio page's line is centred and as wide as its text: 20 pixels a letter here.
    m.radioStageMeta = { id: "radioStageMeta", text: "", width: 0, boundingRect: function() as Object
        return { width: Len(m.text) * 20 }
    end function }
    m.metaLines = {
        radioStageMeta: { flag: { uri: "", visible: false, width: 40 }, w: 1400, centered: true, flagWidth: 40, row: { itemSpacings: [12] } }
        nowMeta: { flag: { uri: "", visible: false, translation: [0, 58], width: 40 }, x: 0, w: 920 }
        infoMeta: { flag: { uri: "", visible: false, translation: [72, 183], width: 40 }, x: 72, w: 1776 }
    }
end sub

' The preview's width can reach the key hints before any hints do: nothing to lay out, and no error.
sub checkKeyHintsBeforeHints()
    savedTop = m.top
    savedBox = m.box
    m.box = { lines: 0, removeChildrenIndex: sub(n as Integer, at as Integer)
        end sub, getChildCount: function() as Integer
            return 0
        end function, createChild: function(kind as String) as Object
            m.lines = m.lines + 1
            return {}
        end function }
    m.top = { hints: invalid, column: false, words: invalid, maxWidth: 400 }
    onHints()
    check(m.box.lines = 0, "no hints yet: no lines")
    m.top = savedTop
    m.box = savedBox
end sub

function testElapsed() as Integer
    return m.ms
end function

sub testMark()
    m.ms = 0
end sub

sub checkStorageFixes()
    m.clockScheduled = true
    m.clockTimer = { control: "start" }
    m.radioStage = { visible: true }
    m.radioStageClock = { visible: false, text: "unchanged" }
    updateRadioClock()
    check(m.clockTimer.control = "stop" and m.radioStageClock.text = "unchanged", "preview stops the hidden radio clock")
    m.current = { isRadio: false }
    m.radioStageClock.visible = true
    m.clockScheduled = true
    m.clockTimer.control = "start"
    updateRadioStage()
    check(not m.radioStage.visible and m.clockTimer.control = "stop", "switching to TV hides the radio stage and stops its clock")
    oldTop = [{ key: "tv:Two.us", plays: 4 }, { key: "tv:One.us@east", plays: 3 }]
    oldMore = [{ key: "tv:One.us@west", plays: 2 }, { key: "tv:Three.us", plays: 1 }]
    m.registry.data["stats_v1"] = FormatJson({ top: oldTop, more: oldMore })
    migrated = LoadStats()
    check(migrated.top[0].key = "tv:One.us" and migrated.top[0].plays = 5 and migrated.more.Count() = 1 and migrated.more[0].key = "tv:Three.us", "old feeds across both lists count once in ranked order")
    m.failed = NewFailed()
    MarkFailed(m.failed, "broken", true)
    SaveFailed(m.failed)
    m.registry.fail = true
    clearData("clearFailed")
    m.registry.fail = false
    check(m.failed.urls.DoesExist("broken") and LoadFailed().urls.DoesExist("broken"), "failed clear keeps both failure lists")

    m.watchClock = invalid
    m.watchDirtyMins = 0
    m.stats = NewStats()
    resetWatchTime()
    m.current = { isRadio: false }
    trackWatch(true)
    check(m.watchTimer.control = "start", "watch timer starts on playback")
    m.watchClock = { ms: 1000, TotalMilliseconds: testElapsed, Mark: testMark }
    onWatchTick()
    check(m.stats.tvMins = 0, "one second at the timer boundary earns no minute")
    m.watchClock.ms = 58000
    handlePlayerState("stopped")
    check(m.watchTimer.control = "stop" and m.watchClock = invalid and m.stats.tvMins = 0, "stop accrues partial time and disables the timer")
    m.current.isRadio = true
    trackWatch(true)
    m.watchClock = { ms: 61000, TotalMilliseconds: testElapsed, Mark: testMark }
    trackWatch(false)
    check(m.stats.radioMins = 1 and m.stats.tvMins = 0, "radio keeps a separate remainder")
    m.current.isRadio = false
    trackWatch(true)
    check(m.watchTimer.duration = 1, "resume schedules only the second left in the minute")
    m.watchClock = { ms: 1000, TotalMilliseconds: testElapsed, Mark: testMark }
    onWatchTick()
    check(m.stats.tvMins = 1 and m.watchDirtyMins = 2, "a resumed second completes the earlier 59 seconds")
    m.watchClock.ms = 59000
    clearData("clearStats")
    m.watchClock.ms = m.watchClock.ms + 1000
    trackWatch(false)
    check(m.stats.tvMins = 0, "clearing stats during playback discards pre-clear elapsed time")
end sub

sub resetTestOverlays()
    m.top = { dialog: invalid }
    m.settingsOverlay = { visible: false }
    m.optionsOverlay = { visible: false }
    m.statsOverlay = { visible: false }
    m.countryOverlay = { visible: false }
    ' The line for the time watched under the preview, and what moves down for it (as in MainScene.xml).
    m.nowWatchedRow = { id: "nowWatchedRow", translation: [0, 96], visible: false }
    m.nowWatched = { text: "" }
    m.nowDivider = { id: "nowDivider", translation: [0, 106] }
    m.listKeys = { id: "listKeys", translation: [0, 128] }
    m.songBase = invalid
    m.song = { url: "", title: "" }
end sub

' Settings redraws its rows: nothing to see here.
sub showSettingsSection(idx as Integer)
end sub

' A stand-in list without the highlight.
function listUnfocused() as Boolean
    return false
end function
