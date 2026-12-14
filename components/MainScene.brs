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
    m.settingsNav = m.top.findNode("settingsNav")
    m.settingsList = m.top.findNode("settingsList")
    m.settingsSection = m.top.findNode("settingsSection")
    m.settingsNote = m.top.findNode("settingsNote")

    m.toastBox = m.top.findNode("toastBox")
    m.toastLabel = m.top.findNode("toastLabel")
    m.fsFocus = m.top.findNode("fsFocus")

    m.holdOkTimer = m.top.findNode("holdOkTimer")
    m.infoTimer = m.top.findNode("infoTimer")
    m.toastTimer = m.top.findNode("toastTimer")
    m.sleepTimer = m.top.findNode("sleepTimer")
    m.clockTimer = m.top.findNode("clockTimer")
    m.watchTimer = m.top.findNode("watchTimer")
    m.loadTimer = m.top.findNode("loadTimer")

    ' Start-up mode
    startMode = LoadSetting("startMode", "last") ' "last" is Where you left off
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
    m.chipFocusIdx = 0
    m.countryAllChannels = []
    m.browseReq = ""
    m.countryPickerMode = "" ' "browse", "category", "broadcastLang" or a setting's key
    m.countryPickerItems = []
    m.countryPickerMinIdx = 0
    m.settingsSectionIdx = 0
    m.settingsInRows = false
    m.confirmKey = ""
    m.optionsSub = ""
    m.updateState = ""
    m.updateTask = invalid
    m.updateNotice = false
    m.fetchToken = 0
    m.langToken = -1
    m.randomCandidates = []
    m.directoryCache = []
    m.rowIndex = {}
    m.rowsRoot = invalid
    m.rowsBuilt = 0
    m.playRecorded = false
    m.waiting = false
    m.reloads = []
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
    m.pickSpan = CreateObject("roTimespan")
    m.exitArmed = false
    m.okDownInFs = false
    m.okHoldFired = false
    m.streamFailed = false
    m.sleepEnded = false
    m.watchDirtyMins = 0

    m.tvCategories = [
        { id: "animation", name: "Animation" }
        { id: "auto", name: "Auto" }
        { id: "business", name: "Business" }
        { id: "classic", name: "Classic" }
        { id: "comedy", name: "Comedy" }
        { id: "cooking", name: "Cooking" }
        { id: "culture", name: "Culture" }
        { id: "documentary", name: "Documentary" }
        { id: "education", name: "Education" }
        { id: "entertainment", name: "Entertainment" }
        { id: "family", name: "Family" }
        { id: "general", name: "General" }
        { id: "kids", name: "Kids" }
        { id: "legislative", name: "Legislative" }
        { id: "lifestyle", name: "Lifestyle" }
        { id: "movies", name: "Movies" }
        { id: "music", name: "Music" }
        { id: "news", name: "News" }
        { id: "outdoor", name: "Outdoor" }
        { id: "public", name: "Public" }
        { id: "relax", name: "Relax" }
        { id: "religious", name: "Religious" }
        { id: "science", name: "Science" }
        { id: "series", name: "Series" }
        { id: "shop", name: "Shop" }
        { id: "sports", name: "Sports" }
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
    m.channelList.observeField("itemSelected", "onChannelSelected")
    ' itemFocused only changes once a held key is let go; currFocusRow follows the highlight all the way.
    m.channelList.observeField("currFocusRow", "onChannelFocused")
    m.optionsList.observeField("itemSelected", "onOptionSelected")
    m.countryPickerList.observeField("itemSelected", "onCountryPickerSelected")
    m.countryPickerList.observeField("itemFocused", "onCountryPickerFocused")
    m.statsList.observeField("itemSelected", "onStatsSelected")
    m.settingsList.observeField("itemSelected", "onSettingSelected")
    m.settingsList.observeField("itemFocused", "onSettingsFocused")
    m.settingsNav.observeField("itemFocused", "onSettingsNavFocused")
    m.settingsNav.observeField("itemSelected", "focusSettingsRows")
    m.videoPlayer.observeField("state", "onVideoState")
    m.audioPlayer.observeField("state", "onAudioState")
    m.radioLogo.observeField("loadStatus", "onRadioLogoStatus")
    m.holdOkTimer.observeField("fire", "onHoldOkTimer")
    m.infoTimer.observeField("fire", "onInfoTimer")
    m.toastTimer.observeField("fire", "onToastTimer")
    m.sleepTimer.observeField("fire", "onSleepTick")
    m.clockTimer.observeField("fire", "onClockTick")
    m.watchTimer.observeField("fire", "onWatchTick")
    m.loadTimer.observeField("fire", "onLoadTimeout")
    m.clockTimer.control = "start"
    m.watchTimer.control = "start"

    InitI18n()
    applyStaticTranslations()
    applyCaptionsSetting()
    applyInfoDuration()
    applyStallSecs()
    updateModeButtons()
    buildMenu()
    applyBrowseLayout()
    updateHints("menu")
    m.menuList.setFocus(true)

    ' Kick off initial data loads
    startFetch("tv_countries", "")
    startFetch("radio_countries", "")
    openBrowse()

    ' Keep playing what was on. Where you left off also goes back to full screen.
    lastCh = LoadLastChannel()
    if lastCh <> invalid and (startMode = "last" or (lastCh.isRadio = true) = m.radioMode)
        playChannel([lastCh], 0, startMode = "last" and LoadSetting("lastFull", "off") = "on")
    end if
    checkForUpdate(false)
end sub

' ------------------------------------------------------------------ layout

sub applyBrowseLayout()
    if m.fullscreen then return

    showMenu = m.menuExpanded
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
    m.settingsTitle.text = Loc("Settings")
    m.statsTitle.text = Loc("Stats")
    m.statTimeHdr.text = Loc("TIME TUNED IN")
    m.statCountriesHdr.text = Loc("COUNTRIES")
    m.statSavedHdr.text = Loc("SAVED")
    m.statMostPlayedHdr.text = Loc("YOUR MOST PLAYED")
    ' (Pairs, not an associative array: those lowercase their keys, and node ids are case-sensitive.)
    hints = [
        ["optionsHint", "OK  choose   ·   LEFT or BACK  go back"]
        ["countryOverlaySub", "LEFT / RIGHT  jump by letter   ·   OK  select   ·   BACK  close"]
        ["statsHint", "OK on a channel or station to play   ·   BACK to close"]
        ["settingsHint", "OK  choose   ·   LEFT or BACK  go back"]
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
    return Left(req, 3) = "tv_" and req <> "tv_countries" and req <> "tv_lang_index" or req = "radio_country" or req = "radio_popular" or req = "radio_language" or req = "radio_genre"
end function

sub startFetch(reqType as String, param as String)
    m.fetchToken = m.fetchToken + 1
    if cacheable(reqType)
        for each entry in m.directoryCache
            if entry.req = reqType and entry.param = param and entry.expires > nowEpoch()
                m.listToken = m.fetchToken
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
    if reqType = "tv_countries"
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
            if not m.radioMode and m.activeGroupType = "tv_country" then refreshBrowseLabels()
        end if
        return
    else if req = "radio_countries"
        if res.ok and res.items.Count() > 0
            m.radioCountries = res.items
            if m.radioMode and m.activeGroupType = "radio_country" then refreshBrowseLabels()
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
            ' Re-filter currently open TV country list if active
            if not m.radioMode and m.activeGroupType = "tv_country" and m.rawCountryItems.Count() > 0
                reapplyCurrentCountryFilter()
            end if
        else
            if m.activeGroupType = "tv_country" and m.rawCountryItems.Count() > 0 then reapplyCurrentCountryFilter()
            showToast(Loc(res.error))
        end if
        return
    end if

    if res.token <> m.listToken then return
    if res.ok and not cached and cacheable(req) and res.items.Count() > 0
        m.directoryCache.Unshift({ req: req, param: res.param, items: res.items, expires: nowEpoch() + 300 })
        ' Up to 3 lists and about 3,000 channels, to keep memory use low.
        total = 0
        for i = 0 to m.directoryCache.Count() - 1
            total = total + m.directoryCache[i].items.Count()
            if i > 0 and (i > 2 or total > 3000)
                while m.directoryCache.Count() > i
                    m.directoryCache.Pop()
                end while
                exit for
            end if
        end for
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

    items = sortChannels(filterChannels(res.items, req), true)
    if m.activeGroupType = "search"
        setListRows(m.searchCountriesMatched, items, false, Loc("No matching channels found"))
        if (m.searchCountriesMatched.Count() + items.Count()) > 0 and not m.fullscreen and not m.settingsOverlay.visible and not m.optionsOverlay.visible
            focusChannelList()
        end if
        return
    end if

end sub

sub focusLoadedItems(items as Object)
    if m.focusListWhenLoaded and items.Count() > 0 and not m.fullscreen and not m.settingsOverlay.visible and not m.optionsOverlay.visible
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

sub reapplyCurrentCountryFilter()
    byLanguage = (m.browseReq = "tv_language")
    if m.activeGroupType = "tv_country" and not byLanguage and m.tvLangCode <> "" and m.tvLangUrls = invalid
        m.countryAllChannels = []
        msg = Loc("Couldn't load channels for this language")
        if m.tvLangTask <> invalid then msg = Loc("Loading...")
        setListRows([], [], false, msg)
        return
    end if
    m.countryAllChannels = sortChannels(filterChannels(m.rawCountryItems, m.browseReq), true)
    cat = browseCategory()
    items = m.countryAllChannels
    if cat <> "any"
        items = []
        for each c in m.countryAllChannels
            if inCategory(c, cat) then items.Push(c)
        end for
    end if
    emptyMsg = Loc("No channels found.")
    if m.countryAllChannels.Count() > 0
        emptyMsg = Loc("No channels in this category.")
    else if LoadSetting("broadcastLang", "any") <> "any" and m.rawCountryItems.Count() > 0
        emptyMsg = Loc("No channels here in the chosen broadcast language.")
    end if
    setListRows([], items, false, emptyMsg)
    focusLoadedItems(items)
end sub

' The category (TV) or genre (radio) chosen in the filters, "any" without one.
function browseCategory() as String
    return LoadSetting(iifStr(m.radioMode, "radioGenre", "tvCategory"), "any")
end function

function inCategory(c as Object, id as String) as Boolean
    if c.isRadio = true
        if c.tags = invalid then return false
        return Instr(1, c.tags, id) > 0
    end if
    if c.group = invalid or c.group = "" then return false
    return Instr(1, ", " + LCase(c.group) + ",", ", " + id + ",") > 0
end function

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

' browse: in Search & browse "Most popular" comes as radio-browser.info ranks stations; TV has no ranking, so
' what you play most goes first. Other lists keep their own order then.
function sortChannels(items as Object, browse = false as Boolean) as Object
    mode = LoadSetting("sortOrder", "default")
    if items.Count() <= 1 then return items
    if mode = "default" and (m.radioMode or not browse) then return items
    if mode = "az"
        out = []
        out.Append(items)
        out.SortBy("name")
        return out
    end if

    playsMap = {}
    playsMap.SetModeCaseSensitive()
    for each t in m.stats.top
        playsMap[t.key] = t.plays
    end for
    if m.stats.more <> invalid
        for each t in m.stats.more
            playsMap[t.key] = t.plays
        end for
    end if
    if playsMap.Count() = 0 then return items
    played = []
    others = []
    for each c in items
        k = ChannelKey(c)
        if playsMap.DoesExist(k)
            played.Push({ p: playsMap[k], c: c })
        else
            others.Push(c)
        end if
    end for
    played.SortBy("p", "r")
    out = []
    for each w in played
        out.Push(w.c)
    end for
    out.Append(others)
    return out
end function

' ------------------------------------------------------------------ filters (Search & browse)

sub clearChips()
    m.chips = []
    m.chipNodes = []
    m.chipBarFocused = false
    while m.chipRow.getChildCount() > 0
        m.chipRow.removeChildIndex(0)
    end while
    m.chipRow.translation = [0, 0]
    m.chipBar.visible = false
    m.channelList.translation = [0, 102]
    m.channelList.numRows = 9
    m.channelList.clippingRect = [0, 0, 840, 890]
end sub

' Search, country, category, language, Random and Clear, each opening its own list to choose from.
sub buildFilters()
    focused = m.chipBarFocused
    focusIdx = m.chipFocusIdx
    clearChips()
    searching = (m.activeGroupType = "search")
    country = iifStr(m.radioMode, m.lastRadioCountry, m.lastTvCountry)
    cat = browseCategory()
    bLang = LoadSetting("broadcastLang", "any")
    catLabel = Loc(iifStr(m.radioMode, "All genres", "All categories"))
    if cat <> "any" then catLabel = Loc(categoryLabel(cat))
    langLabel = Loc("All languages")
    if bLang <> "any" then langLabel = BroadcastLangLabel(bLang)

    addChip("search", iifStr(searching, m.searchQuery, Loc("Search")), searching)
    addChip("country", countryName(country, m.radioMode), not searching and country <> "ALL")
    addChip("category", catLabel, not searching and cat <> "any")
    addChip("language", langLabel, not searching and bLang <> "any")
    addChip("random", Loc("Random"), false)
    if searching or cat <> "any" or bLang <> "any" then addChip("clear", Loc("Clear"), false)

    m.chipBar.visible = true
    m.channelList.translation = [0, 152]
    m.channelList.numRows = 8
    m.channelList.clippingRect = [0, 0, 840, 790]
    m.chipBarFocused = focused
    if focusIdx >= m.chips.Count() then focusIdx = 0
    m.chipFocusIdx = focusIdx
    updateChipStyles()
end sub

sub addChip(id as String, text as String, chosen as Boolean)
    x = 0
    n = m.chipNodes.Count()
    if n > 0 then x = m.chipNodes[n - 1].x + m.chipNodes[n - 1].w + 8
    grp = CreateObject("roSGNode", "Group")
    grp.translation = [x, 2]
    lbl = CreateObject("roSGNode", "Label")
    lbl.font = "font:SmallestBoldSystemFont"
    lbl.text = text
    w = Int(lbl.boundingRect().width) + 24
    if w < 60 then w = 60
    if w > 230 then w = 230
    lbl.translation = [10, 9]
    lbl.width = w - 20
    lbl.height = 30
    lbl.horizAlign = "center"
    bg = CreateObject("roSGNode", "Poster")
    bg.width = w
    bg.height = 46
    grp.appendChild(bg)
    grp.appendChild(lbl)
    m.chipRow.appendChild(grp)
    m.chips.Push({ id: id, chosen: chosen })
    m.chipNodes.Push({ bg: bg, lbl: lbl, x: x, w: w })
end sub

sub updateChipStyles()
    if m.chipNodes.Count() = 0 then return
    for i = 0 to m.chipNodes.Count() - 1
        cn = m.chipNodes[i]
        isFocused = (m.chipBarFocused and i = m.chipFocusIdx)
        cn.lbl.color = "0xFFFFFFFF"
        if m.chips[i].chosen
            cn.bg.uri = iifStr(isFocused, "pkg:/images/ui/pill_blue_focus.9.png", "pkg:/images/ui/pill_blue.9.png")
        else if isFocused
            cn.bg.uri = "pkg:/images/ui/pill_dark_focus.9.png"
        else
            cn.bg.uri = "pkg:/images/ui/card_idle.9.png"
            cn.lbl.color = "0xCBD5E1FF"
        end if
    end for

    curX = 0
    if m.chipBarFocused
        cn = m.chipNodes[m.chipFocusIdx]
        curX = m.chipRow.translation[0]
        if cn.x + curX < 0
            curX = -cn.x
        else if cn.x + cn.w + curX > 840
            curX = 840 - (cn.x + cn.w)
        end if
        if curX > 0 then curX = 0
    end if
    m.chipRow.translation = [curX, 0]
end sub

sub onChipSelected()
    if m.chipFocusIdx >= m.chips.Count() then return
    id = m.chips[m.chipFocusIdx].id
    if id = "search"
        openSearchDialog()
    else if id = "country"
        openCountryPicker("browse")
    else if id = "category"
        openCountryPicker("category")
    else if id = "language"
        openCountryPicker("broadcastLang")
    else if id = "random"
        triggerRandom()
    else if id = "clear"
        savedOk(SaveSetting(iifStr(m.radioMode, "radioGenre", "tvCategory"), "any"))
        savedOk(SaveSetting("broadcastLang", "any"))
        m.chipFocusIdx = 0
        m.focusListWhenLoaded = false
        openBrowse()
        focusChipBar()
    end if
end sub

function categoryLabel(id as String) as String
    list = m.tvCategories
    if m.radioMode then list = m.radioGenres
    for each c in list
        if c.id = id then return c.name
    end for
    return UCase(Left(id, 1)) + Mid(id, 2)
end function

' The title and filters again, when a country list has arrived or the menu language changed.
sub refreshBrowseLabels()
    m.listTitle.text = countryName(iifStr(m.radioMode, m.lastRadioCountry, m.lastTvCountry), m.radioMode)
    buildFilters()
end sub

' ------------------------------------------------------------------ TV / Radio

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
    else
        if m.tvCountries.Count() = 0 then startFetch("tv_countries", "")
    end if
    openBrowse()
end sub

function countryName(code as String, isRadio as Boolean) as String
    if code = "ALL" then return Loc("All countries")
    code = UCase(code)
    if code = "US" then return "United States"
    if code = "GB" or code = "UK" then return "United Kingdom"
    ' The TV names are the short ones ("Bolivia"); the radio directory has some formal ones.
    lists = [m.tvCountries]
    if isRadio then lists.Push(m.radioCountries)
    for each list in lists
        for each c in list
            if UCase(c.code) = code then return c.name
        end for
    end for
    return code
end function

sub buildMenu()
    ' The same order as the Android app. Countries (A-Z) takes the place of its globe.
    items = [
        { type: "browse", id: "browse", title: Loc("Search & browse"), icon: "ic_search" }
        { type: "countries_picker", id: "countries_az", title: Loc("Countries (A-Z)"), icon: "ic_globe" }
        { type: "recent", id: "recent", title: Loc("Recent"), icon: "ic_recent" }
        { type: "favorites", id: "fav", title: Loc("Favorites"), icon: "ic_star_gold" }
        { type: "customs", id: "customs", title: Loc(iifStr(m.radioMode, "My stations", "My channels")), icon: "ic_plus" }
        { type: "stats", id: "stats", title: Loc("Stats"), icon: "ic_stats" }
        { type: "settings", id: "settings", title: Loc("Settings"), icon: "ic_settings" }
        { type: "refresh", id: "refresh", title: Loc(iifStr(m.radioMode, "Refresh stations", "Refresh channel list")), icon: "ic_refresh" }
    ]

    m.menuItems = items
    rootNode = CreateObject("roSGNode", "ContentNode")
    for each it in items
        node = rootNode.CreateChild("ContentNode")
        node.title = it.title
        node.HDPosterUrl = "pkg:/images/ui/" + it.icon + ".png"
        node.description = it.type
    end for
    prevFocus = m.menuList.itemFocused
    m.menuList.content = rootNode
    if prevFocus >= 0 and prevFocus < items.Count()
        m.menuList.jumpToItem = prevFocus
    end if
    updateMenuActiveState()
end sub

sub updateMenuActiveState()
    root = m.menuList.content
    if root = invalid then return
    key = m.activeGroupKey
    if m.activeGroupType = "tv_country" or m.activeGroupType = "radio_country" or m.activeGroupType = "search" then key = "browse:browse"
    for i = 0 to root.getChildCount() - 1
        it = m.menuItems[i]
        root.getChild(i).shortDescriptionLine2 = iifStr(it.type + ":" + it.id = key, "active", "")
    end for
end sub

sub onMenuSelected()
    idx = m.menuList.itemSelected
    if idx < 0 or idx >= m.menuItems.Count() then return
    it = m.menuItems[idx]

    if it.type = "countries_picker"
        openCountryPicker("browse")
        return
    else if it.type = "stats"
        openStats()
        return
    else if it.type = "settings"
        openSettings()
        return
    else if it.type = "refresh"
        refreshLists()
        return
    end if

    m.focusListWhenLoaded = true
    if it.type = "browse"
        ' Already open: just go back to it, where it was.
        if m.activeGroupType <> "tv_country" and m.activeGroupType <> "radio_country" and m.activeGroupType <> "search" then openBrowse()
    else
        openGroup(it.type, it.id, it.title)
    end if
    if (m.shownCountries.Count() + m.shownChannels.Count()) > 0 or m.showAddRow
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

' Search & browse, with the country, category or genre and language last chosen.
sub openBrowse()
    if m.radioMode
        openGroup("radio_country", m.lastRadioCountry, countryName(m.lastRadioCountry, true))
    else
        openGroup("tv_country", m.lastTvCountry, countryName(m.lastTvCountry, false))
    end if
end sub

' What to download for the filters in use. "" when they would need the whole TV catalog.
function browseRequest() as Object
    cat = browseCategory()
    info = BroadcastLangInfo(LoadSetting("broadcastLang", "any"))
    if m.radioMode
        if m.lastRadioCountry <> "ALL" then return ["radio_country", m.lastRadioCountry]
        if info.radio <> "" then return ["radio_language", info.radio]
        if cat <> "any" then return ["radio_genre", cat]
        return ["radio_popular", ""]
    end if
    if m.lastTvCountry <> "ALL" then return ["tv_country", m.lastTvCountry]
    if cat <> "any" then return ["tv_category", cat]
    if info.iso3 <> "" then return ["tv_language", info.iso3]
    return ["", ""]
end function

sub refreshLists()
    m.directoryCache = []
    stopTask(m.tvLangTask)
    m.tvLangTask = invalid
    m.tvLangUrls = invalid
    m.tvLangCode = ""
    m.langToken = -1
    startFetch("tv_countries", "")
    startFetch("radio_countries", "")
    m.focusListWhenLoaded = false
    openBrowse()
    showToast(Loc("Refreshing channel lists..."))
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
        m.lastTvCountry = gId
        ' A list that is by language already needs no second download to filter it.
        if browseRequest()[0] <> "tv_language" then ensureTvLangIndex()
        savedOk(SaveSetting("lastTvCountry", gId))
        buildFilters()
    else if gType = "radio_country"
        m.lastRadioCountry = gId
        savedOk(SaveSetting("lastRadioCountry", gId))
        m.countryAllChannels = []
        buildFilters()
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

    want = browseRequest()
    m.browseReq = want[0]
    if want[0] = ""
        setListRows([], [], false, Loc("Choose a category or language to see channels from every country."))
        return
    end if
    startFetch(want[0], want[1])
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

    ' Every row exists from the start, so a held key can run through the whole list, but is filled in only
    ' just ahead of the highlight: quick to open and light on memory.
    if channels.Count() > 0 then rootNode.createChildren(channels.Count(), "ContentNode")
    m.rowsRoot = rootNode
    m.rowsBuilt = 0
    addListRows(80)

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
    joinList()
end sub

' What plays on its own, like the channel resumed at the start, joins the list that has it, so that
' UP / DOWN in full screen can go on from there.
sub joinList()
    if m.current = invalid or m.randomMode or m.playlist.Count() <> 1 or m.shownChannels.Count() < 2 then return
    for i = 0 to m.shownChannels.Count() - 1
        if m.shownChannels[i].url = m.current.url
            m.playlist = m.shownChannels
            m.playIndex = i
            return
        end if
    end for
end sub

' Long lists get their rows as the highlight comes near them, so opening one stays quick.
sub addListRows(howMany as Integer)
    last = m.rowsBuilt + howMany - 1
    if last > m.shownChannels.Count() - 1 then last = m.shownChannels.Count() - 1
    above = m.shownCountries.Count() + iifInt(m.showAddRow, 1, 0)
    for i = m.rowsBuilt to last
        c = m.shownChannels[i]
        node = m.rowsRoot.getChild(above + i)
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
    m.rowsBuilt = last + 1
end sub

sub onChannelFocused()
    if m.rowsBuilt >= m.shownChannels.Count() then return
    above = m.shownCountries.Count() + iifInt(m.showAddRow, 1, 0)
    row = Int(m.channelList.currFocusRow) - above
    if row > m.rowsBuilt - 40 then addListRows(row - m.rowsBuilt + 80)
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
    m.menuExpanded = false
    applyBrowseLayout()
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
    m.reloads = []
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
    m.videoPlayer.control = "stop"
    m.audioPlayer.control = "stop"
    startCurrentStream()

    refreshPlayingMarker()
    if goFullscreen and not m.fullscreen
        enterFullscreen()
    else if m.fullscreen
        showInfoBar()
    end if
    updateHints(iifStr(m.channelList.hasFocus(), "list", "menu"))
end sub

' Loads m.current in the player, the first time and after a stall.
sub startCurrentStream()
    nextCh = m.current
    m.playerStatus.text = Loc("Loading...")
    m.playerStatus.visible = true
    waitForStream(true)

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
        ' Before the content: after it, the player fails without trying.
        m.videoPlayer.setHttpAgent(streamAgent(nextCh))
        m.videoPlayer.content = content
        applyPreviewAudioState()
        m.videoPlayer.control = "play"
    end if
end sub

' A fresh agent for each stream: headers set any other way are also sent with the next one's requests.
function streamAgent(c as Object) as Object
    agent = CreateObject("roHttpAgent")
    headers = streamHeaders(c)
    for each name in headers
        agent.AddHeader(name, headers[name])
    end for
    return agent
end function

function streamHeaders(c as Object) as Object
    out = {}
    if c.userAgent <> invalid and c.userAgent <> "" then out["User-Agent"] = c.userAgent
    if c.referrer <> invalid and c.referrer <> "" then out["Referer"] = c.referrer
    return out
end function

' Starts or stops the time a stream gets to load or to come back after buffering.
sub waitForStream(on as Boolean)
    m.waiting = on
    m.loadTimer.control = "stop"
    if on then m.loadTimer.control = "start"
end sub

sub onLoadTimeout()
    if not m.waiting or m.current = invalid or m.sleepEnded then return
    m.waiting = false
    m.videoPlayer.control = "stop"
    m.audioPlayer.control = "stop"
    if m.playRecorded and takeReload(nowEpoch())
        startCurrentStream()
    else
        handlePlayerState("error")
    end if
end sub

' A stream that has played often only stalls for a moment: up to 3 reloads within 3 minutes.
function takeReload(now as Integer) as Boolean
    while m.reloads.Count() > 0 and now - m.reloads[0] >= 180
        m.reloads.Shift()
    end while
    if m.reloads.Count() >= 3 then return false
    m.reloads.Push(now)
    return true
end function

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
        if not m.waiting then waitForStream(true)
    else if st = "playing"
        m.streamFailed = false
        waitForStream(false)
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
        waitForStream(false)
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
    savedOk(SaveSetting("lastFull", "on"))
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

sub exitFullscreen()
    if not m.fullscreen then return
    m.holdOkTimer.control = "stop"
    m.okDownInFs = false
    m.okHoldFired = false
    closeOptions()
    m.fullscreen = false
    savedOk(SaveSetting("lastFull", "off"))
    applyPreviewAudioState()
    m.zapDir = 0
    m.zapSkips = 0
    m.infoTimer.control = "stop"
    m.infoBar.visible = false
    m.browseGroup.visible = true
    if (m.shownCountries.Count() = 0 and m.shownChannels.Count() = 0 and not m.showAddRow)
        focusMenuList()
    else
        showPlayingRow()
        focusChannelList()
    end if
    showUpdateNotice()
end sub

' Back in the list, the highlight goes to what is playing when that came from this list.
sub showPlayingRow()
    i = m.playIndex
    if i < 0 or i >= m.shownChannels.Count() or m.current = invalid then return
    if ChannelKey(m.shownChannels[i]) <> ChannelKey(m.current) then return
    if i >= m.rowsBuilt then addListRows(i - m.rowsBuilt + 80)
    m.channelList.jumpToItem = i + m.shownCountries.Count() + iifInt(m.showAddRow, 1, 0)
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

sub applyStallSecs()
    secs = Val(LoadSetting("stallSecs", "15"))
    if secs < 10 then secs = 15
    m.loadTimer.duration = secs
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
    m.infoHint.text = upDown + "      " + Loc("Hold OK  options") + prevHint + "      " + Loc("OK or BACK  close") + "      " + Loc("LEFT  list")
    m.infoBar.visible = true
    m.infoTimer.control = "stop"
    m.infoTimer.control = "start"
end sub

sub onInfoTimer()
    m.infoBar.visible = false
end sub

' ------------------------------------------------------------------ random

' Picks from the list on screen, so the search and filters in use count.
sub triggerRandom()
    if m.shownChannels.Count() = 0
        showToast(Loc("No channels found."))
        return
    end if
    cancelRandom()
    m.randomAttempts = 0
    for i = 0 to m.shownChannels.Count() - 1
        if not m.failedUrls.DoesExist(m.shownChannels[i].url) then m.randomCandidates.Push(i)
    end for
    m.zapDir = 0
    m.randomMode = true
    playRandomFromList(m.shownChannels)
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
        if not m.channelList.hasFocus() then focusBrowse()
    end if
end sub

' Back from a search or filter list: to the filters when they are on screen, else to the left menu.
sub focusBrowse()
    if m.chipBar.visible and not m.menuExpanded
        m.pickSpan.Mark()
        focusChipBar()
    else
        focusMenuList()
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
        focusBrowse()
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
    buildFilters()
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
        focusBrowse()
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

' The list to choose from for a country ("browse"), category, language or a setting with more than two values.
sub openCountryPicker(mode as String)
    m.countryPickerMode = mode
    m.countryPickerItems = []
    m.countryPickerMinIdx = 0
    current = ""
    if mode = "browse"
        m.countryOverlayTitle.text = Loc(iifStr(m.radioMode, "Radio Countries (A-Z)", "TV Countries (A-Z)"))
        current = iifStr(m.radioMode, m.lastRadioCountry, m.lastTvCountry)
        addPickerItem("ALL", "ALL", Loc("All countries"), Loc("Worldwide"))
        m.countryPickerMinIdx = 1
        pool = m.tvCountries
        if m.radioMode then pool = m.radioCountries
        for each c in pool
            meta = ""
            if c.count <> invalid and c.count > 0 then meta = LocF("{0} stations", [c.count])
            addPickerItem(c.code, c.code, c.name, meta)
        end for
    else if mode = "category"
        m.countryOverlayTitle.text = Loc(iifStr(m.radioMode, "Genre", "Category"))
        current = browseCategory()
        addCategoryItems(current)
    else if mode = "broadcastLang"
        m.countryOverlayTitle.text = Loc("Broadcast language")
        current = LoadSetting("broadcastLang", "any")
        for each l in BroadcastLanguages()
            addPickerItem(l.code, iifStr(l.code = "any", "ALL", UCase(l.code)), iifStr(l.code = "any", Loc("All languages"), l.label), "")
        end for
    else
        m.countryOverlayTitle.text = settingTitle(mode)
        current = settingValue(mode)
        for each v in settingChoices(mode)
            addPickerItem(v[0], "", v[1], "")
        end for
    end if

    icon = "ic_settings"
    if mode = "browse" or mode = "broadcastLang" or mode = "lang" then icon = "ic_globe"
    if mode = "category" then icon = "ic_search"
    m.top.findNode("countryOverlayIcon").uri = "pkg:/images/ui/" + icon + ".png"

    ' The A-Z letter jump only applies to the country list.
    m.countryLetterBadge.visible = (mode = "browse")
    hint = m.top.findNode("countryOverlaySub")
    hint.text = Loc(iifStr(mode = "browse", "LEFT / RIGHT  jump by letter   ·   OK  select   ·   BACK  close", "OK  select   ·   BACK  close"))

    rootNode = CreateObject("roSGNode", "ContentNode")
    focusIdx = 0
    for i = 0 to m.countryPickerItems.Count() - 1
        it = m.countryPickerItems[i]
        node = rootNode.CreateChild("ContentNode")
        node.title = it.title
        node.shortDescriptionLine1 = it.code
        node.description = it.meta
        if UCase(it.id) = UCase(current)
            node.shortDescriptionLine2 = "selected"
            focusIdx = i
        end if
    end for
    m.countryPickerList.content = rootNode
    m.countryOverlay.visible = true
    m.countryPickerList.setFocus(true)
    m.countryPickerList.jumpToItem = focusIdx
    updateCountryLetterBadge(focusIdx)
end sub

sub addPickerItem(id as String, code as String, title as String, meta as String)
    m.countryPickerItems.Push({ id: id, code: code, title: title, meta: meta })
end sub

' Categories or genres with how many channels each would list. Worldwide the counts aren't known beforehand.
sub addCategoryItems(current as String)
    all = m.countryAllChannels
    country = iifStr(m.radioMode, m.lastRadioCountry, m.lastTvCountry)
    counted = (country <> "ALL" and all.Count() > 0)
    meta = ""
    if counted then meta = all.Count().ToStr()
    addPickerItem("any", "", Loc(iifStr(m.radioMode, "All genres", "All categories")), meta)

    counts = {}
    if counted
        list = m.radioGenres
        if not m.radioMode then list = []
        for each c in all
            if m.radioMode
                for each g in list
                    if inCategory(c, g.id) then bump(counts, g.id)
                end for
            else if c.group <> ""
                for each part in LCase(c.group).Split(", ")
                    bump(counts, part)
                end for
            end if
        end for
    end if

    list = m.tvCategories
    if m.radioMode then list = m.radioGenres
    for each c in list
        n = counts[c.id]
        if not counted
            addPickerItem(c.id, "", Loc(c.name), "")
        else if n <> invalid or c.id = current
            if n = invalid then n = 0
            addPickerItem(c.id, "", Loc(c.name), n.ToStr())
        end if
    end for
end sub

sub bump(counts as Object, key as String)
    if counts.DoesExist(key)
        counts[key] = counts[key] + 1
    else
        counts[key] = 1
    end if
end sub

sub updateCountryLetterBadge(idx as Integer)
    if m.countryPickerMode <> "browse" or idx < 0 or idx >= m.countryPickerItems.Count() then return
    ltr = "*"
    if idx >= m.countryPickerMinIdx then ltr = UCase(Left(FoldSearchText(m.countryPickerItems[idx].title), 1))
    if ltr = "" then ltr = "#"
    m.countryLetterLabel.text = ltr
end sub

sub onCountryPickerFocused()
    updateCountryLetterBadge(m.countryPickerList.itemFocused)
end sub

sub onCountryPickerSelected()
    idx = m.countryPickerList.itemSelected
    if idx < 0 or idx >= m.countryPickerItems.Count() then return
    id = m.countryPickerItems[idx].id
    mode = m.countryPickerMode
    m.countryOverlay.visible = false
    if mode = "browse" or mode = "category" or mode = "broadcastLang"
        if mode = "category"
            savedOk(SaveSetting(iifStr(m.radioMode, "radioGenre", "tvCategory"), id))
        else if mode = "broadcastLang"
            savedOk(SaveSetting("broadcastLang", id))
        else if m.radioMode
            m.lastRadioCountry = id
        else
            m.lastTvCountry = id
        end if
        m.focusListWhenLoaded = true
        openBrowse()
        ' The list takes the highlight once it has something to show.
        if m.focusListWhenLoaded
            m.pickSpan.Mark()
            focusChipBar()
        end if
    else
        if id <> settingValue(mode) then applySetting(mode, id)
        openSettings()
    end if
end sub

sub closeCountryPicker()
    if not m.countryOverlay.visible then return
    m.countryOverlay.visible = false
    if m.countryPickerMode = "browse" or m.countryPickerMode = "category" or m.countryPickerMode = "broadcastLang"
        focusBrowse()
    else
        openSettings()
    end if
end sub

' ------------------------------------------------------------------ Stats overlay

' 45m, 26h
function shortTime(minutes as Integer) as String
    if minutes < 60 then return minutes.ToStr() + "m"
    return Int(minutes / 60).ToStr() + "h"
end function

sub openStats()
    totalMins = m.stats.tvMins + m.stats.radioMins
    if totalMins >= 60
        hrs = Int(totalMins / 60)
        mins = totalMins mod 60
        m.statTimeVal.text = hrs.ToStr() + "h " + mins.ToStr() + "m"
    else
        m.statTimeVal.text = totalMins.ToStr() + " min"
    end if
    m.statSplitVal.text = Loc("TV") + " " + shortTime(m.stats.tvMins) + " · " + Loc("Radio") + " " + shortTime(m.stats.radioMins)

    cCount = m.stats.countries.Count()
    m.statCountriesVal.text = cCount.ToStr()
    m.statCountriesSub.text = Loc("Countries explored")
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
    m.optionsSub = ""
    m.optionsTitle.text = m.current.name
    rootNode = CreateObject("roSGNode", "ContentNode")

    ' The same order as the Android app.
    isRadio = (m.current.isRadio = true)
    addOptionRow(rootNode, "change", Loc(iifStr(isRadio, "Change station", "Change channel")), Loc("Search, favorites, recent, or by country"), "", iifStr(isRadio, "pkg:/images/ui/ic_radio.png", "pkg:/images/ui/ic_tv.png"))
    if not isRadio
        ccVal = Loc(iifStr(LoadSetting("captions", "off") = "on", "On", "Off"))
        addOptionRow(rootNode, "captions", Loc("Closed captions"), "", ccVal, "pkg:/images/ui/ic_captions.png")
    end if
    isFav = m.favoriteKeys.DoesExist(ChannelKey(m.current))
    favLabel = Loc(iifStr(isFav, "Remove from favorites", "Add to favorites"))
    favIcon = iifStr(isFav, "pkg:/images/ui/ic_star_gold.png", "pkg:/images/ui/ic_star_outline.png")
    addOptionRow(rootNode, "fav", favLabel, "", "", favIcon)
    if m.prevChannel <> invalid
        addOptionRow(rootNode, "prev", Loc("Previous channel"), m.prevChannel.name, "", "pkg:/images/ui/ic_prev.png")
    end if
    addOptionRow(rootNode, "sleep", Loc("Sleep timer"), "", sleepLabel(), "pkg:/images/ui/ic_sleep.png")

    m.optionsList.content = rootNode
    m.optionsOverlay.visible = true
    m.optionsList.setFocus(true)
end sub

' The sleep timer's own page in the drawer; BACK returns to the options.
sub openSleepOptions()
    m.optionsSub = "sleep"
    m.optionActions = []
    m.optionsTitle.text = Loc("Sleep timer")
    rootNode = CreateObject("roSGNode", "ContentNode")
    for each v in settingChoices("sleep")
        addOptionRow(rootNode, v[0], v[1], "", "", "")
    end for
    m.optionsList.content = rootNode
    m.optionsList.jumpToItem = 0
end sub

sub backInOptions()
    if m.optionsSub = ""
        closeOptions()
        return
    end if
    openOptions()
    m.optionsList.jumpToItem = m.optionActions.Count() - 1 ' Sleep timer is the last one
end sub

function sleepLabel() as String
    leftMin = sleepMinutesLeft()
    if leftMin > 0 then return LocF("{0} min left", [leftMin])
    return Loc("Off")
end function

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
    if m.optionsSub = "sleep"
        setSleepTimer(Val(act))
        backInOptions()
    else if act = "change"
        exitFullscreen()
        if m.activeGroupType <> "tv_country" and m.activeGroupType <> "radio_country" and m.activeGroupType <> "search"
            m.focusListWhenLoaded = true
            openBrowse()
        end if
    else if act = "prev"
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
        openSleepOptions()
    end if
end sub

' ------------------------------------------------------------------ Settings overlay

' The same sections, rows and order as the Android app, for what this app has.
function settingsSections() as Object
    return [
        { title: "Language", icon: "ic_globe", rows: ["lang"] }
        { title: "Start-up", icon: "ic_tv", rows: ["startMode"] }
        { title: "Browsing", icon: "ic_search", rows: ["sortOrder", "hideGeo", "hideFailed", "clearFailed"] }
        { title: "Playback", icon: "ic_play", rows: ["previewSound", "sleep", "infoSecs", "skipBrokenZap", "stallSecs", "captions"] }
        { title: "Data", icon: "ic_refresh", rows: ["refreshNow", "clearFavs", "clearStats", "clearRecents"] }
        { title: "About & updates", icon: "ic_info", rows: ["update", "autoUpdate"] }
    ]
end function

function settingTitle(key as String) as String
    titles = {
        lang: "Menu language"
        startMode: "Start in"
        sortOrder: "Sort lists"
        hideGeo: "Hide region-locked TV channels"
        hideFailed: "Hide streams that failed"
        clearFailed: "Clear failed streams"
        previewSound: "Sound in the preview"
        sleep: "Sleep timer"
        infoSecs: "Channel info in full screen"
        skipBrokenZap: "Skip broken channels while surfing"
        stallSecs: "Give up on a stream after"
        captions: "Closed captions"
        refreshNow: "Refresh lists now"
        clearFavs: "Clear favorites"
        clearStats: "Clear stats"
        clearRecents: "Clear recently played"
        update: "Check for updates"
        autoUpdate: "Check automatically"
    }
    return Loc(titles[key])
end function

function settingAbout(key as String) as String
    if key = "update"
        about = LocF("Installed version: {0}", [appVersion()])
        if updateAvailable() then about = about + "  ·  " + LocF("Version {0} is available", [LoadSetting("updateVersion", "")])
        return about
    end if
    about = {
        lang: "Language for menus and messages"
        startMode: "Which mode WorldTV opens in"
        sortOrder: "Popularity is for radio; TV starts with what you play most"
        hideGeo: "Channels marked as working only in some countries"
        hideFailed: "Skip channels and stations that failed to play"
        clearFailed: "Retry previously failed streams"
        previewSound: "Turn off to hear sound only in full screen"
        sleep: "Automatically stop playback"
        infoSecs: "How long the name stays up after changing channel"
        skipBrokenZap: "Automatically try next channel on UP / DOWN"
        stallSecs: "How long to wait for a stream that doesn't load"
        captions: "Shown when a stream includes captions"
        refreshNow: "Reload country and channel lists"
        clearFavs: "Remove all saved favorites"
        clearStats: "Reset watching and listening stats"
        clearRecents: "Remove recently played history"
        autoUpdate: "Once a day, when WorldTV opens"
    }
    if key = "startMode" and settingValue(key) = "last" then return Loc("The same list, channel and full screen as when you left")
    return Loc(about[key])
end function

' What a setting is when it was never changed. Settings not listed here aren't kept as a value.
function settingValue(key as String) as String
    defaults = {
        lang: "auto", startMode: "last", sortOrder: "default", hideGeo: "off", hideFailed: "off"
        previewSound: "on", infoSecs: "5", skipBrokenZap: "on", stallSecs: "15", captions: "off", autoUpdate: "on"
    }
    if key = "sleep" then return iifStr(sleepMinutesLeft() > 0, "", "0")
    if not defaults.DoesExist(key) then return ""
    return LoadSetting(key, defaults[key])
end function

' Every value of a setting with its name. Two values: OK switches between them. More: OK opens a list.
function settingChoices(key as String) as Object
    if key = "lang"
        out = []
        for each code in MenuLangCodes()
            out.Push([code, MenuLangLabel(code)])
        end for
        return out
    else if key = "startMode"
        return [["last", Loc("Where you left off")], ["tv", Loc("TV")], ["radio", Loc("Radio")]]
    else if key = "sortOrder"
        return [["default", Loc("Most popular")], ["played", Loc("Most played by you")], ["az", "A-Z"]]
    else if key = "sleep"
        return [["0", Loc("Off")], ["15", "15 min"], ["30", "30 min"], ["45", "45 min"], ["60", "60 min"], ["90", "90 min"]]
    else if key = "infoSecs"
        return [["3", "3 s"], ["5", "5 s"], ["10", "10 s"]]
    else if key = "stallSecs"
        return [["10", "10 s"], ["15", "15 s"], ["25", "25 s"], ["40", "40 s"]]
    else if settingValue(key) <> ""
        return [["on", Loc("On")], ["off", Loc("Off")]]
    end if
    return []
end function

function settingLabel(key as String) as String
    if key = "sleep" then return sleepLabel() + "  >"
    choices = settingChoices(key)
    if choices.Count() = 0
        if key = "update" then return updateLabel()
        if m.confirmKey = key then return Loc("Press OK again")
        if key = "refreshNow" then return Loc("Refresh")
        if clearCount(key) = 0 then return ""
        return Loc("Clear")
    end if
    cur = settingValue(key)
    label = cur
    for each v in choices
        if v[0] = cur then label = v[1]
    end for
    ' A value an older version offered.
    if label = cur and (key = "infoSecs" or key = "stallSecs") then label = cur + " s"
    return label + iifStr(choices.Count() > 2, "  >", "")
end function

function clearCount(key as String) as Integer
    if key = "clearFavs" then return m.favorites.Count()
    if key = "clearRecents" then return m.recents.Count()
    if key = "clearFailed" then return m.failedUrls.Count()
    return m.stats.top.Count() + m.stats.tvMins + m.stats.radioMins
end function

sub openSettings()
    if m.settingsNav.content = invalid or not m.settingsOverlay.visible
        rootNode = CreateObject("roSGNode", "ContentNode")
        for each sec in settingsSections()
            node = rootNode.CreateChild("ContentNode")
            node.title = Loc(sec.title)
            node.HDPosterUrl = "pkg:/images/ui/" + sec.icon + ".png"
        end for
        m.settingsNav.content = rootNode
        m.settingsNav.jumpToItem = m.settingsSectionIdx
    end if
    m.settingsOverlay.visible = true
    showSettingsSection(m.settingsSectionIdx)
    if m.settingsInRows
        m.settingsList.setFocus(true)
    else
        m.settingsNav.setFocus(true)
    end if
end sub

sub showSettingsSection(idx as Integer)
    sec = settingsSections()[idx]
    changed = (idx <> m.settingsSectionIdx or m.settingKeys.Count() <> sec.rows.Count())
    m.settingsSectionIdx = idx
    m.settingKeys = sec.rows
    m.settingsSection.text = Loc(sec.title)
    nav = m.settingsNav.content
    for i = 0 to nav.getChildCount() - 1
        nav.getChild(i).shortDescriptionLine2 = iifStr(i = idx, "active", "")
    end for

    rootNode = CreateObject("roSGNode", "ContentNode")
    for each key in sec.rows
        node = rootNode.CreateChild("ContentNode")
        node.title = settingTitle(key)
        node.description = settingAbout(key)
        node.shortDescriptionLine1 = settingLabel(key)
    end for
    ' The same rows with new values: keep the highlight where it is.
    if changed or not copySettingsContent(rootNode, m.settingsList.content)
        m.settingsList.content = rootNode
        m.settingsList.jumpToItem = 0
    end if

    m.settingsNote.visible = (sec.title = "About & updates")
    if m.settingsNote.visible
        nl = Chr(10)
        m.settingsNote.text = Loc("New versions: github.com/hcallen/WorldTV-Roku. A Roku app can't install its own updates.") + nl + nl + Loc("TV channels: iptv-org  ·  Radio: radio-browser.info") + nl + Loc("WorldTV hosts no video or audio; it only plays publicly listed streams.") + nl + nl + Loc("No accounts, ads or tracking") + nl + Loc("Your settings, favorites, own channels, Recent and stats stay on this Roku.") + nl + Loc("Channel lists come from iptv-org and radio-browser.info, which also receives your radio searches. Streams and logos come from their own servers, and the update check asks GitHub. Like any website, they can see your internet address.")
    end if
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
    return true
end function

sub onSettingsNavFocused()
    idx = m.settingsNav.itemFocused
    if not m.settingsOverlay.visible or idx < 0 or idx = m.settingsSectionIdx then return
    showSettingsSection(idx)
end sub

sub focusSettingsRows()
    m.settingsInRows = true
    m.settingsList.setFocus(true)
end sub

' Moving off a Clear row takes back the first press.
sub onSettingsFocused()
    if m.confirmKey = "" then return
    idx = m.settingsList.itemFocused
    if idx >= 0 and idx < m.settingKeys.Count() and m.settingKeys[idx] = m.confirmKey then return
    m.confirmKey = ""
    showSettingsSection(m.settingsSectionIdx)
end sub

sub backInSettings()
    m.confirmKey = ""
    if m.settingsInRows
        m.settingsInRows = false
        showSettingsSection(m.settingsSectionIdx)
        m.settingsNav.setFocus(true)
    else
        m.settingsOverlay.visible = false
        focusMenuList()
    end if
end sub

sub onSettingSelected()
    idx = m.settingsList.itemFocused
    if idx < 0 or idx >= m.settingKeys.Count() then return
    key = m.settingKeys[idx]
    choices = settingChoices(key)
    if choices.Count() > 2
        m.settingsOverlay.visible = false
        openCountryPicker(key)
        return
    else if choices.Count() = 2
        applySetting(key, iifStr(settingValue(key) = "on", "off", "on"))
    else if key = "refreshNow"
        m.settingsOverlay.visible = false
        m.settingsInRows = false
        refreshLists()
        focusMenuList()
        return
    else if key = "update"
        checkForUpdate(true)
    else if clearCount(key) > 0
        ' Clearing asks for a second press.
        if m.confirmKey = key
            m.confirmKey = ""
            clearData(key)
        else
            m.confirmKey = key
        end if
    end if
    showSettingsSection(m.settingsSectionIdx)
end sub

sub applySetting(key as String, val as String)
    if key = "sleep"
        setSleepTimer(Val(val))
        return
    end if
    if not savedOk(SaveSetting(key, val)) then return
    if key = "lang"
        ApplyMenuLanguage(val)
        refreshLocalizedUi()
        m.settingsNav.content = invalid ' its names change too
    else if key = "hideGeo" or key = "hideFailed" or key = "sortOrder"
        reapplyCurrentListSettings()
    else if key = "previewSound"
        applyPreviewAudioState()
    else if key = "captions"
        applyCaptionsSetting()
    else if key = "infoSecs"
        applyInfoDuration()
    else if key = "stallSecs"
        applyStallSecs()
    end if
end sub

sub clearData(key as String)
    if key = "clearFavs"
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
        if not savedOk(SaveChannelList("recents", [])) then return
        m.recents = []
        if m.activeGroupType = "recent" then setListRows([], [], false, Loc("Nothing played yet."))
        showToast(Loc("Recent cleared"))
    else if key = "clearStats"
        cs = {}
        cs.SetModeCaseSensitive()
        freshStats = { tvMins: 0, radioMins: 0, countries: cs, top: [], more: [] }
        if not savedOk(SaveStats(freshStats)) then return
        m.stats = freshStats
        m.watchDirtyMins = 0
        showToast(Loc("Stats cleared"))
    else if key = "clearFailed"
        if not savedOk(SaveFailedUrls({})) then return
        m.failedUrls = {}
        m.failedUrls.SetModeCaseSensitive()
        reapplyCurrentListSettings()
        showToast(Loc("Failed streams list cleared"))
    end if
end sub

' ------------------------------------------------------------------ updates

function appVersion() as String
    return CreateObject("roAppInfo").GetVersion()
end function

' 1.1.10 is newer than 1.1.9.
function isNewerVersion(a as String, b as String) as Boolean
    x = a.Split(".")
    y = b.Split(".")
    for i = 0 to 3
        p = 0
        q = 0
        if i < x.Count() then p = Val(x[i])
        if i < y.Count() then q = Val(y[i])
        if p <> q then return p > q
    end for
    return false
end function

function updateAvailable() as Boolean
    return isNewerVersion(LoadSetting("updateVersion", ""), appVersion())
end function

function updateLabel() as String
    if m.updateState = "checking" then return Loc("Checking...")
    if m.updateState = "failed" then return Loc("Couldn't check")
    if updateAvailable() then return Loc("Update available")
    if m.updateState = "done" then return Loc("Up to date")
    return Loc("Check")
end function

' At the start at most once a day, and only when the setting allows it.
sub checkForUpdate(asked as Boolean)
    if m.updateState = "checking" then return
    if not asked
        if LoadSetting("autoUpdate", "on") <> "on" then return
        age = nowEpoch() - Val(LoadSetting("updateChecked", "0"))
        if age >= 0 and age < 86400 then return
    end if
    m.updateState = "checking"
    m.updateTask = CreateObject("roSGNode", "FetchTask")
    m.updateTask.requestType = "latest_release"
    m.updateTask.observeField("result", "onUpdateResult")
    m.updateTask.control = "RUN"
end sub

sub onUpdateResult(event as Object)
    res = event.getData()
    stopTask(m.updateTask)
    m.updateTask = invalid
    m.updateState = iifStr(res.ok, "done", "failed")
    if res.ok
        SaveSetting("updateChecked", nowEpoch().ToStr())
        SaveSetting("updateVersion", res.items[0])
    end if
    if m.settingsOverlay.visible
        showSettingsSection(m.settingsSectionIdx)
    else
        m.updateNotice = updateAvailable()
        showUpdateNotice()
    end if
end sub

' Never over full screen: it waits until that closes.
sub showUpdateNotice()
    if not m.updateNotice or m.fullscreen then return
    m.updateNotice = false
    showToast(LocF("Version {0} is available", [LoadSetting("updateVersion", "")]))
end sub

sub refreshLocalizedUi()
    applyStaticTranslations()
    buildMenu()
    if m.activeGroupType = "tv_country" or m.activeGroupType = "radio_country"
        refreshBrowseLabels()
    else if m.activeGroupType = "search"
        buildFilters()
    else if m.activeGroupType = "favorites"
        m.listTitle.text = Loc("Favorites")
    else if m.activeGroupType = "recent"
        m.listTitle.text = Loc("Recent")
    else if m.activeGroupType = "customs"
        m.listTitle.text = Loc(iifStr(m.radioMode, "My stations", "My channels"))
    end if
    if m.shownCountries.Count() > 0 or m.shownChannels.Count() > 0 or m.showAddRow
        idx = m.channelList.itemFocused
        setListRows(m.shownCountries, m.shownChannels, m.showAddRow, "")
        total = m.shownCountries.Count() + m.shownChannels.Count() + iifInt(m.showAddRow, 1, 0)
        if idx >= 0 and idx < total
            if idx >= m.rowsBuilt then addListRows(idx - m.rowsBuilt + 80)
            m.channelList.jumpToItem = idx
        end if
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

sub setSleepTimer(minutes as Integer)
    m.sleepWarned = false
    m.sleepEnded = false
    if minutes <= 0
        m.sleepEndEpoch = 0
        m.sleepTimer.control = "stop"
        showToast(Loc("Sleep timer off"))
    else
        m.sleepEndEpoch = nowEpoch() + minutes * 60
        m.sleepTimer.control = "start"
        showToast(LocF("Sleep timer: {0} min", [minutes]))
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
        if m.chipBar.visible then txt = txt + Loc("UP at top   ·   filters") + Chr(10)
        txt = txt + Loc("LEFT   ·   show menu")
    else if where = "chips"
        txt = Loc("LEFT / RIGHT   ·   pick a filter") + Chr(10)
        txt = txt + Loc("OK   ·   open") + Chr(10)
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
        else if m.countryPickerMode = "browse"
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
        else if key = "left"
            closeCountryPicker()
            return true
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
        if key = "options"
            closeOptions()
            return true
        else if key = "back" or key = "left"
            backInOptions()
            return true
        end if
        return false
    end if

    ' Settings: sections on the left, their rows on the right
    if m.settingsOverlay.visible
        if key = "back" or key = "left"
            backInSettings()
            return true
        else if key = "right"
            if not m.settingsInRows then focusSettingsRows()
            return true
        end if
        return false
    end if

    ' Full-screen controls
    if m.fullscreen
        if key = "back" and m.infoBar.visible
            m.infoBar.visible = false
            m.infoTimer.control = "stop"
            return true
        else if key = "back" or key = "left"
            exitFullscreen()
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
            end if
            return true
        else if key = "OK"
            ' The press that chose in a list arrives here too when the filters take over the highlight.
            if m.pickSpan.TotalMilliseconds() > 350 then onChipSelected()
            return true
        else if key = "down" or key = "back"
            if (m.shownCountries.Count() + m.shownChannels.Count()) > 0
                focusChannelList()
            else if key = "back"
                focusMenuList()
            end if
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
            else if m.chipBar.visible
                focusChipBar()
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
