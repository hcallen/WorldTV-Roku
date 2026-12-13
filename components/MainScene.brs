sub init()
    ' UI nodes
    m.browseGroup = m.top.findNode("browseGroup")
    m.menuColumn = m.top.findNode("menuColumn")
    m.listColumn = m.top.findNode("listColumn")
    m.previewFrame = m.top.findNode("previewFrame")
    m.nowPanel = m.top.findNode("nowPanel")
    m.previewLiveBadge = m.top.findNode("previewLiveBadge")
    m.nowName = m.top.findNode("nowName")
    m.nowMeta = m.top.findNode("nowMeta")
    m.nowDivider = m.top.findNode("nowDivider")
    m.hintsLabel = m.top.findNode("hintsLabel")

    m.searchBtnBg = m.top.findNode("searchBtnBg")
    m.globeBtnBg = m.top.findNode("globeBtnBg")
    m.tvBtnBg = m.top.findNode("tvBtnBg")
    m.tvBtnIcon = m.top.findNode("tvBtnIcon")
    m.tvBtnLabel = m.top.findNode("tvBtnLabel")
    m.radioBtnBg = m.top.findNode("radioBtnBg")
    m.radioBtnIcon = m.top.findNode("radioBtnIcon")
    m.radioBtnLabel = m.top.findNode("radioBtnLabel")

    m.menuList = m.top.findNode("menuList")
    m.chipBar = m.top.findNode("chipBar")
    m.chipRow = m.top.findNode("chipRow")
    m.channelList = m.top.findNode("channelList")
    m.listTitle = m.top.findNode("listTitle")
    m.listCount = m.top.findNode("listCount")
    m.listStatus = m.top.findNode("listStatus")

    m.playerBox = m.top.findNode("playerBox")
    m.playerBg = m.top.findNode("playerBg")
    m.videoPlayer = m.top.findNode("videoPlayer")
    m.audioPlayer = m.top.findNode("audioPlayer")
    m.playerStatus = m.top.findNode("playerStatus")

    m.radioStage = m.top.findNode("radioStage")
    m.radioStageBg = m.top.findNode("radioStageBg")
    m.radioLogoCard = m.top.findNode("radioLogoCard")
    m.radioLogo = m.top.findNode("radioLogo")
    m.radioFallbackIcon = m.top.findNode("radioFallbackIcon")
    m.radioStageName = m.top.findNode("radioStageName")
    m.radioStageMeta = m.top.findNode("radioStageMeta")
    m.radioStageClock = m.top.findNode("radioStageClock")

    m.infoBar = m.top.findNode("infoBar")
    m.infoName = m.top.findNode("infoName")
    m.infoMeta = m.top.findNode("infoMeta")
    m.infoHint = m.top.findNode("infoHint")

    m.optionsOverlay = m.top.findNode("optionsOverlay")
    m.optionsTitle = m.top.findNode("optionsTitle")
    m.optionsList = m.top.findNode("optionsList")

    m.countryOverlay = m.top.findNode("countryOverlay")
    m.countryOverlayTitle = m.top.findNode("countryOverlayTitle")
    m.countryLetterBadge = m.top.findNode("countryLetterBadge")
    m.countryLetterLabel = m.top.findNode("countryLetterLabel")
    m.countryPickerList = m.top.findNode("countryPickerList")

    m.statsOverlay = m.top.findNode("statsOverlay")
    m.statsTitle = m.top.findNode("statsTitle")
    m.statTimeHdr = m.top.findNode("statTimeHdr")
    m.statCountriesHdr = m.top.findNode("statCountriesHdr")
    m.statSavedHdr = m.top.findNode("statSavedHdr")
    m.statMostPlayedHdr = m.top.findNode("statMostPlayedHdr")
    m.statTimeVal = m.top.findNode("statTimeVal")
    m.statSplitVal = m.top.findNode("statSplitVal")
    m.statCountriesVal = m.top.findNode("statCountriesVal")
    m.statCountriesSub = m.top.findNode("statCountriesSub")
    m.statSavedVal = m.top.findNode("statSavedVal")
    m.statSavedSub = m.top.findNode("statSavedSub")
    m.statsList = m.top.findNode("statsList")
    m.statsEmpty = m.top.findNode("statsEmpty")

    m.settingsOverlay = m.top.findNode("settingsOverlay")
    m.settingsTitle = m.top.findNode("settingsTitle")
    m.settingsList = m.top.findNode("settingsList")

    m.toastBox = m.top.findNode("toastBox")
    m.toastLabel = m.top.findNode("toastLabel")
    m.fsFocus = m.top.findNode("fsFocus")

    m.holdOkTimer = m.top.findNode("holdOkTimer")
    m.infoTimer = m.top.findNode("infoTimer")
    m.toastTimer = m.top.findNode("toastTimer")
    m.sleepTimer = m.top.findNode("sleepTimer")
    m.clockTimer = m.top.findNode("clockTimer")
    m.watchTimer = m.top.findNode("watchTimer")

    ' Start-up mode
    startMode = LoadSetting("startMode", "last")
    if startMode = "tv"
        m.radioMode = false
    else if startMode = "radio"
        m.radioMode = true
    else
        m.radioMode = (LoadSetting("radioMode", "false") = "true")
    end if

    ' App state
    m.fullscreen = false
    m.menuExpanded = true
    m.modeBtnFocus = 0 ' 0 = none, 1 = TV, 2 = Radio
    m.topBtnFocus = 0  ' 0 = none, 1 = Search, 2 = Countries
    m.chipBarFocused = false
    m.chips = []
    m.chipNodes = []
    m.activeChipIdx = 0
    m.chipFocusIdx = 0
    m.countryAllChannels = []
    m.countryPickerMode = "" ' "browse" or "random"
    m.countryPickerItems = []
    m.countryPickerMinIdx = 0
    m.lastMenuIdx = 0
    m.lastSettingIdx = 1
    m.fetchToken = 0
    m.langToken = -1
    m.pendingRandom = invalid
    m.randomToken = -1
    m.randomCandidates = []
    m.directoryCache = []
    m.rowIndex = {}
    m.playRecorded = false
    m.activeGroupKey = ""
    m.activeGroupType = ""
    m.focusListWhenLoaded = true
    m.lastTvCountry = LoadSetting("lastTvCountry", "US")
    m.lastRadioCountry = LoadSetting("lastRadioCountry", "US")

    m.tvCountries = []
    m.radioCountries = []
    m.tvLangUrls = invalid
    m.tvLangCode = ""
    m.rawCountryItems = []
    m.menuItems = []
    m.settingKeys = []
    m.shownCountries = []
    m.shownChannels = []
    m.showAddRow = false
    m.statsEntries = []
    m.playlist = []
    m.playIndex = -1
    m.current = invalid
    m.prevChannel = invalid
    m.prevPlaylist = invalid
    m.prevPlayIndex = -1

    m.favorites = LoadChannelList("favorites")
    m.favoriteKeys = FavoriteIndex(m.favorites)
    m.recents = LoadChannelList("recents")
    m.customs = LoadChannelList("customs")
    m.stats = LoadStats()
    m.failedUrls = LoadFailedUrls()

    m.randomMode = false
    m.randomAttempts = 0
    m.searchQuery = ""
    m.searchCountriesMatched = []
    m.addStep = 0
    m.addPendingName = ""
    m.zapDir = 0
    m.zapSkips = 0
    m.sleepEndEpoch = 0
    m.sleepWarned = false
    m.fsSpan = CreateObject("roTimespan")
    m.exitSpan = CreateObject("roTimespan")
    m.exitArmed = false
    m.okDownInFs = false
    m.okHoldFired = false
    m.streamFailed = false
    m.sleepEnded = false
    m.watchDirtyMins = 0

    m.tvCategories = [
        { id: "news", name: "News" }
        { id: "sports", name: "Sports" }
        { id: "movies", name: "Movies" }
        { id: "music", name: "Music" }
        { id: "documentary", name: "Documentary" }
        { id: "entertainment", name: "Entertainment" }
        { id: "animation", name: "Animation" }
        { id: "kids", name: "Kids" }
        { id: "comedy", name: "Comedy" }
        { id: "science", name: "Science" }
        { id: "travel", name: "Travel" }
        { id: "weather", name: "Weather" }
    ]

    m.radioGenres = [
        { id: "rock", name: "Rock" }
        { id: "pop", name: "Pop" }
        { id: "jazz", name: "Jazz" }
        { id: "news", name: "News" }
        { id: "talk", name: "Talk" }
        { id: "classical", name: "Classical" }
        { id: "hip hop", name: "Hip-hop & rap" }
        { id: "country", name: "Country music" }
        { id: "electronic", name: "Dance & electronic" }
        { id: "blues", name: "Blues" }
        { id: "oldies", name: "Oldies & classics" }
        { id: "chill", name: "Chill & lounge" }
        { id: "latin", name: "Latin" }
        { id: "reggae", name: "Reggae" }
    ]

    ' Observers
    m.menuList.observeField("itemSelected", "onMenuSelected")
    m.menuList.observeField("itemFocused", "onMenuFocused")
    m.channelList.observeField("itemSelected", "onChannelSelected")
    m.optionsList.observeField("itemSelected", "onOptionSelected")
    m.countryPickerList.observeField("itemSelected", "onCountryPickerSelected")
    m.countryPickerList.observeField("itemFocused", "onCountryPickerFocused")
    m.statsList.observeField("itemSelected", "onStatsSelected")
    m.settingsList.observeField("itemSelected", "onSettingSelected")
    m.settingsList.observeField("itemFocused", "onSettingsFocused")
    m.videoPlayer.observeField("state", "onVideoState")
    m.audioPlayer.observeField("state", "onAudioState")
    m.radioLogo.observeField("loadStatus", "onRadioLogoStatus")
    m.holdOkTimer.observeField("fire", "onHoldOkTimer")
    m.infoTimer.observeField("fire", "onInfoTimer")
    m.toastTimer.observeField("fire", "onToastTimer")
    m.sleepTimer.observeField("fire", "onSleepTick")
    m.clockTimer.observeField("fire", "onClockTick")
    m.watchTimer.observeField("fire", "onWatchTick")
    m.clockTimer.control = "start"
    m.watchTimer.control = "start"

    InitI18n()
    applyStaticTranslations()
    applyCaptionsSetting()
    applyInfoDuration()
    updateModeButtons()
    buildMenu()
    applyBrowseLayout()
    updateHints("menu")
    m.menuList.setFocus(true)

    ' Kick off initial data loads
    startFetch("tv_countries", "")
    startFetch("radio_countries", "")
    if m.radioMode
        openGroup("radio_country", m.lastRadioCountry, countryName(m.lastRadioCountry, true))
    else
        openGroup("tv_country", m.lastTvCountry, countryName(m.lastTvCountry, false))
    end if

    ' Resume last channel if enabled (aligning mode when startMode is "last", or matching active mode)
    if LoadSetting("resume", "on") = "on"
        lastCh = LoadLastChannel()
        if lastCh <> invalid and (startMode = "last" or (lastCh.isRadio = true) = m.radioMode)
            goFs = (LoadSetting("startFull", "off") = "on")
            playChannel([lastCh], 0, goFs)
        end if
    end if
end sub

' ------------------------------------------------------------------ layout

sub applyBrowseLayout()
    if m.fullscreen then return

    foldOn = (LoadSetting("foldMenu", "on") = "on")
    showMenu = (not foldOn) or m.menuExpanded
    m.menuColumn.visible = showMenu

    if showMenu
        m.listColumn.translation = [464, 0]
        m.previewFrame.translation = [1340, 48]
        m.previewFrame.width = 532
        m.previewFrame.height = 302
        m.playerBox.translation = [1342, 50]
        m.playerBg.width = 528
        m.playerBg.height = 298
        m.videoPlayer.width = 528
        m.videoPlayer.height = 298
        m.playerStatus.translation = [24, 112]
        m.playerStatus.width = 480

        m.nowPanel.translation = [1344, 370]
        m.nowDivider.width = 528
        m.hintsLabel.width = 528
        m.nowMeta.width = 528
        updateNowPlayingTitleLayout(528)
    else
        m.listColumn.translation = [56, 0]
        m.previewFrame.translation = [940, 48]
        m.previewFrame.width = 924
        m.previewFrame.height = 520
        m.playerBox.translation = [942, 50]
        m.playerBg.width = 920
        m.playerBg.height = 516
        m.videoPlayer.width = 920
        m.videoPlayer.height = 516
        m.playerStatus.translation = [40, 224]
        m.playerStatus.width = 840

        m.nowPanel.translation = [944, 592]
        m.nowDivider.width = 920
        m.hintsLabel.width = 920
        m.nowMeta.width = 920
        updateNowPlayingTitleLayout(920)
    end if

    updateRadioStage()
end sub

sub updateNowPlayingTitleLayout(panelWidth as Integer)
    if m.current <> invalid
        m.previewLiveBadge.visible = true
        m.nowName.translation = [80, 0]
        m.nowName.width = panelWidth - 80
    else
        m.previewLiveBadge.visible = false
        m.nowName.translation = [0, 0]
        m.nowName.width = panelWidth
    end if
end sub

sub applyPreviewAudioState()
    shouldMute = (not m.fullscreen) and (LoadSetting("previewSound", "on") = "off")
    m.videoPlayer.mute = shouldMute
    m.audioPlayer.mute = shouldMute
end sub

' ------------------------------------------------------------------ fetching

sub applyStaticTranslations()
    m.tvBtnLabel.text = Loc("TV")
    m.radioBtnLabel.text = Loc("Radio")
    if m.current = invalid
        m.nowName.text = Loc("Nothing playing")
        m.playerStatus.text = Loc("Pick a channel to start watching")
    end if
    m.optionsTitle.text = Loc("Options")
    m.settingsTitle.text = Loc("Settings")
    m.statsTitle.text = Loc("Stats")
    m.statTimeHdr.text = Loc("TIME TUNED IN")
    m.statCountriesHdr.text = Loc("COUNTRIES")
    m.statSavedHdr.text = Loc("SAVED")
    m.statMostPlayedHdr.text = Loc("YOUR MOST PLAYED")
    ' (Pairs, not an associative array: those lowercase their keys, and node ids are case-sensitive.)
    hints = [
        ["optionsHint", "OK  choose   ·   LEFT or BACK  close"]
        ["countryOverlaySub", "LEFT / RIGHT  jump by letter   ·   OK  select   ·   BACK  close"]
        ["statsHint", "OK on a channel or station to play   ·   BACK to close"]
        ["settingsHint", "OK or LEFT / RIGHT to change   ·   BACK to close"]
    ]
    for each h in hints
        n = m.top.findNode(h[0])
        if n <> invalid then n.text = Loc(h[1])
    end for
    n = m.top.findNode("statsEmpty")
    if n <> invalid then n.text = Loc("Play some channels or radio stations to see your stats here.")
    n = m.top.findNode("listStatus")
    if n <> invalid and n.text = "Loading channels..." then n.text = Loc("Loading channels...")
end sub

sub ensureTvLangIndex()
    bLang = LoadSetting("broadcastLang", "any")
    if m.tvLangCode <> bLang
        m.tvLangUrls = invalid
        m.tvLangCode = ""
        stopTask(m.tvLangTask)
        m.tvLangTask = invalid
        m.langToken = -1
    end if
    if bLang = "any" or bLang = ""
        m.tvLangUrls = invalid
        m.tvLangCode = ""
        return
    end if
    if m.tvLangCode = bLang and (m.tvLangUrls <> invalid or m.tvLangTask <> invalid) then return
    info = BroadcastLangInfo(bLang)
    if info.iso3 <> ""
        m.tvLangCode = bLang
        m.tvLangUrls = invalid
        startFetch("tv_lang_index", info.iso3)
    end if
end sub

sub stopTask(task as Object)
    if task <> invalid
        task.unobserveField("result")
        task.control = "STOP"
    end if
end sub

sub cancelRandom()
    stopTask(m.randomTask)
    m.randomTask = invalid
    m.pendingRandom = invalid
    m.randomToken = -1
    m.randomMode = false
    m.randomCandidates = []
end sub

sub cancelListFetch()
    cancelRandom()
    m.fetchToken = m.fetchToken + 1
    m.listToken = m.fetchToken
    stopTask(m.listTask)
    m.listTask = invalid
end sub

function cacheable(req as String) as Boolean
    return req = "tv_country" or req = "radio_country" or req = "tv_category" or req = "radio_popular"
end function

sub startFetch(reqType as String, param as String, forRandom = false as Boolean)
    m.fetchToken = m.fetchToken + 1
    if forRandom then m.randomToken = m.fetchToken
    if cacheable(reqType)
        for each entry in m.directoryCache
            if entry.req = reqType and entry.param = param and entry.expires > nowEpoch()
                if not forRandom then m.listToken = m.fetchToken
                acceptResult({ requestType: reqType, param: param, token: m.fetchToken, items: entry.items, ok: true }, true)
                return
            end if
        end for
    end if
    task = CreateObject("roSGNode", "FetchTask")
    task.requestType = reqType
    task.param = param
    task.token = m.fetchToken
    task.observeField("result", "onFetchResult")
    if forRandom
        m.randomTask = task
    else if reqType = "tv_countries"
        stopTask(m.tvCountriesTask)
        m.tvCountriesTask = task
    else if reqType = "radio_countries"
        stopTask(m.radioCountriesTask)
        m.radioCountriesTask = task
    else if reqType = "tv_lang_index"
        stopTask(m.tvLangTask)
        m.langToken = m.fetchToken
        m.tvLangTask = task
    else
        stopTask(m.listTask)
        m.listTask = task
        m.listToken = m.fetchToken
    end if
    task.control = "RUN"
end sub

sub onFetchResult(event as Object)
    acceptResult(event.getData(), false)
end sub

sub acceptResult(res as Object, cached as Boolean)
    if res = invalid then return
    req = res.requestType

    if req = "tv_countries"
        if res.ok and res.items.Count() > 0
            m.tvCountries = res.items
            if not m.radioMode and m.activeGroupType = "tv_country"
                updateCountryTitle(countryName(m.lastTvCountry, false))
            end if
        end if
        return
    else if req = "radio_countries"
        if res.ok and res.items.Count() > 0
            m.radioCountries = res.items
            if m.radioMode and m.activeGroupType = "radio_country"
                updateCountryTitle(countryName(m.lastRadioCountry, true))
            end if
        end if
        return
    else if req = "tv_lang_index"
        if res.token <> m.langToken then return
        m.langToken = -1
        m.tvLangTask = invalid
        if res.ok
            urlSet = {}
            urlSet.SetModeCaseSensitive()
            for each u in res.items
                if type(u) = "roString" or type(u) = "String"
                    urlSet[u] = true
                else if type(u) = "roAssociativeArray" and u.url <> invalid
                    urlSet[u.url] = true
                end if
            end for
            m.tvLangUrls = urlSet
            if m.pendingRandom <> invalid
                pending = m.pendingRandom
                m.pendingRandom = invalid
                if pending.token = m.randomToken then acceptResult(pending, true)
            end if
            ' Re-filter currently open TV country list if active
            if not m.radioMode and m.activeGroupType = "tv_country" and m.rawCountryItems.Count() > 0
                reapplyCurrentCountryFilter()
            end if
        else
            if m.pendingRandom <> invalid then cancelRandom()
            if m.activeGroupType = "tv_country" and m.rawCountryItems.Count() > 0 then reapplyCurrentCountryFilter()
            showToast(Loc(res.error))
        end if
        return
    end if

    isRandom = (res.token = m.randomToken)
    if not isRandom and res.token <> m.listToken then return
    if res.ok and not cached and cacheable(req) and res.items.Count() > 0
        m.directoryCache.Unshift({ req: req, param: res.param, items: res.items, expires: nowEpoch() + 300 })
        if m.directoryCache.Count() > 3 then m.directoryCache.Pop()
    end if
    if isRandom
        m.randomTask = invalid
        if not res.ok
            cancelRandom()
            showToast(Loc(res.error))
            return
        end if
        if req = "tv_country" and LoadSetting("broadcastLang", "any") <> "any" and m.tvLangUrls = invalid
            m.pendingRandom = res
            ensureTvLangIndex()
            return
        end if
        m.randomToken = -1
        startRandomPlayback(filterChannels(res.items, req), req)
        return
    end if
    m.listTask = invalid

    if not res.ok
        errMsg = Loc(res.error)
        if m.activeGroupType = "search" and m.searchCountriesMatched.Count() > 0
            setListRows(m.searchCountriesMatched, [], false, "")
            return
        end if
        setListRows([], [], false, errMsg)
        return
    end if

    if m.activeGroupType = "tv_country" or m.activeGroupType = "radio_country"
        m.rawCountryItems = res.items
        reapplyCurrentCountryFilter()
        return
    else
        m.rawCountryItems = []
    end if

    items = sortChannels(filterChannels(res.items, req))
    if m.activeGroupType = "search"
        clearChips()
        setListRows(m.searchCountriesMatched, items, false, Loc("No matching channels found"))
        if (m.searchCountriesMatched.Count() + items.Count()) > 0 and not m.fullscreen and not m.settingsOverlay.visible and not m.optionsOverlay.visible
            focusChannelList()
        end if
        return
    end if

    m.countryAllChannels = []
    clearChips()
    emptyMsg = Loc("No channels found.")
    bLang = LoadSetting("broadcastLang", "any")
    if bLang <> "any" and res.items.Count() > 0 and items.Count() = 0
        emptyMsg = Loc("No channels here in the chosen broadcast language.")
    end if
    setListRows([], items, false, emptyMsg)
    focusLoadedItems(items)
end sub

sub focusLoadedItems(items as Object)
    if m.focusListWhenLoaded and items.Count() > 0 and not m.fullscreen and not m.settingsOverlay.visible and not m.optionsOverlay.visible
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

sub updateCountryTitle(baseName as String)
    bLang = LoadSetting("broadcastLang", "any")
    if bLang <> "any"
        m.listTitle.text = baseName + "  ·  " + BroadcastLangLabel(bLang)
    else
        m.listTitle.text = baseName
    end if
end sub

sub reapplyCurrentCountryFilter()
    if m.activeGroupType = "tv_country" and m.tvLangCode <> "" and m.tvLangUrls = invalid
        m.countryAllChannels = []
        clearChips()
        msg = Loc("Couldn't load channels for this language")
        if m.tvLangTask <> invalid then msg = Loc("Loading...")
        setListRows([], [], false, msg)
        return
    end if
    items = sortChannels(filterChannels(m.rawCountryItems, m.activeGroupType))
    m.countryAllChannels = items
    buildCountryChips(items)
    emptyMsg = Loc("No channels found.")
    bLang = LoadSetting("broadcastLang", "any")
    if bLang <> "any" and m.rawCountryItems.Count() > 0 and items.Count() = 0
        emptyMsg = Loc("No channels here in the chosen broadcast language.")
    end if
    setListRows([], items, false, emptyMsg)
    focusLoadedItems(items)
end sub

function filterChannels(items as Object, reqType = "" as String) as Object
    hideGeo = (LoadSetting("hideGeo", "off") = "on")
    hideFailed = (LoadSetting("hideFailed", "off") = "on")
    bLang = LoadSetting("broadcastLang", "any")
    applyLang = (bLang <> "any" and bLang <> "" and reqType <> "tv_language" and reqType <> "radio_language")
    if not hideGeo and not hideFailed and not applyLang then return items

    langInfo = BroadcastLangInfo(bLang)
    out = []
    for each c in items
        if hideGeo and (c.geoBlocked = true) then continue for
        if hideFailed and m.failedUrls.DoesExist(c.url) then continue for
        if applyLang
            if c.isRadio = true
                if not radioMatchesLang(c, langInfo) then continue for
            else
                if m.tvLangUrls <> invalid and m.tvLangCode = bLang
                    if not m.tvLangUrls.DoesExist(c.url) then continue for
                end if
            end if
        end if
        out.Push(c)
    end for
    return out
end function

function radioMatchesLang(c as Object, langInfo as Object) as Boolean
    if langInfo.code = "any" then return true
    if c.lang <> invalid and c.lang <> "" and langInfo.radio <> ""
        if Instr(1, c.lang, langInfo.radio) > 0 then return true
    end if
    if c.langCodes <> invalid and c.langCodes <> ""
        for each lc in c.langCodes.Split(",")
            lt = lc.Trim()
            if lt = langInfo.code or lt = langInfo.iso3 then return true
        end for
    end if
    return false
end function

function sortChannels(items as Object) as Object
    mode = LoadSetting("sortOrder", "default")
    if mode = "default" or items.Count() <= 1 then return items
    out = []
    for each c in items
        out.Push(c)
    end for
    if mode = "az"
        out.SortBy("name")
    else if mode = "played"
        playsMap = {}
        playsMap.SetModeCaseSensitive()
        for each t in m.stats.top
            playsMap[t.key] = t.plays
        end for
        wrapped = []
        for i = 0 to out.Count() - 1
            c = out[i]
            p = 0
            k = ChannelKey(c)
            if playsMap.DoesExist(k) then p = playsMap[k]
            wrapped.Push({ p: p, i: i, c: c })
        end for
        wrapped.SortBy("p", "r")
        out = []
        for each w in wrapped
            out.Push(w.c)
        end for
    end if
    return out
end function

' ------------------------------------------------------------------ country filter chips

sub clearChips()
    m.chips = []
    m.chipNodes = []
    m.chipBarFocused = false
    m.activeChipIdx = 0
    m.chipFocusIdx = 0
    while m.chipRow.getChildCount() > 0
        m.chipRow.removeChildIndex(0)
    end while
    m.chipRow.translation = [0, 0]
    m.chipBar.visible = false
    m.channelList.translation = [0, 102]
    m.channelList.numRows = 9
    m.channelList.clippingRect = [0, 0, 840, 890]
end sub

sub buildCountryChips(items as Object)
    clearChips()
    if items.Count() < 2 then return

    counts = {}
    for each c in items
        if c.group <> invalid and c.group <> ""
            parts = c.group.Split(",")
            for each p in parts
                gt = p.Trim()
                if gt <> "" and LCase(gt) <> "undefined"
                    lk = LCase(gt)
                    if counts.DoesExist(lk)
                        counts[lk].count = counts[lk].count + 1
                    else
                        counts[lk] = { label: gt, count: 1 }
                    end if
                end if
            end for
        end if
    end for

    cats = []
    for each k in counts
        entry = counts[k]
        if not m.radioMode or entry.count >= 2
            cats.Push(entry)
        end if
    end for
    if cats.Count() < 2 then return
    if m.radioMode
        cats.SortBy("count", "r")
    else
        cats.SortBy("label")
    end if

    m.chips = [{ id: "all", label: "All", count: items.Count() }]
    for each cat in cats
        if m.chips.Count() >= 24 then exit for
        m.chips.Push({ id: LCase(cat.label), label: cat.label, count: cat.count })
    end for

    x = 0
    m.chipNodes = []
    for i = 0 to m.chips.Count() - 1
        ch = m.chips[i]
        text = Loc(ch.label) + "  " + ch.count.ToStr()
        w = Len(text) * 14 + 40
        if w < 96 then w = 96
        if w > 280 then w = 280

        grp = CreateObject("roSGNode", "Group")
        grp.translation = [x, 2]
        bg = CreateObject("roSGNode", "Poster")
        bg.width = w
        bg.height = 46
        lbl = CreateObject("roSGNode", "Label")
        lbl.translation = [0, 9]
        lbl.width = w
        lbl.height = 30
        lbl.horizAlign = "center"
        lbl.font = "font:SmallestBoldSystemFont"
        lbl.text = text
        grp.appendChild(bg)
        grp.appendChild(lbl)
        m.chipRow.appendChild(grp)
        m.chipNodes.Push({ grp: grp, bg: bg, lbl: lbl, x: x, w: w })
        x = x + w + 12
    end for

    m.activeChipIdx = 0
    m.chipFocusIdx = 0
    m.chipBar.visible = true
    m.channelList.translation = [0, 152]
    m.channelList.numRows = 8
    m.channelList.clippingRect = [0, 0, 840, 790]
    updateChipStyles()
end sub

sub updateChipStyles()
    if m.chipNodes.Count() = 0 then return
    for i = 0 to m.chipNodes.Count() - 1
        cn = m.chipNodes[i]
        isActive = (i = m.activeChipIdx)
        isFocused = (m.chipBarFocused and i = m.chipFocusIdx)
        if isActive and isFocused
            cn.bg.uri = "pkg:/images/ui/pill_blue_focus.9.png"
            cn.lbl.color = "0xFFFFFFFF"
        else if isActive
            cn.bg.uri = "pkg:/images/ui/pill_blue.9.png"
            cn.lbl.color = "0xFFFFFFFF"
        else if isFocused
            cn.bg.uri = "pkg:/images/ui/pill_dark_focus.9.png"
            cn.lbl.color = "0xFFFFFFFF"
        else
            cn.bg.uri = "pkg:/images/ui/card_idle.9.png"
            cn.lbl.color = "0xCBD5E1FF"
        end if
    end for

    targetIdx = m.activeChipIdx
    if m.chipBarFocused then targetIdx = m.chipFocusIdx
    if targetIdx >= 0 and targetIdx < m.chipNodes.Count()
        cn = m.chipNodes[targetIdx]
        curX = m.chipRow.translation[0]
        leftEdge = cn.x + curX
        rightEdge = cn.x + cn.w + curX
        if leftEdge < 0
            curX = -cn.x
        else if rightEdge > 840
            curX = 840 - (cn.x + cn.w)
        end if
        if curX > 0 then curX = 0
        m.chipRow.translation = [curX, 0]
    end if
end sub

sub applyChipFilter(idx as Integer)
    if idx < 0 or idx >= m.chips.Count() then return
    m.activeChipIdx = idx
    updateChipStyles()
    ch = m.chips[idx]
    if ch.id = "all"
        setListRows([], m.countryAllChannels, false, Loc("No channels found."))
        return
    end if
    want = ch.id
    out = []
    for each item in m.countryAllChannels
        if item.group <> invalid and item.group <> ""
            parts = item.group.Split(",")
            for each p in parts
                if LCase(p.Trim()) = want
                    out.Push(item)
                    exit for
                end if
            end for
        end if
    end for
    setListRows([], out, false, Loc("No channels in this category."))
end sub

' ------------------------------------------------------------------ menu & lists

sub updateModeButtons()
    if not m.radioMode
        m.tvBtnBg.visible = true
        m.tvBtnIcon.opacity = 1.0
        m.tvBtnLabel.color = "0xFFFFFFFF"
        if m.modeBtnFocus = 1
            m.tvBtnBg.uri = "pkg:/images/ui/pill_blue_focus.9.png"
        else
            m.tvBtnBg.uri = "pkg:/images/ui/pill_blue.9.png"
        end if

        if m.modeBtnFocus = 2
            m.radioBtnBg.visible = true
            m.radioBtnBg.uri = "pkg:/images/ui/pill_dark_focus.9.png"
            m.radioBtnIcon.opacity = 1.0
            m.radioBtnLabel.color = "0xFFFFFFFF"
        else
            m.radioBtnBg.visible = false
            m.radioBtnIcon.opacity = 0.60
            m.radioBtnLabel.color = "0x94A3B8FF"
        end if
    else
        m.radioBtnBg.visible = true
        m.radioBtnIcon.opacity = 1.0
        m.radioBtnLabel.color = "0xFFFFFFFF"
        if m.modeBtnFocus = 2
            m.radioBtnBg.uri = "pkg:/images/ui/pill_blue_focus.9.png"
        else
            m.radioBtnBg.uri = "pkg:/images/ui/pill_blue.9.png"
        end if

        if m.modeBtnFocus = 1
            m.tvBtnBg.visible = true
            m.tvBtnBg.uri = "pkg:/images/ui/pill_dark_focus.9.png"
            m.tvBtnIcon.opacity = 1.0
            m.tvBtnLabel.color = "0xFFFFFFFF"
        else
            m.tvBtnBg.visible = false
            m.tvBtnIcon.opacity = 0.60
            m.tvBtnLabel.color = "0x94A3B8FF"
        end if
    end if

    if m.topBtnFocus = 1
        m.searchBtnBg.uri = "pkg:/images/ui/pill_dark_focus.9.png"
        m.globeBtnBg.uri = "pkg:/images/ui/card_idle.9.png"
    else if m.topBtnFocus = 2
        m.searchBtnBg.uri = "pkg:/images/ui/card_idle.9.png"
        m.globeBtnBg.uri = "pkg:/images/ui/pill_dark_focus.9.png"
    else
        m.searchBtnBg.uri = "pkg:/images/ui/card_idle.9.png"
        m.globeBtnBg.uri = "pkg:/images/ui/card_idle.9.png"
    end if
end sub

sub switchMode(toRadio as Boolean)
    if toRadio = m.radioMode then return
    m.radioMode = toRadio
    savedOk(SaveSetting("radioMode", iifStr(m.radioMode, "true", "false")))
    updateModeButtons()
    buildMenu()
    m.focusListWhenLoaded = false
    if m.radioMode
        if m.radioCountries.Count() = 0 then startFetch("radio_countries", "")
        openGroup("radio_country", m.lastRadioCountry, countryName(m.lastRadioCountry, true))
    else
        if m.tvCountries.Count() = 0 then startFetch("tv_countries", "")
        openGroup("tv_country", m.lastTvCountry, countryName(m.lastTvCountry, false))
    end if
end sub

function countryName(code as String, isRadio as Boolean) as String
    list = m.tvCountries
    if isRadio then list = m.radioCountries
    for each c in list
        if UCase(c.code) = UCase(code) then return c.name
    end for
    if UCase(code) = "US" then return "United States"
    return UCase(code)
end function

sub buildMenu()
    items = []
    items.Push({ type: "favorites", id: "fav", title: Loc("Favorites"), count: "", icon: "pkg:/images/ui/ic_star_gold.png" })
    items.Push({ type: "recent", id: "recent", title: Loc("Recent"), count: "", icon: "pkg:/images/ui/ic_recent.png" })
    items.Push({ type: "customs", id: "customs", title: Loc(iifStr(m.radioMode, "My stations", "My channels")), count: "", icon: "pkg:/images/ui/ic_plus.png" })
    items.Push({ type: "search", id: "search", title: Loc("Search"), count: "", icon: "pkg:/images/ui/ic_search.png" })
    items.Push({ type: "countries_picker", id: "countries_az", title: Loc("Countries (A-Z)"), count: "", icon: "pkg:/images/ui/ic_globe.png" })
    if m.radioMode
        items.Push({ type: "random", id: "random", title: Loc("Random station"), count: "", icon: "pkg:/images/ui/ic_random.png" })
        items.Push({ type: "radio_popular", id: "popular", title: Loc("Popular worldwide"), count: "", icon: "pkg:/images/ui/ic_popular.png" })
    else
        items.Push({ type: "random", id: "random", title: Loc("Random channel"), count: "", icon: "pkg:/images/ui/ic_random.png" })
    end if
    items.Push({ type: "stats", id: "stats", title: Loc("Stats"), count: "", icon: "pkg:/images/ui/ic_stats.png" })
    items.Push({ type: "settings", id: "settings", title: Loc("Settings"), count: "", icon: "pkg:/images/ui/ic_settings.png" })

    m.menuItems = items
    rootNode = CreateObject("roSGNode", "ContentNode")
    for each it in items
        node = rootNode.CreateChild("ContentNode")
        node.title = it.title
        node.HDPosterUrl = it.icon
        if it.type = "header"
            node.description = "header"
        else
            node.description = it.type
            node.shortDescriptionLine1 = it.count
            if (it.type + ":" + it.id) = m.activeGroupKey
                node.shortDescriptionLine2 = "active"
            else
                node.shortDescriptionLine2 = ""
            end if
        end if
    end for
    prevFocus = m.menuList.itemFocused
    m.menuList.content = rootNode
    if prevFocus >= 0 and prevFocus < items.Count()
        m.menuList.jumpToItem = prevFocus
    end if
end sub

sub updateMenuActiveState()
    root = m.menuList.content
    if root = invalid then return
    count = root.getChildCount()
    for i = 0 to count - 1
        if i >= m.menuItems.Count() then exit for
        it = m.menuItems[i]
        if it.type <> "header"
            node = root.getChild(i)
            if (it.type + ":" + it.id) = m.activeGroupKey
                node.shortDescriptionLine2 = "active"
            else
                node.shortDescriptionLine2 = ""
            end if
        end if
    end for
end sub

sub onMenuFocused()
    idx = m.menuList.itemFocused
    if idx < 0 or idx >= m.menuItems.Count() then return
    if m.menuItems[idx].type = "header"
        if idx > m.lastMenuIdx and idx + 1 < m.menuItems.Count()
            m.menuList.jumpToItem = idx + 1
        else if idx > 0
            m.menuList.jumpToItem = idx - 1
        end if
        return
    end if
    m.lastMenuIdx = idx
end sub

sub onMenuSelected()
    idx = m.menuList.itemSelected
    if idx < 0 or idx >= m.menuItems.Count() then return
    it = m.menuItems[idx]
    if it.type = "header" then return

    if it.type = "random"
        triggerRandom()
        return
    else if it.type = "search"
        openSearchDialog()
        return
    else if it.type = "countries_picker"
        openCountryPicker("browse")
        return
    else if it.type = "stats"
        openStats()
        return
    else if it.type = "settings"
        openSettings()
        return
    end if

    m.focusListWhenLoaded = true
    openGroup(it.type, it.id, it.title)
    if (m.shownCountries.Count() + m.shownChannels.Count()) > 0 or m.showAddRow
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

sub openGroup(gType as String, gId as String, title as String)
    cancelListFetch()
    m.randomMode = false
    m.rawCountryItems = []
    m.activeGroupType = gType
    m.activeGroupKey = gType + ":" + gId
    updateMenuActiveState()
    m.listTitle.text = title
    m.listCount.text = ""
    clearChips()

    if gType = "tv_country"
        m.countryAllChannels = []
        ensureTvLangIndex()
        m.lastTvCountry = gId
        savedOk(SaveSetting("lastTvCountry", gId))
        updateCountryTitle(title)
    else if gType = "radio_country"
        m.lastRadioCountry = gId
        savedOk(SaveSetting("lastRadioCountry", gId))
        updateCountryTitle(title)
    end if

    if gType = "favorites"
        list = []
        for each c in m.favorites
            if (c.isRadio = true) = m.radioMode then list.Push(c)
        end for
        setListRows([], sortChannels(list), false, Loc("No favorites yet. Press * on any channel to add it."))
        return
    else if gType = "recent"
        list = []
        for each c in m.recents
            if (c.isRadio = true) = m.radioMode then list.Push(c)
        end for
        setListRows([], list, false, Loc("Nothing played yet."))
        return
    else if gType = "customs"
        list = []
        for each c in m.customs
            if (c.isRadio = true) = m.radioMode then list.Push(c)
        end for
        setListRows([], list, true, "")
        return
    end if

    startFetch(gType, gId)
    if m.listTask <> invalid then setListRows([], [], false, Loc("Loading..."))
end sub

sub setListRows(countries as Object, channels as Object, showAdd as Boolean, emptyMsg as String)
    m.shownCountries = countries
    m.shownChannels = channels
    m.showAddRow = showAdd

    rootNode = CreateObject("roSGNode", "ContentNode")
    m.rowIndex = {}
    m.rowIndex.SetModeCaseSensitive()
    m.markedKey = ChannelKey(m.current)

    if showAdd
        addNode = rootNode.CreateChild("ContentNode")
        addNode.title = Loc(iifStr(m.radioMode, "Add a station", "Add a channel"))
        addNode.description = Loc("Enter a stream link (HLS .m3u8, MP3, AAC...)")
        addNode.shortDescriptionLine2 = "add"
    end if

    for each ct in countries
        cNode = rootNode.CreateChild("ContentNode")
        cNode.title = ct.name
        if ct.count <> invalid and ct.count > 0
            cNode.description = LocF(iifStr(m.radioMode, "Country  ·  {0} stations  ·  OK to open", "Country  ·  {0} channels  ·  OK to open"), [ct.count])
        else
            cNode.description = Loc("Country  ·  OK to open")
        end if
        cNode.shortDescriptionLine2 = "country"
    end for

    for i = 0 to channels.Count() - 1
        c = channels[i]
        node = rootNode.CreateChild("ContentNode")
        node.title = c.name
        node.description = LocMeta(c.meta)
        if c.logo <> invalid
            node.HDPosterUrl = c.logo
        else
            node.HDPosterUrl = ""
        end if
        node.shortDescriptionLine1 = (i + 1).ToStr()

        k = ChannelKey(c)
        if not m.rowIndex.DoesExist(k) then m.rowIndex[k] = []
        m.rowIndex[k].Push(node)
        node.shortDescriptionLine2 = markerFlags(k)
    end for

    m.channelList.content = rootNode
    totalItems = countries.Count() + channels.Count()
    if totalItems = 0 and not showAdd
        m.listStatus.text = emptyMsg
        m.listStatus.visible = true
        m.listCount.text = ""
    else
        m.listStatus.visible = false
        if countries.Count() > 0
            cWord = iifStr(countries.Count() = 1, "1 " + Loc("Country"), countries.Count().ToStr() + " " + Loc("Countries"))
            if channels.Count() > 0
                m.listCount.text = cWord + " · " + channels.Count().ToStr()
            else
                m.listCount.text = cWord
            end if
        else if channels.Count() > 0
            m.listCount.text = channels.Count().ToStr()
        else
            m.listCount.text = ""
        end if
    end if
end sub

function markerFlags(k as String) as String
    fav = m.favoriteKeys.DoesExist(k)
    if k = m.markedKey then return iifStr(fav, "fav|play", "play")
    return iifStr(fav, "fav", "")
end function

sub refreshMarker(k as String)
    if not m.rowIndex.DoesExist(k) then return
    flags = markerFlags(k)
    for each node in m.rowIndex[k]
        node.shortDescriptionLine2 = flags
    end for
end sub

sub refreshPlayingMarker()
    oldKey = m.markedKey
    m.markedKey = ChannelKey(m.current)
    if oldKey = m.markedKey then return
    if oldKey <> invalid then refreshMarker(oldKey)
    refreshMarker(m.markedKey)
end sub

function savedOk(ok as Boolean) as Boolean
    if not ok then showToast(Loc("Could not save. Check available storage."))
    return ok
end function

sub toggleFavorite(c as Object)
    res = ToggleFavoriteList(m.favorites, c)
    if not savedOk(res <> invalid) then return
    m.favorites = res.list
    m.favoriteKeys = FavoriteIndex(m.favorites)
    showToast(Loc(iifStr(res.added, "Added to favorites", "Removed from favorites")))
    if m.activeGroupType = "favorites"
        reapplyCurrentListSettings()
    else
        refreshMarker(ChannelKey(c))
    end if
end sub

sub focusChannelList()
    m.modeBtnFocus = 0
    m.topBtnFocus = 0
    m.chipBarFocused = false
    m.menuExpanded = false
    updateModeButtons()
    updateChipStyles()
    applyBrowseLayout()
    m.channelList.setFocus(true)
    updateHints("list")
end sub

sub focusMenuList()
    m.modeBtnFocus = 0
    m.topBtnFocus = 0
    m.chipBarFocused = false
    m.menuExpanded = true
    updateModeButtons()
    updateChipStyles()
    applyBrowseLayout()
    m.menuList.setFocus(true)
    updateHints("menu")
end sub

sub focusChipBar()
    if not m.chipBar.visible or m.chips.Count() = 0 then return
    m.modeBtnFocus = 0
    m.topBtnFocus = 0
    m.chipBarFocused = true
    m.chipFocusIdx = m.activeChipIdx
    m.fsFocus.setFocus(true)
    updateChipStyles()
    updateHints("chips")
end sub

' ------------------------------------------------------------------ playback

sub onChannelSelected()
    if m.fullscreen or m.optionsOverlay.visible or m.settingsOverlay.visible or m.countryOverlay.visible or m.statsOverlay.visible then return
    idx = m.channelList.itemSelected
    if idx < 0 then return

    offset = 0
    if m.showAddRow
        if idx = 0
            openAddCustomDialog()
            return
        end if
        offset = 1
    end if

    rel = idx - offset
    if rel < m.shownCountries.Count()
        ct = m.shownCountries[rel]
        m.focusListWhenLoaded = true
        if m.radioMode
            openGroup("radio_country", ct.code, ct.name)
        else
            openGroup("tv_country", ct.code, ct.name)
        end if
        return
    end if

    chIdx = rel - m.shownCountries.Count()
    if chIdx < 0 or chIdx >= m.shownChannels.Count() then return
    c = m.shownChannels[chIdx]
    cancelRandom()
    if m.current <> invalid and ChannelKey(c) = ChannelKey(m.current)
        enterFullscreen()
    else
        m.randomMode = false
        m.zapDir = 0
        m.zapSkips = 0
        playChannel(m.shownChannels, chIdx, false)
    end if
end sub

sub playChannel(list as Object, idx as Integer, goFullscreen as Boolean, randomPick = false as Boolean)
    if list = invalid or idx < 0 or idx >= list.Count() then return
    if not randomPick then cancelRandom()
    m.playRecorded = false
    nextCh = list[idx]
    if m.current <> invalid and ChannelKey(m.current) <> ChannelKey(nextCh)
        m.prevChannel = m.current
        m.prevPlaylist = m.playlist
        m.prevPlayIndex = m.playIndex
    end if
    m.playlist = list
    m.playIndex = idx
    m.current = nextCh
    m.streamFailed = false
    m.sleepEnded = false

    m.nowName.text = nextCh.name
    m.nowMeta.text = LocMeta(nextCh.meta)
    updateNowPlayingTitleLayout(m.nowDivider.width)
    m.playerStatus.text = Loc("Loading...")
    m.playerStatus.visible = true

    m.videoPlayer.control = "stop"
    m.audioPlayer.control = "stop"

    content = CreateObject("roSGNode", "ContentNode")
    content.url = nextCh.url
    content.title = nextCh.name
    content.live = true

    if nextCh.isRadio = true
        codecVal = ""
        if nextCh.codec <> invalid then codecVal = nextCh.codec
        content.streamFormat = guessAudioFormat(nextCh.url, codecVal)
        m.videoPlayer.visible = false
        m.audioPlayer.content = content
        applyPreviewAudioState()
        m.audioPlayer.control = "play"
        updateRadioStage()
    else
        content.streamFormat = guessVideoFormat(nextCh.url)
        m.radioStage.visible = false
        m.videoPlayer.visible = true
        m.videoPlayer.content = content
        applyPreviewAudioState()
        m.videoPlayer.control = "play"
    end if

    refreshPlayingMarker()
    if goFullscreen and not m.fullscreen
        enterFullscreen()
    else if m.fullscreen
        showInfoBar()
    end if
    updateHints(iifStr(m.channelList.hasFocus(), "list", "menu"))
end sub

function guessVideoFormat(url as String) as String
    u = LCase(url)
    q = Instr(1, u, "?")
    if q > 0 then u = Left(u, q - 1)
    h = Instr(1, u, "#")
    if h > 0 then u = Left(u, h - 1)
    if Right(u, 4) = ".mpd" or Instr(1, u, ".mpd/") > 0 then return "dash"
    if Right(u, 4) = ".mp4" then return "mp4"
    if Right(u, 4) = ".mkv" then return "mkv"
    if Instr(1, u, ".ism") > 0 then return "ism"
    return "hls"
end function

function guessAudioFormat(url as String, codec = "" as String) as String
    u = LCase(url)
    c = LCase(codec)
    if Instr(1, u, ".m3u8") > 0 or c = "hls" then return "hls"
    if Instr(1, u, ".aac") > 0 or Instr(1, c, "aac") > 0 then return "aac"
    if Instr(1, u, ".flac") > 0 or c = "flac" then return "flac"
    if Instr(1, u, ".wma") > 0 or c = "wma" then return "wma"
    return "mp3"
end function

sub onVideoState()
    st = m.videoPlayer.state
    if m.current = invalid or m.current.isRadio = true then return
    handlePlayerState(st)
end sub

sub onAudioState()
    st = m.audioPlayer.state
    if m.current = invalid or not (m.current.isRadio = true) then return
    handlePlayerState(st)
end sub

sub handlePlayerState(st as String)
    if m.sleepEnded then return
    if st = "buffering"
        m.streamFailed = false
        m.playerStatus.text = Loc("Loading...")
        m.playerStatus.visible = true
    else if st = "playing"
        m.streamFailed = false
        m.playerStatus.visible = false
        m.randomMode = false
        m.randomCandidates = []
        m.randomAttempts = 0
        m.zapDir = 0
        m.zapSkips = 0
        if m.failedUrls.DoesExist(m.current.url)
            m.failedUrls.Delete(m.current.url)
            savedOk(SaveFailedUrls(m.failedUrls))
        end if
        if not m.playRecorded
            m.playRecorded = true
            m.recents = AddRecentList(m.recents, m.current)
            RecordChannelPlay(m.stats, m.current)
            if savedOk(SavePlayback(m.current, m.recents, m.stats)) then m.watchDirtyMins = 0
        end if
        if m.current.isRadio = true then updateRadioStage()
    else if st = "error" or st = "finished"
        m.streamFailed = true
        if m.current <> invalid and not m.failedUrls.DoesExist(m.current.url)
            m.failedUrls[m.current.url] = true
            savedOk(SaveFailedUrls(m.failedUrls))
        end if
        if m.randomMode and m.randomAttempts < 15
            m.randomAttempts = m.randomAttempts + 1
            m.playerStatus.text = Loc("Stream offline. Trying another...")
            m.playerStatus.visible = true
            playRandomFromList(m.playlist)
            return
        end if
        skipBroken = (LoadSetting("skipBrokenZap", "on") = "on")
        if skipBroken and m.fullscreen and m.zapDir <> 0 and m.zapSkips < 10 and m.playlist.Count() > 1
            m.zapSkips = m.zapSkips + 1
            m.playerStatus.text = Loc("Stream offline. Skipping to next...")
            m.playerStatus.visible = true
            zapChannel(m.zapDir, true)
            return
        end if
        m.randomMode = false
        m.zapDir = 0
        m.zapSkips = 0
        m.playerStatus.text = Loc("This stream isn't working right now.")
        m.playerStatus.visible = true
    end if
end sub

sub onWatchTick()
    if m.current = invalid then return
    isPlaying = false
    if m.current.isRadio = true
        isPlaying = (m.audioPlayer.state = "playing")
    else
        isPlaying = (m.videoPlayer.state = "playing")
    end if
    if not isPlaying then return
    if m.current.isRadio = true
        m.stats.radioMins = m.stats.radioMins + 1
    else
        m.stats.tvMins = m.stats.tvMins + 1
    end if
    m.watchDirtyMins = m.watchDirtyMins + 1
    if m.watchDirtyMins >= 5
        if savedOk(SaveStats(m.stats)) then m.watchDirtyMins = 0
    end if
end sub

sub zapChannel(delta as Integer, continuing = false as Boolean)
    if m.playlist = invalid or m.playlist.Count() <= 1 then return
    m.zapDir = delta
    if not continuing then m.zapSkips = 0
    n = m.playlist.Count()
    nextIdx = ((m.playIndex + delta) mod n + n) mod n
    playChannel(m.playlist, nextIdx, false)
end sub

sub switchToPrevious()
    if m.prevChannel = invalid
        showToast(Loc("No previous channel yet"))
        return
    end if
    m.zapDir = 0
    m.zapSkips = 0
    if m.prevPlaylist <> invalid and m.prevPlayIndex >= 0 and m.prevPlayIndex < m.prevPlaylist.Count()
        playChannel(m.prevPlaylist, m.prevPlayIndex, m.fullscreen)
    else
        playChannel([m.prevChannel], 0, m.fullscreen)
    end if
end sub

sub enterFullscreen()
    if m.current = invalid or m.fullscreen then return
    m.fullscreen = true
    applyPreviewAudioState()
    m.browseGroup.visible = false
    m.playerBox.translation = [0, 0]
    m.playerBg.width = 1920
    m.playerBg.height = 1080
    m.videoPlayer.width = 1920
    m.videoPlayer.height = 1080
    m.playerStatus.translation = [460, 490]
    m.playerStatus.width = 1000
    updateRadioStage()
    m.fsSpan.Mark()
    m.fsFocus.setFocus(true)
    showInfoBar()
end sub

sub exitFullscreen(openMenu = false as Boolean)
    if not m.fullscreen then return
    m.holdOkTimer.control = "stop"
    m.okDownInFs = false
    m.okHoldFired = false
    closeOptions()
    m.fullscreen = false
    applyPreviewAudioState()
    m.zapDir = 0
    m.zapSkips = 0
    m.infoTimer.control = "stop"
    m.infoBar.visible = false
    m.browseGroup.visible = true
    if openMenu or (m.shownCountries.Count() = 0 and m.shownChannels.Count() = 0 and not m.showAddRow)
        focusMenuList()
    else
        focusChannelList()
    end if
end sub

sub onHoldOkTimer()
    if m.fullscreen and m.okDownInFs and not m.optionsOverlay.visible
        m.okHoldFired = true
        m.okDownInFs = false
        openOptions()
    end if
end sub

sub updateRadioStage()
    if m.current = invalid or not (m.current.isRadio = true)
        m.radioStage.visible = false
        return
    end if
    m.radioStage.visible = true
    if m.fullscreen
        m.radioStageBg.width = 1920
        m.radioStageBg.height = 1080
        m.radioLogoCard.translation = [820, 210]
        m.radioLogoCard.width = 280
        m.radioLogoCard.height = 280
        m.radioLogo.translation = [850, 240]
        m.radioLogo.width = 220
        m.radioLogo.height = 220
        m.radioFallbackIcon.translation = [900, 290]
        m.radioFallbackIcon.width = 120
        m.radioFallbackIcon.height = 120
        m.radioStageName.translation = [260, 526]
        m.radioStageName.width = 1400
        m.radioStageName.visible = true
        m.radioStageMeta.translation = [260, 590]
        m.radioStageMeta.width = 1400
        m.radioStageMeta.visible = true
        m.radioStageClock.translation = [260, 650]
        m.radioStageClock.width = 1400
        m.radioStageClock.visible = true
    else
        pw = m.playerBg.width
        ph = m.playerBg.height
        m.radioStageBg.width = pw
        m.radioStageBg.height = ph
        cardSz = Int(ph * 0.44)
        if cardSz < 130 then cardSz = 130
        if cardSz > 210 then cardSz = 210
        cx = Int((pw - cardSz) / 2)
        cy = Int((ph - cardSz) / 2)
        m.radioLogoCard.translation = [cx, cy]
        m.radioLogoCard.width = cardSz
        m.radioLogoCard.height = cardSz
        pad = Int(cardSz * 0.14)
        m.radioLogo.translation = [cx + pad, cy + pad]
        m.radioLogo.width = cardSz - pad * 2
        m.radioLogo.height = cardSz - pad * 2
        icSz = Int(cardSz * 0.50)
        m.radioFallbackIcon.translation = [Int((pw - icSz) / 2), Int((ph - icSz) / 2)]
        m.radioFallbackIcon.width = icSz
        m.radioFallbackIcon.height = icSz
        m.radioStageName.visible = false
        m.radioStageMeta.visible = false
        m.radioStageClock.visible = false
    end if

    favMark = iifStr(m.favoriteKeys.DoesExist(ChannelKey(m.current)), "   ★", "")
    m.radioStageName.text = m.current.name + favMark
    m.radioStageMeta.text = LocMeta(m.current.meta)
    if m.current.logo <> invalid and m.current.logo <> ""
        m.radioLogo.uri = m.current.logo
        m.radioLogo.visible = true
        m.radioFallbackIcon.visible = false
    else
        m.radioLogo.uri = ""
        m.radioLogo.visible = false
        m.radioFallbackIcon.visible = true
    end if
    updateRadioClock()
end sub

sub onRadioLogoStatus()
    if m.radioLogo.loadStatus = "failed"
        m.radioLogo.visible = false
        m.radioFallbackIcon.visible = true
    end if
end sub

sub updateRadioClock()
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    hr = dt.GetHours()
    mn = dt.GetMinutes()
    ampm = "AM"
    if hr >= 12 then ampm = "PM"
    h12 = hr mod 12
    if h12 = 0 then h12 = 12
    mnStr = mn.ToStr()
    if mn < 10 then mnStr = "0" + mnStr
    clock = h12.ToStr() + ":" + mnStr + " " + ampm
    leftMin = sleepMinutesLeft()
    if leftMin > 0 then clock = clock + "   ·   " + LocF("Sleep {0} min", [leftMin])
    m.radioStageClock.text = clock
end sub

sub onClockTick()
    if m.radioStage.visible then updateRadioClock()
end sub

sub applyInfoDuration()
    secs = Val(LoadSetting("infoSecs", "5"))
    if secs < 3 then secs = 5
    m.infoTimer.duration = secs
end sub

sub showInfoBar()
    if m.current = invalid or not m.fullscreen then return
    numPrefix = ""
    if m.playlist.Count() > 1 then numPrefix = (m.playIndex + 1).ToStr() + "   "
    favMark = iifStr(m.favoriteKeys.DoesExist(ChannelKey(m.current)), "   ★", "")
    sleepTag = ""
    leftMin = sleepMinutesLeft()
    if leftMin > 0 then sleepTag = "    ·    " + LocF("Sleep {0} min", [leftMin])
    m.infoName.text = numPrefix + m.current.name + favMark + sleepTag
    m.infoMeta.text = LocMeta(m.current.meta)
    upDown = Loc(iifStr(m.current.isRadio = true, "UP / DOWN  change station", "UP / DOWN  change channel"))
    prevHint = ""
    if m.prevChannel <> invalid then prevHint = "      " + Loc("REPLAY  previous")
    m.infoHint.text = upDown + "      " + Loc("Hold OK  options") + prevHint + "      " + Loc("LEFT  menu") + "      " + Loc("BACK  list")
    m.infoBar.visible = true
    m.infoTimer.control = "stop"
    m.infoTimer.control = "start"
end sub

sub onInfoTimer()
    m.infoBar.visible = false
end sub

' ------------------------------------------------------------------ random

sub triggerRandom()
    cancelRandom()
    m.randomAttempts = 0
    scope = LoadSetting("randomFrom", "all")
    bLang = LoadSetting("broadcastLang", "any")
    langInfo = BroadcastLangInfo(bLang)

    if m.radioMode
        genre = LoadSetting("randomRadioGenre", "any")
        if scope = "country"
            startFetch("radio_country", m.lastRadioCountry, true)
        else if Len(scope) = 2
            startFetch("radio_country", UCase(scope), true)
        else if bLang <> "any" and langInfo.radio <> ""
            startFetch("radio_language", langInfo.radio, true)
        else if genre <> "any"
            startFetch("radio_genre", genre, true)
        else
            startFetch("radio_popular", "", true)
        end if
    else
        cat = LoadSetting("randomTvCategory", "any")
        if scope = "country"
            startFetch("tv_country", m.lastTvCountry, true)
        else if Len(scope) = 2
            startFetch("tv_country", UCase(scope), true)
        else if bLang <> "any" and langInfo.iso3 <> ""
            startFetch("tv_language", langInfo.iso3, true)
        else if cat <> "any"
            startFetch("tv_category", cat, true)
        else
            cats = ["news", "movies", "sports", "music", "entertainment", "documentary"]
            pickCat = cats[Rnd(cats.Count()) - 1]
            startFetch("tv_category", pickCat, true)
        end if
    end if
end sub

function matchesRandomGroup(c as Object, groupId as String) as Boolean
    if groupId = "any" then return true
    if c.isRadio = true
        if c.tags = invalid then return false
        return Instr(1, c.tags, groupId) > 0
    end if
    for each part in c.group.Split(",")
        if LCase(part.Trim()) = groupId then return true
    end for
    return false
end function

sub startRandomPlayback(items as Object, req as String)
    groupId = "any"
    if req = "tv_country" or req = "tv_language"
        groupId = LoadSetting("randomTvCategory", "any")
    else if req = "radio_country" or req = "radio_language"
        groupId = LoadSetting("randomRadioGenre", "any")
    end if
    pool = []
    m.randomCandidates = []
    for each c in items
        if matchesRandomGroup(c, groupId)
            if not m.failedUrls.DoesExist(c.url) then m.randomCandidates.Push(pool.Count())
            pool.Push(c)
        end if
    end for
    if pool.Count() = 0
        cancelRandom()
        showToast(Loc("No matching channels found"))
        return
    end if
    m.zapDir = 0
    m.randomMode = true
    playRandomFromList(pool)
end sub

sub playRandomFromList(list as Object)
    n = m.randomCandidates.Count()
    if n = 0
        cancelRandom()
        showToast(Loc("Couldn't find a working stream"))
        return
    end if
    slot = Rnd(n) - 1
    pick = m.randomCandidates[slot]
    m.randomCandidates[slot] = m.randomCandidates[n - 1]
    m.randomCandidates.Pop()
    playChannel(list, pick, true, true)
end sub

' ------------------------------------------------------------------ search (countries + channels/stations!)

sub openSearchDialog()
    dlg = CreateObject("roSGNode", "StandardKeyboardDialog")
    dlg.title = Loc(iifStr(m.radioMode, "Search countries & radio stations", "Search countries & TV channels"))
    dlg.buttons = [Loc("Search"), Loc("Cancel")]
    dlg.observeField("buttonSelected", "onSearchDialogButton")
    dlg.observeField("wasClosed", "onSearchDialogClosed")
    m.searchDialog = dlg
    m.top.dialog = dlg
end sub

sub onSearchDialogClosed()
    m.searchDialog = invalid
    if not m.fullscreen and not m.settingsOverlay.visible and not m.optionsOverlay.visible and not m.countryOverlay.visible and not m.statsOverlay.visible
        if not m.channelList.hasFocus() then focusMenuList()
    end if
end sub

sub onSearchDialogButton()
    dlg = m.searchDialog
    if dlg = invalid then return
    btn = dlg.buttonSelected
    q = dlg.text.Trim()
    m.searchDialog = invalid
    m.top.dialog = invalid
    if btn <> 0 or q = ""
        focusMenuList()
        return
    end if
    runSearch(q)
end sub

sub runSearch(q as String)
    cancelListFetch()
    m.searchQuery = q
    m.activeGroupType = "search"
    m.activeGroupKey = "search:search"
    updateMenuActiveState()
    clearChips()
    m.listTitle.text = Chr(34) + q + Chr(34)

    ' 1. Match countries (codes, aliases like uk/usa/holland/turkey, and accent-folded names)
    ctryPool = m.tvCountries
    if m.radioMode then ctryPool = m.radioCountries
    m.searchCountriesMatched = SearchCountries(ctryPool, q)

    if m.radioMode
        ' Show matching countries immediately while radio stations load from directory
        setListRows(m.searchCountriesMatched, [], false, Loc("Searching radio directory..."))
        if m.searchCountriesMatched.Count() > 0 then focusChannelList()
        startFetch("radio_search", q)
        return
    end if

    ' 2. For TV: search across loaded country channels + favorites + recents + customs
    fq = FoldSearchText(q)
    matches = []
    seen = {}
    seen.SetModeCaseSensitive()
    pools = [m.countryAllChannels, m.favorites, m.recents, m.customs]
    for each pool in pools
        for each c in pool
            if (c.isRadio = true) then continue for
            if seen.DoesExist(c.url) then continue for
            if c.searchName = invalid then c.searchName = FoldSearchText(c.name)
            if c.searchMeta = invalid then c.searchMeta = FoldSearchText(c.meta)
            if Instr(1, c.searchName, fq) > 0 or Instr(1, c.searchMeta, fq) > 0
                seen[c.url] = true
                matches.Push(c)
            end if
        end for
    end for

    ' If query matches a TV category name, also fetch that iptv-org category live!
    matchedCat = ""
    for each cat in m.tvCategories
        if FoldSearchText(cat.name) = fq or cat.id = fq
            matchedCat = cat.id
            exit for
        end if
    end for
    if matchedCat <> ""
        setListRows(m.searchCountriesMatched, matches, false, LocF("Loading {0} channels...", [matchedCat]))
        startFetch("tv_category", matchedCat)
        return
    end if

    setListRows(m.searchCountriesMatched, sortChannels(matches), false, LocF("No countries or channels match '{0}'.", [q]))
    if (m.searchCountriesMatched.Count() + matches.Count()) > 0
        focusChannelList()
    else
        focusMenuList()
    end if
end sub

' ------------------------------------------------------------------ My channels / My stations

sub openAddCustomDialog()
    m.addStep = 1
    m.addPendingName = ""
    dlg = CreateObject("roSGNode", "StandardKeyboardDialog")
    dlg.title = Loc(iifStr(m.radioMode, "Step 1 of 2: Station name", "Step 1 of 2: Channel name"))
    dlg.buttons = [Loc("Next"), Loc("Cancel")]
    dlg.observeField("buttonSelected", "onAddDialogButton")
    dlg.observeField("wasClosed", "onAddDialogClosed")
    m.addDialog = dlg
    m.top.dialog = dlg
end sub

sub onAddDialogClosed(event as Object)
    if m.addStep = 0 or m.addDialog = invalid then return
    if event <> invalid and event.getRoSGNode() <> invalid and not event.getRoSGNode().isSameNode(m.addDialog) then return
    m.addDialog = invalid
    m.addStep = 0
    focusChannelList()
end sub

sub onAddDialogButton()
    dlg = m.addDialog
    if dlg = invalid then return
    btn = dlg.buttonSelected
    val = dlg.text.Trim()
    dlg.unobserveField("buttonSelected")
    dlg.unobserveField("wasClosed")
    m.addDialog = invalid
    m.top.dialog = invalid

    if btn <> 0 or val = ""
        m.addStep = 0
        focusChannelList()
        return
    end if

    if m.addStep = 1
        m.addPendingName = val
        m.addStep = 2
        dlg2 = CreateObject("roSGNode", "StandardKeyboardDialog")
        dlg2.title = Loc("Step 2 of 2: Stream URL (https://...)")
        dlg2.text = "https://"
        dlg2.buttons = [Loc("Save"), Loc("Cancel")]
        dlg2.observeField("buttonSelected", "onAddDialogButton")
        dlg2.observeField("wasClosed", "onAddDialogClosed")
        m.addDialog = dlg2
        m.top.dialog = dlg2
        return
    end if

    ' Step 2: save custom channel/station
    m.addStep = 0
    if Left(LCase(val), 7) <> "http://" and Left(LCase(val), 8) <> "https://"
        val = "https://" + val
    end if
    entry = {
        id: "custom:" + nowEpoch().ToStr() + ":" + m.addPendingName
        name: m.addPendingName
        url: val
        logo: ""
        meta: iifStr(m.radioMode, "My station", "My channel")
        country: ""
        group: ""
        codec: ""
        geoBlocked: false
        isRadio: m.radioMode
    }
    proposed = [entry]
    proposed.Append(m.customs)
    if not savedOk(SaveChannelList("customs", proposed))
        focusChannelList()
        return
    end if
    m.customs = proposed
    showToast(LocF("Saved {0}", [m.addPendingName]))
    openGroup("customs", "customs", Loc(iifStr(m.radioMode, "My stations", "My channels")))
    focusChannelList()
end sub

' ------------------------------------------------------------------ Fast Countries A-Z Picker

sub openCountryPicker(mode as String)
    m.countryPickerMode = mode
    m.countryPickerItems = []
    ' The A-Z letter jump only applies to the country lists.
    isLangMode = (mode = "menuLang" or mode = "broadcastLang")
    if m.countryLetterBadge <> invalid then m.countryLetterBadge.visible = not isLangMode
    hint = m.top.findNode("countryOverlaySub")
    if hint <> invalid
        if isLangMode
            hint.text = Loc("OK  select   ·   BACK  close")
        else
            hint.text = Loc("LEFT / RIGHT  jump by letter   ·   OK  select   ·   BACK  close")
        end if
    end if
    rootNode = CreateObject("roSGNode", "ContentNode")
    focusIdx = 0

    if mode = "menuLang"
        m.countryOverlayTitle.text = Loc("Menu language")
        curLang = LoadSetting("lang", "auto")
        m.countryPickerMinIdx = 0
        for each code in MenuLangCodes()
            idx = m.countryPickerItems.Count()
            lbl = MenuLangLabel(code)
            pill = iifStr(code = "auto", "*", UCase(code))
            m.countryPickerItems.Push({ id: code, code: pill, title: lbl, meta: "" })
            node = rootNode.CreateChild("ContentNode")
            node.title = lbl
            node.shortDescriptionLine1 = pill
            node.description = ""
            if code = curLang
                node.shortDescriptionLine2 = "selected"
                focusIdx = idx
            end if
        end for
    else if mode = "broadcastLang"
        m.countryOverlayTitle.text = Loc("Broadcast language")
        curBL = LoadSetting("broadcastLang", "any")
        m.countryPickerMinIdx = 1
        for each l in BroadcastLanguages()
            idx = m.countryPickerItems.Count()
            lbl = iifStr(l.code = "any", Loc("Any"), l.label)
            pill = iifStr(l.code = "any", "ALL", UCase(l.code))
            m.countryPickerItems.Push({ id: l.code, code: pill, title: lbl, meta: "" })
            node = rootNode.CreateChild("ContentNode")
            node.title = lbl
            node.shortDescriptionLine1 = pill
            node.description = ""
            if l.code = curBL
                node.shortDescriptionLine2 = "selected"
                focusIdx = idx
            end if
        end for
    else
        pool = m.tvCountries
        if m.radioMode then pool = m.radioCountries
        curRand = LoadSetting("randomFrom", "all")
        curBrowse = iifStr(m.radioMode, m.lastRadioCountry, m.lastTvCountry)

        if mode = "random"
            m.countryOverlayTitle.text = Loc("Random picks from")
            m.countryPickerItems.Push({ id: "all", code: "", title: Loc("All countries"), meta: Loc("Worldwide") })
            n0 = rootNode.CreateChild("ContentNode")
            n0.title = Loc("All countries")
            n0.shortDescriptionLine1 = "ALL"
            n0.description = Loc("Worldwide")
            if curRand = "all" then n0.shortDescriptionLine2 = "selected"

            m.countryPickerItems.Push({ id: "country", code: "", title: Loc("Current country"), meta: countryName(curBrowse, m.radioMode) })
            n1 = rootNode.CreateChild("ContentNode")
            n1.title = Loc("Current country")
            n1.shortDescriptionLine1 = "NOW"
            n1.description = countryName(curBrowse, m.radioMode)
            if curRand = "country"
                n1.shortDescriptionLine2 = "selected"
                focusIdx = 1
            end if
            m.countryPickerMinIdx = 2
        else
            m.countryOverlayTitle.text = Loc(iifStr(m.radioMode, "Radio Countries (A-Z)", "TV Countries (A-Z)"))
            m.countryPickerMinIdx = 0
        end if

        for each c in pool
            idx = m.countryPickerItems.Count()
            meta = ""
            if c.count <> invalid and c.count > 0 then meta = LocF(iifStr(m.radioMode, "{0} stations", "{0} channels"), [c.count])
            m.countryPickerItems.Push({ id: c.code, code: c.code, title: c.name, meta: meta })
            node = rootNode.CreateChild("ContentNode")
            node.title = c.name
            node.shortDescriptionLine1 = c.code
            node.description = meta
            if (mode = "random" and UCase(curRand) = UCase(c.code)) or (mode = "browse" and UCase(curBrowse) = UCase(c.code))
                node.shortDescriptionLine2 = "selected"
                focusIdx = idx
            end if
        end for
    end if

    m.countryPickerList.content = rootNode
    m.countryOverlay.visible = true
    m.countryPickerList.setFocus(true)
    if focusIdx >= 0 and focusIdx < m.countryPickerItems.Count()
        m.countryPickerList.jumpToItem = focusIdx
    end if
    updateCountryLetterBadge(focusIdx)
end sub

sub updateCountryLetterBadge(idx as Integer)
    if idx < 0 or idx >= m.countryPickerItems.Count() then return
    it = m.countryPickerItems[idx]
    if m.countryPickerMode = "menuLang"
        m.countryLetterLabel.text = it.code
        return
    end if
    if idx < m.countryPickerMinIdx
        m.countryLetterLabel.text = "*"
    else
        ltr = UCase(Left(FoldSearchText(it.title), 1))
        if ltr = "" then ltr = "#"
        m.countryLetterLabel.text = ltr
    end if
end sub

sub onCountryPickerFocused()
    updateCountryLetterBadge(m.countryPickerList.itemFocused)
end sub

sub onCountryPickerSelected()
    idx = m.countryPickerList.itemSelected
    if idx < 0 or idx >= m.countryPickerItems.Count() then return
    it = m.countryPickerItems[idx]
    mode = m.countryPickerMode
    m.countryOverlay.visible = false

    if mode = "random"
        savedOk(SaveSetting("randomFrom", it.id))
        openSettings()
    else if mode = "menuLang"
        savedOk(SaveSetting("lang", it.id))
        ApplyMenuLanguage(LoadSetting("lang", "auto"))
        refreshLocalizedUi()
        openSettings()
    else if mode = "broadcastLang"
        savedOk(SaveSetting("broadcastLang", it.id))
        onBroadcastLangChanged()
        openSettings()
    else
        m.focusListWhenLoaded = true
        if m.radioMode
            openGroup("radio_country", it.id, it.title)
        else
            openGroup("tv_country", it.id, it.title)
        end if
    end if
end sub

sub onBroadcastLangChanged()
    cancelRandom()
    ensureTvLangIndex()
    if m.activeGroupType = "tv_country"
        updateCountryTitle(countryName(m.lastTvCountry, false))
        if m.rawCountryItems.Count() > 0 then reapplyCurrentCountryFilter()
    else if m.activeGroupType = "radio_country"
        updateCountryTitle(countryName(m.lastRadioCountry, true))
        if m.rawCountryItems.Count() > 0 then reapplyCurrentCountryFilter()
    end if
end sub

sub closeCountryPicker()
    if not m.countryOverlay.visible then return
    mode = m.countryPickerMode
    m.countryOverlay.visible = false
    if mode = "random" or mode = "menuLang" or mode = "broadcastLang"
        m.settingsOverlay.visible = true
        m.settingsList.setFocus(true)
    else
        focusMenuList()
    end if
end sub

' ------------------------------------------------------------------ Stats overlay

sub openStats()
    totalMins = m.stats.tvMins + m.stats.radioMins
    if totalMins >= 60
        hrs = Int(totalMins / 60)
        mins = totalMins mod 60
        m.statTimeVal.text = hrs.ToStr() + "h " + mins.ToStr() + "m"
    else
        m.statTimeVal.text = totalMins.ToStr() + " min"
    end if
    m.statSplitVal.text = Loc("TV") + " " + m.stats.tvMins.ToStr() + "m · " + Loc("Radio") + " " + m.stats.radioMins.ToStr() + "m"

    cCount = m.stats.countries.Count()
    m.statCountriesVal.text = cCount.ToStr()
    m.statCountriesSub.text = iifStr(cCount = 1, Loc("1 country tuned in"), LocF("{0} countries tuned in", [cCount]))
    m.statSavedVal.text = LocF("{0} favorites", [m.favorites.Count()])
    m.statSavedSub.text = LocF("{0} custom links", [m.customs.Count()])

    m.statsEntries = []
    rootNode = CreateObject("roSGNode", "ContentNode")
    for i = 0 to m.stats.top.Count() - 1
        t = m.stats.top[i]
        m.statsEntries.Push(t)
        node = rootNode.CreateChild("ContentNode")
        node.title = t.name
        pWord = iifStr(t.plays = 1, Loc("1 play"), LocF("{0} plays", [t.plays]))
        kind = Loc(iifStr(t.isRadio = true, "Radio", "TV"))
        node.description = kind + "  ·  " + pWord + iifStr(t.meta <> invalid and t.meta <> "", "  ·  " + LocMeta(t.meta), "")
        node.shortDescriptionLine1 = (i + 1).ToStr()
        if t.logo <> invalid then node.HDPosterUrl = t.logo else node.HDPosterUrl = ""
        node.shortDescriptionLine2 = iifStr(m.favoriteKeys.DoesExist(ChannelKey(t)), "fav", "")
    end for

    m.statsList.content = rootNode
    m.statsEmpty.visible = (m.statsEntries.Count() = 0)
    m.statsOverlay.visible = true
    if m.statsEntries.Count() > 0
        m.statsList.setFocus(true)
    else
        m.fsFocus.setFocus(true)
    end if
end sub

sub onStatsSelected()
    idx = m.statsList.itemSelected
    if idx < 0 or idx >= m.statsEntries.Count() then return
    m.statsOverlay.visible = false
    playChannel(m.statsEntries, idx, true)
end sub

sub closeStats()
    if not m.statsOverlay.visible then return
    m.statsOverlay.visible = false
    focusMenuList()
end sub

' ------------------------------------------------------------------ * / Hold OK Options drawer

sub openOptions()
    if m.current = invalid then return
    m.infoBar.visible = false
    m.infoTimer.control = "stop"
    m.optionActions = []
    rootNode = CreateObject("roSGNode", "ContentNode")

    if m.prevChannel <> invalid
        addOptionRow(rootNode, "prev", Loc("Previous channel"), m.prevChannel.name, "", "pkg:/images/ui/ic_prev.png")
    end if
    if not (m.current.isRadio = true)
        ccVal = Loc(iifStr(LoadSetting("captions", "off") = "on", "On", "Off"))
        addOptionRow(rootNode, "captions", Loc("Closed captions"), "", ccVal, "pkg:/images/ui/ic_captions.png")
    end if
    leftMin = sleepMinutesLeft()
    sleepVal = iifStr(leftMin > 0, leftMin.ToStr() + " min", Loc("Off"))
    addOptionRow(rootNode, "sleep", Loc("Sleep timer"), "", sleepVal, "pkg:/images/ui/ic_sleep.png")

    isFav = m.favoriteKeys.DoesExist(ChannelKey(m.current))
    favLabel = Loc(iifStr(isFav, "Remove from favorites", "Add to favorites"))
    favIcon = iifStr(isFav, "pkg:/images/ui/ic_star_gold.png", "pkg:/images/ui/ic_star_outline.png")
    addOptionRow(rootNode, "fav", favLabel, "", "", favIcon)

    addOptionRow(rootNode, "random", Loc(iifStr(m.radioMode, "Random station", "Random channel")), "", "", "pkg:/images/ui/ic_random.png")

    m.optionsList.content = rootNode
    m.optionsOverlay.visible = true
    m.optionsList.setFocus(true)
end sub

sub addOptionRow(rootNode as Object, actionId as String, title as String, desc as String, val as String, iconUri as String)
    m.optionActions.Push(actionId)
    node = rootNode.CreateChild("ContentNode")
    node.title = title
    node.description = desc
    node.shortDescriptionLine1 = val
    node.HDPosterUrl = iconUri
end sub

sub closeOptions()
    if not m.optionsOverlay.visible then return
    m.optionsOverlay.visible = false
    if m.fullscreen
        m.fsFocus.setFocus(true)
    else if (m.shownCountries.Count() + m.shownChannels.Count()) > 0 or m.showAddRow
        focusChannelList()
    else
        focusMenuList()
    end if
end sub

sub onOptionSelected()
    if m.current = invalid then return
    idx = m.optionsList.itemSelected
    if idx < 0 or idx >= m.optionActions.Count() then return
    act = m.optionActions[idx]
    if act = "prev"
        closeOptions()
        switchToPrevious()
    else if act = "fav"
        toggleFavorite(m.current)
        updateRadioStage()
        openOptions()
        m.optionsList.jumpToItem = idx
    else if act = "captions"
        cur = LoadSetting("captions", "off")
        savedOk(SaveSetting("captions", iifStr(cur = "on", "off", "on")))
        applyCaptionsSetting()
        openOptions()
        m.optionsList.jumpToItem = idx
    else if act = "sleep"
        cycleSleepTimer()
        openOptions()
        m.optionsList.jumpToItem = idx
    else if act = "random"
        closeOptions()
        triggerRandom()
    end if
end sub

' ------------------------------------------------------------------ Settings overlay

sub openSettings()
    m.settingKeys = []
    rootNode = CreateObject("roSGNode", "ContentNode")
    m.settingSectionName = ""
    m.settingSections = []

    addSettingHeader(rootNode, Loc("LANGUAGE"))
    addSettingRow(rootNode, "lang", Loc("Menu language"), Loc("Language for menus and messages"), MenuLangLabel(LoadSetting("lang", "auto")))

    addSettingHeader(rootNode, Loc("START-UP"))
    sm = LoadSetting("startMode", "last")
    smLabel = Loc(iifStr(sm = "tv", "TV", iifStr(sm = "radio", "Radio", "Last used")))
    addSettingRow(rootNode, "startMode", Loc("Start in"), Loc("Which mode WorldTV opens in"), smLabel)
    addSettingRow(rootNode, "resume", Loc("Resume the last channel"), Loc("Keep playing what was on when you left"), Loc(iifStr(LoadSetting("resume", "on") = "on", "On", "Off")))
    addSettingRow(rootNode, "startFull", Loc("Start in full screen"), Loc("When resuming, go straight to full screen"), Loc(iifStr(LoadSetting("startFull", "off") = "on", "On", "Off")))

    addSettingHeader(rootNode, Loc("BROWSING"))
    addSettingRow(rootNode, "foldMenu", Loc("Fold menu while browsing"), Loc("Hide left sidebar for a larger live preview"), Loc(iifStr(LoadSetting("foldMenu", "on") = "on", "On", "Off")))
    addSettingRow(rootNode, "hideGeo", Loc("Hide region-locked TV"), Loc("Skip channels marked geo-blocked"), Loc(iifStr(LoadSetting("hideGeo", "off") = "on", "On", "Off")))
    addSettingRow(rootNode, "hideFailed", Loc("Hide streams that failed"), Loc("Skip channels and stations that failed to play"), Loc(iifStr(LoadSetting("hideFailed", "off") = "on", "On", "Off")))
    addSettingRow(rootNode, "broadcastLang", Loc("Broadcast language"), Loc("Filter TV channels and radio stations by language"), BroadcastLangLabel(LoadSetting("broadcastLang", "any")))
    so = LoadSetting("sortOrder", "default")
    soLabel = Loc(iifStr(so = "az", "A-Z", iifStr(so = "played", "Most played", "Default")))
    addSettingRow(rootNode, "sortOrder", Loc("Sort lists"), Loc("How channels and stations are ordered"), soLabel)

    addSettingHeader(rootNode, Loc("RANDOM"))
    rf = LoadSetting("randomFrom", "all")
    rfLabel = Loc("All countries")
    if rf = "country"
        rfLabel = Loc("Current country")
    else if Len(rf) = 2
        rfLabel = countryName(rf, m.radioMode)
    end if
    addSettingRow(rootNode, "randomFrom", Loc("Random picks from"), Loc("Press OK to pick a specific country (A-Z)"), rfLabel)
    addSettingRow(rootNode, "randomTvCategory", Loc("Random TV category"), Loc("Category for Random channel"), Loc(tvCatLabel(LoadSetting("randomTvCategory", "any"))))
    addSettingRow(rootNode, "randomRadioGenre", Loc("Random radio genre"), Loc("Genre for Random station"), Loc(radioGenreLabel(LoadSetting("randomRadioGenre", "any"))))

    addSettingHeader(rootNode, Loc("PLAYBACK"))
    addSettingRow(rootNode, "previewSound", Loc("Sound in the preview"), Loc("Turn off to hear sound only in full screen"), Loc(iifStr(LoadSetting("previewSound", "on") = "on", "On", "Off")))
    addSettingRow(rootNode, "captions", Loc("Closed captions"), Loc("Shown when a stream includes captions"), Loc(iifStr(LoadSetting("captions", "off") = "on", "On", "Off")))
    addSettingRow(rootNode, "infoSecs", Loc("Channel info in full screen"), Loc("How long the info bar stays up"), LoadSetting("infoSecs", "5") + "s")
    addSettingRow(rootNode, "skipBrokenZap", Loc("Skip broken while surfing"), Loc("Automatically try next channel on UP / DOWN"), Loc(iifStr(LoadSetting("skipBrokenZap", "on") = "on", "On", "Off")))
    leftMin = sleepMinutesLeft()
    addSettingRow(rootNode, "sleep", Loc("Sleep timer"), Loc("Automatically stop playback"), iifStr(leftMin > 0, leftMin.ToStr() + " min", Loc("Off")))

    addSettingHeader(rootNode, Loc("DATA"))
    addSettingRow(rootNode, "refreshNow", Loc("Refresh lists now"), Loc("Reload country and channel lists"), "OK")
    addSettingRow(rootNode, "clearFavs", Loc("Clear favorites"), Loc("Remove all saved favorites"), m.favorites.Count().ToStr())
    addSettingRow(rootNode, "clearRecents", Loc("Clear recent"), Loc("Remove recently played history"), m.recents.Count().ToStr())
    addSettingRow(rootNode, "clearStats", Loc("Clear stats"), Loc("Reset watching and listening stats"), (m.stats.tvMins + m.stats.radioMins).ToStr() + "m")
    fCount = m.failedUrls.Count()
    addSettingRow(rootNode, "clearFailed", Loc("Clear failed streams"), Loc("Retry previously failed streams"), fCount.ToStr())

    ' Already open (a value changed): update the rows in place, so the selection and highlight stay put.
    if m.settingsOverlay.visible and copySettingsContent(rootNode, m.settingsList.content) then return

    prev = m.settingsList.itemFocused
    if prev < 0 or prev >= m.settingKeys.Count() then prev = 0
    m.settingsList.content = rootNode
    m.settingsOverlay.visible = true
    m.settingsList.setFocus(true)
    m.settingsList.jumpToItem = prev
    updateSettingsSection()
end sub

' Copies titles and values onto the list's existing content when the layout is the same. Returns false otherwise.
function copySettingsContent(src as Object, dst as Object) as Boolean
    if dst = invalid or src.getChildCount() <> dst.getChildCount() then return false
    for i = 0 to src.getChildCount() - 1
        si = src.getChild(i)
        di = dst.getChild(i)
        if di.title <> si.title then di.title = si.title
        if di.description <> si.description then di.description = si.description
        if di.shortDescriptionLine1 <> si.shortDescriptionLine1 then di.shortDescriptionLine1 = si.shortDescriptionLine1
    end for
    updateSettingsSection()
    return true
end function

' Section names aren't rows (a row you could land on but not use); the label above the list shows the
' section of whichever setting is selected.
sub addSettingHeader(rootNode as Object, title as String)
    m.settingSectionName = title
end sub

sub addSettingRow(rootNode as Object, key as String, title as String, desc as String, val as String)
    m.settingKeys.Push(key)
    m.settingSections.Push(m.settingSectionName)
    node = rootNode.CreateChild("ContentNode")
    node.title = title
    node.description = desc
    if key = "clearFavs" or key = "clearRecents" or key = "clearStats" or key = "clearFailed" or key = "refreshNow"
        node.shortDescriptionLine1 = val
    else if key = "randomFrom" or key = "broadcastLang" or key = "lang"
        node.shortDescriptionLine1 = val + "  >"
    else
        node.shortDescriptionLine1 = "<  " + val + "  >"
    end if
end sub

sub onSettingsFocused()
    updateSettingsSection()
end sub

sub updateSettingsSection()
    lbl = m.top.findNode("settingsSection")
    idx = m.settingsList.itemFocused
    if lbl = invalid or m.settingSections = invalid then return
    if idx >= 0 and idx < m.settingSections.Count() then lbl.text = m.settingSections[idx]
end sub

sub closeSettings()
    if not m.settingsOverlay.visible then return
    m.settingsOverlay.visible = false
    focusMenuList()
end sub

sub onSettingSelected()
    stepSetting(1, true)
end sub

sub stepSetting(delta as Integer, fromOk = false as Boolean)
    idx = m.settingsList.itemFocused
    if idx < 0 or idx >= m.settingKeys.Count() then return
    key = m.settingKeys[idx]
    if key = "__header__" then return

    if key = "lang"
        if fromOk
            m.settingsOverlay.visible = false
            openCountryPicker("menuLang")
            return
        else
            nextLang = cycleValue(MenuLangCodes(), LoadSetting("lang", "auto"), delta)
            savedOk(SaveSetting("lang", nextLang))
            ApplyMenuLanguage(LoadSetting("lang", "auto"))
            refreshLocalizedUi()
        end if
    else if key = "startMode"
        savedOk(SaveSetting("startMode", cycleValue(["last", "tv", "radio"], LoadSetting("startMode", "last"), delta)))
    else if key = "resume"
        savedOk(SaveSetting("resume", iifStr(LoadSetting("resume", "on") = "on", "off", "on")))
    else if key = "startFull"
        savedOk(SaveSetting("startFull", iifStr(LoadSetting("startFull", "off") = "on", "off", "on")))
    else if key = "foldMenu"
        savedOk(SaveSetting("foldMenu", iifStr(LoadSetting("foldMenu", "on") = "on", "off", "on")))
        applyBrowseLayout()
    else if key = "hideGeo"
        savedOk(SaveSetting("hideGeo", iifStr(LoadSetting("hideGeo", "off") = "on", "off", "on")))
        reapplyCurrentListSettings()
    else if key = "hideFailed"
        savedOk(SaveSetting("hideFailed", iifStr(LoadSetting("hideFailed", "off") = "on", "off", "on")))
        reapplyCurrentListSettings()
    else if key = "broadcastLang"
        if fromOk
            m.settingsOverlay.visible = false
            openCountryPicker("broadcastLang")
            return
        else
            codes = []
            for each l in BroadcastLanguages()
                codes.Push(l.code)
            end for
            nextBL = cycleValue(codes, LoadSetting("broadcastLang", "any"), delta)
            savedOk(SaveSetting("broadcastLang", nextBL))
            onBroadcastLangChanged()
        end if
    else if key = "sortOrder"
        savedOk(SaveSetting("sortOrder", cycleValue(["default", "played", "az"], LoadSetting("sortOrder", "default"), delta)))
        reapplyCurrentListSettings()
    else if key = "randomFrom"
        if fromOk
            m.settingsOverlay.visible = false
            openCountryPicker("random")
            return
        else
            cur = LoadSetting("randomFrom", "all")
            if cur <> "all" and cur <> "country" then cur = "all"
            savedOk(SaveSetting("randomFrom", cycleValue(["all", "country"], cur, delta)))
        end if
    else if key = "randomTvCategory"
        vals = ["any"]
        for each c in m.tvCategories
            vals.Push(c.id)
        end for
        savedOk(SaveSetting("randomTvCategory", cycleValue(vals, LoadSetting("randomTvCategory", "any"), delta)))
    else if key = "randomRadioGenre"
        vals = ["any"]
        for each g in m.radioGenres
            vals.Push(g.id)
        end for
        savedOk(SaveSetting("randomRadioGenre", cycleValue(vals, LoadSetting("randomRadioGenre", "any"), delta)))
    else if key = "previewSound"
        savedOk(SaveSetting("previewSound", iifStr(LoadSetting("previewSound", "on") = "on", "off", "on")))
        applyPreviewAudioState()
    else if key = "captions"
        savedOk(SaveSetting("captions", iifStr(LoadSetting("captions", "off") = "on", "off", "on")))
        applyCaptionsSetting()
    else if key = "infoSecs"
        savedOk(SaveSetting("infoSecs", cycleValue(["3", "5", "8", "12"], LoadSetting("infoSecs", "5"), delta)))
        applyInfoDuration()
    else if key = "skipBrokenZap"
        savedOk(SaveSetting("skipBrokenZap", iifStr(LoadSetting("skipBrokenZap", "on") = "on", "off", "on")))
    else if key = "sleep"
        cycleSleepTimer()
    else if key = "refreshNow"
        if not fromOk then return
        m.directoryCache = []
        stopTask(m.tvLangTask)
        m.tvLangTask = invalid
        m.tvLangUrls = invalid
        m.langToken = -1
        startFetch("tv_countries", "")
        startFetch("radio_countries", "")
        if m.radioMode
            openGroup("radio_country", m.lastRadioCountry, countryName(m.lastRadioCountry, true))
        else
            openGroup("tv_country", m.lastTvCountry, countryName(m.lastTvCountry, false))
        end if
        showToast(Loc("Refreshing channel lists..."))
    else if key = "clearFavs"
        if not fromOk then return
        if not savedOk(SaveChannelList("favorites", [])) then return
        previousKeys = m.favoriteKeys
        m.favorites = []
        m.favoriteKeys = FavoriteIndex(m.favorites)
        if m.activeGroupType = "favorites"
            reapplyCurrentListSettings()
        else
            for each k in previousKeys
                refreshMarker(k)
            end for
        end if
        showToast(Loc("Favorites cleared"))
    else if key = "clearRecents"
        if not fromOk then return
        if not savedOk(SaveChannelList("recents", [])) then return
        m.recents = []
        if m.activeGroupType = "recent" then setListRows([], [], false, Loc("Nothing played yet."))
        showToast(Loc("Recent cleared"))
    else if key = "clearStats"
        if not fromOk then return
        cs = {}
        cs.SetModeCaseSensitive()
        freshStats = { tvMins: 0, radioMins: 0, countries: cs, top: [] }
        if not savedOk(SaveStats(freshStats)) then return
        m.stats = freshStats
        m.watchDirtyMins = 0
        showToast(Loc("Stats cleared"))
    else if key = "clearFailed"
        if not fromOk then return
        if not savedOk(SaveFailedUrls({})) then return
        m.failedUrls = {}
        m.failedUrls.SetModeCaseSensitive()
        reapplyCurrentListSettings()
        showToast(Loc("Failed streams list cleared"))
    end if
    openSettings()
end sub

sub refreshLocalizedUi()
    applyStaticTranslations()
    buildMenu()
    if m.activeGroupType = "tv_country"
        updateCountryTitle(countryName(m.lastTvCountry, false))
    else if m.activeGroupType = "radio_country"
        updateCountryTitle(countryName(m.lastRadioCountry, true))
    else if m.activeGroupType = "favorites"
        m.listTitle.text = Loc("Favorites")
    else if m.activeGroupType = "recent"
        m.listTitle.text = Loc("Recent")
    else if m.activeGroupType = "customs"
        m.listTitle.text = Loc(iifStr(m.radioMode, "My stations", "My channels"))
    else if m.activeGroupType = "radio_popular"
        m.listTitle.text = Loc("Popular worldwide")
    end if
    if m.shownCountries.Count() > 0 or m.shownChannels.Count() > 0 or m.showAddRow
        idx = m.channelList.itemFocused
        setListRows(m.shownCountries, m.shownChannels, m.showAddRow, "")
        total = m.shownCountries.Count() + m.shownChannels.Count() + iifInt(m.showAddRow, 1, 0)
        if idx >= 0 and idx < total then m.channelList.jumpToItem = idx
    end if
    if m.current <> invalid
        m.nowMeta.text = LocMeta(m.current.meta)
        updateRadioStage()
    end if
    updateHints(iifStr(m.channelList.hasFocus(), "list", "menu"))
end sub

sub reapplyCurrentListSettings()
    if (m.activeGroupType = "tv_country" or m.activeGroupType = "radio_country") and m.rawCountryItems.Count() > 0
        reapplyCurrentCountryFilter()
    else if m.activeGroupType = "favorites"
        list = []
        for each c in m.favorites
            if (c.isRadio = true) = m.radioMode then list.Push(c)
        end for
        setListRows([], sortChannels(list), false, Loc("No favorites yet. Press * on any channel to add it."))
    end if
end sub

function cycleValue(vals as Object, cur as String, delta as Integer) as String
    n = vals.Count()
    idx = 0
    for i = 0 to n - 1
        if vals[i] = cur
            idx = i
            exit for
        end if
    end for
    return vals[((idx + delta) mod n + n) mod n]
end function

function tvCatLabel(id as String) as String
    if id = "any" then return "Any"
    for each c in m.tvCategories
        if c.id = id then return c.name
    end for
    return id
end function

function radioGenreLabel(id as String) as String
    if id = "any" then return "Any"
    for each g in m.radioGenres
        if g.id = id then return g.name
    end for
    return id
end function

sub applyCaptionsSetting()
    if LoadSetting("captions", "off") = "on"
        m.videoPlayer.globalCaptionMode = "On"
    else
        m.videoPlayer.globalCaptionMode = "Off"
    end if
end sub

' ------------------------------------------------------------------ sleep timer & toast

function nowEpoch() as Integer
    dt = CreateObject("roDateTime")
    return dt.AsSeconds()
end function

function sleepMinutesLeft() as Integer
    if m.sleepEndEpoch <= 0 then return 0
    remainingSec = m.sleepEndEpoch - nowEpoch()
    if remainingSec <= 0 then return 0
    return Int((remainingSec + 59) / 60)
end function

sub cycleSleepTimer()
    presets = [0, 15, 30, 45, 60, 90]
    leftMin = sleepMinutesLeft()
    nextMin = 0
    for each p in presets
        if p > leftMin
            nextMin = p
            exit for
        end if
    end for
    m.sleepWarned = false
    if nextMin <= 0
        m.sleepEndEpoch = 0
        m.sleepEnded = false
        m.sleepTimer.control = "stop"
        showToast(Loc("Sleep timer off"))
    else
        m.sleepEndEpoch = nowEpoch() + nextMin * 60
        m.sleepEnded = false
        m.sleepTimer.control = "start"
        showToast(LocF("Sleep timer: {0} min", [nextMin]))
    end if
    updateRadioClock()
end sub

sub onSleepTick()
    if m.sleepEndEpoch <= 0 then return
    remainingSec = m.sleepEndEpoch - nowEpoch()
    if remainingSec <= 0
        m.sleepEndEpoch = 0
        cancelRandom()
        m.zapDir = 0
        m.sleepEnded = true
        m.sleepTimer.control = "stop"
        m.videoPlayer.control = "stop"
        m.audioPlayer.control = "stop"
        if m.watchDirtyMins > 0
            if savedOk(SaveStats(m.stats)) then m.watchDirtyMins = 0
        end if
        m.playerStatus.text = Loc("Sleep timer ended")
        m.playerStatus.visible = true
        showToast(Loc("Sleep timer ended"))
        return
    end if
    if remainingSec <= 60 and not m.sleepWarned
        m.sleepWarned = true
        showToast(Loc("Sleep timer: stopping in 1 minute"))
    end if
end sub

sub showToast(msg as String)
    m.toastLabel.text = msg
    m.toastBox.visible = true
    m.toastTimer.control = "stop"
    m.toastTimer.control = "start"
end sub

sub onToastTimer()
    m.toastBox.visible = false
end sub

sub updateHints(where as String)
    if where = "list"
        txt = Loc("OK   ·   play, then full screen") + Chr(10)
        if m.current <> invalid then txt = txt + Loc("RIGHT   ·   full screen") + Chr(10)
        if m.showAddRow
            txt = txt + Loc("*   ·   remove custom entry") + Chr(10)
        else
            txt = txt + Loc("*   ·   add / remove favorite") + Chr(10)
        end if
        if m.chipBar.visible then txt = txt + Loc("UP at top   ·   category filters") + Chr(10)
        txt = txt + Loc("LEFT   ·   show menu")
    else if where = "chips"
        txt = Loc("LEFT / RIGHT   ·   pick a filter") + Chr(10)
        txt = txt + Loc("OK   ·   apply filter") + Chr(10)
        txt = txt + Loc("DOWN   ·   back to channel list") + Chr(10)
        txt = txt + Loc("LEFT at edge   ·   show menu")
    else if where = "mode"
        txt = Loc("OK   ·   switch between TV and Radio") + Chr(10)
        txt = txt + Loc("UP   ·   Search & Countries (A-Z)") + Chr(10)
        txt = txt + Loc("DOWN   ·   back to menu")
    else if where = "topBtns"
        txt = Loc("LEFT / RIGHT   ·   Search or Countries (A-Z)") + Chr(10)
        txt = txt + Loc("OK   ·   open") + Chr(10)
        txt = txt + Loc("DOWN   ·   TV / Radio switch")
    else
        txt = Loc("OK   ·   open") + Chr(10)
        txt = txt + Loc("RIGHT   ·   go into channel list") + Chr(10)
        txt = txt + Loc("UP at top   ·   TV / Radio switch")
    end if
    m.hintsLabel.text = txt
end sub

'  Channel details ("US  ·  Animation, Kids  ·  720p  ·  Region-locked") come from the fetch task in English;
'  translate the category names and labels in them for the menu language.
function LocMeta(meta as Dynamic) as String
    if meta = invalid or meta = "" then return ""
    if m.i18nMap = invalid then return meta
    parts = meta.Split("  ·  ")
    out = []
    for each p in parts
        words = p.Split(", ")
        tw = []
        for each w in words
            tw.Push(Loc(w))
        end for
        out.Push(tw.Join(", "))
    end for
    return out.Join("  ·  ")
end function

function iifStr(cond as Boolean, a as String, b as String) as String
    if cond then return a
    return b
end function

function iifInt(cond as Boolean, a as Integer, b as Integer) as Integer
    if cond then return a
    return b
end function

' ------------------------------------------------------------------ remote keys

function onKeyEvent(key as String, press as Boolean) as Boolean
    ' Handle OK key-up in full screen for short-press vs Hold OK (matches Android TV)
    if not press
        if m.fullscreen and not m.optionsOverlay.visible and key = "OK"
            m.holdOkTimer.control = "stop"
            if m.okDownInFs and not m.okHoldFired
                m.okDownInFs = false
                if (m.streamFailed or m.sleepEnded) and m.current <> invalid
                    playChannel(m.playlist, m.playIndex, true)
                else if m.infoBar.visible
                    m.infoBar.visible = false
                    m.infoTimer.control = "stop"
                else
                    showInfoBar()
                end if
            else
                m.okDownInFs = false
                m.okHoldFired = false
            end if
            return true
        end if
        return false
    end if

    ' Country A-Z Picker overlay
    if m.countryOverlay.visible
        if key = "back"
            closeCountryPicker()
            return true
        else if m.countryPickerMode <> "menuLang" and m.countryPickerMode <> "broadcastLang"
            if key = "left" or key = "rewind"
                nxt = JumpByLetterIndex(m.countryPickerItems, m.countryPickerList.itemFocused, -1, m.countryPickerMinIdx)
                m.countryPickerList.jumpToItem = nxt
                updateCountryLetterBadge(nxt)
                return true
            else if key = "right" or key = "fastforward"
                nxt = JumpByLetterIndex(m.countryPickerItems, m.countryPickerList.itemFocused, 1, m.countryPickerMinIdx)
                m.countryPickerList.jumpToItem = nxt
                updateCountryLetterBadge(nxt)
                return true
            end if
        end if
        return false
    end if

    ' Stats overlay
    if m.statsOverlay.visible
        if key = "back" or key = "left"
            closeStats()
            return true
        end if
        return false
    end if

    ' Options drawer
    if m.optionsOverlay.visible
        if key = "back" or key = "options" or key = "left"
            closeOptions()
            return true
        end if
        return false
    end if

    ' Settings overlay
    if m.settingsOverlay.visible
        if key = "back"
            closeSettings()
            return true
        else if key = "left"
            stepSetting(-1, false)
            return true
        else if key = "right"
            stepSetting(1, false)
            return true
        end if
        return false
    end if

    ' Full-screen controls (Android TV parity)
    if m.fullscreen
        if key = "back"
            exitFullscreen(false)
            return true
        else if key = "left"
            exitFullscreen(true)
            return true
        else if key = "right"
            showInfoBar()
            return true
        else if key = "up"
            zapChannel(-1)
            return true
        else if key = "down"
            zapChannel(1)
            return true
        else if key = "OK"
            if m.fsSpan.TotalMilliseconds() < 350 then return true
            m.okDownInFs = true
            m.okHoldFired = false
            m.holdOkTimer.control = "stop"
            m.holdOkTimer.control = "start"
            return true
        else if key = "options"
            openOptions()
            return true
        else if key = "replay"
            switchToPrevious()
            return true
        else if key = "play"
            if m.current <> invalid
                if m.current.isRadio = true
                    if m.audioPlayer.state = "playing"
                        m.audioPlayer.control = "stop"
                        m.playerStatus.text = Loc("Paused")
                        m.playerStatus.visible = true
                    else
                        m.audioPlayer.control = "play"
                    end if
                else
                    if m.videoPlayer.state = "playing"
                        m.videoPlayer.control = "stop"
                        m.playerStatus.text = Loc("Paused")
                        m.playerStatus.visible = true
                    else
                        m.videoPlayer.control = "play"
                    end if
                end if
            end if
            return true
        end if
        return true
    end if

    ' Top Search & Countries quick buttons beside WorldTV title
    if m.topBtnFocus > 0
        if key = "left"
            m.topBtnFocus = 1
            updateModeButtons()
            return true
        else if key = "right"
            if m.topBtnFocus = 1
                m.topBtnFocus = 2
                updateModeButtons()
            else if (m.shownCountries.Count() + m.shownChannels.Count()) > 0 or m.showAddRow
                focusChannelList()
            end if
            return true
        else if key = "OK"
            which = m.topBtnFocus
            m.topBtnFocus = 0
            updateModeButtons()
            if which = 1
                openSearchDialog()
            else
                openCountryPicker("browse")
            end if
            return true
        else if key = "down" or key = "back"
            m.topBtnFocus = 0
            m.modeBtnFocus = iifStr(m.radioMode, "2", "1").ToInt()
            updateModeButtons()
            updateHints("mode")
            return true
        end if
        return true
    end if

    ' TV / Radio mode switch row
    if m.modeBtnFocus > 0
        if key = "left"
            m.modeBtnFocus = 1
            updateModeButtons()
            return true
        else if key = "right"
            m.modeBtnFocus = 2
            updateModeButtons()
            return true
        else if key = "up"
            m.modeBtnFocus = 0
            m.topBtnFocus = 1
            updateModeButtons()
            updateHints("topBtns")
            return true
        else if key = "OK"
            switchMode(m.modeBtnFocus = 2)
            focusMenuList()
            return true
        else if key = "down" or key = "back"
            focusMenuList()
            return true
        end if
        return true
    end if

    ' Country category / genre filter chip bar
    if m.chipBarFocused
        if key = "left"
            if m.chipFocusIdx > 0
                m.chipFocusIdx = m.chipFocusIdx - 1
                updateChipStyles()
            else
                focusMenuList()
            end if
            return true
        else if key = "right"
            if m.chipFocusIdx + 1 < m.chips.Count()
                m.chipFocusIdx = m.chipFocusIdx + 1
                updateChipStyles()
            else if m.current <> invalid
                enterFullscreen()
            end if
            return true
        else if key = "OK"
            applyChipFilter(m.chipFocusIdx)
            return true
        else if key = "down" or key = "back"
            focusChannelList()
            return true
        end if
        return true
    end if

    ' Menu list
    if m.menuList.hasFocus()
        if key <> "back" then m.exitArmed = false
        if key = "up" and m.menuList.itemFocused <= 0
            m.modeBtnFocus = iifStr(m.radioMode, "2", "1").ToInt()
            m.fsFocus.setFocus(true)
            updateModeButtons()
            updateHints("mode")
            return true
        else if key = "rewind"
            m.menuList.jumpToItem = 0
            m.modeBtnFocus = iifStr(m.radioMode, "2", "1").ToInt()
            m.fsFocus.setFocus(true)
            updateModeButtons()
            updateHints("mode")
            return true
        else if key = "right"
            if (m.shownCountries.Count() + m.shownChannels.Count()) > 0 or m.showAddRow
                focusChannelList()
            end if
            return true
        else if key = "back"
            if m.exitArmed and m.exitSpan.TotalMilliseconds() < 2500
                return false
            end if
            m.exitArmed = true
            m.exitSpan.Mark()
            showToast(Loc("Press BACK again to exit"))
            return true
        end if
    end if

    ' Channel list
    if m.channelList.hasFocus()
        if key = "up" and m.channelList.itemFocused <= 0 and m.chipBar.visible
            focusChipBar()
            return true
        else if key = "rewind"
            m.channelList.jumpToItem = 0
            return true
        else if key = "left" or key = "back"
            focusMenuList()
            return true
        else if key = "right"
            if m.current <> invalid then enterFullscreen()
            return true
        else if key = "options"
            idx = m.channelList.itemFocused
            offset = iifInt(m.showAddRow, 1, 0) + m.shownCountries.Count()
            chIdx = idx - offset
            if chIdx >= 0 and chIdx < m.shownChannels.Count()
                target = m.shownChannels[chIdx]
                if m.showAddRow
                    ' Remove custom channel/station
                    newList = []
                    for each c in m.customs
                        if ChannelKey(c) <> ChannelKey(target) then newList.Push(c)
                    end for
                    if not savedOk(SaveChannelList("customs", newList)) then return true
                    m.customs = newList
                    showToast(LocF("Removed {0}", [target.name]))
                    openGroup("customs", "customs", Loc(iifStr(m.radioMode, "My stations", "My channels")))
                else
                    toggleFavorite(target)
                end if
            end if
            return true
        end if
    end if

    return false
end function
