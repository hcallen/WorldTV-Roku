sub init()
    ' UI nodes
    m.rootBg = m.top.findNode("rootBg")
    m.browseGroup = m.top.findNode("browseGroup")
    m.menuColumn = m.top.findNode("menuColumn")
    m.listColumn = m.top.findNode("listColumn")
    m.previewFrame = m.top.findNode("previewFrame")
    m.nowPanel = m.top.findNode("nowPanel")
    m.nowName = m.top.findNode("nowName")
    m.nowMeta = m.top.findNode("nowMeta")
    m.nowDivider = m.top.findNode("nowDivider")
    m.nowSong = m.top.findNode("nowSong")
    m.nowWatchedRow = m.top.findNode("nowWatchedRow")
    m.nowWatched = m.top.findNode("nowWatched")
    m.radioStageSong = m.top.findNode("radioStageSong")
    m.listKeys = m.top.findNode("listKeys")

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
    m.radioArt = m.top.findNode("radioArt")
    m.radioStageName = m.top.findNode("radioStageName")
    m.radioStageMeta = m.top.findNode("radioStageMeta")
    m.radioStageMetaRow = m.top.findNode("radioStageMetaRow")
    m.radioStageClock = m.top.findNode("radioStageClock")

    m.infoBar = m.top.findNode("infoBar")
    m.infoName = m.top.findNode("infoName")
    m.infoMeta = m.top.findNode("infoMeta")
    stageFlag = m.top.findNode("radioStageFlag")
    ' Where the details lines start and how wide they are without a flag before them (showMetaLine).
    m.metaLines = {
        nowMeta: { flag: m.top.findNode("nowMetaFlag"), x: m.nowMeta.translation[0], w: m.nowMeta.width }
        infoMeta: { flag: m.top.findNode("infoMetaFlag"), x: m.infoMeta.translation[0], w: m.infoMeta.width }
        radioStageMeta: { flag: stageFlag, w: 1400, centered: true, flagWidth: stageFlag.width, row: m.radioStageMetaRow }
    }
    m.infoKeys = m.top.findNode("infoKeys")

    m.optionsOverlay = m.top.findNode("optionsOverlay")
    m.optionsTitle = m.top.findNode("optionsTitle")
    m.optionsList = m.top.findNode("optionsList")
    m.optionsHint = m.top.findNode("optionsHint")
    m.optionsKeys = m.top.findNode("optionsKeys")

    m.countryOverlay = m.top.findNode("countryOverlay")
    m.countryOverlayTitle = m.top.findNode("countryOverlayTitle")
    m.countryLetterBadge = m.top.findNode("countryLetterBadge")
    m.listLetterBadge = m.top.findNode("listLetterBadge")
    m.letterTimer = m.top.findNode("letterTimer")
    m.letterTimer.observeField("fire", "onLetterTimer")
    m.holdKeys = m.top.findNode("holdKeys")
    m.global.addField("heldRow", "node", false)
    m.holdTimer = m.top.findNode("holdTimer")
    m.holdTimer.observeField("fire", "onHoldTick")
    m.holdClock = CreateObject("roTimespan")
    m.listHold = newHold()
    m.pickerHold = newHold()
    m.countryPickerList = m.top.findNode("countryPickerList")

    m.statsOverlay = m.top.findNode("statsOverlay")
    m.statsTitle = m.top.findNode("statsTitle")
    m.statTime = m.top.findNode("statTime")
    m.statCountries = m.top.findNode("statCountries")
    m.statSaved = m.top.findNode("statSaved")
    m.statDaysHdr = m.top.findNode("statDaysHdr")
    m.statTvKey = m.top.findNode("statTvKey")
    m.statRadioKey = m.top.findNode("statRadioKey")
    m.statMarkTop = m.top.findNode("statMarkTop")
    m.statMarkMid = m.top.findNode("statMarkMid")
    m.statBars = m.top.findNode("statBars")
    m.statStreak = m.top.findNode("statStreak")
    m.statLongest = m.top.findNode("statLongest")
    m.statMostPlayedHdr = m.top.findNode("statMostPlayedHdr")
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
    m.saveTimer = m.top.findNode("saveTimer")

    ' Start-up mode
    startMode = Setting("startMode") ' "last" is Where you left off
    if startMode = "tv"
        m.radioMode = false
    else if startMode = "radio"
        m.radioMode = true
    else
        m.radioMode = (Setting("radioMode") = "true")
    end if

    ' App state
    m.fullscreen = false
    m.menuExpanded = true
    m.modeBtnFocus = 0 ' 0 = none, 1 = TV, 2 = Radio
    m.chipBarFocused = false
    m.chips = []
    m.chipNodes = []
    ' Measures the chips' texts, off screen.
    m.chipRuler = CreateObject("roSGNode", "Label")
    m.chipRuler.font = chipFont()
    m.chipFocusIdx = 0
    m.countryAllChannels = []
    m.browseReq = ""
    m.listError = "" ' why the list on screen couldn't load, in English; "" when it could
    m.searchWait = ""
    m.fromStats = false
    m.countryPickerMode = "" ' "browse", "category", "broadcastLang" or a setting's key
    m.countryPickerItems = []
    m.countryPickerMinIdx = 0
    m.pickerLetters = false
    m.settingsSectionIdx = 0
    m.settingsInRows = false
    m.confirmKey = ""
    m.optionsSub = ""
    m.optionsFromList = invalid
    m.triedStreams = NewKeySet()
    m.playingSince = invalid
    resetPlaylistLinks()
    m.levels = { url: "", items: invalid }
    m.levelsTask = invalid
    m.countsTask = invalid
    m.countsQueued = invalid
    m.tvCounts = invalid
    m.tvCountsAsked = ""
    m.quality = { url: "", kbps: 0 }
    m.resolveTask = invalid
    ' What the player was handed for the channel playing (its address and the kind told), or invalid while its
    ' playlist link is still read; the addresses found to be of another kind than they say; and whether each
    ' player's last report was a failure.
    m.loaded = invalid
    m.untold = NewKeySet()
    m.failureTold = {}
    m.gaveUp = false
    m.frozen = { pos: -1.0, secs: 0.0 }
    m.updateState = ""
    m.updateTask = invalid
    m.updateNotice = false
    m.fetchToken = 0
    m.langToken = -1
    m.randomCandidates = []
    m.directoryCache = []
    m.rawFrom = { req: "", param: "" }
    m.keptCounts = {}
    m.listsNewerThan = 0
    m.rowIndex = {}
    m.rowsRoot = invalid
    m.rowBlocks = []
    m.blocksLeft = 0
    m.playRecorded = false
    m.playCounted = false
    m.channelPlayed = false
    m.waiting = false
    m.reloads = []
    m.activeGroupKey = ""
    m.activeGroupType = ""
    m.focusListWhenLoaded = true
    m.lastTvCountry = Setting("lastTvCountry")
    m.lastRadioCountry = Setting("lastRadioCountry")

    m.tvCountries = []
    m.radioCountries = []
    m.countryNames = {}
    m.tvLangUrls = invalid
    m.tvLangCode = ""
    m.tvLangOld = false
    m.rawCountryItems = []
    m.groups = invalid
    m.menuItems = []
    m.settingKeys = []
    m.shownCountries = []
    m.shownChannels = []
    m.listAlphaStart = invalid
    m.showAddRow = false
    m.listRowKind = ""
    m.statsEntries = []
    m.playlist = []
    m.playIndex = -1
    m.current = invalid
    m.prevChannel = invalid
    m.prevPlaylist = invalid
    m.prevPlayIndex = -1

    m.openedGroup = -1 ' in m.savedGroups; -1: the list of groups
    m.groupsEntry = invalid ' what the groups pop-up adds and removes
    m.groupAsk = -1 ' the group being renamed; -1: a new one
    m.recents = LoadChannelList("recents")
    m.customs = LoadChannelList("customs")
    m.stats = LoadStats()
    m.failed = LoadFailed()
    m.pendingSaves = {}
    ' Saved with whatever is saved next (the timer that saves comes later).
    if DropExpired(m.failed, Val(Setting("skipFailedDays"))) then m.pendingSaves.failed = true
    m.saveWarned = false

    m.randomMode = false
    m.randomAttempts = 0
    m.searchQuery = ""
    m.searchCountriesMatched = []
    m.searchLocalMatches = []
    m.addStep = 0
    m.addPendingName = ""
    resetZap()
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
        { id: "interactive", name: "Interactive" }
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
        { id: "woman", name: "Woman" }
    ]

    m.radioGenres = [
        { id: "rock", name: "Rock" }
        { id: "pop", name: "Pop" }
        { id: "jazz", name: "Jazz" }
        { id: "news", name: "News" }
        { id: "talk", name: "Talk" }
        { id: "classical", name: "Classical" }
        { id: "hip hop", name: "Hip-hop & rap", words: ["hip hop", "hip-hop", "hiphop", "rap"] }
        { id: "country", name: "Country music" }
        { id: "electronic", name: "Dance & electronic", words: ["electronic", "dance", "techno", "edm"] }
        { id: "blues", name: "Blues" }
        { id: "oldies", name: "Oldies & classics", words: ["oldies", "classics", "classic hits"] }
        { id: "chill", name: "Chill & lounge", words: ["chill", "lounge"] }
        { id: "latin", name: "Latin" }
        { id: "reggae", name: "Reggae" }
    ]

    ' Observers
    m.menuList.observeField("itemSelected", "onMenuSelected")
    m.channelList.observeField("itemSelected", "onChannelSelected")
    ' itemFocused only changes once a held key is let go; currFocusRow follows the highlight all the way.
    m.channelList.observeField("currFocusRow", "onChannelFocused")
    m.channelList.observeField("itemFocused", "onChannelItemFocused")
    m.optionsList.observeField("itemSelected", "onOptionSelected")
    m.optionsList.observeField("itemFocused", "onOptionFocused")
    m.countryPickerList.observeField("itemSelected", "onCountryPickerSelected")
    m.countryPickerList.observeField("currFocusRow", "onPickerRowPassed")
    m.statsList.observeField("itemSelected", "onStatsSelected")
    m.settingsList.observeField("itemSelected", "onSettingSelected")
    m.settingsList.observeField("itemFocused", "onSettingsFocused")
    m.settingsNav.observeField("itemFocused", "onSettingsNavFocused")
    m.settingsNav.observeField("itemSelected", "focusSettingsRows")
    m.videoPlayer.observeField("state", "onVideoState")
    m.audioPlayer.observeField("state", "onAudioState")
    m.radioLogo.observeField("loadStatus", "onRadioLogoStatus")
    m.radioArt.observeField("loadStatus", "onRadioLogoStatus")
    m.holdOkTimer.observeField("fire", "onHoldOkTimer")
    m.infoTimer.observeField("fire", "onInfoTimer")
    m.toastTimer.observeField("fire", "onToastTimer")
    m.sleepTimer.observeField("fire", "onSleepTick")
    m.clockTimer.observeField("fire", "updateRadioClock")
    m.watchTimer.observeField("fire", "onWatchTick")
    m.loadTimer.observeField("fire", "onLoadTimeout")
    m.primeTimer = m.top.findNode("primeTimer")
    m.primeTimer.observeField("fire", "onPrimeTick")
    m.homeCountry = IsoCountry(CreateObject("roDeviceInfo").GetUserCountryCode())
    m.freezeTimer = m.top.findNode("freezeTimer")
    m.freezeTimer.observeField("fire", "onFreezeTick")
    m.saveTimer.observeField("fire", "flushSaves")
    resetWatchTime()
    m.songTimer = m.top.findNode("songTimer")
    m.songTimer.observeField("fire", "askSong")
    m.song = { url: "", title: "" }
    m.healthTile = m.top.findNode("healthTile")
    m.healthTimer = m.top.findNode("healthTimer")
    m.healthTimer.observeField("fire", "syncHealth")
    m.healthClock = CreateObject("roTimespan")
    m.health = newHealth()
    m.clock24 = (CreateObject("roDeviceInfo").GetClockFormat() = "24h")

    InitI18n()
    useGroups(LoadGroups(Loc("Favorites")))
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
    if playsOnStart(lastCh, startMode, m.radioMode)
        playChannel([lastCh], 0, startMode = "last" and Setting("lastFull") = "on")
    else
        ' Opens with the menu: it keeps the highlight while the list loads.
        m.focusListWhenLoaded = false
    end if
    checkForUpdate(false)
end sub

' Opens with what was playing (Settings > Start-up), when it belongs to the mode WorldTV opens in; Where you
' left off goes back to it in either mode.
function playsOnStart(lastCh as Dynamic, startMode as String, radioMode as Boolean) as Boolean
    if lastCh = invalid or Setting("opensWith") <> "last" then return false
    return startMode = "last" or (lastCh.isRadio = true) = radioMode
end function

' ------------------------------------------------------------------ layout

sub applyBrowseLayout()
    if m.fullscreen then return

    showMenu = m.menuExpanded
    m.browseLayout = showMenu
    m.menuColumn.visible = showMenu

    if showMenu
        m.listColumn.translation = [520, 0]
        placePreview(1430, 440)
    else
        m.listColumn.translation = [56, 0]
        placePreview(970, 892)
    end if

    updateRadioStage()
end sub

' The preview, 16:9 at x and w wide, with its frame, its status line and the now-playing panel below it.
sub placePreview(x as Integer, w as Integer)
    h = Int(w * 9 / 16)
    m.previewFrame.translation = [x - 2, 48]
    m.previewFrame.width = w + 4
    m.previewFrame.height = h + 4
    m.playerBox.translation = [x, 50]
    m.playerBg.width = w
    m.playerBg.height = h
    m.videoPlayer.width = w
    m.videoPlayer.height = h
    pad = Int(w / 22)
    ' Two lines fit (a message is wrapped in the small preview, not cut short), centred.
    m.playerStatus.translation = [pad, Int((h - m.playerStatus.height) / 2)]
    m.playerStatus.width = w - pad * 2
    m.nowPanel.translation = [x + 2, 76 + h]
    m.nowDivider.width = w
    ' The details line is as wide as the preview, less its flag (showMetaLine moved it right for one).
    line = m.metaLines.nowMeta
    line.w = w
    m.nowMeta.width = w - (m.nowMeta.translation[0] - line.x)
    m.nowSong.width = w
    m.nowWatched.width = w - 40 ' less its icon
    m.listKeys.maxWidth = w
    m.nowName.width = w
end sub

' The channel list below the title, or below the filter row when it shows: as many whole rows (98 high, 6 apart)
' as fit above the bottom edge, so the highlight never sits on a row cut in half.
' Only when it changes: a new number of rows lays the list out again.
sub placeChannelList(belowFilters as Boolean)
    top = iifInt(belowFilters, 152, 102)
    rows = Int((1040 - top + 6) / 104)
    if m.channelList.numRows = rows and m.channelList.translation[1] = top then return
    m.channelList.translation = [0, top]
    m.channelList.numRows = rows
    m.channelList.clippingRect = [0, 0, listWidth(), rows * 104 - 6]
end sub

' The channel list's width, and its filter row's (the XML sets the same).
function listWidth() as Integer
    return 880
end function

sub applyPreviewAudioState()
    shouldMute = (not m.fullscreen) and (Setting("previewSound") = "off")
    m.videoPlayer.mute = shouldMute
    m.audioPlayer.mute = shouldMute
end sub

' ------------------------------------------------------------------ fetching

' The preview's words while nothing plays, for TV or Radio.
sub showNothingPlaying()
    if m.current <> invalid then return
    m.nowName.text = Loc("Nothing playing")
    m.playerStatus.text = Loc(iifStr(m.radioMode, "Pick a station to start listening", "Pick a channel to start watching"))
end sub

sub applyStaticTranslations()
    m.tvBtnLabel.text = Loc("TV")
    m.radioBtnLabel.text = Loc("Radio")
    showNothingPlaying()
    m.settingsTitle.text = Loc("Settings")
    m.statsTitle.text = Loc("Stats")
    m.statTime.header = Loc("TIME TUNED IN")
    m.statCountries.header = UCase(Loc("Countries")) ' its own text would clash: translations are looked up without case
    m.statSaved.header = Loc("SAVED")
    m.statDaysHdr.text = Loc("LAST 14 DAYS")
    m.statTvKey.text = Loc("TV")
    m.statRadioKey.text = Loc("Radio")
    m.statStreak.header = Loc("CURRENT STREAK")
    m.statLongest.header = Loc("LONGEST STREAK")
    m.statMostPlayedHdr.text = Loc("YOUR MOST PLAYED")
    showKeys(m.top.findNode("settingsKeys"), chooseKeys())
    n = m.top.findNode("statsEmpty")
    if n <> invalid then n.text = Loc("Play some channels or radio stations to see your stats here.")
    n = m.top.findNode("listStatus")
    if n <> invalid and n.text = "Loading channels..." then n.text = Loc("Loading channels...")
end sub

sub ensureTvLangIndex()
    bLang = Setting("broadcastLang")
    if m.tvLangCode <> bLang then resetTvLangIndex()
    if bLang = "any" or bLang = ""
        m.tvLangUrls = invalid
        m.tvLangCode = ""
        return
    end if
    ' An older copy filters until a new one comes: it is asked for again with each list opened.
    if m.tvLangCode = bLang and ((m.tvLangUrls <> invalid and not m.tvLangOld) or m.tvLangTask <> invalid) then return
    info = BroadcastLangInfo(bLang)
    if info.iso3 <> ""
        m.tvLangCode = bLang
        if not m.tvLangOld then m.tvLangUrls = invalid
        startFetch("tv_lang_index", info.iso3)
    end if
end sub

' Forgets the TV language index (and stops loading it).
sub resetTvLangIndex()
    stopTask(m.tvLangTask)
    m.tvLangTask = invalid
    m.tvLangUrls = invalid
    m.tvLangOld = false
    m.tvLangCode = ""
    m.langToken = -1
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
    m.listError = ""
end sub

function cacheable(req as String) as Boolean
    return Left(req, 3) = "tv_" and req <> "tv_countries" and req <> "tv_lang_index" and req <> "tv_counts" or req = "radio_country" or req = "radio_popular" or req = "radio_language" or req = "radio_genre"
end function

function taskSlots() as Object
    return { tv_countries: "tvCountriesTask", radio_countries: "radioCountriesTask", resolve: "resolveTask", levels: "levelsTask", now_playing: "songTask", tv_counts: "countsTask", tv_lang_index: "tvLangTask" }
end function

sub startFetch(reqType as String, param as String, query = invalid as Dynamic)
    m.fetchToken = m.fetchToken + 1
    if cacheable(reqType)
        for each entry in m.directoryCache
            if isListOf(entry, reqType, param) and entry.expires > nowEpoch()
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
    task.newerThan = m.listsNewerThan
    if query <> invalid then task.query = query
    task.observeField("result", "onFetchResult")
    ' Each kind of request has its own task: a new one replaces the one before. Lists share one.
    slot = taskSlots()[reqType]
    if slot = invalid
        slot = "listTask"
        m.listToken = m.fetchToken
    end if
    if reqType = "tv_lang_index" then m.langToken = m.fetchToken
    stopTask(m[slot])
    m[slot] = task
    task.control = "RUN"
end sub

sub onFetchResult(event as Object)
    acceptResult(event.getData(), false)
end sub

sub acceptResult(res as Object, cached as Boolean)
    if res = invalid then return
    req = res.requestType

    if req = "tv_counts"
        onTvCounts(res)
        return
    else if req = "tv_countries"
        ' Done: the task and its copy of the answer go.
        m.tvCountriesTask = invalid
        if res.ok and res.items.Count() > 0
            m.tvCountries = res.items
            if res.names <> invalid
                m.countryNames = res.names
                showCountryNames()
            end if
            useShortRadioNames()
            if not m.radioMode and m.activeGroupType = "tv_country" then refreshBrowseLabels()
            fillCountryPicker(false)
        end if
        return
    else if req = "radio_countries"
        m.radioCountriesTask = invalid
        if res.ok and res.items.Count() > 0
            m.radioCountries = res.items
            useShortRadioNames()
            if m.radioMode and m.activeGroupType = "radio_country" then refreshBrowseLabels()
            fillCountryPicker(true)
        end if
        return
    else if req = "levels"
        if m.levelsTask = invalid or res.token <> m.levelsTask.token then return
        m.levelsTask = invalid
        if not res.ok
            m.levels = { url: "", items: invalid }
            return
        end if
        m.levels = { url: res.param, items: res.items }
        ' The options show the Quality row once the levels are known.
        if m.optionsOverlay.visible and m.optionsSub = "" and res.items.Count() > 1
            openOptionsOn(m.optionActions[m.optionsList.itemFocused])
        end if
        return
    else if req = "now_playing"
        if m.songTask = invalid or res.token <> m.songTask.token then return
        m.songTask = invalid
        onSong(res)
        return
    else if req = "resolve"
        if m.resolveTask = invalid or res.token <> m.resolveTask.token then return
        m.resolveTask = invalid
        info = { hls: false, url: "" }
        if res.ok and res.items.Count() > 0 then info = res.items[0]
        rememberPlaylist(res.param, info)
        ' Even on failure try the original link once, without caching the failure or resolving recursively.
        if m.current <> invalid and m.current.url = res.param and not m.sleepEnded then startCurrentStream(info)
        return
    else if req = "tv_lang_index"
        if res.token <> m.langToken then return
        m.langToken = -1
        m.tvLangTask = invalid
        tellOldCopy(res)
        ' The older copy once more: it filters already.
        if res.ok and res.old = true and m.tvLangUrls <> invalid then return
        if res.ok
            m.tvLangOld = (res.old = true)
            urlSet = NewKeySet()
            for each u in res.items
                if IsStr(u)
                    urlSet[u] = true
                else if type(u) = "roAssociativeArray" and u.url <> invalid
                    urlSet[u.url] = true
                end if
            end for
            m.tvLangUrls = urlSet
            m.keptCounts = {}
            ' Re-filter currently open TV country list if active
            if not m.radioMode and m.activeGroupType = "tv_country" and m.rawCountryItems.Count() > 0
                reapplyCurrentCountryFilter()
            else if not m.radioMode and m.activeGroupType = "search"
                relistSearch()
            end if
        else
            ' An older copy goes on filtering.
            if m.tvLangUrls <> invalid
                if not m.radioMode then showToast(Loc(res.error))
            else if not m.radioMode
                if m.activeGroupType = "tv_country" and m.rawCountryItems.Count() > 0 then reapplyCurrentCountryFilter()
                if m.activeGroupType = "search"
                    m.searchLanguageFailed = true
                    relistSearch()
                end if
                showToast(Loc(res.error))
            end if
        end if
        return
    end if

    if res.token <> m.listToken then return
    ' An older copy that came because the download failed isn't kept as a fresh list: opening it again asks again.
    tellOldCopy(res)
    if res.ok and not cached and res.old <> true and cacheable(req) and res.items.Count() > 0
        m.groups = invalid
        m.keptCounts = {}
        ' Expired lists and an older copy of this one go.
        kept = [{ req: req, param: res.param, items: res.items, expires: nowEpoch() + 1800 }]
        for each entry in m.directoryCache
            if entry.expires > nowEpoch() and not isListOf(entry, req, res.param) then kept.Push(entry)
        end for
        m.directoryCache = kept
        ' Up to 3 lists and about 3,000 channels, for half an hour, to keep memory use low.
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

    if m.activeGroupType = "search" or m.activeGroupType = "popular"
        m.directoryResults = []
        m.searchWait = ""
        if res.ok
            m.directoryResults = res.items
        else
            m.listError = res.error
        end if
        ' What a search showed while it loaded (countries, saved channels) stays above: so does the highlight in it.
        if m.activeGroupType = "search" and not cached and listHasRows() then relistSearch() else renderDirectoryResults()
        focusLoadedItems(m.shownChannels)
        return
    end if
    if not res.ok
        m.listError = res.error
        showNoRows()
    else if isBrowseGroup(false)
        m.rawCountryItems = res.items
        m.rawFrom = { req: req, param: res.param }
        m.groups = invalid
        reapplyCurrentCountryFilter()
    end if
end sub

sub tellOldCopy(res as Object)
    if res.old = true then showToast(Loc("Couldn't update this list. Showing the saved one."))
end sub

' A kept list (m.directoryCache) is the answer to this request.
function isListOf(entry as Object, req as String, param as Dynamic) as Boolean
    return entry.req = req and entry.param = param
end function

' Retain the current response so changing filters needs neither a download nor a new search.
sub renderDirectoryResults()
    if m.activeGroupType = "popular"
        ' Keep worldwide rank regardless of language.
        msg = Loc("Couldn't load popular stations")
        if hasText(m.listError) then msg = Loc(m.listError)
        setListRows([], filterChannels(m.directoryResults, "radio_popular", false), false, msg)
        return
    end if
    items = []
    m.listPrime = listPrimeKey()
    if m.searchLanguageFailed = true
        m.listError = "Couldn't load channels for this language"
    else
        ' "": a list by language (m.browseReq) holds no other language, but favorites and Recent may.
        ' Hide failed goes first: of a channel's saved streams, the row is one that works.
        items = SortedByName(mergeByUrl(withoutFailed(m.searchLocalMatches), []), "name")
        if m.directoryResults <> invalid and m.directoryResults.Count() > 0
            items = mergeByUrl(items, SortedByName(m.directoryResults, "name"))
        end if
        ' Filtered last: a saved station the directory sent too has its genres and languages there.
        items = searchFiltered(items, "")
    end if
    setListRows(primeCountries(m.searchCountriesMatched), items, false, searchMessage())
end sub

' The search's rows again, after more came or some went: a row moved to stays highlighted wherever it is now, and
' an empty list gives the highlight away.
sub relistSearch()
    idx = m.channelList.itemFocused
    row = listRowId(idx)
    renderDirectoryResults()
    if idx > 0 or not listHasRows() then keepHighlight(rowAt(row, idx))
end sub

' What a search without results says: why it failed, what it still waits for, or that nothing was found.
function searchMessage() as String
    if hasText(m.listError) then return Loc(m.listError)
    if m.searchWait = "directory" then return Loc("Searching radio directory...")
    if m.searchWait = "category" then return LocF("Loading {0} channels...", [m.searchCat])
    if m.searchWait = "nothing" then return LocF("No countries or channels match '{0}'.", [m.searchQuery])
    if m.radioMode then return noneFoundText()
    return Loc("No matching channels found")
end function

' Something covers the lists: full screen, a panel or a keyboard.
function overlayOpen() as Boolean
    return m.fullscreen or m.settingsOverlay.visible or m.optionsOverlay.visible or m.countryOverlay.visible or m.statsOverlay.visible or m.top.dialog <> invalid
end function

' One row per channel (by its key or its link: a saved entry has the link of the one stream played or saved):
' the first list, then what the second, a list just loaded, adds. A channel in both shows the loaded list's row.
function mergeByUrl(first as Object, second as Object) as Object
    if first.Count() = 0 then return second
    out = []
    rowOf = NewKeySet()
    for each c in first
        if channelRow(rowOf, c) = invalid
            rowOf[ChannelKey(c)] = out.Count()
            rowOf[c.url] = out.Count()
            out.Push(c)
        end if
    end for
    replaced = {}
    for each c in second
        i = channelRow(rowOf, c)
        if i = invalid or replaced.DoesExist(i.ToStr())
            out.Push(c)
        else
            replaced[i.ToStr()] = true
            out[i] = c
        end if
    end for
    return out
end function

function channelRow(rowOf as Object, c as Object) as Dynamic
    i = rowOf[ChannelKey(c)]
    if i = invalid then i = rowOf[c.url]
    return i
end function

sub focusLoadedItems(items as Object)
    if m.focusListWhenLoaded and items.Count() > 0 and not overlayOpen()
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

sub reapplyCurrentCountryFilter()
    m.countryAllChannels = m.rawCountryItems
    m.listPrime = listPrimeKey()
    pool = countryPool()
    if pool = invalid
        if m.tvLangTask = invalid then m.listError = "Couldn't load channels for this language"
        showNoRows()
        return
    end if
    items = SortedByName(inCategoryOnly(pool, browseCategory()), "name")
    emptyMsg = noneFoundText()
    if pool.Count() > 0
        emptyMsg = Loc(iifStr(m.radioMode, "No stations in this genre.", "No channels in this category."))
    else if primeOnly() and m.rawCountryItems.Count() > 0 and (browseCountry() = "ALL" or not inPrime(browseCountry()))
        emptyMsg = Loc(iifStr(m.radioMode, "No stations from countries in prime time now.", "No channels from countries in prime time now."))
    else if Setting("broadcastLang") <> "any" and m.rawCountryItems.Count() > 0
        emptyMsg = Loc(iifStr(m.radioMode, "No stations here in the chosen broadcast language.", "No channels here in the chosen broadcast language."))
    end if
    setListRows([], items, false, emptyMsg)
    focusLoadedItems(items)
end sub

' Nothing to list or to pick from, in the words of the mode.
function noneFoundText() as String
    return Loc(iifStr(m.radioMode, "No stations found.", "No channels found."))
end function

' The empty list while it loads, when it couldn't, or when the filters ask for no list.
sub showNoRows()
    msg = Loc("Loading...")
    if hasText(m.listError)
        msg = Loc(m.listError)
    else if isBrowseGroup(false) and m.browseReq = ""
        msg = Loc("Choose a category or language to see channels from every country.")
    end if
    setListRows([], [], false, msg)
end sub

' The list's channels or stations with every filter but the category, as they are now (a stream that failed or
' played since counts); invalid while the TV broadcast language's addresses are still to come.
function countryPool() as Dynamic
    if not m.radioMode and isBrowseGroup(true) and m.browseReq <> "tv_language" and m.tvLangCode <> "" and m.tvLangUrls = invalid then return invalid
    return filterChannels(m.rawCountryItems, m.browseReq)
end function

' The category (TV) or genre (radio) chosen in the filters, "any" without one.
function browseCategory() as String
    return Setting(categoryKey())
end function

' ---- What differs between TV and Radio, in one place each.

' The setting that holds the chosen category (TV) or genre (radio).
function categoryKey() as String
    return iifStr(m.radioMode, "radioGenre", "tvCategory")
end function

function modeCategories() as Object
    if m.radioMode then return m.radioGenres
    return m.tvCategories
end function

function allCategoriesLabel() as String
    return Loc(iifStr(m.radioMode, "All genres", "All categories"))
end function

function modeCountries() as Object
    if m.radioMode then return m.radioCountries
    return m.tvCountries
end function

' The country chosen in the filters ("ALL" for every country).
function browseCountry() as String
    return iifStr(m.radioMode, m.lastRadioCountry, m.lastTvCountry)
end function

sub setBrowseCountry(code as String)
    keepBrowseCountry(code)
    savedOk(SaveSetting(countryKey(), code))
end sub

sub keepBrowseCountry(code as String)
    if m.radioMode then m.lastRadioCountry = code else m.lastTvCountry = code
end sub

function countryKey() as String
    return iifStr(m.radioMode, "lastRadioCountry", "lastTvCountry")
end function

sub openCountry(code as String, name as String)
    openGroup(iifStr(m.radioMode, "radio_country", "tv_country"), code, name)
end sub

function customsTitle() as String
    return Loc(iifStr(m.radioMode, "My stations", "My channels"))
end function

' The channels (TV) or stations (radio) of a saved list.
function forMode(list as Object) as Object
    out = []
    for each c in list
        if (c.isRadio = true) = m.radioMode then out.Push(c)
    end for
    return out
end function

' Search & browse (withSearch: or search results) is open.
function isBrowseGroup(withSearch as Boolean) as Boolean
    t = m.activeGroupType
    return t = "tv_country" or t = "radio_country" or (withSearch and t = "search")
end function

' The channels or stations in a category (TV) or genre (radio); all of them for "any".
function inCategoryOnly(items as Object, cat as String) as Object
    if cat = "any" then return items
    out = []
    for each c in items
        if inCategory(c, cat) then out.Push(c)
    end for
    return out
end function

function inCategory(c as Object, id as String) as Boolean
    if c.isRadio = true
        ' A saved station has only its first tag, as its group.
        tags = c.tags
        if not hasText(tags) then tags = c.group
        if not hasText(tags) then return false
        tags = LCase(tags)
        for each w in genreWords(id)
            if Instr(1, tags, w) > 0 then return true
        end for
        return false
    end if
    for each part in groupParts(c)
        if part = id then return true
    end for
    return false
end function

' A channel's categories, lower case (" / " between them; ", " in channels saved before).
function groupParts(c as Object) as Object
    if not hasText(c.group) then return []
    return SplitValues(LCase(c.group))
end function

' The station tags a genre takes in (its name can promise more than one).
function genreWords(id as String) as Object
    if m.genreWords = invalid
        m.genreWords = {}
        if m.radioGenres <> invalid
            for each g in m.radioGenres
                if g.words <> invalid then m.genreWords[g.id] = g.words
            end for
        end if
    end if
    words = m.genreWords[id]
    if words = invalid then return [id]
    return words
end function

' withLang false: every filter but the broadcast language (to count each language).
function filterChannels(items as Object, reqType = "" as String, withLang = true as Boolean) as Object
    hideGeo = (Setting("hideGeo") = "on")
    hideFailed = (Setting("hideFailed") = "on")
    bLang = Setting("broadcastLang")
    applyLang = (withLang and bLang <> "any" and bLang <> "" and reqType <> "tv_language" and reqType <> "radio_language")
    ' Popular worldwide has no filters.
    prime = (primeOnly() and m.activeGroupType <> "popular")
    if prime and isBrowseGroup(true) and browseCountry() <> "ALL"
        ' All from one country: in prime time as a whole, or not at all.
        if not inPrime(browseCountry()) then return []
        prime = false
    end if
    if not hideGeo and not hideFailed and not applyLang and not prime then return items
    if hideFailed then dropExpiredFailed()

    langInfo = BroadcastLangInfo(bLang)
    primeCodes = primeNow().codes
    out = []
    for each c in items
        keep = not (hideGeo and c.geoBlocked = true) and not (hideFailed and channelFailed(c))
        if keep and applyLang
            if c.isRadio = true
                keep = radioMatchesLang(c, langInfo)
            else if m.tvLangUrls <> invalid and m.tvLangCode = bLang
                ' Nobody knows the language of an own channel (onAddDialogButton): it may be this one.
                keep = anyStreamIn(c, m.tvLangUrls) or (hasText(c.id) and Left(c.id, 7) = "custom:")
            end if
        end if
        if keep and prime then keep = primeCodes.DoesExist(channelCountry(c))
        if keep then out.Push(c)
    end for
    return out
end function

' codes: the station's language codes (stationLangCodes), when they were worked out already for another language.
function radioMatchesLang(c as Object, langInfo as Object, codes = invalid as Dynamic) as Boolean
    if langInfo.code = "any" then return true
    ' Saved without its language, which may be this one.
    if c.lang = invalid and c.langCodes = invalid then return true
    if hasText(c.lang) and langInfo.radio <> ""
        if Instr(1, c.lang, langInfo.radio) > 0 then return true
    end if
    if codes = invalid then codes = stationLangCodes(c)
    return codes.DoesExist(langInfo.code) or codes.DoesExist(langInfo.iso3)
end function

' A station's language codes ("en, spa"), as a set.
function stationLangCodes(c as Object) as Object
    codes = NewKeySet()
    if hasText(c.langCodes)
        for each lc in c.langCodes.Split(",")
            lt = lc.Trim()
            if lt <> "" then codes[lt] = true
        end for
    end if
    return codes
end function

' ------------------------------------------------------------------ filters (Search & browse)

' A list without filters: their row goes and the list takes its place. The chips stay for the next list that has them.
sub hideFilters()
    showNode(m.chipBar, false)
    placeChannelList(false)
end sub

' Search, country, category, language, Prime time (on or off), Random and Clear, the others each opening its own list to choose from.
sub buildFilters()
    syncChips(filterChips())
    showNode(m.chipBar, true)
    placeChannelList(true)
end sub

' The filter row's chips, in order: id, text and whether it shows as chosen.
function filterChips() as Object
    if groupShown() then return groupChips()
    searching = (m.activeGroupType = "search")
    country = browseCountry()
    cat = browseCategory()
    bLang = Setting("broadcastLang")
    catLabel = allCategoriesLabel()
    if cat <> "any" then catLabel = Loc(categoryLabel(cat))
    langLabel = Loc("All languages")
    if bLang <> "any" then langLabel = BroadcastLangLabel(bLang)
    chips = [{ id: "search", text: iifStr(searching, m.searchQuery, Loc("Search")), chosen: searching }]
    ' Search keeps to the filters, so they show as chosen there too.
    chips.Push({ id: "country", text: countryName(country, m.radioMode), chosen: country <> "ALL" })
    chips.Push({ id: "category", text: catLabel, chosen: cat <> "any" })
    chips.Push({ id: "language", text: langLabel, chosen: bLang <> "any" })
    chips.Push({ id: "prime", text: Loc("Prime time"), chosen: primeOnly() })
    chips.Push({ id: "random", text: Loc("Random"), chosen: false })
    if searching or filtersNarrow() or bLang <> "any" or primeOnly() then chips.Push({ id: "clear", text: Loc("Clear"), chosen: false })
    return chips
end function

function chipFont() as String
    return "font:SmallestBoldSystemFont"
end function

' The filter row shows these chips (filterChips), changing only what differs from the ones it has.
sub syncChips(chips as Object)
    m.chips = chips
    x = 0
    for i = 0 to chips.Count() - 1
        if i = m.chipNodes.Count() then addChip()
        cn = m.chipNodes[i]
        if cn.w = 0 or cn.text <> chips[i].text then setChipText(cn, chips[i].text)
        if cn.x <> x
            cn.x = x
            cn.grp.translation = [x, 2]
        end if
        x = x + cn.w + 8
    end for
    while m.chipNodes.Count() > chips.Count()
        m.chipNodes.Pop()
        m.chipRow.removeChildIndex(m.chipNodes.Count())
    end while
    if m.chipFocusIdx >= chips.Count() then m.chipFocusIdx = 0
    updateChipStyles(true)
end sub

' An empty chip after the others: syncChips gives it its text and place, updateChipStyles its look.
sub addChip()
    grp = m.chipRow.createChild("Group")
    bg = grp.createChild("Poster")
    bg.height = 46
    lbl = grp.createChild("Label")
    lbl.font = chipFont()
    lbl.translation = [10, 9]
    lbl.height = 30
    lbl.horizAlign = "center"
    m.chipNodes.Push({ grp: grp, bg: bg, lbl: lbl, text: "", look: "", x: -1, w: 0 })
end sub

sub setChipText(cn as Object, text as String)
    m.chipRuler.text = text
    w = Int(m.chipRuler.boundingRect().width) + 24
    if w < 60 then w = 60
    if w > 290 then w = 290
    cn.text = text
    cn.lbl.text = text
    if cn.w = w then return
    cn.w = w
    cn.lbl.width = w - 20
    cn.bg.width = w
end sub

' fromStart: scrolled only as far as the chip with the highlight needs from the row's start (its chips changed).
sub updateChipStyles(fromStart = false as Boolean)
    if m.chipNodes.Count() = 0 then return
    for i = 0 to m.chipNodes.Count() - 1
        cn = m.chipNodes[i]
        isFocused = (m.chipBarFocused and i = m.chipFocusIdx)
        uri = pillUri(m.chips[i].chosen, isFocused)
        look = iifStr(uri = "", "pkg:/images/ui/card_idle.9.png", uri)
        if cn.look <> look
            cn.look = look
            cn.lbl.color = iifStr(uri = "", "0xCBD5E1FF", "0xFFFFFFFF")
            cn.bg.uri = look
        end if
    end for

    curX = 0
    if m.chipBarFocused
        cn = m.chipNodes[m.chipFocusIdx]
        if not fromStart then curX = m.chipRow.translation[0]
        if cn.x + curX < 0
            curX = -cn.x
        else if cn.x + cn.w + curX > listWidth()
            curX = listWidth() - (cn.x + cn.w)
        end if
        if curX > 0 then curX = 0
    end if
    moveNode(m.chipRow, curX, 0)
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
    else if id = "prime"
        ' One country's whole list is on screen, and it is prime time there: the filter leaves it as it is.
        same = browseCountry() <> "ALL" and inPrime(browseCountry()) and (not primeOnly() or m.listPrime = listPrimeKey())
        savedOk(SaveSetting("primeOnly", iifStr(primeOnly(), "off", "on")))
        buildFilters()
        if same
            m.focusListWhenLoaded = false
            m.listPrime = listPrimeKey()
        else
            relistPrime()
        end if
        syncPrime()
    else if id = "random"
        triggerRandom()
    else if id = "sort"
        openGroupSort()
    else if id = "edit"
        openGroupEdit()
    else if id = "clear"
        clearFilters()
        m.chipFocusIdx = 0
        m.focusListWhenLoaded = false
        openBrowse()
        focusChipBar()
    end if
end sub

' Clear: the search term and every filter (country, category or genre, language, Prime time).
sub clearFilters()
    m.searchQuery = ""
    m.searchLocalMatches = []
    m.searchCountriesMatched = []
    keepBrowseCountry("ALL")
    savedOk(SaveSettings([[categoryKey(), "any"], ["broadcastLang", "any"], ["primeOnly", "off"], [countryKey(), "ALL"]]))
end sub

function categoryLabel(id as String) as String
    for each c in modeCategories()
        if c.id = id then return c.name
    end for
    return UCase(Left(id, 1)) + Mid(id, 2)
end function

' The title and filters again, when a country list has arrived or the menu language changed.
sub refreshBrowseLabels()
    m.listTitle.text = countryName(browseCountry(), m.radioMode)
    buildFilters()
end sub

' ------------------------------------------------------------------ prime time

' The countries where it is prime time now, by the hours chosen in Settings (PrimeTimeAt): worked out again only
' once a country has come in or gone out.
function primeNow() as Object
    now = nowEpoch()
    if m.prime = invalid or now >= m.prime.until
        ' The Roku's own clock, in minutes from UTC (a day more or less makes no difference).
        dt = CreateObject("roDateTime")
        utc = dt.GetHours() * 60 + dt.GetMinutes()
        dt.ToLocalTime()
        m.prime = PrimeTimeAt(now, Int(Val(Setting("primeFrom"))), Int(Val(Setting("primeTo"))), m.homeCountry, dt.GetHours() * 60 + dt.GetMinutes() - utc)
    end if
    return m.prime
end function

function inPrime(code as String) as Boolean
    return primeNow().codes.DoesExist(IsoCountry(code))
end function

' The Prime time filter is on: one for TV and Radio.
function primeOnly() as Boolean
    return Setting("primeOnly") = "on"
end function

' The countries the Prime time filter lets through (kept: one that stays), all of them when it is off.
function primeCountries(countries as Object, kept = "" as String) as Object
    if not primeOnly() then return countries
    out = []
    codes = primeNow().codes
    for each c in countries
        if c.code = kept or codes.DoesExist(IsoCountry(c.code)) then out.Push(c)
    end for
    return out
end function

' What one country's list has of prime time: only whether it is that there. "ALL": which countries it is that in.
function primeKeyFor(country as String) as String
    if country = "ALL" then return primeNow().key
    return country + iifStr(inPrime(country), " in", " out")
end function

' What the list on screen has of prime time: nothing with the filter off; with one country chosen, that country's alone.
function listPrimeKey() as String
    if primeOnly() and isBrowseGroup(true) then return primeKeyFor(browseCountry())
    return ""
end function

' What the open list of countries, categories or languages has of prime time: the countries' own, every country.
function pickerPrimeKey() as String
    if m.countryPickerMode = "browse" then return primeNow().key
    return primeKeyFor(browseCountry())
end function

' Something on screen follows prime time: a list the filter makes, or the counts of its categories and languages.
function primeShows() as Boolean
    if not primeOnly() then return false
    if m.countryOverlay.visible then return m.pickerLetters = true
    if m.browseGroup.visible <> true then return false
    return isBrowseGroup(true)
end function

' What shows prime time is brought up to date, and looked at again when a country next comes in or goes out: one
' timer, which runs only while something shows it. Called when that may have changed.
sub syncPrime()
    if not primeShows()
        if m.primeTickAt <> invalid then m.primeTimer.control = "stop"
        m.primeTickAt = invalid
        return
    end if
    prime = primeNow()
    movePrime()
    if m.primeTickAt <> invalid
        if m.primeTickAt = prime.until then return
        m.primeTimer.control = "stop"
    end if
    m.primeTickAt = prime.until
    secs = prime.until - nowEpoch()
    m.primeTimer.duration = iifInt(secs < 1, 1, secs)
    m.primeTimer.control = "start"
end sub

sub onPrimeTick()
    m.primeTickAt = invalid
    syncPrime()
end sub

' Other countries are in prime time than when the rows on screen were made: listed again, but never under the
' highlight or during a letter run (focusArea and endLetterRun come back to it).
sub movePrime()
    if m.letterRun <> invalid then return
    if m.countryOverlay.visible
        key = pickerPrimeKey()
        if m.pickerPrime = key then return
        m.pickerPrime = key
        refillPicker()
        return
    end if
    key = listPrimeKey()
    if m.listPrime = key then return
    ' A list still loading is filtered when it comes.
    if m.listTask <> invalid or (m.tvLangTask <> invalid and m.tvLangUrls = invalid) then return
    if m.channelList.hasFocus() or m.optionsOverlay.visible or m.top.dialog <> invalid then return
    m.listPrime = key
    relistPrime()
end sub

' Search & browse's list again after the Prime time filter lets others through, on the same row if it's still there.
sub relistPrime()
    m.focusListWhenLoaded = false
    idx = m.channelList.itemFocused
    row = listRowId(idx)
    reapplyCurrentListSettings()
    at = rowAt(row, idx)
    if at <> idx then keepHighlight(at)
end sub

' Where a row (listRowId) is in the list now; idx when it isn't there.
function rowAt(row as String, idx as Integer) as Integer
    if row = "" then return idx
    for i = 0 to rowsAbove() + m.shownChannels.Count() - 1
        if listRowId(i) = row then return i
    end for
    return idx
end function

' What a row of the list is, whatever its place: its country or channel; "" for none.
function listRowId(idx as Integer) as String
    above = rowsAbove()
    if idx < 0 or idx >= above + m.shownChannels.Count() or rowKind(idx) = "add" then return ""
    if idx < above then return "country:" + m.shownCountries[idx - iifInt(m.showAddRow, 1, 0)].code
    return ChannelKey(m.shownChannels[idx - above])
end function

' ------------------------------------------------------------------ TV / Radio

sub updateModeButtons()
    styleModeButton(m.tvBtnBg, m.tvBtnIcon, m.tvBtnLabel, not m.radioMode, m.modeBtnFocus = 1)
    styleModeButton(m.radioBtnBg, m.radioBtnIcon, m.radioBtnLabel, m.radioMode, m.modeBtnFocus = 2)
end sub

' A pill's background: blue when on (brighter with the highlight), dark with only the highlight, else "".
function pillUri(on as Boolean, focused as Boolean) as String
    if on then return iifStr(focused, "pkg:/images/ui/pill_blue_focus.9.png", "pkg:/images/ui/pill_blue.9.png")
    if focused then return "pkg:/images/ui/pill_dark_focus.9.png"
    return ""
end function

' The mode in use is blue; the other one shows only its icon and name until it has the highlight.
sub styleModeButton(bg as Object, icon as Object, label as Object, inUse as Boolean, focused as Boolean)
    shown = inUse or focused
    look = iifStr(shown, pillUri(inUse, focused), "")
    ' Only when it changes. (A colour or an opacity reads back as another kind of value than was set.)
    if m.modeLooks = invalid then m.modeLooks = {}
    if m.modeLooks[bg.id] = look then return
    m.modeLooks[bg.id] = look
    showNode(bg, shown)
    if shown then bg.uri = look
    icon.opacity = iifFloat(shown, 1.0, 0.60)
    label.color = iifStr(shown, "0xFFFFFFFF", "0x94A3B8FF")
end sub

sub switchMode(toRadio as Boolean)
    if toRadio = m.radioMode then return
    m.radioMode = toRadio
    savedOk(SaveSetting("radioMode", iifStr(m.radioMode, "true", "false")))
    updateModeButtons()
    showNothingPlaying()
    buildMenu()
    m.focusListWhenLoaded = false
    askCountries()
    openBrowse()
end sub

' The country list of the mode in use, when it never came (no network at the start): asked for once at a time.
sub askCountries()
    if modeCountries().Count() > 0 then return
    req = iifStr(m.radioMode, "radio_countries", "tv_countries")
    if m[taskSlots()[req]] = invalid then startFetch(req, "")
end sub

function countryName(code as String, isRadio as Boolean) as String
    if code = "ALL" then return Loc("All countries")
    code = UCase(code)
    if code = "US" then return "United States"
    if IsoCountry(code) = "GB" then return "United Kingdom"
    n = m.countryNames[code]
    if n <> invalid then return n
    if isRadio
        for each c in m.radioCountries
            if UCase(c.code) = code then return c.name
        end for
    end if
    return code
end function

' The radio directory's names are formal ("The United States Of America", "United Republic Of Tanzania"):
' the radio countries take the TV list's short ones and sort again, once both lists are in.
sub useShortRadioNames()
    if m.countryNames.Count() = 0 or m.radioCountries.Count() = 0 then return
    changed = false
    for each c in m.radioCountries
        short = countryName(c.code, false)
        if short <> c.code and short <> c.name
            c.name = short
            changed = true
        end if
    end for
    if changed then m.radioCountries.SortBy("name", "i")
end sub

sub buildMenu()
    items = menuDefs()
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

' The left menu's rows: the same order as the Android app, for what this app has.
function menuDefs() as Object
    items = [
        { type: "browse", id: "browse", title: Loc("Search & browse"), icon: "ic_search" }
        { type: "popular", id: "popular", title: Loc("Popular worldwide"), icon: "ic_popular" }
        { type: "recent", id: "recent", title: Loc("Recent"), icon: "ic_recent" }
        { type: "favorites", id: "fav", title: Loc("Groups"), icon: "ic_star_white" }
        { type: "customs", id: "customs", title: customsTitle(), icon: "ic_plus" }
        { type: "stats", id: "stats", title: Loc("Stats"), icon: "ic_stats" }
        { type: "settings", id: "settings", title: Loc("Settings"), icon: "ic_settings" }
        { type: "refresh", id: "refresh", title: Loc(iifStr(m.radioMode, "Refresh stations", "Refresh channel list")), icon: "ic_refresh" }
    ]
    ' Popular worldwide is radio-browser.info's ranking: TV has none.
    if not m.radioMode then items.Delete(1)
    return items
end function

sub updateMenuActiveState()
    root = m.menuList.content
    if root = invalid then return
    key = m.activeGroupKey
    if isBrowseGroup(true) then key = "browse:browse"
    for i = 0 to root.getChildCount() - 1
        it = m.menuItems[i]
        setField(root.getChild(i), "shortDescriptionLine2", iifStr(it.type + ":" + it.id = key, "active", ""))
    end for
end sub

sub onMenuSelected()
    idx = m.menuList.itemSelected
    if idx < 0 or idx >= m.menuItems.Count() then return
    it = m.menuItems[idx]

    if it.type = "stats"
        openStats()
        return
    else if it.type = "settings"
        openSettings()
        return
    else if it.type = "refresh"
        refreshLists()
        return
    end if

    if it.type = "browse"
        showBrowse()
        return
    end if
    m.focusListWhenLoaded = true
    openGroup(it.type, it.id, it.title)
    focusShownList()
end sub

' Search & browse, from the menu and from Change channel alike: already open, it's shown where it was, or loaded
' again when it couldn't be.
sub showBrowse()
    m.focusListWhenLoaded = true
    failed = (hasText(m.listError) and not listHasRows())
    if failed and m.activeGroupType = "search"
        runSearch(m.searchQuery)
    else if failed or not isBrowseGroup(true)
        openBrowse()
    end if
    focusShownList()
    if listHasRows() then return
    ' Nothing to highlight in the list: the filters, or while it loads the menu when it has the highlight.
    loading = (m.listTask <> invalid or m.tvLangTask <> invalid)
    if not loading or m.channelList.hasFocus() then waitOnFilters()
end sub

' The filters have the highlight until the list has something to show.
sub waitOnFilters()
    m.pickSpan.Mark()
    focusChipBar()
end sub

' A list on screen takes the highlight now; one still loading takes it when it comes.
sub focusShownList()
    if listHasRows()
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

' Search & browse, with the country, category or genre and language last chosen.
sub openBrowse()
    openCountry(browseCountry(), countryName(browseCountry(), m.radioMode))
end sub

' What to download for the filters in use. "" when they would need the whole TV catalog.
function browseRequest() as Object
    cat = browseCategory()
    info = BroadcastLangInfo(Setting("broadcastLang"))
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
    ' Refresh downloads again rather than using lists kept on the Roku.
    m.listsNewerThan = nowEpoch()
    m.directoryCache = []
    m.groups = invalid
    m.tvCounts = invalid
    m.tvCountsAsked = ""
    stopTask(m.countsTask)
    m.countsTask = invalid
    m.countsQueued = invalid
    resetTvLangIndex()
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
    m.rawFrom = { req: "", param: "" }
    m.groups = invalid
    m.directoryResults = invalid
    m.searchLocalMatches = []
    m.activeGroupType = gType
    m.openedGroup = -1
    m.activeGroupKey = gType + ":" + gId
    updateMenuActiveState()
    m.listTitle.text = title
    m.listCount.text = ""
    m.chipBarFocused = false
    if not isBrowseGroup(false) then hideFilters()

    if isBrowseGroup(false)
        m.countryAllChannels = []
        setBrowseCountry(gId)
        ' A list that is by language already needs no second download to filter it.
        if not m.radioMode and browseRequest()[0] <> "tv_language" then ensureTvLangIndex()
        buildFilters()
    end if

    if gType = "favorites"
        showFavorites()
        return
    else if gType = "recent"
        showRecent()
        return
    else if gType = "customs"
        showCustoms()
        return
    else if gType = "popular"
        startFetch("radio_popular", "")
        if m.listTask <> invalid then showNoRows()
        return
    end if

    want = browseRequest()
    m.browseReq = want[0]
    if want[0] = ""
        showNoRows()
        return
    end if
    startFetch(want[0], want[1])
    if m.listTask <> invalid then showNoRows()
end sub

sub setListRows(countries as Object, channels as Object, showAdd as Boolean, emptyMsg as String)
    m.shownCountries = countries
    m.shownChannels = channels
    m.listAlphaStart = invalid
    m.showAddRow = showAdd

    rootNode = CreateObject("roSGNode", "ContentNode")
    m.rowIndex = NewKeySet()
    markPlaying()

    if showAdd
        addNode = rootNode.CreateChild("ContentNode")
        if m.activeGroupType = "favorites"
            addNode.title = Loc("New group")
            addNode.description = Loc("Keep channels or stations together")
        else
            addNode.title = Loc(iifStr(m.radioMode, "Add a station", "Add a channel"))
            addNode.description = Loc("Enter a stream link (HLS .m3u8, MP3, AAC...)")
        end if
        addNode.shortDescriptionLine2 = "add"
    end if

    for each ct in countries
        node = rootNode.CreateChild("ContentNode")
        if m.activeGroupType = "favorites" then groupRow(node, ct) else countryRow(node, ct)
    end for

    ' Every row exists from the start, so a held key can run through the whole list, but is filled in only
    ' around the highlight: quick to open and light on memory.
    if channels.Count() > 0 then rootNode.createChildren(channels.Count(), "ContentNode")
    m.rowsRoot = rootNode
    resetRows()
    ensureRows(0)

    m.channelList.content = rootNode
    totalItems = countries.Count() + channels.Count()
    if totalItems = 0 and not showAdd
        m.listStatus.text = emptyMsg
        m.listStatus.visible = true
        m.listCount.text = ""
    else
        m.listStatus.visible = false
        if m.activeGroupType = "favorites" and countries.Count() > 0
            m.listCount.text = countries.Count().ToStr()
        else if countries.Count() > 0
            cWord = iifStr(countries.Count() = 1, "1 " + Loc("Country"), countries.Count().ToStr() + " " + Loc("Countries"))
            if channels.Count() > 0
                ' Closer than MetaSep(): the count's corner is narrow ("1 Country · 12").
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
    ' New rows can change the kind of row under the highlight without moving it.
    refreshRowHints()
    syncPrime()
end sub

' What plays on its own, like the channel resumed at the start, joins the list that has it, so that
' UP / DOWN in full screen can go on from there.
sub joinList()
    if m.current = invalid or m.randomMode or m.playlist.Count() <> 1 or m.shownChannels.Count() < 2 then return
    for i = 0 to m.shownChannels.Count() - 1
        if sameChannel(m.shownChannels[i], m.current)
            m.playlist = m.shownChannels
            m.playIndex = i
            m.surfGone = invalid
            return
        end if
    end for
end sub

' The kind of list row idx is: "add" (Add a channel, New group), "country" (in search), "group" or "channel".
function rowKind(idx as Integer) as String
    if m.showAddRow and idx = 0 then return "add"
    if idx < rowsAbove() then return iifStr(m.activeGroupType = "favorites", "group", "country")
    return "channel"
end function

' The kind of row highlighted in the list.
function focusedRowKind() as String
    idx = m.channelList.itemFocused
    if idx = invalid then idx = 0
    return rowKind(idx)
end function

' Rows above the channels: the Add row and the matching countries, or the groups.
function rowsAbove() as Integer
    return m.shownCountries.Count() + iifInt(m.showAddRow, 1, 0)
end function

' The channel list has something to move to.
function listHasRows() as Boolean
    return m.shownCountries.Count() + m.shownChannels.Count() > 0 or m.showAddRow
end function

' Long lists get their rows in blocks of 40 as the highlight comes near them, so opening one stays quick.
sub resetRows()
    m.rowBlocks = []
    blocks = Int((m.shownChannels.Count() + 39) / 40)
    for b = 1 to blocks
        m.rowBlocks.Push(false)
    end for
    m.blocksLeft = blocks
end sub

' The rows from 40 before a channel to 80 after it are filled in.
' The blocks within a screen and a half of the row in view (about 15 ms a block on the Roku): a list opens with
' one, the next fills as the highlight comes near it. While a letter run steps through the list, only the rows a
' step shows: the rest fill once it stops (endLetterRun).
sub ensureRows(row as Integer)
    if m.blocksLeft = 0 then return
    first = row - 15
    last = row + 15
    if m.letterRun <> invalid
        first = row
        last = row + 8
    end if
    if first < 0 then first = 0
    if last > m.shownChannels.Count() - 1 then last = m.shownChannels.Count() - 1
    for b = Int(first / 40) to Int(last / 40)
        if not m.rowBlocks[b]
            m.rowBlocks[b] = true
            m.blocksLeft = m.blocksLeft - 1
            fillRows(b * 40, iifInt(b * 40 + 39 < m.shownChannels.Count(), b * 40 + 39, m.shownChannels.Count() - 1))
        end if
    end for
end sub

sub fillRows(first as Integer, last as Integer)
    above = rowsAbove()
    for i = first to last
        c = m.shownChannels[i]
        node = m.rowsRoot.getChild(above + i)
        k = ChannelKey(c)
        if not m.rowIndex.DoesExist(k) then m.rowIndex[k] = []
        m.rowIndex[k].Push(node)
        url = iifStr(c.tied = true, c.url, "")
        meta = metaOf(c)
        setChannelRow(node, c, i + 1, LocMeta(meta), markerFlags(k, url), true, url, meta)
    end for
end sub

' The country names came in after the details on screen were drawn with codes: draw them again.
sub showCountryNames()
    if m.current <> invalid
        showMetaLine(m.nowMeta, m.current)
        showMetaLine(m.infoMeta, m.current)
        showMetaLine(m.radioStageMeta, m.current)
    end if
    if m.rowBlocks = invalid then return
    above = rowsAbove()
    for b = 0 to m.rowBlocks.Count() - 1
        if m.rowBlocks[b]
            last = b * 40 + 39
            if last > m.shownChannels.Count() - 1 then last = m.shownChannels.Count() - 1
            for i = b * 40 to last
                m.rowsRoot.getChild(above + i).description = LocMeta(metaOf(m.shownChannels[i]))
            end for
        end if
    end for
end sub

' A country found by a search (ChannelItem), with its flag where the globe would be.
sub countryRow(node as Object, ct as Object)
    node.setFields({ title: ct.name, description: Loc("Country  ·  OK to open"), shortDescriptionLine2: "country", SDPosterUrl: flagUri(ct.code) })
end sub

' A group in the list of groups: its name and how many channels or stations it holds.
sub groupRow(node as Object, g as Object)
    count = countText(g.items.Count(), iifStr(g.radio, "1 station", "1 channel"), iifStr(g.radio, "{0} stations", "{0} channels"))
    node.setFields({ title: g.name, description: count, shortDescriptionLine2: "country|group", SDPosterUrl: "pkg:/images/ui/ic_star_white.png" })
end sub

' One channel or station row (ChannelItem): name, the line under it, number, logo, and its marks.
' The row's flag goes before the country its details start with (ChannelItem): a list row's details are its own
' (listRow), other rows' may start with something else (Stats: "Radio  ·  43 plays  ·  …").
' url: a favorite stream's row keeps its stream (markerFlags). All in one go: the list may be showing the row.
sub setChannelRow(node as Object, c as Object, num as Integer, desc as String, flags as String, listRow = false as Boolean, url = "" as String, meta = invalid as Dynamic)
    logo = ""
    if c.logo <> invalid then logo = c.logo
    if meta = invalid then meta = metaOf(c)
    code = metaCountry(meta)
    if code <> "" and not listRow
        first = desc.Split(MetaSep())[0]
        if first <> code and first <> countryName(code, false) then code = ""
    end if
    node.setFields({
        title: c.name, description: desc, shortDescriptionLine1: num.ToStr(), shortDescriptionLine2: flags
        HDPosterUrl: logo, SDPosterUrl: iifStr(code <> "", flagUri(code), ""), url: url
    })
end sub

' The keys shown follow the kind of row highlighted (itemFocused: currFocusRow moves on before it does).
sub onChannelItemFocused()
    refreshRowHints()
end sub

' The list's keys again when the kind of row highlighted changed (moving, or new rows under the highlight).
sub refreshRowHints()
    if m.channelList.hasFocus() and focusedRowKind() <> m.listRowKind then updateHints("list")
end sub

sub onChannelFocused()
    onChannelRowPassed()
    if m.blocksLeft > 0 then ensureRows(Int(m.channelList.currFocusRow) - rowsAbove())
end sub

' url: a favorite stream's row, marked playing only while that stream plays.
function markerFlags(k as String, url = "" as Dynamic) as String
    fav = m.favoriteKeys.DoesExist(k)
    if k = m.markedKey and (not hasText(url) or url = m.markedUrl) then return iifStr(fav, "fav|play", "play")
    return iifStr(fav, "fav", "")
end function

sub refreshMarker(k as String)
    if not m.rowIndex.DoesExist(k) then return
    for each node in m.rowIndex[k]
        setField(node, "shortDescriptionLine2", markerFlags(k, node.url))
    end for
end sub

sub markPlaying()
    m.markedKey = ChannelKey(m.current)
    m.markedUrl = ""
    if m.current <> invalid then m.markedUrl = m.current.url
end sub

sub refreshPlayingMarker()
    oldKey = m.markedKey
    oldUrl = m.markedUrl
    markPlaying()
    if oldKey = m.markedKey and oldUrl = m.markedUrl then return
    if oldKey <> invalid and oldKey <> m.markedKey then refreshMarker(oldKey)
    refreshMarker(m.markedKey)
end sub

' The message where the picture is: a text of the translations, or one already put together.
sub showPlayerStatus(msg as String)
    m.statusMsg = msg
    m.playerStatus.text = Loc(msg)
    m.playerStatus.visible = true
    if m.radioStage.visible then showRadioLogo()
end sub

' The message's top in full screen: in the middle for TV, below a station's clock for radio.
function fullStatusTop() as Integer
    return iifInt(m.current.isRadio = true, 760, 490)
end function

' The message where full screen shows it for what plays now; left alone when it's there already. For radio it is
' narrower, which leaves room beside it for the stream health in a bottom corner.
sub placeFullStatus()
    top = fullStatusTop()
    w = iifInt(m.current.isRadio = true, 560, 1000)
    x = 960 - Int(w / 2)
    moveNode(m.playerStatus, x, top)
    setField(m.playerStatus, "width", w)
end sub

' Surfing in full screen (UP / DOWN) starts over.
sub resetZap()
    m.zapDir = 0
    m.zapSkips = 0
end sub

sub hideInfoBar()
    setInfoBar(false)
    m.infoTimer.control = "stop"
end sub

' The player for what plays now: audio for radio, video for TV.
function activePlayer() as Object
    if m.current <> invalid and m.current.isRadio = true then return m.audioPlayer
    return m.videoPlayer
end function

' Favorites are what is in any of the groups (m.savedGroups), each once: m.favorites, m.favoriteKeys.
' A star after the name of a favorite (of the stream, for a channel with several).
function favMark(c as Object) as String
    return iifStr(isFavorited(c), "   ★", "")
end function

function isFavorited(c as Object) as Boolean
    if not m.favoriteKeys.DoesExist(ChannelKey(c)) then return false
    return FavoriteIn(m.favorites, favoriteEntry(c))
end function

' What a favorite saves: the stream playing of a channel with several (each of them can be a favorite), with
' that stream's name and details; otherwise the channel.
function favoriteEntry(c as Object) as Object
    ' Played before its channel's list was loaded (resumed, from Recent): its stream in today's list, if there.
    ' A channel saved whole is left as it is, so it can still be removed.
    if c.tied <> true and c.streams = invalid and not FavoriteIn(m.favorites, c)
        g = groupFor(c)
        at = streamIndex(g, c.url)
        if streamCount(g) > 1 and at >= 0 then c = withStream(g, at)
    end if
    if not showsStream(c) then return c
    s = c.streams[c.streamAt]
    out = CompactChannel(c)
    ExpandChannel(out)
    out.tied = true
    ' Named as in the stream list ("PBS KQED", "PBS East"), so two of a channel's streams can be told apart.
    if hasText(s.label)
        if Left(s.label, Len(c.name)) = c.name then out.name = s.label else out.name = c.name + " " + s.label
    end if
    middle = ["Stream " + (c.streamAt + 1).ToStr() + " of " + c.streams.Count().ToStr()]
    if hasText(s.quality) then middle.Push(s.quality)
    out.meta = M3uMeta(metaCountry(metaOf(c)), out.group, middle, s.geo = true)
    return out
end function

' Saves what plays, failed streams and full screen a few seconds later, once: changing channels quickly
' then writes the registry once instead of on every channel.
sub queueSave(what as String)
    m.pendingSaves[what] = true
    m.saveTimer.control = "stop"
    m.saveTimer.control = "start"
end sub

sub flushSaves()
    m.saveTimer.control = "stop"
    p = m.pendingSaves
    m.pendingSaves = {}
    ok = true
    if p.playback = true and m.savedPlay <> invalid
        if SavePlayback(m.savedPlay, m.recents, m.stats)
            m.watchDirtyMins = 0
        else
            ok = false
        end if
    end if
    if p.failed = true and not SaveFailed(m.failed) then ok = false
    if p.lastFull = true and not SaveSetting("lastFull", iifStr(m.fullscreen, "on", "off")) then ok = false
    autoSaved(ok)
end sub

' Playing ends (the sleep timer, leaving the app): what still waits to be saved is saved now.
sub saveAllPending()
    flushSaves()
    if m.watchDirtyMins > 0 then saveWatchTime()
end sub

' Saving on its own (not asked for): a full registry is said once, not on every channel.
sub autoSaved(ok as Boolean)
    if ok or m.saveWarned then return
    m.saveWarned = true
    savedOk(false)
end sub

function savedOk(ok as Boolean) as Boolean
    if not ok then showToast(Loc("Could not save. Check available storage."))
    return ok
end function

' Adds what the groups pop-up is about (a favoriteEntry) to a group, or takes it out.
sub toggleFavorite(c as Object, at as Integer)
    groups = CopyGroups(m.savedGroups)
    res = ToggleFavoriteList(groups[at].items, c)
    groups[at].items = res.list
    if not saveNewGroups(groups) then return
    showToast(LocF(iifStr(res.added, "Added to {0}", "Removed from {0}"), [groups[at].name]))
    groupChanged(at, c)
end sub

sub focusChannelList()
    focusArea("list", m.channelList)
end sub

sub focusMenuList()
    ' Going to the menu while a list loads keeps the highlight there.
    m.focusListWhenLoaded = false
    focusArea("menu", m.menuList)
    resortGroup()
end sub

sub focusChipBar()
    if not m.chipBar.visible or m.chips.Count() = 0 then return
    focusArea("chips", m.fsFocus)
end sub

' The list, the menu or the filters takes the highlight; the menu shows only with its own.
sub focusArea(where as String, node as Object)
    m.modeBtnFocus = 0
    syncCovered()
    m.chipBarFocused = (where = "chips")
    m.menuExpanded = (where = "menu")
    updateModeButtons()
    updateChipStyles()
    ' Laid out again only when the menu comes or goes, or full screen moved the player.
    if m.browseLayout = invalid or m.browseLayout <> m.menuExpanded then applyBrowseLayout()
    node.setFocus(true)
    updateHints(where)
    ' The highlight has left the list: one that waited for it is made again.
    if where <> "list" then syncPrime()
end sub

' The TV / Radio switch takes the highlight, on the mode in use.
sub focusModeSwitch()
    m.modeBtnFocus = iifInt(m.radioMode, 2, 1)
    m.fsFocus.setFocus(true)
    updateModeButtons()
    updateHints("mode")
end sub

' ------------------------------------------------------------------ playback

sub onChannelSelected()
    if overlayOpen() then return
    idx = m.channelList.itemSelected
    if idx < 0 then return

    kind = rowKind(idx)
    if kind = "add"
        if m.activeGroupType = "favorites" then askGroupName(-1) else openAddCustomDialog()
        return
    else if kind = "group"
        openSavedGroup(modeGroups(m.radioMode)[idx - 1])
        return
    else if kind = "country"
        ct = m.shownCountries[idx - iifInt(m.showAddRow, 1, 0)]
        m.focusListWhenLoaded = true
        openCountry(ct.code, ct.name)
        if m.focusListWhenLoaded then waitOnFilters()
        return
    end if

    chIdx = idx - rowsAbove()
    if chIdx < 0 or chIdx >= m.shownChannels.Count() then return
    c = m.shownChannels[chIdx]
    cancelRandom()
    g = groupFor(c)
    if sameChannel(c, m.current)
        enterFullscreen()
    else if streamCount(g) > 1 and not (c.tied = true and streamIndex(g, c.url) >= 0)
        openStreamChoices(m.shownChannels, chIdx)
    else
        m.randomMode = false
        resetZap()
        playChannel(m.shownChannels, chIdx, false)
    end if
end sub

' streamAt: which of the channel's streams (-1: the one played last, else the first that works).
sub playChannel(list as Object, idx as Integer, goFullscreen as Boolean, randomPick = false as Boolean, streamAt = -1 as Integer)
    if list = invalid or idx < 0 or idx >= list.Count() then return
    if not randomPick then cancelRandom()
    m.playRecorded = false
    m.playCounted = false
    m.reloads = []
    nextCh = chosenStream(list[idx], streamAt)
    m.triedStreams = NewKeySet()
    m.triedStreams[nextCh.url] = true
    m.playingSince = invalid
    if not sameChannel(m.current, nextCh)
        ' The options are about the channel left.
        closeOptions()
        ' One that never played (offline, passed over) is no previous channel.
        if m.current <> invalid and m.channelPlayed
            m.prevChannel = m.current
            m.prevPlaylist = m.playlist
            m.prevPlayIndex = m.playIndex
            m.prevSurfGone = m.surfGone
        end if
        m.channelPlayed = false
    end if
    m.playlist = list
    m.playIndex = idx
    m.surfGone = invalid
    m.current = nextCh
    m.streamFailed = false
    m.sleepEnded = false
    m.health = newHealth()
    forgetSong()

    m.nowName.text = nextCh.name
    showMetaLine(m.nowMeta, nextCh)
    showWatched()
    ' The player isn't stopped first: new content replaces what plays (stopping a playing video holds the
    ' screen almost half a second on the Roku). startCurrentStream stops the other player.
    startCurrentStream()
    syncHealth()

    refreshPlayingMarker()
    if goFullscreen and not m.fullscreen
        enterFullscreen()
    else
        updateRadioStage()
        if m.fullscreen
            placeFullStatus()
            showInfoBar()
        end if
    end if
    ' Full screen hides the list's keys: they're set again on the way back.
    if not m.fullscreen then updateHints(iifStr(m.channelList.hasFocus(), "list", "menu"))
end sub

sub resetPlaylistLinks()
    m.playlistLinks = NewKeySet()
    m.playlistOrder = []
end sub

sub rememberPlaylist(link as String, info as Object)
    if not info.hls and info.url = "" then return
    if not m.playlistLinks.DoesExist(link)
        if m.playlistOrder.Count() >= 32 then m.playlistLinks.Delete(m.playlistOrder.Shift())
        m.playlistOrder.Push(link)
    end if
    m.playlistLinks[link] = info
end sub

' Loads m.current in the player, the first time and after a stall.
sub startCurrentStream(info = invalid as Dynamic)
    trackWatch(false)
    nextCh = m.current
    showPlayerStatus("Loading...")
    waitForStream(true)
    ' The stream before may have stood still for a while: this one is watched once it plays.
    m.freezeTimer.control = "stop"
    ' Until this channel's stream is handed to the player, the player still holds the one before.
    m.loaded = invalid

    ' A playlist link is read first: the stream in it plays.
    link = nextCh.url
    hls = false
    if isPlaylistLink(link)
        if info = invalid then info = m.playlistLinks[link]
        if info = invalid
            ' Nothing else plays while the link is read, and the time a stream gets to load only starts once it
            ' is: reading has a limit of its own, which can be the longer of the two.
            stopPlayers()
            waitForStream(false)
            startFetch("resolve", link, { headers: streamHeaders(nextCh) })
            return
        end if
        hls = info.hls
        if info.url <> "" then link = info.url
    end if
    format = streamKind(nextCh, link, hls)
    m.loaded = { link: link, kind: format, sure: hls or linkEnding(link) = "m3u8" }

    content = CreateObject("roSGNode", "ContentNode")
    content.url = link
    content.title = nextCh.name
    content.live = true
    ' The quality chosen for this channel: no higher than that level.
    if m.quality.url = nextCh.url and m.quality.kbps > 0 then content.MaxBandwidth = m.quality.kbps

    content.streamFormat = format
    if nextCh.isRadio = true
        stopPlayer(m.videoPlayer)
        m.videoPlayer.visible = false
        m.audioPlayer.content = content
        applyPreviewAudioState()
        m.audioPlayer.control = "play"
    else
        stopPlayer(m.audioPlayer)
        m.videoPlayer.visible = true
        ' Before the content: after it, the player fails without trying.
        m.videoPlayer.setHttpAgent(streamAgent(nextCh))
        m.videoPlayer.content = content
        applyPreviewAudioState()
        m.videoPlayer.control = "play"
    end if
end sub

' A player that plays or loads something is stopped; one already idle isn't asked again.
sub stopPlayer(player as Object)
    st = player.state
    if st <> "none" and st <> "stopped" and st <> "finished" and st <> "error" then player.control = "stop"
end sub

sub stopPlayers()
    stopPlayer(m.videoPlayer)
    stopPlayer(m.audioPlayer)
end sub

' A fresh agent for each stream: headers set any other way are also sent with the next one's requests.
function streamAgent(c as Object) as Object
    agent = CreateObject("roHttpAgent")
    AddHeaders(agent, streamHeaders(c))
    return agent
end function

function streamHeaders(c as Object) as Object
    out = {}
    if hasText(c.userAgent) then out["User-Agent"] = c.userAgent
    if hasText(c.referrer) then out["Referer"] = c.referrer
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
    reloadOrFail()
end sub

' A stream that played and stopped is reloaded, three times in three minutes at most; then it has failed.
sub reloadOrFail()
    stopPlayers()
    m.gaveUp = true
    handlePlayerState("error")
    m.gaveUp = false
end sub

' While a stream plays: a position that stands still 8 seconds is a frozen stream (the player still says it
' plays), as in the Android app. Checked every 2 seconds, only while playing.
sub onFreezeTick()
    p = activePlayer()
    if m.current = invalid or m.sleepEnded or p.state <> "playing"
        m.freezeTimer.control = "stop"
        return
    end if
    if frozenFor(p.position, m.freezeTimer.duration) >= 8
        m.freezeTimer.control = "stop"
        m.frozen = { pos: -1.0, secs: 0.0 }
        reloadOrFail()
    end if
end sub

' How long the playing position has stood still, given the one now and the seconds since the last look.
function frozenFor(now as Float, gap as Float) as Float
    if Abs(now - m.frozen.pos) > 0.2
        m.frozen = { pos: now, secs: 0.0 }
    else
        m.frozen.secs = m.frozen.secs + gap
    end if
    return m.frozen.secs
end function

' A stream that has played often only stalls for a moment: up to 3 reloads within 3 minutes.
function takeReload(now as Integer) as Boolean
    while m.reloads.Count() > 0 and now - m.reloads[0] >= 180
        m.reloads.Shift()
    end while
    if m.reloads.Count() >= 3 then return false
    m.reloads.Push(now)
    return true
end function

' A link's path in lower case, without its query or fragment.
function linkPath(url as String) as String
    u = LCase(url)
    q = Instr(1, u, "?")
    if q > 0 then u = Left(u, q - 1)
    h = Instr(1, u, "#")
    if h > 0 then u = Left(u, h - 1)
    return u
end function

' What a link's path ends with after its last dot, in lower case ("m3u8", "mp3"), or "" when its last part has
' none. The dots of the server's name and what follows "?" or "#" don't count.
function linkEnding(url as String) as String
    found = CreateObject("roRegex", "^https?://[^/]+/(?:.*/)?[^/]*\.([a-z0-9]+)$", "").Match(linkPath(url))
    if found.Count() < 2 then return ""
    return found[1]
end function

' A link to a playlist of streams (.m3u, .pls) rather than to a stream (.m3u8 is HLS).
function isPlaylistLink(url as String) as Boolean
    e = linkEnding(url)
    return e = "m3u" or e = "pls"
end function

' The kind of stream to tell the Roku's player. A playlist link that was read says it itself; else the address or
' the radio directory does. "" tells none, and the Roku goes by what the stream sends: for a station nothing is
' known of, and for a stream the player turned down as the kind first told (anotherKind).
function streamKind(c as Object, link as String, hls as Boolean) as String
    if hls then return "hls"
    if m.untold.DoesExist(link) then return ""
    if c.isRadio = true then return guessAudioFormat(link, c.codec)
    return guessVideoFormat(link)
end function

' A stream the Roku's player turned down before any of it played may only be of another kind than was told: a
' file where a playlist was expected, a playlist behind an address that doesn't end in ".m3u8", a playlist or an
' MP4 listed as MP3. It is loaded once more with no kind told, and its address is remembered while WorldTV runs, so
' later starts tell none at once; when it fails that way too, whatever the reason, it is no longer remembered.
' Only where telling none can help: not the kinds the Roku has to be told (FLAC, DASH...), not an address that
' says it is HLS or a playlist link that couldn't be read, not after an HTTP error or a timeout (the Roku's -1 and
' -2), not when WorldTV gave up itself, and never a stream that has played. Returns whether it was loaded again.
function anotherKind(st as String) as Boolean
    was = m.loaded
    if was = invalid or m.playRecorded then return false
    if was.kind = ""
        m.untold.Delete(was.link)
        return false
    end if
    if was.sure or m.gaveUp or isPlaylistLink(was.link) then return false
    if was.kind <> "hls" and was.kind <> "mp3" and was.kind <> "aac" then return false
    ' An end told with no error has no code of its own: the player may still hold the one before's.
    if st = "error"
        code = activePlayer().errorCode
        if code = -1 or code = -2 then return false
    end if
    if m.untold.Count() >= 64 then m.untold = NewKeySet()
    m.untold[was.link] = true
    startCurrentStream()
    return true
end function

' Whether a player's report isn't the playing channel's own, to be left out: a failure's second telling (toldTwice,
' by the report itself: read a moment late, the player's state can be another), or anything told while the channel's
' playlist link is still read, when the player holds nothing of it yet.
function notItsOwn(player as String, ev as Dynamic, st as String) as Boolean
    told = st
    if ev <> invalid then told = ev.getData()
    if toldTwice(player, told) then return true
    return m.current <> invalid and m.loaded = invalid
end function

' The Roku tells a failure twice: "error", then "finished" 2 to 40 ms later. By then the next stream may have been
' started (another stream of the channel, the next channel, a random one), and the second report was taken for it:
' it was passed over untried and marked as failing. Returns whether st is that second report, to be left out: a
' failure told right after an "error", with nothing in between (a stream started after a failure always tells
' "buffering" first). A failure the Roku tells with "finished" alone (a stream that isn't of the kind told) has no
' "error" before it.
function toldTwice(player as String, st as String) as Boolean
    again = m.failureTold[player] = true and (st = "finished" or st = "error")
    m.failureTold[player] = (st = "error" and not again)
    return again
end function

' What the link ends with says the format. A Smooth Streaming server also serves HLS and DASH from the same
' folder (".isml/hls/x.m3u8", ".ism/manifest(format=mpd-time-csf)"): told it's Smooth, the Roku's player crashes.
function guessVideoFormat(url as String) as String
    u = linkPath(url)
    e = linkEnding(url)
    if e = "mpd" or Instr(1, u, ".mpd/") > 0 or Instr(1, u, "format=mpd") > 0 then return "dash"
    ' Files: QuickTime's and MPEG-4's play as "mp4", WebM as "mkv" (told "hls", the Roku turns them down).
    if e = "mp4" or e = "m4v" or e = "mov" then return "mp4"
    if e = "mkv" or e = "webm" then return "mkv"
    if Right(u, 13) = ".ism/manifest" or Right(u, 14) = ".isml/manifest" then return "ism"
    return "hls"
end function

' A station's kind: by what its address ends with (a server's name or a query with ".aac" in it says nothing), then
' by the directory's codec. "" when neither says: told "mp3", the Roku plays MP3 alone (it waits for good on AAC and
' ends a playlist or an MP4 at once), while told nothing it plays MP3, AAC, MP4, WAV and HLS alike; told "aac" too,
' so an ".mp3" the directory lists as AAC is told as that. FLAC has to be told. (Measured on a Streaming Stick Plus,
' 2026-12-27.)
function guessAudioFormat(url as String, codec = "" as Dynamic) as String
    e = linkEnding(url)
    c = ""
    if IsStr(codec) then c = LCase(codec)
    if e = "m3u8" then return "hls"
    if e = "aac" or e = "flac" or e = "wma" then return e
    if Instr(1, c, "aac") > 0 then return "aac"
    if e = "mp3" then return e
    if c = "hls" or c = "flac" or c = "wma" or c = "mp3" then return c
    return ""
end function

' What a player's report is about. Reports can be read a moment late, all of a failure's at once: once the player
' has ended ("error", "finished"), each says itself what it tells, or "buffering" would be taken for the failure and
' the failure for the next stream's. While the player loads or plays, that is what counts: an older report is then
' about a stream already left.
function reportedState(player as Object, ev as Dynamic) as String
    st = player.state
    if ev <> invalid and (st = "error" or st = "finished") then return ev.getData()
    return st
end function

sub onVideoState(ev = invalid as Dynamic)
    st = reportedState(m.videoPlayer, ev)
    if notItsOwn("video", ev, st) then return
    if m.current = invalid or m.current.isRadio = true then return
    handlePlayerState(st)
end sub

sub onAudioState(ev = invalid as Dynamic)
    st = reportedState(m.audioPlayer, ev)
    if notItsOwn("audio", ev, st) then return
    if m.current = invalid or not (m.current.isRadio = true) then return
    handlePlayerState(st)
    ' The hint for * comes and goes with the sound.
    if m.channelList.hasFocus() then updateHints("list")
end sub

sub handlePlayerState(st as String)
    if m.sleepEnded then return
    trackWatch(st = "playing")
    if st = "buffering"
        m.streamFailed = false
        showPlayerStatus("Loading...")
        if not m.waiting then waitForStream(true)
    else if st = "playing"
        m.streamFailed = false
        waitForStream(false)
        m.playerStatus.visible = false
        if m.radioStage.visible then showRadioLogo()
        m.randomMode = false
        m.randomCandidates = []
        m.randomAttempts = 0
        resetZap()
        if m.playingSince = invalid then m.playingSince = nowEpoch()
        m.frozen = { pos: -1.0, secs: 0.0 }
        m.freezeTimer.control = "start"
        if MarkFailed(m.failed, m.current.url, false) then queueSave("failed")
        if not m.playRecorded
            m.playRecorded = true
            m.recents = AddRecentList(m.recents, m.current)
            ' Another stream of the channel is the same play.
            RecordChannelPlay(m.stats, m.current, m.playCounted <> true)
            showWatched()
            m.playCounted = true
            m.channelPlayed = true
            m.savedPlay = m.current
            queueSave("playback")
        end if
        if m.current.isRadio = true then startSong()
    else if st = "finished" and m.playRecorded and playedToEnd()
        ' Nothing is wrong with it and nothing follows: OK plays it again.
        m.streamFailed = true
        refreshInfoKeys()
        waitForStream(false)
        m.randomMode = false
        resetZap()
        showPlayerStatus("The stream has ended.")
    else if st = "error" or st = "finished"
        ' It was playing: loaded again first, whether it stalled, broke off or ended.
        if m.playRecorded and takeReload(nowEpoch())
            startCurrentStream()
            return
        end if
        if anotherKind(st) then return
        m.streamFailed = true
        refreshInfoKeys()
        waitForStream(false)
        if m.current <> invalid and MarkFailed(m.failed, m.current.url, true) then queueSave("failed")
        ' A channel with more streams goes on to the next one first, whichever way it is playing.
        if tryNextStream() then return
        if m.randomMode and m.randomAttempts < 15 and m.randomCandidates.Count() > 0
            m.randomAttempts = m.randomAttempts + 1
            showPlayerStatus("Stream offline. Trying another...")
            playRandomFromList(m.playlist)
            return
        end if
        skipBroken = (Setting("skipBrokenZap") = "on")
        if skipBroken and m.fullscreen and m.zapDir <> 0 and m.zapSkips < 10 and m.playlist.Count() > 1
            m.zapSkips = m.zapSkips + 1
            showPlayerStatus("Stream offline. Skipping to next...")
            zapChannel(m.zapDir, true)
            return
        end if
        m.randomMode = false
        resetZap()
        showPlayerStatus("This stream isn't working right now.")
    end if
end sub

' A link to a file (an MP3 or MP4), by what it ends with. HLS and DASH (.m3u8, .mpd) can be live.
function isFileLink(url as String) as Boolean
    e = linkEnding(url)
    return e <> "" and Instr(1, " mp3 mp4 m4a m4v aac ogg oga opus flac wav mkv mov webm ", " " + e + " ") > 0
end function

' A file of a known length that played to its end (an own link to an MP3 or MP4), unlike a live stream that broke
' off: the Roku can give that a length too, with the position near its end.
function playedToEnd() as Boolean
    player = activePlayer()
    ' The link that plays: the one in a playlist, when the channel's own is a playlist.
    if player.content = invalid or not isFileLink(player.content.url) then return false
    length = player.duration
    at = player.position
    if length = invalid or at = invalid or length <= 0 then return false
    return at >= length - 5
end function

' Count elapsed playback only. Each mode keeps its fraction of a minute across tunes.
sub resetWatchTime()
    m.watchRemainder = { tvMins: 0, radioMins: 0 }
    m.watchShares = NewKeySet()
    if m.watchClock <> invalid
        m.watchClock.Mark()
        m.watchTimer.control = "stop"
        scheduleWatchMinute()
    end if
end sub

sub trackWatch(playing as Boolean)
    if playing = (m.watchClock <> invalid) then return
    if playing
        m.watchField = iifStr(m.current.isRadio = true, "radioMins", "tvMins")
        ' When it stops, m.current may be the next channel already.
        m.watchKey = ChannelKey(m.current)
        m.watchClock = CreateObject("roTimespan")
        scheduleWatchMinute()
    else
        m.watchTimer.control = "stop"
        recordElapsedTime()
        m.watchClock = invalid
    end if
end sub

sub scheduleWatchMinute()
    m.watchTimer.duration = (60000 - m.watchRemainder[m.watchField]) / 1000.0
    m.watchTimer.control = "start"
end sub

sub onWatchTick()
    if m.watchClock = invalid then return
    recordElapsedTime()
    scheduleWatchMinute()
end sub

sub recordElapsedTime()
    field = m.watchField
    ms = m.watchClock.TotalMilliseconds()
    elapsed = m.watchRemainder[field] + ms
    m.watchClock.Mark()
    mins = Int(elapsed / 60000)
    m.watchRemainder[field] = elapsed mod 60000
    ' A channel's minutes are its own: the seconds left of the one before count for TV or Radio, not for this one.
    own = ms
    if m.watchShares.DoesExist(m.watchKey) then own = own + m.watchShares[m.watchKey]
    if m.watchShares.Count() >= 64 then m.watchShares = NewKeySet()
    m.watchShares[m.watchKey] = own mod 60000
    ownMins = Int(own / 60000)
    if mins = 0 and ownMins = 0 then return
    if mins > 0 then AddWatchMinutes(m.stats, field, mins, LocalDay())
    if ownMins > 0 then AddChannelMinutes(m.stats, m.watchKey, ownMins)
    showWatched()
    if m.statsOverlay.visible then showStatTimes()
    m.watchDirtyMins = m.watchDirtyMins + iifInt(mins > ownMins, mins, ownMins)
    if m.watchDirtyMins >= 5 then saveWatchTime()
end sub

sub saveWatchTime()
    ok = SaveStats(m.stats)
    autoSaved(ok)
    if ok then m.watchDirtyMins = 0
end sub

sub zapChannel(delta as Integer, continuing = false as Boolean)
    if m.playlist = invalid or m.playlist.Count() <= 1 then return
    m.zapDir = delta
    if not continuing then m.zapSkips = 0
    n = m.playlist.Count()
    nextIdx = ((m.playIndex + delta) mod n + n) mod n
    playInPlaylist(nextIdx, false)
end sub

' Another channel of the list surfed in, or the same again: the list stays the group's it was (relinkPlaylist).
sub playInPlaylist(idx as Integer, goFullscreen as Boolean)
    gone = m.surfGone
    playChannel(m.playlist, idx, goFullscreen)
    m.surfGone = gone
end sub

' What played before, when it is of the kind that plays now (TV or radio): a TV channel is no previous station.
function previousOfKind() as Dynamic
    p = m.prevChannel
    if p = invalid or m.current = invalid then return invalid
    ' Back on it already, from a channel that never played.
    if sameChannel(p, m.current) then return invalid
    if (p.isRadio = true) <> (m.current.isRadio = true) then return invalid
    return p
end function

sub switchToPrevious()
    if previousOfKind() = invalid
        ' Worded for what is playing: Radio mode can still be playing a TV channel.
        playingRadio = m.radioMode
        if m.current <> invalid then playingRadio = (m.current.isRadio = true)
        showToast(Loc(iifStr(playingRadio, "No previous station yet", "No previous channel yet")))
        return
    end if
    resetZap()
    if m.prevPlaylist <> invalid and m.prevPlayIndex >= 0 and m.prevPlayIndex < m.prevPlaylist.Count()
        ' (playChannel puts what plays now there.)
        gone = m.prevSurfGone
        playChannel(m.prevPlaylist, m.prevPlayIndex, m.fullscreen)
        m.surfGone = gone
    else
        playChannel([m.prevChannel], 0, m.fullscreen)
    end if
end sub

sub enterFullscreen()
    if m.current = invalid or m.fullscreen then return
    m.fullscreen = true
    queueSave("lastFull")
    applyPreviewAudioState()
    m.browseLayout = invalid
    m.playerBox.translation = [0, 0]
    m.playerBg.width = 1920
    m.playerBg.height = 1080
    m.videoPlayer.width = 1920
    m.videoPlayer.height = 1080
    placeFullStatus()
    updateRadioStage()
    m.fsSpan.Mark()
    m.fsFocus.setFocus(true)
    syncCovered()
    showInfoBar()
    syncHealth()
end sub

' Full screen, the lists to choose from, Stats and Settings are opaque and fill the screen: the lists and the
' background under them aren't drawn meanwhile. Called once the highlight has moved to one, and before it comes
' back to the lists (focusArea).
sub syncCovered()
    shown = not (m.fullscreen or m.countryOverlay.visible or m.statsOverlay.visible or m.settingsOverlay.visible)
    back = shown and m.browseGroup.visible <> true
    showNode(m.browseGroup, shown)
    showNode(m.rootBg, shown)
    if back then showWatched()
    syncPrime()
end sub

sub showNode(node as Object, shown as Boolean)
    setField(node, "visible", shown)
end sub

' Sets a node's field only when that changes it: setting it again would draw it again.
sub setField(node as Object, field as String, value as Dynamic)
    if node[field] <> value then node[field] = value
end sub

' Moves a node, only when it isn't there already.
sub moveNode(node as Object, x as Dynamic, y as Dynamic)
    at = node.translation
    if at[0] <> x or at[1] <> y then node.translation = [x, y]
end sub

sub exitFullscreen()
    if not m.fullscreen then return
    m.holdOkTimer.control = "stop"
    m.okDownInFs = false
    m.okHoldFired = false
    closeOptions()
    cancelRandom()
    m.fullscreen = false
    m.fromStats = false
    queueSave("lastFull")
    applyPreviewAudioState()
    resetZap()
    hideInfoBar()
    syncHealth()
    syncCovered()
    resortGroup()
    if not listHasRows()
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
    ' The playlist has a channel that the group no longer has.
    if m.surfGone <> invalid and groupShown() and i >= 0 and i < m.playlist.Count() then i = FavoriteAt(m.shownChannels, m.playlist[i])
    if i < 0 or i >= m.shownChannels.Count() or m.current = invalid then return
    if ChannelKey(m.shownChannels[i]) <> ChannelKey(m.current) then return
    ensureRows(i)
    m.channelList.jumpToItem = i + rowsAbove()
end sub

' What stopped (a failed stream, or the sleep timer) starts again. Returns whether it did.
function retryStopped() as Boolean
    if m.current = invalid or not (m.streamFailed or m.sleepEnded) then return false
    playInPlaylist(m.playIndex, m.fullscreen)
    return true
end function

sub onHoldOkTimer()
    if m.fullscreen and m.okDownInFs and not m.optionsOverlay.visible
        m.okHoldFired = true
        m.okDownInFs = false
        openOptions()
    end if
end sub

sub updateRadioStage()
    if m.current = invalid or not (m.current.isRadio = true)
        if m.radioStage.visible
            m.radioStage.visible = false
            updateRadioClock()
        end if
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
        m.radioStageMetaRow.visible = true
        placeStageSong()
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
        m.radioStageMetaRow.visible = false
        m.radioStageClock.visible = false
        m.radioStageSong.visible = false
    end if

    m.radioStageName.text = m.current.name + favMark(m.current)
    showMetaLine(m.radioStageMeta, m.current)
    logo = ""
    if m.current.logo <> invalid then logo = m.current.logo
    if m.radioLogo.uri <> logo then m.radioLogo.uri = logo
    showSongArt()
    showRadioLogo()
    updateRadioClock()
end sub

sub onRadioLogoStatus()
    showRadioLogo()
end sub

' The station's logo once it has loaded, as in the rows; the radio icon until then, and when it has none or it fails.
' In the preview a message (Loading, Paused) takes its place: there is no room for both. In full screen the song's
' cover takes it once loaded.
sub showRadioLogo()
    ready = (m.radioLogo.uri <> "" and m.radioLogo.loadStatus = "ready")
    shown = m.fullscreen or not m.playerStatus.visible
    art = (m.fullscreen and m.radioArt.uri <> "" and m.radioArt.loadStatus = "ready")
    showNode(m.radioLogoCard, shown)
    showNode(m.radioArt, art)
    showNode(m.radioLogo, shown and ready and not art)
    showNode(m.radioFallbackIcon, shown and not ready and not art)
end sub

' The cover the station sent with its song: loaded once, only in full screen, and let go with the song.
sub showSongArt()
    art = ""
    if IsStr(m.song.art) then art = m.song.art
    if art <> "" and art <> m.radioArt.uri and not m.fullscreen then art = ""
    if art = m.radioArt.uri then return
    m.radioArt.uri = art
    showRadioLogo()
end sub

sub updateRadioClock()
    if m.clockScheduled = true
        m.clockTimer.control = "stop"
        m.clockScheduled = false
    end if
    if not m.radioStage.visible or not m.radioStageClock.visible then return
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    clock = clockText(dt.GetHours(), dt.GetMinutes(), m.clock24 = true)
    leftMin = sleepMinutesLeft()
    if leftMin > 0 then clock = clock + MetaSep() + LocF("Sleep {0} min", [leftMin])
    if m.radioStageClock.text <> clock then m.radioStageClock.text = clock
    ' Again when the minute turns, while the radio screen shows.
    m.clockTimer.duration = 60 - dt.GetSeconds()
    m.clockTimer.control = "start"
    m.clockScheduled = true
end sub

' 9:05 PM, or 21:05 on a 24-hour clock.
function clockText(h as Integer, mn as Integer, is24 as Boolean) as String
    mm = Pad2(mn)
    if is24 then return Pad2(h) + ":" + mm
    h12 = h mod 12
    if h12 = 0 then h12 = 12
    return h12.ToStr() + ":" + mm + " " + Loc(iifStr(h < 12, "AM", "PM"))
end function

sub applyInfoDuration()
    applyTimerSetting(m.infoTimer, "infoSecs", 3)
end sub

sub applyStallSecs()
    applyTimerSetting(m.loadTimer, "stallSecs", 10)
end sub

' A timer as long as its setting says, or the default when the value is too short.
sub applyTimerSetting(timer as Object, key as String, minSecs as Integer)
    secs = Val(Setting(key))
    if secs < minSecs then secs = Val(SettingDefault(key))
    timer.duration = secs
end sub

sub showInfoBar()
    if m.current = invalid or not m.fullscreen then return
    numPrefix = ""
    if m.playlist.Count() > 1 then numPrefix = (m.playIndex + 1).ToStr() + "   "
    sleepTag = ""
    leftMin = sleepMinutesLeft()
    if leftMin > 0 then sleepTag = "    ·    " + LocF("Sleep {0} min", [leftMin])
    m.infoName.text = numPrefix + m.current.name + favMark(m.current) + sleepTag
    showMetaLine(m.infoMeta, m.current)
    showKeys(m.infoKeys, fullscreenKeys())
    setInfoBar(true)
    m.infoTimer.control = "stop"
    m.infoTimer.control = "start"
end sub

sub onInfoTimer()
    setInfoBar(false)
end sub

' The channel info in full screen, shown or put away. A station's stream health at the bottom is drawn in the same
' place, so it makes way meanwhile (veilHealth).
sub setInfoBar(shown as Boolean)
    showNode(m.infoBar, shown)
    veilHealth()
end sub

' ------------------------------------------------------------------ channels with several streams

function streamCount(c as Dynamic) as Integer
    if c = invalid then return 0
    if c.streams = invalid then return 1
    return c.streams.Count()
end function

' The same channel (a channel with several streams is the same whichever of them plays).
function sameChannel(a as Dynamic, b as Dynamic) as Boolean
    if a = invalid or b = invalid then return false
    if a.url = b.url then return true
    ' A saved stream is the channel's row (all of its streams), not another of its streams playing.
    if a.tied = true or b.tied = true
        t = a
        o = b
        if b.tied = true
            t = b
            o = a
        end if
        return o.tied <> true and o.streams <> invalid and o.streamAt = invalid and streamIndex(o, t.url) >= 0
    end if
    return (a.streams <> invalid or b.streams <> invalid) and ChannelKey(a) = ChannelKey(b)
end function

' Every list loaded now: the one on screen and those kept in memory (usually it is one of them: once is enough).
function loadedPools() as Object
    pools = []
    onScreen = false
    for each e in m.directoryCache
        pools.Push(e.items)
        if isListOf(e, m.rawFrom.req, m.rawFrom.param) then onScreen = true
    end for
    if not onScreen then pools.Unshift(m.rawCountryItems)
    return pools
end function

' Today's channel with all its streams, for one saved with only the stream played (favorites, recent, stats).
function groupFor(c as Object) as Object
    if c.streams <> invalid or c.isRadio = true then return c
    if m.groups = invalid
        m.groups = NewKeySet()
        for each pool in loadedPools()
            for each x in pool
                if x.streams <> invalid then m.groups[ChannelKey(x)] = x
            end for
        end for
    end if
    g = m.groups[ChannelKey(c)]
    if g = invalid then return c
    return g
end function

' The channel set to play one of its streams: that stream's link and headers on it, and which one it is.
function withStream(c as Object, at as Integer) as Object
    out = {}
    for each k in c
        out[k] = c[k]
    end for
    s = c.streams[at]
    out.url = s.url
    ReplaceHeaders(s, out)
    out.streamAt = at
    return out
end function

' Which stream to start on: the one asked for, else the one played last (recent, favorites), else the first
' that didn't fail, else the first.
function chosenStream(c as Object, at as Integer) as Object
    g = groupFor(c)
    n = streamCount(g)
    if n < 2 then return c
    if at >= n then at = -1
    dropExpiredFailed()
    ' A saved entry starts on its own stream; a row of today's list on the one played last.
    if at < 0 and c.streams = invalid then at = streamIndex(g, c.url)
    if at < 0
        last = lastStreamUrl(g)
        if last <> "" then at = streamIndex(g, last)
    end if
    if at < 0
        for i = 0 to n - 1
            if not m.failed.urls.DoesExist(g.streams[i].url)
                at = i
                exit for
            end if
        end for
    end if
    if at < 0 then at = 0
    return withStream(g, at)
end function

function streamIndex(c as Object, url as String) as Integer
    if c.streams = invalid then return -1
    for i = 0 to c.streams.Count() - 1
        if c.streams[i].url = url then return i
    end for
    return -1
end function

' The stream of this channel played last, from recent or favorites; "" when none.
function lastStreamUrl(c as Object) as String
    k = ChannelKey(c)
    for each list in [m.recents, m.favorites]
        for each x in list
            if ChannelKey(x) = k and streamIndex(c, x.url) >= 0 then return x.url
        end for
    end for
    return ""
end function

' Streams that failed longer ago than they are skipped for (Settings) get another chance: looked at where the
' failed streams are used, so no timer runs for it. Returns whether there were any.
function dropExpiredFailed() as Boolean
    if not DropExpired(m.failed, Val(Setting("skipFailedDays"))) then return false
    ' Saved, or a longer time chosen later would bring them back at the next start.
    queueSave("failed")
    return true
end function

' Every stream of a channel has failed (a channel with one stream: that one).
function channelFailed(c as Object) as Boolean
    if c.streams = invalid then return m.failed.urls.DoesExist(c.url)
    for each s in c.streams
        if not m.failed.urls.DoesExist(s.url) then return false
    end for
    return true
end function

function anyStreamIn(c as Object, urls as Object) as Boolean
    if c.streams = invalid then return urls.DoesExist(c.url)
    for each s in c.streams
        if urls.DoesExist(s.url) then return true
    end for
    return false
end function

' After a stream failed: the next one of the channel not tried yet (going round, those that didn't fail last time
' first). A stream that played a minute or more before failing makes the others worth trying again.
function tryNextStream() as Boolean
    c = m.current
    n = streamCount(c)
    if n < 2 or c.streamAt = invalid then return false
    if m.playingSince <> invalid and nowEpoch() - m.playingSince >= 60
        m.triedStreams = NewKeySet()
        m.triedStreams[c.url] = true
    end if
    m.playingSince = invalid
    pick = -1
    for pass = 0 to 1
        for k = 1 to n - 1
            i = (c.streamAt + k) mod n
            u = c.streams[i].url
            if not m.triedStreams.DoesExist(u) and (pass = 1 or not m.failed.urls.DoesExist(u))
                pick = i
                exit for
            end if
        end for
        if pick >= 0 then exit for
    end for
    if pick < 0 then return false
    switchStream(pick)
    showPlayerStatus(LocF("Trying backup stream {0} of {1}...", [pick + 1, n]))
    return true
end function

' Plays another stream of the channel playing, in the same place.
sub switchStream(at as Integer)
    m.current = withStream(m.current, at)
    m.triedStreams[m.current.url] = true
    m.reloads = []
    m.streamFailed = false
    m.playRecorded = false
    showMetaLine(m.nowMeta, m.current)
    refreshPlayingMarker()
    restartVideo()
    if m.fullscreen and m.infoBar.visible then showInfoBar()
end sub

' Both a stream change and a quality choice resume playback after the sleep timer.
sub restartVideo()
    if m.sleepEnded
        m.sleepEnded = false
        refreshInfoKeys()
    end if
    m.health = newHealth()
    m.videoPlayer.control = "stop"
    startCurrentStream()
    syncHealth()
end sub

' The details under the name while playing name the stream played, for a channel with several, after its country
' ("United States  ·  Stream 2 of 5  ·  East  ·  720p").
function showsStream(c as Object) as Boolean
    return streamCount(c) >= 2 and c.streamAt <> invalid
end function

' A details line under the name (preview, full-screen info): the channel's details, with its flag before them
' when they start with its country, as on Android. Nothing playing: empty.
sub showMetaLine(label as Object, c as Dynamic)
    text = ""
    uri = ""
    if c <> invalid
        text = playingMeta(c)
        uri = metaFlag(metaOf(c))
    end if
    label.text = text
    line = m.metaLines[label.id]
    shown = showIcon(line.flag, uri)
    if line.centered = true
        ' Centred with its flag (a LayoutGroup), which keeps a hidden flag's room and the gap after it: without a
        ' flag neither is there, so the text alone is centred (it stood 26 pixels to the right). A picture with
        ' no width takes its file's, so a hidden flag has no file either.
        if line.flagShown <> shown
            line.flagShown = shown
            line.flag.width = iifInt(shown, line.flagWidth, 0)
            if not shown then line.flag.uri = ""
            line.row.itemSpacings = [iifInt(shown, 12, 0)]
        end if
        shift = iifInt(shown, line.flagWidth + 12, 0)
        ' As wide as its text, cut short only past the line's width.
        label.width = 0
        if label.boundingRect().width > line.w - shift then label.width = line.w - shift
        return
    end if
    shift = iifInt(shown, line.flag.width + 12, 0)
    label.translation = [line.x + shift, label.translation[1]]
    label.width = line.w - shift
end sub

function playingMeta(c as Object) as String
    if not showsStream(c) then return LocMeta(metaOf(c))
    n = streamCount(c)
    text = LocF("Stream {0} of {1}", [c.streamAt + 1, n]) + MetaSep() + streamText(c.streams[c.streamAt], c.streamAt)
    code = metaCountry(metaOf(c))
    if code <> "" then text = countryName(code, false) + MetaSep() + text
    return text
end function

' A stream as the list of streams shows it: its label and quality, or its number.
function streamText(s as Object, at as Integer) as String
    parts = []
    if hasText(s.label) then parts.Push(s.label)
    if hasText(s.quality) then parts.Push(s.quality)
    if s.geo = true then parts.Push(Loc("Region-locked"))
    if parts.Count() = 0 then return LocF("Stream {0}", [at + 1])
    return parts.Join(MetaSep())
end function

' ------------------------------------------------------------------ random

' Picks from the list on screen, so the search and filters in use count.
sub triggerRandom()
    if m.shownChannels.Count() = 0
        showToast(noneFoundText())
        return
    end if
    cancelRandom()
    m.randomAttempts = 0
    dropExpiredFailed()
    for i = 0 to m.shownChannels.Count() - 1
        if not channelFailed(m.shownChannels[i]) then m.randomCandidates.Push(i)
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

' A keyboard to type in, with its first button to go ahead and its second to cancel.
function openKeyboard(title as String, okLabel as String, onButton as String, onClosed as String, text = "" as String) as Object
    dlg = CreateObject("roSGNode", "StandardKeyboardDialog")
    dlg.title = title
    dlg.text = text
    dlg.buttons = [okLabel, Loc("Cancel")]
    dlg.observeField("buttonSelected", onButton)
    dlg.observeField("wasClosed", onClosed)
    m.top.dialog = dlg
    return dlg
end function

' What a search looks through: countries too, unless a country or category is chosen in the filters.
function searchTitle() as String
    if filtersNarrow() then return iifStr(m.radioMode, "Search radio stations", "Search TV channels")
    return iifStr(m.radioMode, "Search countries & radio stations", "Search countries & TV channels")
end function

sub openSearchDialog()
    m.searchDialog = openKeyboard(Loc(searchTitle()), Loc("Search"), "onSearchDialogButton", "onSearchDialogClosed")
end sub

sub onSearchDialogClosed(event as Object)
    if m.searchDialog <> invalid and not event.getRoSGNode().isSameNode(m.searchDialog) then return
    m.searchDialog = invalid
    m.top.dialog = invalid
    if not overlayOpen() and not m.channelList.hasFocus() then focusBrowse()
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
    m.focusListWhenLoaded = true
    m.searchLanguageFailed = false
    m.directoryResults = []
    m.searchQuery = q
    m.searchLocalMatches = []
    m.searchWait = ""
    m.activeGroupType = "search"
    m.activeGroupKey = "search:search"
    updateMenuActiveState()
    buildFilters()
    m.listTitle.text = Chr(34) + q + Chr(34)

    ' 1. Match countries (codes, aliases like uk/usa/holland/turkey, and accent-folded names), and below a whole
    ' category by its name: not while a country or category is chosen in the filters, which search keeps to.
    narrowed = filtersNarrow()
    m.searchCountriesMatched = []
    if not narrowed then m.searchCountriesMatched = SearchCountries(modeCountries(), q)

    ' 2. Channels or stations by name and details: favorites, recents and customs, and on TV the country list loaded
    ' (the radio directory searches itself). The TV broadcast language's addresses filter them (the search is
    ' filtered again when they come).
    pools = [m.favorites, m.recents, m.customs]
    if not m.radioMode
        ensureTvLangIndex()
        pools.Unshift(m.countryAllChannels)
    end if
    fq = FoldSearchText(q)
    matches = []
    for each pool in pools
        for each c in pool
            if (c.isRadio = true) = m.radioMode
                if c.searchName = invalid then c.searchName = FoldSearchText(c.name)
                if c.searchMeta = invalid then c.searchMeta = FoldSearchText(c.meta)
                if Instr(1, c.searchName, fq) > 0 or Instr(1, c.searchMeta, fq) > 0 then matches.Push(c)
            end if
        end for
    end for
    m.searchLocalMatches = matches

    if m.radioMode
        ' Matching countries and saved stations show at once, while the directory's stations load.
        m.searchWait = "directory"
        renderDirectoryResults()
        focusShownList()
        ' The directory itself keeps to the country chosen (a line apart: a search has no line breaks).
        param = q
        if browseCountry() <> "ALL" then param = q + SearchSep() + browseCountry()
        startFetch("radio_search", param)
        return
    end if

    ' If query matches a TV category name, also fetch that iptv-org category live!
    matchedCat = ""
    if not narrowed then catsToMatch = m.tvCategories else catsToMatch = []
    for each cat in catsToMatch
        if FoldSearchText(cat.name) = fq or cat.id = fq
            matchedCat = cat.id
            exit for
        end if
    end for
    if matchedCat <> ""
        m.searchWait = "category"
        m.searchCat = matchedCat
        renderDirectoryResults()
        startFetch("tv_category", matchedCat)
        return
    end if

    if not narrowed then m.searchWait = "nothing"
    renderDirectoryResults()
    focusShownList()
    if m.focusListWhenLoaded then focusBrowse()
end sub

' ------------------------------------------------------------------ My channels / My stations

sub openAddCustomDialog()
    m.addStep = 1
    m.addPendingName = ""
    m.addDialog = openKeyboard(Loc(iifStr(m.radioMode, "Step 1 of 2: Station name", "Step 1 of 2: Channel name")), Loc("Next"), "onAddDialogButton", "onAddDialogClosed")
end sub

sub onAddDialogClosed(event as Object)
    if m.addStep = 0 or m.addDialog = invalid then return
    if event <> invalid and event.getRoSGNode() <> invalid and not event.getRoSGNode().isSameNode(m.addDialog) then return
    m.addDialog = invalid
    m.addStep = 0
    m.top.dialog = invalid
    leaveAddDialog()
end sub

' The keyboard closed: back to what it opened over, the drawer or the list.
sub leaveAddDialog()
    if m.optionsOverlay.visible then m.optionsList.setFocus(true) else focusUnder()
end sub

sub onAddDialogButton()
    dlg = m.addDialog
    if dlg = invalid then return
    btn = dlg.buttonSelected
    val = dlg.text.Trim()
    if m.addStep = 2 then val = customLink(val)
    dlg.unobserveField("buttonSelected")
    dlg.unobserveField("wasClosed")
    m.addDialog = invalid
    m.top.dialog = invalid

    ' Step 3 is a group's name (askGroupName).
    if btn <> 0 or (val = "" and m.addStep <> 3)
        m.addStep = 0
        leaveAddDialog()
        return
    end if

    if m.addStep = 3
        m.addStep = 0
        nameGroup(val)
        return
    end if

    if m.addStep = 1
        m.addPendingName = val
        m.addStep = 2
        m.addDialog = openKeyboard(Loc("Step 2 of 2: Stream URL (https://...)"), Loc("Save"), "onAddDialogButton", "onAddDialogClosed", "https://")
        return
    end if

    ' Step 2: save custom channel/station
    m.addStep = 0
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
    openGroup("customs", "customs", customsTitle())
    focusChannelList()
end sub

' The stream link typed in, with https:// when it has no scheme; "" when nothing was typed after it.
function customLink(typed as String) as String
    t = typed.Trim()
    lower = LCase(t)
    if lower = "" or lower = "https://" or lower = "http://" then return ""
    if Left(lower, 7) <> "http://" and Left(lower, 8) <> "https://" then t = "https://" + t
    return t
end function

' ------------------------------------------------------------------ Fast Countries A-Z Picker

' The list to choose from for a country ("browse"), category, language or a setting with more than two values.
' keep: ids of the choices to start on, the first one shown wins (a list counted again keeps its place); without
' them, the one in use.
sub openCountryPicker(mode as String, keep = invalid as Dynamic)
    m.countryPickerMode = mode
    m.pickerWaits = false
    if primeOnly() then m.pickerPrime = pickerPrimeKey()
    m.countryPickerItems = []
    current = ""
    if mode = "browse"
        m.countryOverlayTitle.text = Loc(iifStr(m.radioMode, "Radio Countries (A-Z)", "TV Countries (A-Z)"))
        current = browseCountry()
        askCountries()
        counts = tvCounts("browse")
        ' The row it stays on, also when it isn't prime time there any more.
        kept = ""
        if keep <> invalid and keep.Count() > 0 then kept = keep[0]
        allMeta = Loc("Worldwide")
        ' Its count in place of "Worldwide" when known, as the other rows have theirs.
        if counts <> invalid and counts.all >= 0 then allMeta = counts.all.ToStr()
        addPickerItem("ALL", "ALL", Loc("All countries"), allMeta)
        for each c in primeCountries(modeCountries(), kept)
            if counts = invalid
                addPickerItem(c.code, c.code, c.name, "")
            else
                n = countOf(counts.counts, c.code)
                if n > 0 or UCase(c.code) = UCase(current) or c.code = kept then addPickerItem(c.code, c.code, c.name, n.ToStr())
            end if
        end for
    else if mode = "category"
        m.countryOverlayTitle.text = Loc(iifStr(m.radioMode, "Genre", "Category"))
        current = browseCategory()
        addCategoryItems(current)
    else if mode = "broadcastLang"
        m.countryOverlayTitle.text = Loc("Broadcast language")
        current = Setting("broadcastLang")
        counts = languageCounts()
        for each l in BroadcastLanguages()
            n = invalid
            if counts <> invalid then n = counts[l.code]
            if counts = invalid or (n <> invalid and n > 0) or l.code = "any" or l.code = current
                meta = ""
                if counts <> invalid and n = invalid and l.code <> "any" then n = 0
                if n <> invalid and n >= 0 then meta = n.ToStr()
                addPickerItem(l.code, iifStr(l.code = "any", "ALL", UCase(l.code)), iifStr(l.code = "any", Loc("All languages"), Loc(l.label)), meta)
            end if
        end for
    else
        m.countryOverlayTitle.text = settingTitle(mode)
        current = settingValue(mode)
        for each v in settingChoices(mode)
            addPickerItem(v[0], "", v[1], "")
        end for
    end if

    ' Countries, categories and languages: A-Z under their "All …" row, with letter jumps. Setting choices keep
    ' their order and have none.
    m.pickerLetters = (mode = "browse" or mode = "category" or mode = "broadcastLang")
    m.countryPickerMinIdx = m.countryPickerItems.Count()
    if m.pickerLetters and m.countryPickerItems.Count() > 1
        first = m.countryPickerItems[0]
        m.countryPickerItems.Delete(0)
        m.countryPickerItems = SortedByName(m.countryPickerItems, "title")
        m.countryPickerItems.Unshift(first)
        m.countryPickerMinIdx = AlphaStart(m.countryPickerItems, 1)
    end if

    icon = "ic_settings"
    if mode = "browse" or mode = "broadcastLang" or mode = "lang" then icon = "ic_globe"
    if mode = "category" then icon = "ic_search"
    m.top.findNode("countryOverlayIcon").uri = "pkg:/images/ui/" + icon + ".png"

    m.countryLetterBadge.visible = false
    if m.pickerLetters
        keys = [keyHint("leftright or hold updown", "Jump by letter"), keyHint("ok", "Select"), keyHint("back", "Close")]
    else
        keys = [keyHint("ok", "Select"), keyHint("left or back", "Close")]
    end if
    showKeys(m.top.findNode("pickerKeys"), keys)

    rootNode = CreateObject("roSGNode", "ContentNode")
    focusIdx = 0
    keepAt = {}
    if keep = invalid then keep = []
    for k = keep.Count() - 1 to 0 step -1
        keepAt[keep[k]] = k
    end for
    best = keep.Count()
    currentIdx = 0
    for i = 0 to m.countryPickerItems.Count() - 1
        it = m.countryPickerItems[i]
        node = rootNode.CreateChild("ContentNode")
        node.title = it.title
        node.shortDescriptionLine1 = it.code
        if mode = "browse" then node.SDPosterUrl = flagUri(it.code)
        if mode = "healthCorner" then node.SDPosterUrl = cornerIcon(it.id)
        node.description = it.meta
        if UCase(it.id) = UCase(current)
            node.shortDescriptionLine2 = "selected"
            currentIdx = i
        end if
        rank = keepAt[it.id]
        if rank <> invalid and rank < best
            best = rank
            focusIdx = i
        end if
    end for
    if best = keep.Count() then focusIdx = currentIdx
    m.countryPickerList.content = rootNode
    m.countryOverlay.visible = true
    m.countryPickerList.setFocus(true)
    m.countryPickerList.jumpToItem = focusIdx
    syncCovered()
end sub

sub addPickerItem(id as String, code as String, title as String, meta as String)
    m.countryPickerItems.Push({ id: id, code: code, title: title, meta: meta })
end sub

' Categories or genres with how many channels each would list. Worldwide the counts aren't known beforehand.
sub addCategoryItems(current as String)
    country = browseCountry()
    counted = false
    meta = ""
    counts = {}
    if country = "ALL" and not m.radioMode
        ' Worldwide the TV counts come from the catalog.
        t = tvCounts("category")
        if t <> invalid
            counted = true
            counts = t.counts
            if t.all >= 0 then meta = t.all.ToStr()
        end if
    else if country <> "ALL"
        kept = categoryCounts()
        counted = kept.known
        if counted then meta = kept.all.ToStr()
        counts = kept.counts
    end if

    addPickerItem("any", "", allCategoriesLabel(), meta)
    for each c in modeCategories()
        n = countOf(counts, c.id)
        if not counted
            addPickerItem(c.id, "", Loc(c.name), "")
        else if n > 0 or c.id = current
            addPickerItem(c.id, "", Loc(c.name), n.ToStr())
        end if
    end for
end sub

' How many channels or stations the country's list has with the other filters (all), and per category or genre (counts).
function categoryCounts() as Object
    key = countsKey("category")
    kept = m.keptCounts.category
    if kept <> invalid and kept.key = key then return kept
    all = countryPool()
    ' Not known until the list and the language's addresses have come.
    known = (all <> invalid and m.rawCountryItems.Count() > 0)
    if all = invalid then all = []
    counts = {}
    for each c in all
        if m.radioMode
            for each g in m.radioGenres
                if inCategory(c, g.id) then bump(counts, g.id)
            end for
        else
            for each part in groupParts(c)
                bump(counts, part)
            end for
        end if
    end for
    kept = { key: key, known: known, all: all.Count(), counts: counts }
    m.keptCounts.category = kept
    return kept
end function

' What the counts of the loaded list depend on, per filter list ("category", "broadcastLang"; its own choice doesn't
' count): counted again only when this changes, or a list is downloaded (acceptResult empties m.keptCounts).
function countsKey(picker as String) as String
    failed = []
    if Setting("hideFailed") = "on"
        dropExpiredFailed()
        failed = m.failed.list
    end if
    parts = [m.radioMode, browseCountry(), m.activeGroupType, m.browseReq, m.rawCountryItems.Count(), Setting("hideGeo"), failed]
    if picker = "category"
        parts.Append([Setting("broadcastLang"), m.tvLangCode, m.tvLangUrls <> invalid])
    else
        parts.Push(browseCategory())
    end if
    if primeOnly() then parts.Push(listPrimeKey())
    return FormatJson(parts)
end function

' Channels or stations per broadcast language, with every other filter applied ("any": all of them, -1 when
' unknown); invalid where that isn't known (TV until the catalog has counted, radio worldwide).
function languageCounts() as Dynamic
    if not m.radioMode
        t = tvCounts("broadcastLang")
        if t = invalid then return invalid
        counts = { any: t.all }
        for each l in BroadcastLanguages()
            if l.code <> "any" then counts[l.code] = countOf(t.counts, l.label)
        end for
        return counts
    end if
    if browseCountry() = "ALL" or m.rawCountryItems.Count() = 0 then return invalid
    key = countsKey("broadcastLang")
    kept = m.keptCounts.broadcastLang
    if kept <> invalid and kept.key = key then return kept.counts
    cat = browseCategory()
    counts = { any: 0 }
    known = NewKeySet()
    for each c in filterChannels(m.rawCountryItems, m.browseReq, false)
        if cat = "any" or inCategory(c, cat)
            counts.any = counts.any + 1
            for each code in stationLangs(c, known)
                bump(counts, code)
            end for
        end if
    end for
    m.keptCounts.broadcastLang = { key: key, counts: counts }
    return counts
end function

' The broadcast languages a station counts for. A country's stations share a few languages: known keeps the answer
' for each, so the list of languages is gone through once per kind of station, not per station.
function stationLangs(c as Object, known as Object) as Object
    spoken = FormatJson([c.lang, c.langCodes])
    if known.DoesExist(spoken) then return known[spoken]
    out = []
    codes = stationLangCodes(c)
    for each l in BroadcastLanguages()
        if l.code <> "any" and radioMatchesLang(c, l, codes) then out.Push(l.code)
    end for
    known[spoken] = out
    return out
end function

function countOf(counts as Object, key as String) as Integer
    n = counts[key]
    if n = invalid then return 0
    return n
end function

' TV: how many channels each choice of a filter list ("browse", "category" worldwide, "broadcastLang") would show
' with the other filters, counted in the background from iptv-org's indexes (FetchTask "tv_counts"). invalid until
' they've come for the filters in use: the picker is filled again then.
function tvCounts(picker as String) as Dynamic
    if m.radioMode then return invalid
    q = tvCountQuery(picker)
    if m.tvCounts <> invalid and m.tvCounts.key = q.key then return m.tvCounts
    if m.tvCountsAsked <> q.key
        m.tvCountsAsked = q.key
        ' One count at a time, never stopped: the first one builds the catalog every count needs (several MB
        ' downloaded). The latest one asked for waits for it.
        if m.countsTask <> invalid and m.countsTask.state = "run"
            m.countsQueued = q
        else
            startFetch("tv_counts", q.key, q)
        end if
    end if
    ' The picker being built fills in its counts when they come (refreshPickerCounts).
    m.pickerWaits = true
    return invalid
end function

function tvCountQuery(picker as String) as Object
    lang = ""
    info = BroadcastLangInfo(Setting("broadcastLang"))
    if info.code <> "any" then lang = info.label
    langs = []
    for each l in BroadcastLanguages()
        if l.code <> "any" then langs.Push(l.label)
    end for
    failed = {}
    if Setting("hideFailed") = "on"
        dropExpiredFailed()
        failed = m.failed.urls
    end if
    q = { picker: picker, country: m.lastTvCountry, cat: browseCategory(), lang: lang, langs: langs, geo: Setting("hideGeo") = "on", failed: failed }
    ' Keyed by what changes this list's counts: its own choice doesn't (CatalogCounts).
    parts = [picker, q.geo.ToStr(), FormatJson(failed.Keys())]
    if picker = "browse"
        parts.Append([q.cat, lang])
    else if picker = "category"
        parts.Push(lang)
    else
        parts.Append([q.country, q.cat])
    end if
    if primeOnly()
        q.prime = primeNow().codes
        parts.Push(primeKeyFor(iifStr(picker = "broadcastLang", q.country, "ALL")))
    end if
    q.key = parts.Join("|")
    return q
end function

sub onTvCounts(res as Object)
    m.countsTask = invalid
    q = m.countsQueued
    m.countsQueued = invalid
    if q <> invalid and q.key = m.tvCountsAsked and q.key <> res.param then startFetch("tv_counts", q.key, q)
    if res.param <> m.tvCountsAsked then return
    ' Not counted (no network): asked again the next time a list opens.
    if not res.ok
        m.tvCountsAsked = ""
        return
    end if
    m.tvCounts = res.counts
    m.tvCounts.key = res.param
    refreshPickerCounts()
end sub

' The TV picker waiting for these counts, still open: filled again in place, on the row it was passing or the
' nearest one still shown (rows without channels go). Not while a letter run steps through its rows: endLetterRun
' calls this when it ends.
sub refreshPickerCounts()
    if m.radioMode or not m.countryOverlay.visible or m.pickerWaits <> true or m.letterRun <> invalid then return
    if m.tvCounts = invalid or tvCountQuery(m.countryPickerMode).key <> m.tvCounts.key then return
    refillPicker()
end sub

' The country picker opened before its countries came (only "All countries" in it): filled now.
sub fillCountryPicker(isRadio as Boolean)
    if isRadio <> m.radioMode or not m.countryOverlay.visible or m.countryPickerMode <> "browse" then return
    ' Opened afresh: on the country in use, not on the one row there was.
    if m.countryPickerItems.Count() = 1 then openCountryPicker("browse")
end sub

' The open picker's rows again, on the row it was passing or the nearest one still shown.
sub refillPicker()
    idx = passedRow(m.countryPickerList)
    keep = []
    for i = idx to m.countryPickerItems.Count() - 1
        keep.Push(m.countryPickerItems[i].id)
    end for
    for i = idx - 1 to 0 step -1
        keep.Push(m.countryPickerItems[i].id)
    end for
    openCountryPicker(m.countryPickerMode, keep)
end sub

sub bump(counts as Object, key as String)
    if counts.DoesExist(key)
        counts[key] = counts[key] + 1
    else
        counts[key] = 1
    end if
end sub

sub updateCountryLetterBadge(idx as Integer)
    if not m.pickerLetters or idx < 0 or idx >= m.countryPickerItems.Count() then return
    showJumpLetter(m.countryLetterBadge, RunLetter(m.countryPickerItems, idx, m.countryPickerMinIdx))
end sub

' The letter a jump reached, big over the middle of its list for a moment (onLetterTimer).
sub showJumpLetter(badge as Object, letter as String)
    badge.letter = letter
    badge.visible = true
    m.letterTimer.control = "stop"
    m.letterTimer.control = "start"
end sub

sub jumpPickerLetter(delta as Integer)
    nxt = JumpByLetterIndex(m.countryPickerItems, m.countryPickerList.itemFocused, delta, m.countryPickerMinIdx)
    m.countryPickerList.jumpToItem = nxt
    updateCountryLetterBadge(nxt)
end sub

sub onPickerRowPassed()
    rowPassed(m.countryPickerList, m.pickerHold, m.countryPickerItems, 0, m.countryPickerMinIdx, true)
end sub

' A list's highlight passed a row: after a few in quick succession (a held key), the list steps by letter. Only
' while the list still glides: once it has stopped (itemFocused caught up), the key was let go before this came, and
' a run begun now would hear no release to end it.
sub rowPassed(list as Object, st as Object, items as Object, offset as Integer, minIdx as Integer, picker as Boolean)
    if m.letterRun <> invalid then return
    row = passedRow(list)
    t = holdJump(st, row, m.holdClock.TotalMilliseconds(), items, offset, minIdx)
    if t >= 0 and list.itemFocused <> row then startLetterRun(list, items, offset, minIdx, t, st.dir, picker)
end sub

' The row a list's highlight is passing: while a key is held the list moves without updating itemFocused (it does
' when it stops), but its currFocusRow follows it.
function passedRow(list as Object) as Integer
    return Int(list.currFocusRow + 0.5)
end function

' ---------------------------------------------------------------- Holding UP or DOWN jumps by letter

function newHold() as Object
    return { last: -1, at: 0, dir: 0, streak: 0, self: -1 }
end function

' Holding UP or DOWN in a long list: once the highlight has moved row by row at the remote's repeat pace for a
' moment, each further step goes to the next first letter instead, and stops at the ends (no wrap). Returns the
' row to jump to, or -1. items are the list's entries from row offset on; rows before minIdx aren't in A-Z order.
' st remembers the last rows (newHold); the jump's own focus change is passed over.
function holdJump(st as Object, idx as Integer, now as Integer, items as Object, offset as Integer, minIdx = 0 as Integer) as Integer
    prev = st.last
    ' The same row reported again (the list reports it frame by frame as it glides) isn't a step: the time is
    ' kept from when the row was reached.
    if idx = prev then return -1
    gap = now - st.at
    st.at = now
    st.last = idx
    if idx = st.self
        st.self = -1
        return -1
    end if
    delta = idx - prev
    ' The first row seen starts the count (there is no row -1 to have come from).
    if prev < 0 or gap > 350 or (delta <> 1 and delta <> -1)
        st.streak = 0
        return -1
    end if
    if delta <> st.dir then st.streak = 0
    st.dir = delta
    st.streak = st.streak + 1
    ' Four rows at the remote's repeat pace (about half a second) make a hold.
    if st.streak < 4 then return -1
    t = letterStep(items, prev - offset, delta, minIdx)
    if t < 0 then return -1
    t = t + offset
    if t = idx then return -1
    st.self = t
    return t
end function

' The entry a letter on from entry from (delta 1 down, -1 up; up from inside a letter goes to its start first),
' or -1 at the end of the list: no wrap.
function letterStep(items as Object, from as Integer, delta as Integer, minIdx as Integer) as Integer
    if minIdx >= items.Count() or from < 0 or from >= items.Count() then return -1
    ' The rows above the A-Z part are one stop: its top.
    if from < minIdx
        if delta > 0 then return minIdx
        if from > 0 then return 0
        return -1
    end if
    if delta < 0 and from = minIdx
        if minIdx > 0 then return 0
        return -1
    end if
    t = from
    if delta < 0
        while t > minIdx and letterOf(items[t - 1]) = letterOf(items[from])
            t = t - 1
        end while
    end if
    if t = from then t = JumpByLetterIndex(items, from, delta, minIdx)
    if delta > 0 and t <= from then t = items.Count() - 1
    if delta < 0 and t >= from then t = minIdx
    if t = from then return -1
    return t
end function

' A held list glides on by itself and passes over jumpToItem, so once a hold is seen the app takes the key: the
' list gives the highlight to a key catcher (which stops its gliding), a timer steps it a letter at a time, and
' letting go of the key (or reaching the end) gives the list back its highlight on the letter reached.
sub startLetterRun(list as Object, items as Object, offset as Integer, minIdx as Integer, row as Integer, dir as Integer, picker as Boolean)
    m.letterRun = { list: list, items: items, offset: offset, minIdx: minIdx, at: row, dir: dir, picker: picker }
    m.holdKeys.setFocus(true)
    list.jumpToItem = row
    showRunLetter()
    m.holdTimer.control = "start"
end sub

sub onHoldTick()
    r = m.letterRun
    if r = invalid
        m.holdTimer.control = "stop"
        return
    end if
    t = letterStep(r.items, r.at - r.offset, r.dir, r.minIdx)
    if t < 0
        endLetterRun()
        return
    end if
    r.at = t + r.offset
    r.list.jumpToItem = r.at
    showRunLetter()
end sub

sub showRunLetter()
    r = m.letterRun
    ' Without the focus the list lights no row: the row reached lights itself (ItemBase heldHere).
    m.global.heldRow = r.list.content.getChild(r.at)
    if r.picker
        updateCountryLetterBadge(r.at)
        return
    end if
    showJumpLetter(m.listLetterBadge, RunLetter(r.items, r.at - r.offset, r.minIdx))
end sub

sub endLetterRun()
    r = m.letterRun
    if r = invalid then return
    m.letterRun = invalid
    m.holdTimer.control = "stop"
    m.listHold = newHold()
    m.pickerHold = newHold()
    m.global.heldRow = invalid
    r.list.setFocus(true)
    if r.picker
        refreshPickerCounts()
    else if m.blocksLeft > 0
        ensureRows(r.at - r.offset)
    end if
    syncPrime()
end sub

' Keys while a run goes on: letting go of UP or DOWN ends it, as does any other key; the held key itself is passed over.
function letterRunKey(key as String, press as Boolean) as Boolean
    if m.letterRun = invalid then return false
    if press and (key = "up" or key = "down") then return true
    endLetterRun()
    return true
end function

' The channel list: the same, with the letter shown over the list for a moment.
sub onChannelRowPassed()
    listJumps()
    rowPassed(m.channelList, m.listHold, m.shownChannels, rowsAbove(), m.listAlphaStart, false)
end sub

sub onLetterTimer()
    m.listLetterBadge.visible = false
    m.countryLetterBadge.visible = false
end sub

sub onCountryPickerSelected()
    idx = m.countryPickerList.itemSelected
    if idx < 0 or idx >= m.countryPickerItems.Count() then return
    id = m.countryPickerItems[idx].id
    mode = m.countryPickerMode
    hidePicker()
    if mode = "browse" or mode = "category" or mode = "broadcastLang"
        if isBrowseGroup(false) and listHasRows()
            if (mode = "category" and id = browseCategory()) or (mode = "broadcastLang" and id = Setting("broadcastLang")) or (mode = "browse" and id = browseCountry())
                focusShownList()
                return
            end if
        end if
        if mode = "category"
            savedOk(SaveSetting(categoryKey(), id))
        else if mode = "broadcastLang"
            savedOk(SaveSetting("broadcastLang", id))
        else
            setBrowseCountry(id)
        end if
        m.focusListWhenLoaded = true
        openBrowse()
        ' The list takes the highlight once it has something to show.
        if m.focusListWhenLoaded then waitOnFilters()
    else
        if id <> settingValue(mode) then applySetting(mode, id)
        openSettings()
    end if
end sub

sub closeCountryPicker()
    if not m.countryOverlay.visible then return
    hidePicker()
    if m.countryPickerMode = "browse" or m.countryPickerMode = "category" or m.countryPickerMode = "broadcastLang"
        focusBrowse()
    else
        openSettings()
    end if
end sub

' ------------------------------------------------------------------ Stats overlay

' 45m, 26h
function shortTime(minutes as Integer) as String
    if minutes < 60 then return LocF("{0}m", [minutes])
    return LocF("{0}h", [Int(minutes / 60)])
end function

' 45 min
function minsText(minutes as Integer) as String
    return LocF("{0} min", [minutes])
end function

' 45 min, 26h 5m
function longTime(minutes as Integer) as String
    if minutes < 60 then return minsText(minutes)
    return shortTime(minutes) + " " + shortTime(minutes mod 60)
end function

function daysText(n as Integer) as String
    return countText(n, "1 day", "{0} days")
end function

' How many there are, in the menu's language: "1 day", "12 days".
function countText(n as Integer, one as String, many as String) as String
    if n = 1 then return Loc(one)
    return LocF(many, [n])
end function

' What the time played changes in Stats: as it opens, and each minute counted while it is open.
sub showStatTimes()
    setField(m.statTime, "value", longTime(m.stats.tvMins + m.stats.radioMins))
    ' Closer than MetaSep(): the card is narrow, and "TV 28h  ·  Radio 10h" is cut short there.
    setField(m.statTime, "sub", Loc("TV") + " " + shortTime(m.stats.tvMins) + " · " + Loc("Radio") + " " + shortTime(m.stats.radioMins))
    today = StatsDay(m.stats, LocalDay())
    setField(m.statStreak, "value", daysText(CurrentStreak(m.stats, today)))
    setField(m.statLongest, "value", daysText(LongestStreak(m.stats)))
    showDayBars(RecentDays(m.stats, today), today)
end sub

' The chart of the last 14 days (RecentDays): the bars are made once, then only what changed is set.
sub showDayBars(days as Object, today as Integer)
    if m.statBars.getChildCount() = 0 then buildDayBars()
    tallest = 0
    for i = 0 to 13
        if days[i] + days[14 + i] > tallest then tallest = days[i] + days[14 + i]
    end for
    half = chartStep(tallest)
    setField(m.statMarkMid, "text", shortTime(half))
    setField(m.statMarkTop, "text", shortTime(half * 2))
    letters = Loc("S M T W T F S").Split(" ")
    for i = 0 to 13
        slot = m.statBars.getChild(i)
        ' Day 0 (January 1, 1970) was a Thursday; the first bar is 13 days ago (+ 5, never below zero: - 13 + 4 + 14).
        setField(slot.getChild(0), "text", letters[(today + 5 + i) mod 7])
        h = barHeights(days[i], days[14 + i], half * 2)
        placeBar(slot.getChild(1), chartHeight(), h[0])
        placeBar(slot.getChild(2), chartHeight() - h[0], h[1])
    end for
end sub

' From the chart's top line to its bottom one in MainScene.xml.
function chartHeight() as Integer
    return 152
end function

' 14 days, 34 wide each: the weekday's letter below the chart (today's in white) and the bars of TV and radio.
sub buildDayBars()
    for i = 0 to 13
        slot = m.statBars.createChild("Group")
        slot.translation = [i * 34, 0]
        letter = slot.createChild("Label")
        letter.translation = [0, chartHeight() + 8]
        letter.width = 34
        letter.height = 28
        letter.horizAlign = "center"
        letter.font = "font:SmallestSystemFont"
        letter.color = iifStr(i = 13, "0xF8FAFCFF", "0x8B9BB2FF")
        for each colour in ["0x60A5FAFF", "0xE0A33AFF"]
            bar = slot.createChild("Rectangle")
            bar.width = 22
            bar.color = colour
        end for
    end for
end sub

sub placeBar(bar as Object, bottom as Integer, h as Integer)
    setField(bar, "height", h)
    showNode(bar, h > 0)
    moveNode(bar, 6, bottom - h)
end sub

' The time at the chart's middle line: a round one, the least that has the longest day below twice as much.
function chartStep(tallest as Integer) as Integer
    for each s in [1, 2, 5, 10, 15, 20, 30, 60, 120, 180, 240, 300, 360, 600, 720]
        if tallest <= s * 2 then return s
    end for
    return 1440
end function

' How high a day's parts of TV and radio are, top being the time at the chart's top. A day with only a little
' still shows a sliver, of what there was more of.
function barHeights(tv as Integer, radio as Integer, top as Integer) as Object
    span = chartHeight()
    both = Int(span * (tv + radio) / top + 0.5)
    if tv + radio > 0 and both < 3
        if radio > tv then return [0, 3]
        return [3, 0]
    end if
    hTv = Int(span * tv / top + 0.5)
    return [hTv, both - hTv]
end function

sub openStats()
    showStatTimes()

    cCount = m.stats.countries.Count()
    m.statCountries.value = cCount.ToStr()
    m.statCountries.sub = Loc("Countries explored")
    m.statSaved.value = countText(m.savedGroups.Count(), "1 group", "{0} groups")
    m.statSaved.sub = LocF("{0} custom links", [m.customs.Count()])

    m.statsEntries = []
    rootNode = CreateObject("roSGNode", "ContentNode")
    for i = 0 to m.stats.top.Count() - 1
        t = m.stats.top[i]
        m.statsEntries.Push(t)
        node = rootNode.CreateChild("ContentNode")
        setChannelRow(node, t, i + 1, statDetails(t), markerFlags(ChannelKey(t)))
    end for

    m.statsList.content = rootNode
    m.statsEmpty.visible = (m.statsEntries.Count() = 0)
    keys = []
    if m.statsEntries.Count() > 0 then keys.Push(keyHint("ok", "Play"))
    keys.Push(keyHint("left or back", "Close"))
    showKeys(m.top.findNode("statsKeys"), keys)
    m.statsOverlay.visible = true
    if m.statsEntries.Count() > 0
        m.statsList.setFocus(true)
    else
        m.fsFocus.setFocus(true)
    end if
    syncCovered()
end sub

sub onStatsSelected()
    idx = m.statsList.itemSelected
    if idx < 0 or idx >= m.statsEntries.Count() then return
    m.statsOverlay.visible = false
    ' Made again on the way back (backFromFullscreen).
    m.statsList.content = invalid
    m.statsEntries[idx] = todaysCopy(m.statsEntries[idx])
    playChannel(m.statsEntries, idx, true)
    m.fromStats = true
end sub

' BACK in full screen goes back one screen: to Stats, on what plays, when it was started there.
sub backFromFullscreen()
    toStats = m.fromStats
    exitFullscreen()
    if not toStats then return
    openStats()
    for i = 0 to m.statsEntries.Count() - 1
        if ChannelKey(m.statsEntries[i]) = ChannelKey(m.current)
            m.statsList.jumpToItem = i
            exit for
        end if
    end for
end sub

' The channel as the lists loaded now have it: its stream may have moved since it was saved.
' The same stream stays when a list still has it.
function todaysCopy(c as Object) as Object
    k = ChannelKey(c)
    found = invalid
    for each pool in loadedPools()
        for each x in pool
            if x.url = c.url then return c
            if found = invalid and ChannelKey(x) = k then found = x
        end for
    end for
    if found <> invalid then return found
    return c
end function

' Closed screens let go of their rows: they're built again on the next open.
sub hidePicker()
    m.countryOverlay.visible = false
    m.countryPickerList.content = invalid
    m.countryPickerItems = []
end sub

sub closeStats()
    if not m.statsOverlay.visible then return
    m.statsOverlay.visible = false
    m.statsList.content = invalid
    focusMenuList()
end sub

' ------------------------------------------------------------------ * / Hold OK Options drawer

sub openOptions()
    if m.current = invalid then return
    hideInfoBar()
    m.optionsFromList = invalid
    rootNode = startOptionsPage("", m.current.name, "")

    ' Most used first: changing and switching what plays, its groups, what is heard and seen, and
    ' settings for the evening.
    isRadio = (m.current.isRadio = true)
    addOptionRow(rootNode, "change", Loc(iifStr(isRadio, "Change station", "Change channel")), Loc("Search & browse"), "", iifStr(isRadio, "pkg:/images/ui/ic_radio.png", "pkg:/images/ui/ic_tv.png"))
    n = streamCount(m.current)
    if n > 1 then addOptionRow(rootNode, "stream", Loc("Switch stream"), "", LocF("Stream {0} of {1}", [m.current.streamAt + 1, n]), "pkg:/images/ui/ic_tv.png")
    names = groupNamesOf(favoriteEntry(m.current))
    addOptionRow(rootNode, "groups", Loc("Groups"), "", names.Join(ValueSep()), iifStr(names.Count() > 0, "pkg:/images/ui/ic_star_white.png", "pkg:/images/ui/ic_star_outline.png"))
    if previousOfKind() <> invalid
        addOptionRow(rootNode, "prev", Loc(iifStr(isRadio, "Previous station", "Previous channel")), m.prevChannel.name, "", "pkg:/images/ui/ic_prev.png")
    end if
    if not isRadio
        addOptionRow(rootNode, "captions", Loc("Closed captions"), "", settingLabel("captions"), "pkg:/images/ui/ic_captions.png")
    end if
    tracks = audioTracks()
    if tracks.Count() > 1 then addOptionRow(rootNode, "audio", Loc("Audio track"), "", tracks[currentAudioIndex(tracks)].label, "pkg:/images/ui/ic_radio.png")
    levels = qualityChoices()
    if levels.Count() > 1
        addOptionRow(rootNode, "quality", Loc("Quality"), "", levels[qualityIndex(levels)].label, "pkg:/images/ui/ic_settings.png")
    end if
    addOptionRow(rootNode, "sleep", Loc("Sleep timer"), "", sleepLabel(), "pkg:/images/ui/ic_sleep.png")
    addOptionRow(rootNode, "health", Loc("Stream health"), "", settingLabel("health"), "pkg:/images/ui/ic_stats.png")
    if Setting("health") = "on"
        corner = Setting("healthCorner")
        addOptionRow(rootNode, "healthCorner", settingTitle("healthCorner"), "", choiceName("healthCorner", corner), cornerIcon(corner))
    end if
    showOptionsPage(rootNode)
end sub

' The options again after a row changed something, on that row.

' The options again with a row added or gone above it: on the same row as before.
sub openOptionsOn(act as String)
    openOptions()
    for i = 0 to m.optionActions.Count() - 1
        if m.optionActions[i] = act then m.optionsList.jumpToItem = i
    end for
end sub

' A setting's own page in the drawer (the sleep timer, stream health's corner); BACK returns to the options.
sub openSettingOptions(key as String)
    openChoicesPage(key, settingTitle(key), settingChoices(key), settingValue(key))
end sub

' A page of the drawer with values to choose from ([value, name] each), on the one in use.
sub openChoicesPage(page as String, title as String, choices as Object, current as String)
    rows = []
    at = 0
    for each v in choices
        if v[0] = current then at = rows.Count()
        rows.Push({ id: v[0], title: v[1], desc: "", icon: iifStr(page = "healthCorner", cornerIcon(v[0]), "") })
    end for
    openOptionsPage(page, title, "", rows, at)
end sub

' BACK on a page of the drawer: to the row of the options that opened it, or from a stream's groups to its
' channel's streams (closed when it came from the list).
sub backInOptions()
    from = m.optionsFromList
    if m.optionsSub = "groups" and from <> invalid and from.at <> invalid
        openStreamChoices(from.list, from.idx, true, from.at)
        return
    end if
    if m.optionsSub = "" or from <> invalid
        closeOptions()
        return
    end if
    openOptionsOn(m.optionsSub)
end sub

' A page of the drawer: its title, a note under it, and rows to choose from, starting on one.
sub openOptionsPage(sub_ as String, title as String, note as String, rows as Object, focusIdx as Integer)
    rootNode = startOptionsPage(sub_, title, note)
    for i = 0 to rows.Count() - 1
        id = rows[i].id
        if id = invalid then id = i.ToStr()
        icon = rows[i].icon
        if icon = invalid then icon = ""
        addOptionRow(rootNode, id, rows[i].title, rows[i].desc, "", icon)
    end for
    showOptionsPage(rootNode)
    m.optionsList.jumpToItem = focusIdx
end sub

' Starts a page of the drawer (the options are page ""): its title and hint; rows go in the node returned.
function startOptionsPage(sub_ as String, title as String, note as String) as Object
    m.optionsSub = sub_
    m.optionActions = []
    m.optionsConfirm = ""
    m.optionsTitle.text = title
    ' A page's note in place of its keys.
    m.optionsHint.text = note
    m.optionsKeys.visible = (note = "")
    showKeys(m.optionsKeys, chooseKeys())
    return CreateObject("roSGNode", "ContentNode")
end function

sub showOptionsPage(rootNode as Object)
    m.optionsList.content = rootNode
    m.optionsOverlay.visible = true
    m.optionsList.setFocus(true)
end sub

' The keys of the drawer and of Settings.
function chooseKeys() as Object
    return [keyHint("ok", "Choose"), keyHint("left or back", "Go back")]
end function

' Which stream: on OK in the list (list and idx) or from the options (the channel playing).
' forFav: OK opens the stream's groups; at: the row to start on.
sub openStreamChoices(list = invalid as Dynamic, idx = 0 as Integer, forFav = false as Boolean, at = -1 as Integer)
    if list <> invalid
        m.optionsFromList = { list: list, idx: idx, fav: forFav }
        c = chosenStream(list[idx], -1)
    else
        m.optionsFromList = invalid
        c = m.current
    end if
    if streamCount(c) < 2 then return
    hideInfoBar()
    rows = []
    for i = 0 to c.streams.Count() - 1
        st = c.streams[i]
        rows.Push({ title: (i + 1).ToStr() + MetaSep() + streamText(st, i) + favMark(withStream(c, i)), desc: iifStr(m.failed.urls.DoesExist(st.url), Loc("didn't work last time"), "") })
    end for
    note = LocF("{0} streams. They can show different programs.", [rows.Count()])
    if forFav then note = Loc("Add to or remove from a group")
    if at < 0 then at = c.streamAt
    openOptionsPage("stream", c.name, note, rows, at)
end sub

' The audio tracks of the stream playing: { id, label } each, named by language when it is known.
function audioTracks() as Object
    out = []
    if m.current = invalid or m.current.isRadio = true then return out
    list = m.videoPlayer.availableAudioTracks
    if type(list) <> "roArray" then return out
    for each t in list
        if type(t) = "roAssociativeArray" and t.Track <> invalid
            label = ""
            if hasText(t.Language)
                info = BroadcastLangByCode(LCase(t.Language))
                if info <> invalid then label = Loc(info.label)
            end if
            if label = "" and t.Name <> invalid then label = t.Name
            if label = "" then label = LocF("Track {0}", [out.Count() + 1])
            out.Push({ id: t.Track, label: label })
        end if
    end for
    return out
end function

function currentAudioIndex(tracks as Object) as Integer
    cur = m.videoPlayer.currentAudioTrack
    for i = 0 to tracks.Count() - 1
        if tracks[i].id = cur then return i
    end for
    return 0
end function

' The qualities of the stream playing, "Automatic" first; asked for the first time the options open for it.
function qualityChoices() as Object
    c = m.current
    if c = invalid or c.isRadio = true or guessVideoFormat(c.url) <> "hls" then return []
    if m.levels.url <> c.url
        m.levels = { url: c.url, items: invalid }
        startFetch("levels", c.url, { headers: streamHeaders(c) })
        return []
    end if
    if m.levels.items = invalid or m.levels.items.Count() < 2 then return []
    out = [{ label: Loc("Automatic"), kbps: 0 }]
    out.Append(m.levels.items)
    return out
end function

function qualityIndex(levels as Object) as Integer
    if m.current <> invalid and m.quality.url = m.current.url
        for i = 0 to levels.Count() - 1
            if levels[i].kbps = m.quality.kbps then return i
        end for
    end if
    return 0
end function

sub chooseQuality()
    levels = qualityChoices()
    if levels.Count() < 2 then return
    m.optionsFromList = invalid
    openOptionsPage("quality", Loc("Quality"), "", labelRows(levels), qualityIndex(levels))
end sub

' A choices page's rows from things with a label (audio tracks, qualities).
function labelRows(list as Object) as Object
    rows = []
    for each x in list
        rows.Push({ title: x.label, desc: "" })
    end for
    return rows
end function

' Two tracks switch with OK; more open a list (as every choice in the app).
sub chooseAudioTrack()
    tracks = audioTracks()
    if tracks.Count() < 2 then return
    cur = currentAudioIndex(tracks)
    if tracks.Count() = 2
        m.videoPlayer.audioTrack = tracks[1 - cur].id
        openOptionsOn("audio")
        return
    end if
    m.optionsFromList = invalid
    openOptionsPage("audio", Loc("Audio track"), "", labelRows(tracks), cur)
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
    toChips = (m.optionsFromList <> invalid and m.optionsFromList.chips = true)
    m.optionsOverlay.visible = false
    m.optionsFromList = invalid
    ' A keyboard opened from the options stays, with the highlight, when another channel closes them (leaveAddDialog).
    if m.top.dialog = invalid then focusUnder(toChips)
end sub

' What the options or a keyboard covered takes the highlight back.
sub focusUnder(toChips = false as Boolean)
    if m.fullscreen
        m.fsFocus.setFocus(true)
        return
    end if
    ' A list that waited for the options (movePrime) is made again first: it may be empty now.
    syncCovered()
    if listHasRows() and not toChips
        focusChannelList()
    else
        focusBrowse()
    end if
end sub

sub onOptionSelected()
    idx = m.optionsList.itemSelected
    if idx < 0 or idx >= m.optionActions.Count() then return
    act = m.optionActions[idx]
    if m.optionsSub = "stream" and m.optionsFromList <> invalid and m.optionsFromList.fav = true
        from = m.optionsFromList
        from.at = idx
        openGroupsPage(favoriteEntry(withStream(chosenStream(from.list[from.idx], -1), idx)))
        return
    else if m.optionsSub = "stream" and m.optionsFromList <> invalid
        from = m.optionsFromList
        closeOptions()
        m.randomMode = false
        resetZap()
        playChannel(from.list, from.idx, false, false, idx)
        return
    else if m.optionsSub = "groups"
        onGroupsPage(act, idx)
        return
    else if m.optionsSub = "groupSort"
        sortGroup(act)
        return
    else if m.optionsSub = "groupEdit"
        if act = "rename"
            askGroupName(m.openedGroup)
        else if confirmOption(act, idx)
            deleteGroup()
        end if
        return
    end if
    if m.current = invalid then return
    if m.optionsSub = "sleep" or m.optionsSub = "healthCorner"
        applySetting(m.optionsSub, act)
        backInOptions()
    else if m.optionsSub = "stream"
        if idx <> m.current.streamAt
            m.triedStreams = NewKeySet()
            switchStream(idx)
        end if
        backInOptions()
    else if m.optionsSub = "quality"
        levels = qualityChoices()
        if idx < levels.Count() and idx <> qualityIndex(levels)
            m.quality = { url: m.current.url, kbps: levels[idx].kbps }
            m.reloads = []
            restartVideo()
        end if
        backInOptions()
    else if m.optionsSub = "audio"
        tracks = audioTracks()
        if idx < tracks.Count() then m.videoPlayer.audioTrack = tracks[idx].id
        backInOptions()
    else if act = "stream"
        openStreamChoices()
    else if act = "audio"
        chooseAudioTrack()
    else if act = "quality"
        chooseQuality()
    else if act = "change"
        ' The list of the kind that plays, which the other mode may be playing.
        switchMode(m.current.isRadio = true)
        exitFullscreen()
        showBrowse()
    else if act = "prev"
        closeOptions()
        switchToPrevious()
    else if act = "groups"
        openGroupsPage(favoriteEntry(m.current))
    else if act = "captions" or act = "health"
        applySetting(act, otherValue(act))
        openOptionsOn(act)
    else if act = "sleep" or act = "healthCorner"
        openSettingOptions(act)
    end if
end sub

' ------------------------------------------------------------------ Groups

' These groups are in use from now on.
sub useGroups(groups as Object)
    m.savedGroups = groups
    m.favorites = GroupedChannels(groups)
    m.favoriteKeys = FavoriteIndex(m.favorites)
end sub

' Saves changed groups (CopyGroups); those in use stay when they couldn't be saved.
function saveNewGroups(groups as Object) as Boolean
    if not savedOk(SaveGroups(groups)) then return false
    useGroups(groups)
    return true
end function

' A group is open, rather than the list of groups or another list.
function groupShown() as Boolean
    return m.activeGroupType = "favorites" and m.openedGroup >= 0
end function

' TV's groups, or Radio's: where each is in m.savedGroups.
function modeGroups(radio as Boolean) as Object
    out = []
    for i = 0 to m.savedGroups.Count() - 1
        if m.savedGroups[i].radio = radio then out.Push(i)
    end for
    return out
end function

function groupNamesOf(c as Object) as Object
    out = []
    for each g in m.savedGroups
        if g.radio = (c.isRadio = true) and FavoriteIn(g.items, c) then out.Push(g.name)
    end for
    return out
end function

sub openSavedGroup(at as Integer)
    m.openedGroup = at
    m.chipFocusIdx = 0
    m.listTitle.text = m.savedGroups[at].name
    showFavorites()
    if listHasRows() then focusChannelList() else waitOnFilters()
end sub

' The list of groups, with the highlight on a row.
sub showGroupList(row as Integer)
    m.openedGroup = -1
    hideFilters()
    m.listTitle.text = Loc("Groups")
    showFavorites()
    keepHighlight(row)
end sub

' From the open group back to the list of groups, on its row (below New group).
sub closeSavedGroup()
    row = 1
    for each at in modeGroups(m.radioMode)
        if at < m.openedGroup then row = row + 1
    end for
    showGroupList(row)
    focusChannelList()
end sub

' An open group's row: only what can do something in it.
function groupChips() as Object
    g = m.savedGroups[m.openedGroup]
    several = g.items.Count() > 1
    chips = []
    if several
        label = Loc("Sort")
        if g.sort <> "own" then label = pairName(groupSorts(), g.sort)
        chips.Push({ id: "sort", text: label, chosen: g.sort <> "own" })
    end if
    chips.Push({ id: "edit", text: Loc("Edit"), chosen: false })
    if several then chips.Push({ id: "random", text: Loc("Random"), chosen: false })
    return chips
end function

' The orders a group can be listed in, with their names.
function groupSorts() as Object
    return [
        ["own", Loc("Custom")]
        ["az", Loc("A to Z")]
        ["often", Loc(iifStr(m.radioMode, "Played most often", "Watched most often"))]
        ["longest", Loc(iifStr(m.radioMode, "Played longest", "Watched longest"))]
    ]
end function

sub openGroupSort()
    m.optionsFromList = { chips: true }
    openChoicesPage("groupSort", Loc("Sort"), groupSorts(), m.savedGroups[m.openedGroup].sort)
end sub

sub sortGroup(sort as String)
    if sort <> m.savedGroups[m.openedGroup].sort
        groups = CopyGroups(m.savedGroups)
        groups[m.openedGroup].sort = sort
        if saveNewGroups(groups)
            was = m.shownChannels
            showFavorites()
            relinkPlaylist(was)
        end if
    end if
    closeOptions()
end sub

sub openGroupEdit()
    m.optionsFromList = { chips: true }
    rows = [{ id: "rename", title: Loc("Rename"), desc: "" }, { id: "delete", title: Loc("Delete group"), desc: "" }]
    openOptionsPage("groupEdit", m.savedGroups[m.openedGroup].name, "", rows, 0)
end sub

sub deleteGroup()
    groups = CopyGroups(m.savedGroups)
    name = groups[m.openedGroup].name
    groups.Delete(m.openedGroup)
    if not saveNewGroups(groups) then return
    showToast(LocF("Removed {0}", [name]))
    m.optionsOverlay.visible = false
    m.optionsFromList = invalid
    closeSavedGroup()
end sub

' A row of the drawer that deletes asks for a second press, as Settings' Clear rows do.
function confirmOption(act as String, idx as Integer) as Boolean
    if m.optionsConfirm = act then return true
    m.optionsConfirm = act
    m.optionsList.content.getChild(idx).shortDescriptionLine1 = Loc("Press OK again")
    return false
end function

' Moving off that row takes back the first press.
sub onOptionFocused()
    if m.optionsConfirm = "" then return
    idx = m.optionsList.itemFocused
    if idx >= 0 and idx < m.optionActions.Count() and m.optionActions[idx] = m.optionsConfirm then return
    for i = 0 to m.optionActions.Count() - 1
        if m.optionActions[i] = m.optionsConfirm then m.optionsList.content.getChild(i).shortDescriptionLine1 = ""
    end for
    m.optionsConfirm = ""
end sub

' The groups pop-up: the groups a channel or stream (favoriteEntry) is and can be in. One of the owner's own
' channels can be deleted there too, from their own list only.
sub openGroupsPage(entry as Object, focusIdx = 0 as Integer)
    hideInfoBar()
    m.groupsEntry = entry
    rows = []
    for each at in modeGroups(entry.isRadio = true)
        rows.Push({ id: at.ToStr(), title: groupTitle(at), desc: "" })
    end for
    rows.Push({ id: "new", title: Loc("New group"), desc: "" })
    if m.activeGroupType = "customs" and m.optionsFromList <> invalid then rows.Push({ id: "delete", title: Loc("Delete"), desc: "" })
    openOptionsPage("groups", entry.name, "", rows, focusIdx)
end sub

function groupTitle(at as Integer) as String
    g = m.savedGroups[at]
    return g.name + iifStr(FavoriteIn(g.items, m.groupsEntry), "   ✓", "")
end function

' OK in the groups pop-up; it stays open for more.
sub onGroupsPage(act as String, idx as Integer)
    if act = "new"
        askGroupName(-1)
    else if act = "delete"
        if confirmOption(act, idx) then deleteCustom()
    else
        at = Int(Val(act))
        toggleFavorite(m.groupsEntry, at)
        node = m.optionsList.content.getChild(idx)
        if node.title <> groupTitle(at) then node.title = groupTitle(at)
    end if
end sub

sub deleteCustom()
    newList = WithoutKey(m.customs, ChannelKey(m.groupsEntry))
    if not savedOk(SaveChannelList("customs", newList)) then return
    m.customs = newList
    showToast(LocF("Removed {0}", [m.groupsEntry.name]))
    idx = m.channelList.itemFocused
    showCustoms()
    keepHighlight(idx)
    closeOptions()
end sub

' What shows the group or its channel's star follows a channel added or taken out.
sub groupChanged(at as Integer, c as Object)
    if m.fullscreen then updateRadioStage()
    if m.activeGroupType <> "favorites"
        refreshMarker(ChannelKey(c))
    else if not groupShown() or m.openedGroup = at
        was = m.shownChannels
        reapplyCurrentListSettings()
        if groupShown() then relinkPlaylist(was)
    end if
end sub

' The keyboard for a group's name: a new one (-1), offered as Favorites when it is the first, or a new name.
sub askGroupName(at as Integer)
    m.groupAsk = at
    ' Asked for in the options: what plays may close them, or change, while the name is typed.
    m.groupAskFor = invalid
    if at < 0 and m.optionsOverlay.visible then m.groupAskFor = m.groupsEntry
    m.addStep = 3
    name = ""
    if at >= 0
        name = m.savedGroups[at].name
    else if modeGroups(newGroupRadio()).Count() = 0
        name = Loc("Favorites")
    end if
    m.addDialog = openKeyboard(Loc(iifStr(at >= 0, "Rename", "New group")), Loc("Save"), "onAddDialogButton", "onAddDialogClosed", name)
end sub

' A new group from the pop-up is of the kind of what goes in it: full screen may play the other mode's.
function newGroupRadio() as Boolean
    if m.groupAskFor <> invalid then return m.groupAskFor.isRadio = true
    return m.radioMode
end function

sub nameGroup(name as String)
    at = m.groupAsk
    radio = (at < 0 and newGroupRadio()) or (at >= 0 and m.savedGroups[at].radio)
    other = GroupNamed(m.savedGroups, name, radio)
    if name = "" or (other >= 0 and other <> at)
        showToast(Loc(iifStr(name = "", "Type a name for the group", "A group with this name already exists")))
        leaveAddDialog()
        return
    end if
    if at >= 0
        renameGroup(at, name)
        return
    end if
    groups = CopyGroups(m.savedGroups)
    entry = m.groupAskFor
    groups.Push({ name: name, radio: radio, sort: "own", items: [] })
    if entry <> invalid then groups.Peek().items.Push(entry)
    if not saveNewGroups(groups)
        leaveAddDialog()
    else if entry <> invalid
        showToast(LocF("Added to {0}", [name]))
        groupChanged(groups.Count() - 1, entry)
        if m.optionsOverlay.visible then openGroupsPage(entry, modeGroups(radio).Count() - 1) else leaveAddDialog()
    else
        showToast(LocF("Saved {0}", [name]))
        showGroupList(modeGroups(radio).Count())
        focusChannelList()
    end if
end sub

sub renameGroup(at as Integer, name as String)
    if name <> m.savedGroups[at].name
        groups = CopyGroups(m.savedGroups)
        groups[at].name = name
        if saveNewGroups(groups) then m.listTitle.text = name
    end if
    closeOptions()
end sub

' The open group has another order: what plays from it, in its order until now (was), goes on surfing in the new one.
sub relinkPlaylist(was as Object)
    i = m.playIndex
    if i < 0 or i >= m.playlist.Count() then return
    playing = m.playlist[i]
    before = groupInPlaylist()
    ' Another group can have as many channels, and share some.
    if not SameOrder(before, was) then return
    at = FavoriteAt(before, playing)
    if at >= 0 then i = at
    m.playlist = m.shownChannels
    m.playIndex = placeInGroup(m.shownChannels, playing)
    m.surfGone = invalid
    if m.playIndex >= 0 then return
    ' Just taken out of the group: it keeps its place while it plays.
    m.surfGone = playing
    if i > m.shownChannels.Count() then i = m.shownChannels.Count()
    m.playlist = InsertedAt(m.shownChannels, playing, i)
    m.playIndex = i
end sub

' The playlist as its group had it: without the channel taken out of it while it played (m.surfGone).
function groupInPlaylist() as Object
    if m.surfGone = invalid then return m.playlist
    out = []
    for each c in m.playlist
        if not SameFavorite(c, m.surfGone) then out.Push(c)
    end for
    return out
end function

' Where what plays is in its group; -1 when it isn't there. A channel saved whole is one of its streams once that is
' saved in its place.
function placeInGroup(list as Object, c as Object) as Integer
    at = FavoriteAt(list, c)
    if at >= 0 or c.tied = true then return at
    k = ChannelKey(c)
    for i = 0 to list.Count() - 1
        if ChannelKey(list[i]) = k then return i
    end for
    return -1
end function

function InsertedAt(list as Object, c as Object, at as Integer) as Object
    out = []
    for i = 0 to list.Count() - 1
        if i = at then out.Push(c)
        out.Push(list[i])
    end for
    if at = list.Count() then out.Push(c)
    return out
end function

' A group listed by what was watched is put in order again, only while the highlight is elsewhere (back from full
' screen, in the menu) and only when its order changed. What plays goes on surfing in the list as it is now.
sub resortGroup()
    if not groupShown() then return
    g = m.savedGroups[m.openedGroup]
    if not SortsByWatching(g.sort) then return
    was = m.shownChannels
    sorted = GroupSorted(g.items, g.sort, m.stats)
    if was.Count() <> sorted.Count() or SameOrder(sorted, was) then return
    idx = m.channelList.itemFocused
    setListRows([], sorted, false, "")
    relinkPlaylist(was)
    if idx < 0 or idx >= was.Count() then return
    keepHighlight(FavoriteAt(sorted, was[idx]))
end sub

' ------------------------------------------------------------------ Song titles (radio)

' The song a station plays, when its stream sends titles (Icecast, Shoutcast): read in the background as it starts
' playing, then every 30 seconds while it plays. A station that sends none isn't asked again.
sub startSong()
    url = songUrl(m.current)
    if url = "" then return
    if url = m.song.url
        if m.song.suspended <> true then return
        m.song.suspended = false
    else
        m.song = { url: url, title: "" }
    end if
    askSong()
    m.songTimer.control = "start"
end sub

' The timer calls this too: only while the station plays, one question at a time.
sub askSong()
    c = m.current
    if c = invalid or m.sleepEnded or songUrl(c) <> m.song.url or m.audioPlayer.state <> "playing"
        m.song.suspended = true
        m.songTimer.control = "stop"
        return
    end if
    if m.songTask <> invalid then return
    startFetch("now_playing", m.song.url, { headers: streamHeaders(c) })
end sub

sub onSong(res as Object)
    if res.param <> m.song.url then return
    ' A read that failed says nothing about the station: asked again next time. Three in a row from a station that
    ' never sent a title end the questions (a stream that can't be read at all would be tried every 30 s for good).
    if res.failed = true
        fails = 1
        if m.song.fails <> invalid then fails = m.song.fails + 1
        m.song.fails = fails
        if m.song.sends <> true and fails >= 3 then endSongQuestions()
        return
    end if
    m.song.fails = 0
    title = ""
    if res.ok and res.items.Count() > 0 and IsStr(res.items[0]) then title = res.items[0]
    ' sends: an ad or a station's own spot, which shows no title.
    if title <> "" or res.sends = true then m.song.sends = true
    ' Nothing, and never a title before: the station sends none.
    if m.song.sends <> true then endSongQuestions()
    if title = m.song.title then return
    m.song.title = title
    m.song.art = res.art
    showSong()
end sub

' This station isn't asked for its song again until it is played afresh.
sub endSongQuestions()
    m.song.suspended = false
    m.songTimer.control = "stop"
end sub

' What plays changed: its song is no longer known.
sub forgetSong()
    stopTask(m.songTask)
    m.songTask = invalid
    m.songTimer.control = "stop"
    if m.song.url = "" and m.song.title = "" then return
    m.song = { url: "", title: "" }
    showSong()
end sub

' The address the titles are read from: a station's own stream, or the one its playlist link leads to. HLS
' streams carry none.
function songUrl(c as Dynamic) as String
    if c = invalid or c.isRadio <> true then return ""
    link = c.url
    if isPlaylistLink(link)
        info = m.playlistLinks[link]
        if info = invalid or info.hls or info.url = "" then return ""
        link = info.url
    end if
    if guessAudioFormat(link, c.codec) = "hls" then return ""
    return link
end function

' Under the station's name, below the preview and on the full-screen stage; the lines below move down for it.
sub showSong()
    t = m.song.title
    placeSongLine(m.nowSong, t, t <> "", 40, [m.nowWatchedRow])
    placeNowKeys()
    placeStageSong()
    showSongArt()
end sub

' The keys below the preview move down for each line above them that isn't always there: song and time watched.
sub placeNowKeys()
    lines = iifInt(m.song.title <> "", 1, 0) + iifInt(m.nowWatchedRow.visible, 1, 0)
    moveDown([m.nowDivider, m.listKeys], lines * 40)
end sub

' How long and how often the channel in the preview was watched, when the stats know. Hidden under a panel or
' full screen: syncCovered sets it on the way back.
sub showWatched()
    if m.browseGroup.visible = false then return
    text = watchedLine(m.current)
    if text <> "" then setField(m.nowWatched, "text", text)
    if m.nowWatchedRow.visible = (text <> "") then return
    m.nowWatchedRow.visible = (text <> "")
    placeNowKeys()
end sub

' "Watched 2 min  ·  2 times", "Listened …" for a station; only the times before a whole minute, "" for neither.
function watchedLine(c as Dynamic) as String
    if c = invalid then return ""
    entry = StatEntry(m.stats, ChannelKey(c))
    if entry = invalid then return ""
    often = ""
    if entry.plays = 1 then often = Loc("once")
    if entry.plays > 1 then often = LocF("{0} times", [entry.plays])
    if entry.mins = invalid then return UCase(Left(often, 1)) + Mid(often, 2)
    time = LocF(iifStr(c.isRadio = true, "Listened {0}", "Watched {0}"), [longTime(entry.mins)])
    return time + iifStr(often <> "", MetaSep() + often, "")
end function

sub placeStageSong()
    t = m.song.title
    placeSongLine(m.radioStageSong, t, t <> "" and m.fullscreen, 64, [m.radioStageMetaRow, m.radioStageClock])
end sub

' A song line under a station's name: what's below it moves down by room while there's a title, and back to
' where MainScene.xml put it when there's none (each keeps its first place in songBase).
sub placeSongLine(label as Object, title as String, shown as Boolean, room as Integer, below as Object)
    label.text = title
    label.visible = shown
    moveDown(below, iifInt(title <> "", room, 0))
end sub

' Puts nodes this far below where MainScene.xml has them.
sub moveDown(below as Object, down as Integer)
    if m.songBase = invalid then m.songBase = {}
    for each node in below
        base = m.songBase[node.id]
        if base = invalid
            base = node.translation
            m.songBase[node.id] = base
        end if
        moveNode(node, base[0], base[1] + down)
    end for
end sub

' ------------------------------------------------------------------ Stream health

' What the player reports about the stream, in a corner of full screen (Settings), as in the Android app.
' Shown only in full screen while something plays, and read once a second only then. The timer calls this too.
sub syncHealth()
    shown = m.fullscreen and m.current <> invalid and not m.sleepEnded and Setting("health") = "on"
    if shown <> m.healthTile.visible
        m.healthTile.visible = shown
        m.healthTimer.control = iifStr(shown, "start", "stop")
        ' Time hidden isn't counted, and the tile is measured afresh.
        m.health.prev = ""
        m.health.width = 0
    end if
    if shown then sampleHealth()
end sub

function newHealth() as Object
    return { prev: "", last: 0, bufferedMs: 0, width: 0, videoW: 0, videoH: 0, segBps: 0, shown: "", played: false }
end function

' A node's field, or invalid where the node hasn't that field (the audio player has no video readings).
function nodeField(node as Object, name as String) as Dynamic
    if type(node) = "roSGNode" and not node.hasField(name) then return invalid
    return node[name]
end function

sub sampleHealth()
    p = activePlayer()
    h = m.health
    st = healthNow(p)
    r = { bufferedMs: trackHealth(h, st, m.healthClock.TotalMilliseconds()), bitrate: 0, measured: 0, width: 0, height: 0, videoFormat: "", audioFormat: "" }
    ' The player keeps the last stream's readings until the new one sends its own: they're read once it plays.
    if st = "playing" then h.played = true
    if not h.played
        showHealth(st, healthRows(r))
        return
    end if
    ' Audio segments come between the video ones: the picture's size is kept from the last video segment.
    seg = nodeField(p, "streamingSegment")
    if seg <> invalid and seg.width <> invalid and seg.width > 0
        h.videoW = seg.width
        h.videoH = seg.height
    end if
    r.width = h.videoW
    r.height = h.videoH
    ' The bitrate as received: the last video (or whole) segment's size over its length. Playlists often
    ' declare a wrong one, so theirs is only used until a segment came.
    dl = nodeField(p, "downloadedSegment")
    if dl <> invalid and dl.segSize <> invalid and dl.segDuration <> invalid and dl.segDuration > 0 and dl.segType <> 1
        h.segBps = dl.segSize * 8000.0 / dl.segDuration
    end if
    r.bitrate = h.segBps
    info = nodeField(p, "streamInfo")
    ' A station's own bitrate is in its details already; the one its stream declares is often wrong.
    isRadio = (m.current.isRadio = true)
    if info <> invalid
        if r.bitrate <= 0 and not isRadio and info.streamBitrate <> invalid then r.bitrate = info.streamBitrate
        if info.measuredBitrate <> invalid then r.measured = info.measuredBitrate
    end if
    r.videoFormat = nodeField(p, "videoFormat")
    r.audioFormat = nodeField(p, "audioFormat")
    showHealth(st, healthRows(r))
end sub

' What the stream is doing, for Stream health.
function healthNow(p as Object) as String
    ' The player says what the last stream did (played, failed) until the new one starts loading.
    if m.loaded = invalid or (m.waiting and p.state <> "buffering") then return "loading"
    ' A film that played to its end counts as failed only so that OK plays it again.
    return healthState(p.state, m.streamFailed and not (m.playRecorded and playedToEnd()))
end function

' The player's state as the readings name it.
function healthState(st as String, failed as Boolean) as String
    if failed or st = "error" then return "error"
    if st = "finished" then return "ended"
    if st = "paused" or st = "buffering" or st = "playing" then return st
    return "loading"
end function

' Records a reading and returns the time spent buffering while the readings were shown: a gap of more than
' 2.5 seconds (hidden, or a slow moment) isn't counted.
function trackHealth(h as Object, st as String, now as Integer) as Integer
    if h.prev = "buffering" and now - h.last <= 2500 then h.bufferedMs = h.bufferedMs + now - h.last
    h.prev = st
    h.last = now
    return h.bufferedMs
end function

' The rows under the state: [name, value], only what the player reported.
function healthRows(r as Object) as Object
    rows = []
    video = []
    if r.width > 0 and r.height > 0 then video.Push(r.width.ToStr() + "×" + r.height.ToStr())
    if r.bitrate > 0 then video.Push(mbpsText(r.bitrate))
    if video.Count() > 0 then rows.Push([Loc("Video"), video.Join(MetaSep())])
    codec = formatName(r.videoFormat)
    if codec <> "" then rows.Push([Loc("Codec"), codec])
    codec = formatName(r.audioFormat)
    if codec <> "" then rows.Push([Loc("Audio"), codec])
    if r.measured > 0 then rows.Push([Loc("Connection speed"), mbpsText(r.measured)])
    rows.Push([Loc("Time buffering"), secsText(DecimalText(r.bufferedMs / 1000.0, 1))])
    return rows
end function

' The names people know for the formats the Roku reports ("mpeg4_10b" is H.264, "aac_adts" AAC).
function formatName(f as Dynamic) as String
    ' Keys are found whatever their case.
    if not IsStr(f) or f = "" or f = "none" then return ""
    names = {
        "mpeg4_10b": "H.264", "mpeg4_2": "MPEG-4", "mpeg2": "MPEG-2", "hevc": "HEVC", "hevc_b": "HEVC", "vc1": "VC-1"
        "vp8": "VP8", "vp9": "VP9", "av1": "AV1", "aac": "AAC", "aac_adts": "AAC", "aac_latm": "AAC", "ac3": "AC-3"
        "eac3": "E-AC-3", "mp3": "MP3", "mpg123": "MP3", "mp2": "MP2", "opus": "Opus", "flac": "FLAC", "vorbis": "Vorbis", "alac": "ALAC"
        "pcm": "PCM", "dts": "DTS", "wma": "WMA", "wmapro": "WMA Pro"
    }
    if names.DoesExist(f) then return names[f]
    return UCase(f)
end function

function healthLook(st as String) as Object
    looks = {
        playing: ["Playing", &h4ADE80FF], buffering: ["Buffering", &hFFB454FF], paused: ["Paused", &h9CCEFFFF]
        ended: ["The stream has ended.", &h8B98A9FF], error: ["Playback error", &hFF7878FF], loading: ["Loading...", &hEBC16BFF]
    }
    look = looks[st]
    return { text: Loc(look[0]), color: look[1] }
end function

' Draws the readings when they changed. The tile only grows while shown, so it doesn't wobble as numbers change.
sub showHealth(st as String, rows as Object)
    key = st + FormatJson(rows)
    if key = m.health.shown then return
    m.health.shown = key
    tile = m.healthTile
    title = tile.findNode("healthTitle")
    state = tile.findNode("healthState")
    title.text = Loc("Stream health")
    look = healthLook(st)
    state.text = look.text
    state.color = look.color
    names = tile.findNode("healthNames")
    values = tile.findNode("healthValues")
    while names.getChildCount() < rows.Count()
        healthLabel(names, "0x8B9BB2FF")
        healthLabel(values, "0xE6ECF5FF")
    end while
    for i = 0 to names.getChildCount() - 1
        shown = i < rows.Count()
        nameLabel = names.getChild(i)
        valueLabel = values.getChild(i)
        nameLabel.visible = shown
        valueLabel.visible = shown
        if shown
            nameLabel.text = rows[i][0]
            valueLabel.text = rows[i][1]
        end if
    end for
    ' Inside: 28 around, a 24 gap between the columns; 40 a row under the title row.
    namesW = names.boundingRect().width
    values.translation = [28 + namesW + 24, 72]
    state.translation = [28 + title.boundingRect().width + 20, 22]
    w = 56 + namesW + 24 + values.boundingRect().width
    top = 56 + title.boundingRect().width + 20 + state.boundingRect().width
    if top > w then w = top
    if w > m.health.width then m.health.width = w
    bg = tile.findNode("healthBg")
    bg.width = m.health.width
    bg.height = 72 + 40 * rows.Count() + 22
    placeHealth()
end sub

' A station's tile at the bottom is where the channel info is drawn for a few seconds after tuning: it isn't drawn
' meanwhile, and goes on measuring, so the time spent buffering loses nothing. TV's tile ends above the info
' (placeHealth) and one at the top is nowhere near: both stay.
sub veilHealth()
    under = m.infoBar.visible = true and m.current <> invalid and m.current.isRadio = true and Left(Setting("healthCorner"), 6) = "bottom"
    setField(m.healthTile, "opacity", iifInt(under, 0, 1))
end sub

' The tile in its corner. At the bottom it ends a little above TV's channel info (infoBar: the name starts at 898), which
' comes and goes, and its tallest (five rows) starts where the message in the middle ends (fullStatusTop). A station's name, song and clock are always there: it goes
' below them, as far from the screen's edge as at the top. Left alone when it's there already.
sub placeHealth()
    corner = Setting("healthCorner")
    bg = m.healthTile.findNode("healthBg")
    x = iifInt(Right(corner, 4) = "left", 72, 1848 - bg.width)
    bottom = 884
    if m.current <> invalid and m.current.isRadio = true then bottom = 1080 - 54
    y = iifInt(Left(corner, 3) = "top", 54, bottom - bg.height)
    moveNode(m.healthTile, x, y)
end sub

function cornerIcon(corner as String) as String
    return "pkg:/images/ui/ic_corner_" + corner + ".png"
end function

sub healthLabel(column as Object, color as String)
    label = column.createChild("Label")
    label.height = 40
    label.font = "font:SmallSystemFont"
    label.color = color
end sub

' ------------------------------------------------------------------ Settings overlay

' The same sections, rows and order as the Android app, for what this app has.
function settingsSections() as Object
    playback = ["previewSound", "sleep", "infoSecs", "skipBrokenZap", "stallSecs", "health"]
    if Setting("health") = "on" then playback.Push("healthCorner")
    playback.Push("captions")
    return [
        { title: "Language", icon: "ic_globe", rows: ["lang"] }
        { title: "Start-up", icon: "ic_tv", rows: ["startMode", "opensWith"] }
        { title: "Browsing", icon: "ic_search", rows: ["hideGeo", "hideFailed", "skipFailedDays", "clearFailed", "primeFrom", "primeTo"] }
        { title: "Playback", icon: "ic_play", rows: playback }
        { title: "Data", icon: "ic_refresh", rows: ["refreshNow", "clearFavs", "clearStats", "clearRecents"] }
        { title: "About & updates", icon: "ic_info", rows: ["update", "autoUpdate"] }
    ]
end function

function settingTitle(key as String) as String
    titles = {
        lang: "Menu language"
        startMode: "Start in"
        opensWith: "Opens with"
        hideGeo: "Hide region-locked TV channels"
        hideFailed: "Hide streams that failed"
        skipFailedDays: "Skip failed streams for"
        clearFailed: "Clear failed streams"
        primeFrom: "Prime time starts"
        primeTo: "Prime time ends"
        previewSound: "Sound in the preview"
        sleep: "Sleep timer"
        infoSecs: "Channel info in full screen"
        skipBrokenZap: "Skip broken channels while surfing"
        stallSecs: "Give up on a stream after"
        health: "Stream health"
        healthCorner: "Stream health position"
        captions: "Closed captions"
        refreshNow: "Refresh lists now"
        clearFavs: "Clear groups"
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
        if updateAvailable() then about = about + MetaSep() + LocF("Version {0} is available", [Setting("updateVersion")])
        return about
    end if
    about = {
        lang: "Language for menus and messages"
        startMode: "Which mode WorldTV opens in"
        opensWith: "What shows when WorldTV opens"
        hideGeo: "Channels marked as working only in some countries"
        hideFailed: "Skip channels and stations that failed to play"
        skipFailedDays: "How long before a stream that failed is tried again"
        clearFailed: "Retry previously failed streams"
        primeFrom: "By the local time of each country"
        primeTo: "By the local time of each country"
        previewSound: "Turn off to hear sound only in full screen"
        sleep: "Automatically stop playback"
        infoSecs: "How long the name stays up after changing channel"
        skipBrokenZap: "Automatically try next channel on UP / DOWN"
        stallSecs: "How long to wait for a stream that doesn't load"
        health: "Playback details in a corner of the screen"
        healthCorner: "The corner where they appear"
        captions: "Shown when a stream includes captions"
        refreshNow: "Reload country and channel lists"
        clearFavs: "Delete all groups"
        clearStats: "Reset watching and listening stats"
        clearRecents: "Remove recently played history"
        autoUpdate: "Once a day, when WorldTV opens"
    }
    if key = "startMode" and settingValue(key) = "last" and Setting("opensWith") = "last" then return Loc("The same list, channel and full screen as when you left")
    return Loc(about[key])
end function

' What a setting is when it was never changed. Settings not listed here aren't kept as a value.
' A Settings row's value; "" for rows that aren't a stored setting (actions such as Clear or Refresh).
function settingValue(key as String) as String
    if key = "sleep" then return iifStr(sleepMinutesLeft() > 0, "", "0")
    if SettingDefault(key) = invalid then return ""
    ' Up to 0.6.1 OK saved "on" or "off" here: anything but What was playing is The menu.
    if key = "opensWith" and Setting(key) <> "last" then return "menu"
    return Setting(key)
end function

function secsText(secs as Dynamic) as String
    return LocF("{0} s", [secs])
end function

function secsChoices(values as Object) as Object
    out = []
    for each n in values
        out.Push([n.ToStr(), secsText(n)])
    end for
    return out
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
    else if key = "sleep"
        out = [["0", Loc("Off")]]
        for each n in [15, 30, 45, 60, 90]
            out.Push([n.ToStr(), minsText(n)])
        end for
        return out
    else if key = "infoSecs"
        return secsChoices([3, 5, 10])
    else if key = "stallSecs"
        return secsChoices([10, 15, 25, 40])
    else if key = "health"
        return [["off", Loc("Hidden")], ["on", Loc("Shown")]]
    else if key = "primeFrom" or key = "primeTo"
        hours = []
        for h = 0 to 23
            hours.Push([h.ToStr(), clockText(h, 0, m.clock24 = true)])
        end for
        return hours
    else if key = "healthCorner"
        return [["top-left", Loc("Top left")], ["top-right", Loc("Top right")], ["bottom-left", Loc("Bottom left")], ["bottom-right", Loc("Bottom right")]]
    else if key = "skipFailedDays"
        return [["7", daysText(7)], ["30", daysText(30)], ["90", daysText(90)], ["0", Loc("Forever")]]
    else if key = "opensWith"
        return [["menu", Loc("The menu")], ["last", Loc("What was playing")]]
    else if settingValue(key) <> ""
        return [["on", Loc("On")], ["off", Loc("Off")]]
    end if
    return []
end function

' The value OK switches a setting of two values to.
function otherValue(key as String) as String
    choices = settingChoices(key)
    return iifStr(settingValue(key) = choices[0][0], choices[1][0], choices[0][0])
end function

' A choice's name; the value itself when it isn't one of the choices.
function choiceName(key as String, val as String) as String
    return pairName(settingChoices(key), val)
end function

' The name of a value in a list of [value, name]; the value itself when it isn't in it.
function pairName(pairs as Object, val as String) as String
    for each v in pairs
        if v[0] = val then return v[1]
    end for
    return val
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
    label = choiceName(key, cur)
    ' A value an older version offered.
    if label = cur and (key = "infoSecs" or key = "stallSecs") then label = secsText(cur)
    return label + iifStr(choices.Count() > 2, "  >", "")
end function

function clearCount(key as String) as Integer
    if key = "clearFavs" then return m.savedGroups.Count()
    if key = "clearRecents" then return m.recents.Count()
    if key = "clearFailed" then return m.failed.list.Count()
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
    syncCovered()
end sub

sub showSettingsSection(idx as Integer)
    sec = settingsSections()[idx]
    changed = (idx <> m.settingsSectionIdx or m.settingKeys.Count() <> sec.rows.Count())
    row = m.settingsList.itemFocused
    was = ""
    if row >= 0 and row < m.settingKeys.Count() then was = m.settingKeys[row]
    m.settingsSectionIdx = idx
    m.settingKeys = sec.rows
    m.settingsSection.text = Loc(sec.title)
    nav = m.settingsNav.content
    for i = 0 to nav.getChildCount() - 1
        nav.getChild(i).shortDescriptionLine2 = iifStr(i = idx, "active", "")
    end for

    rootNode = CreateObject("roSGNode", "ContentNode")
    at = 0
    for each key in sec.rows
        if key = was then at = rootNode.getChildCount()
        node = rootNode.CreateChild("ContentNode")
        node.title = settingTitle(key)
        node.description = settingAbout(key)
        node.shortDescriptionLine1 = settingLabel(key)
    end for
    ' The same rows with new values: keep the highlight where it is. A row came or went (Stream health's position):
    ' the highlight stays on the same setting. Another section starts at its top.
    if changed or not copySettingsContent(rootNode, m.settingsList.content)
        m.settingsList.content = rootNode
        m.settingsList.jumpToItem = at
    end if

    m.settingsNote.visible = (sec.title = "About & updates")
    if m.settingsNote.visible
        nl = Chr(10)
        m.settingsNote.text = Loc("New versions: github.com/hcallen/WorldTV-Roku") + nl + Loc("A Roku app can't install its own updates.") + nl + nl + Loc("TV channels: iptv-org  ·  Radio: radio-browser.info") + nl + Loc("WorldTV hosts no video or audio; it only plays publicly listed streams.") + nl + nl + Loc("No accounts, ads or tracking") + nl + Loc("Your settings, groups, own channels, Recent and stats stay on this Roku.") + nl + Loc("Channel lists come from iptv-org and radio-browser.info, which also receives your radio searches. Streams, logos and song artwork come from their own servers, and the update check asks GitHub. Like any website, they can see your internet address.")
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
        applySetting(key, otherValue(key))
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

sub applySetting(key as String, value as String)
    if key = "sleep"
        setSleepTimer(Val(value))
        return
    end if
    if not savedOk(SaveSetting(key, value)) then return
    if key = "lang"
        ApplyMenuLanguage(value)
        refreshLocalizedUi()
        m.settingsNav.content = invalid ' its names change too
    else if key = "hideGeo" or key = "hideFailed"
        refilterList()
    else if key = "skipFailedDays"
        if dropExpiredFailed() then refilterFailed()
    else if key = "previewSound"
        applyPreviewAudioState()
    else if key = "captions"
        applyCaptionsSetting()
    else if key = "infoSecs"
        applyInfoDuration()
    else if key = "stallSecs"
        applyStallSecs()
    else if key = "health"
        syncHealth()
    else if key = "primeFrom" or key = "primeTo"
        ' The lists follow once they're back on screen (syncPrime).
        m.prime = invalid
    else if key = "healthCorner"
        placeHealth()
        veilHealth()
    end if
end sub

sub clearData(key as String)
    if key = "clearFavs"
        previousKeys = m.favoriteKeys
        if not saveNewGroups([]) then return
        if m.activeGroupType = "favorites"
            showGroupList(0)
        else
            for each k in previousKeys
                refreshMarker(k)
            end for
        end if
        showToast(Loc("Groups cleared"))
    else if key = "clearRecents"
        if not savedOk(SaveChannelList("recents", [])) then return
        m.recents = []
        if m.activeGroupType = "recent" then showRecent()
        showToast(Loc("Recent cleared"))
    else if key = "clearStats"
        freshStats = NewStats()
        ' What is on goes on counting, as one play; what stopped or hasn't started yet counts once it plays.
        playing = m.playRecorded and not m.streamFailed and not m.sleepEnded
        if playing then RecordChannelPlay(freshStats, m.current)
        if not savedOk(SaveStats(freshStats)) then return
        m.stats = freshStats
        m.playCounted = playing
        resetWatchTime()
        m.watchDirtyMins = 0
        showToast(Loc("Stats cleared"))
    else if key = "clearFailed"
        freshFailed = NewFailed()
        if not savedOk(SaveFailed(freshFailed)) then return
        m.failed = freshFailed
        refilterFailed()
        showToast(Loc("Failed streams list cleared"))
    end if
    ' What was cleared made room: the next save tries the rest of the history whole.
    m.historyStep = 0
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
    return isNewerVersion(Setting("updateVersion"), appVersion())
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
        if Setting("autoUpdate") <> "on" then return
        age = nowEpoch() - Val(Setting("updateChecked"))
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
        SafeRegWriteMany([["set_updateChecked", nowEpoch().ToStr()], ["set_updateVersion", res.items[0]]])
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
    showToast(LocF("Version {0} is available", [Setting("updateVersion")]))
end sub

sub refreshLocalizedUi()
    applyStaticTranslations()
    buildMenu()
    if isBrowseGroup(false)
        refreshBrowseLabels()
    else if m.activeGroupType = "search"
        buildFilters()
    else if groupShown()
        buildFilters()
    else if m.activeGroupType = "favorites"
        m.listTitle.text = Loc("Groups")
    else if m.activeGroupType = "recent"
        m.listTitle.text = Loc("Recent")
    else if m.activeGroupType = "customs"
        m.listTitle.text = customsTitle()
    else if m.activeGroupType = "popular"
        m.listTitle.text = Loc("Popular worldwide")
    end if
    if listHasRows()
        idx = m.channelList.itemFocused
        setListRows(m.shownCountries, m.shownChannels, m.showAddRow, "")
        keepHighlight(idx)
    else
        refreshEmptyList()
    end if
    if m.current <> invalid
        showMetaLine(m.nowMeta, m.current)
        updateRadioStage()
        if m.statusMsg <> invalid then setField(m.playerStatus, "text", Loc(m.statusMsg))
    end if
    updateHints(iifStr(m.channelList.hasFocus(), "list", "menu"))
end sub

' An empty list's message again, in the menu language just chosen.
sub refreshEmptyList()
    if m.activeGroupType = "favorites"
        showFavorites()
    else if m.activeGroupType = "recent"
        showRecent()
    else if m.activeGroupType = "search" or (m.activeGroupType = "popular" and m.listTask = invalid)
        renderDirectoryResults()
    else if m.listTask <> invalid or hasText(m.listError) or m.browseReq = ""
        showNoRows()
    else
        reapplyCurrentCountryFilter()
    end if
end sub

' The list again after what the settings hide has changed. Groups show all they hold.
sub refilterList()
    if m.activeGroupType <> "favorites" then reapplyCurrentListSettings()
end sub

' With Hide failed on, the channels that have a stream that works.
function withoutFailed(items as Object) as Object
    if Setting("hideFailed") <> "on" then return items
    dropExpiredFailed()
    out = []
    for each c in items
        if not channelFailed(c) then out.Push(c)
    end for
    return out
end function

' And after other streams count as failed: only a list that hides them changes.
sub refilterFailed()
    if Setting("hideFailed") = "on" then refilterList()
end sub

sub reapplyCurrentListSettings()
    idx = m.channelList.itemFocused
    if isBrowseGroup(false) and m.rawCountryItems.Count() > 0
        reapplyCurrentCountryFilter()
    else if m.activeGroupType = "favorites"
        showFavorites()
    else if (m.activeGroupType = "search" or m.activeGroupType = "popular") and m.directoryResults <> invalid
        renderDirectoryResults()
    else
        return
    end if
    keepHighlight(idx)
end sub

' After the list was built again: the highlight stays on the same row, or on the last one.
sub keepHighlight(idx as Integer)
    total = rowsAbove() + m.shownChannels.Count()
    if total = 0
        ' The last channel is gone: the menu takes the highlight, or nothing on screen would have it.
        if m.channelList.hasFocus() then focusMenuList()
        return
    end if
    if idx < 0 then return
    if idx >= total then idx = total - 1
    ensureRows(idx - rowsAbove())
    m.channelList.jumpToItem = idx
end sub

' The open group's channels, or the list of groups.
sub showFavorites()
    if groupShown()
        buildFilters()
        g = m.savedGroups[m.openedGroup]
        setListRows([], GroupSorted(g.items, g.sort, m.stats), false, Loc(iifStr(m.radioMode, "This group is empty. Press * on a station to add it.", "This group is empty. Press * on a channel to add it.")))
        return
    end if
    rows = []
    for each at in modeGroups(m.radioMode)
        rows.Push(m.savedGroups[at])
    end for
    setListRows(rows, [], true, "")
end sub

sub showRecent()
    setListRows([], forMode(m.recents), false, Loc("Nothing played yet."))
end sub

sub showCustoms()
    setListRows([], forMode(m.customs), true, "")
end sub

sub applyCaptionsSetting()
    if Setting("captions") = "on"
        m.videoPlayer.globalCaptionMode = "On"
    else
        m.videoPlayer.globalCaptionMode = "Off"
    end if
end sub

' ------------------------------------------------------------------ sleep timer & toast


function sleepMinutesLeft() as Integer
    if m.sleepEndEpoch <= 0 then return 0
    remainingSec = m.sleepEndEpoch - nowEpoch()
    if remainingSec <= 0 then return 0
    return Int((remainingSec + 59) / 60)
end function

sub setSleepTimer(minutes as Integer)
    m.sleepWarned = false
    if minutes <= 0
        m.sleepEndEpoch = 0
        m.sleepTimer.control = "stop"
        showToast(Loc("Sleep timer off"))
    else
        m.sleepEndEpoch = nowEpoch() + minutes * 60
        m.sleepTimer.control = "start"
        showToast(LocF("Sleep timer: {0} min", [minutes]))
    end if
    ' A new timer chosen after the last one ended: playing starts again, which updates the clock too. Off leaves
    ' it stopped, with OK still there to play again.
    if m.sleepEnded and minutes > 0 and retryStopped() then return
    updateRadioClock()
end sub

sub onSleepTick()
    if m.sleepEndEpoch <= 0 then return
    remainingSec = m.sleepEndEpoch - nowEpoch()
    if remainingSec <= 0
        m.sleepEndEpoch = 0
        cancelRandom()
        m.zapDir = 0
        trackWatch(false)
        m.sleepEnded = true
        refreshInfoKeys()
        m.sleepTimer.control = "stop"
        m.videoPlayer.control = "stop"
        m.audioPlayer.control = "stop"
        saveAllPending()
        showPlayerStatus("Sleep timer ended")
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

' Whether * reaches the app in the lists: while a station plays, the Roku keeps the key for its own panel.
function starWorks() as Boolean
    if m.current = invalid or m.current.isRadio <> true then return true
    return m.audioPlayer.state <> "playing" and m.audioPlayer.state <> "buffering"
end function

sub updateHints(where as String)
    ' Hidden under a panel or full screen: focusArea sets the keys again on the way back.
    if m.browseGroup.visible = false then return
    if where = "list"
        ' What OK, RIGHT and * do depends on the row: Add a channel and a country (in search) only open.
        m.listRowKind = focusedRowKind()
        if m.listRowKind = "add" and m.activeGroupType = "favorites"
            keys = [keyHint("ok", "New group")]
        else if m.listRowKind = "add"
            keys = [keyHint("ok", iifStr(m.radioMode, "Add a station", "Add a channel"))]
        else if m.listRowKind = "country" or m.listRowKind = "group"
            keys = [keyHint("ok", "Open")]
        else
            keys = [keyHint("ok", "Play, then full screen")]
            if m.current <> invalid then keys.Push(keyHint("right", "Full screen"))
            if starWorks() then keys.Push(keyHint("star", iifStr(m.showAddRow, "Groups or delete", "Add to or remove from a group")))
        end if
        if listJumps() then keys.Push(keyHint("hold updown", "Jump by letter"))
        if m.chipBar.visible then keys.Push(keyHint("replay", iifStr(groupShown(), "Sort and edit", "Filters")))
        if groupShown()
            keys.Push(keyHint("left", "Show menu"))
            keys.Push(keyHint("back", "Groups"))
        else
            keys.Push(keyHint("left or back", "Show menu"))
        end if
    else if where = "chips" and groupShown()
        keys = [keyHint("leftright", "Pick what to do"), keyHint("ok", "Choose")]
        if listHasRows() then keys.Push(keyHint("down or back", "Back to the list")) else keys.Push(keyHint("back", "Groups"))
        keys.Push(keyHint("left", "Show menu, from the first one"))
    else if where = "chips"
        keys = [keyHint("leftright", "Pick a filter"), keyHint("ok", "Choose"), keyHint("down or back", "Back to the list"), keyHint("left", "Show menu, from the first filter")]
    else if where = "mode"
        keys = [keyHint("leftright", "Pick TV or Radio"), keyHint("ok", "Switch"), keyHint("down or back", "Back to menu")]
    else
        keys = [keyHint("ok", "Open"), keyHint("right", iifStr(m.radioMode, "Go into station list", "Go into channel list")), keyHint("up", "TV / Radio switch, from the top")]
    end if
    showKeys(m.listKeys, keys)
end sub

' Full screen: the Roku opens its own panel on * while something plays, so only holding OK is shown for the
' options; changing channel only where there is a list to change in; after a stream failed or the sleep
' timer ended, OK tries again.
function fullscreenKeys() as Object
    keys = []
    if m.playlist.Count() > 1
        if m.current.isRadio = true
            keys.Push(keyHint("updown", "Change station"))
        else
            keys.Push(keyHint("updown", "Change channel"))
        end if
    end if
    keys.Push(keyHint("hold ok", "Options"))
    if previousOfKind() <> invalid then keys.Push(keyHint("replay", "Previous"))
    if m.streamFailed or m.sleepEnded
        keys.Push(keyHint("ok", "Try again"))
        keys.Push(keyHint("back", "Close"))
    else
        keys.Push(keyHint("ok or back", "Close"))
    end if
    keys.Push(keyHint("left", "List"))
    keys.Push(keyHint("playpause", "Pause"))
    return keys
end function

' The full-screen keys again while they show: OK tries again once playing has stopped.
sub refreshInfoKeys()
    if m.infoBar.visible then showKeys(m.infoKeys, fullscreenKeys())
end sub

' Holding UP or DOWN jumps by letter: in a list longer than the screen with an A-Z part.
function listJumps() as Boolean
    if m.listAlphaStart = invalid
        m.listAlphaStart = AlphaStart(m.shownChannels)
        ' A group in another order may have a stretch that happens to be A-Z.
        if groupShown() and m.savedGroups[m.openedGroup].sort <> "az" then m.listAlphaStart = m.shownChannels.Count()
    end if
    return m.shownChannels.Count() > 9 and m.listAlphaStart < m.shownChannels.Count()
end function

' One key hint: the keys (images/ui/key_*.png names, "or", "hold") and what they do.
function keyHint(keys as String, text as String) as Object
    return { keys: keys, text: Loc(text) }
end function

' Hints on a KeyHints node; the same ones again, in the same width, change nothing. shown goes last: it lays them out.
sub showKeys(node as Object, keys as Object)
    words = { or: Loc("or"), hold: Loc("Hold") }
    shown = FormatJson([keys, words, node.maxWidth])
    if node.shown = shown then return
    node.words = words
    node.hints = keys
    node.shown = shown
end sub

'  Details start with the channel's country code ("US  ·  Music  ·  720p").
function isCountryCode(p as String) as Boolean
    return Len(p) = 2 and p = UCase(p) and p <> LCase(p)
end function

' The country code a channel's details start with, or "".
function metaCountry(meta as Dynamic) as String
    if not hasText(meta) then return ""
    p = meta.Split(MetaSep())[0]
    if not isCountryCode(p) then return ""
    return p
end function

' The flag of the country a channel's details start with, or "".
function metaFlag(meta as Dynamic) as String
    p = metaCountry(meta)
    if p = "" then return ""
    return flagUri(p)
end function

' A channel's or station's country as ISO writes it ("GB"), or "" when nothing says: lists by category or language
' don't, but an iptv-org id ends in it ("CNN.us@HD").
function channelCountry(c as Object) as String
    if hasText(c.country) then return IsoCountry(c.country)
    code = metaCountry(c.meta)
    if code = "" then return TvIdCountry(c)
    return IsoCountry(code)
end function

' A most-played row's details in Stats: "TV  ·  43 plays  ·  United States  ·  Relax".
function statDetails(t as Object) as String
    parts = [Loc(iifStr(t.isRadio = true, "Radio", "TV")), countText(t.plays, "1 play", "{0} plays")]
    meta = metaOf(t)
    if meta <> "" then parts.Push(LocMeta(meta))
    return parts.Join(MetaSep())
end function

' A channel's or station's details with its country first, as every row and details line shows them: a list by
' category or language (channels from every country) says no country, and channelCountry finds it.
function metaOf(c as Object) as String
    meta = ""
    if hasText(c.meta) then meta = c.meta
    if metaCountry(meta) <> "" then return meta
    code = channelCountry(c)
    if not isCountryCode(code) then return meta
    if meta = "" then return code
    return code + MetaSep() + meta
end function

' Whether a country or a category (TV) or genre (radio) is chosen in the filters.
function filtersNarrow() as Boolean
    return browseCountry() <> "ALL" or browseCategory() <> "any"
end function

' Search results with the filters in use: the country, the category (TV) or genre (radio), the broadcast language
' and settings like Hide streams that failed.
function searchFiltered(items as Object, reqType as String) as Object
    items = inCategoryOnly(filterChannels(items, reqType), browseCategory())
    if browseCountry() = "ALL" then return items
    country = IsoCountry(browseCountry())
    out = []
    for each c in items
        if channelCountry(c) = country then out.Push(c)
    end for
    return out
end function

' A favorite stream's place among its channel's, from its details ("Stream 2 of 3"): [2, 3], else invalid.
function streamOf(p as String) as Dynamic
    w = p.Split(" ")
    if w.Count() <> 4 or w[0] <> "Stream" or w[2] <> "of" then return invalid
    a = Int(Val(w[1]))
    b = Int(Val(w[3]))
    if a < 1 or b < a or w[1] <> a.ToStr() or w[3] <> b.ToStr() then return invalid
    return [a, b]
end function

' A category or a station's genre. Among those "country" is the music: the text "Country" is a land (translations
' are found whatever the case).
function genreText(w as String) as String
    if LCase(w) <> "country" then return Loc(w)
    music = Loc("Country music")
    return iifStr(music = "Country music", w, music)
end function

' Channel details in the menu language ("US  ·  Music / Kids  ·  720p", from the fetch task in English): each
' part, and each of several values in a part. "3 streams" is counted; the country's code at the start shows as its name.
function LocMeta(meta as Dynamic) as String
    if not hasText(meta) then return ""
    out = []
    for each p in meta.Split(MetaSep())
        n = Int(Val(p))
        if out.Count() = 0 and isCountryCode(p)
            out.Push(countryName(p, false))
        else if n > 1 and p = n.ToStr() + " streams"
            out.Push(LocF("{0} streams", [n]))
        else if streamOf(p) <> invalid
            out.Push(LocF("Stream {0} of {1}", streamOf(p)))
        else
            tw = []
            for each w in SplitValues(p)
                tw.Push(genreText(w))
            end for
            out.Push(tw.Join(ValueSep()))
        end if
    end for
    return out.Join(MetaSep())
end function

' Keys on the channel list.
function channelListKey(key as String) as Boolean
    if key = "up" and m.channelList.itemFocused <= 0 and m.chipBar.visible
        focusChipBar()
        return true
    else if key = "replay" or key = "rewind"
        ' Back to the top, and to the filters when there are some: no scrolling up a long list. (The list
        ' itself takes REWIND to go up a page, so it only arrives here at the top.)
        m.channelList.jumpToItem = 0
        focusChipBar()
        return true
    else if key = "back" and groupShown()
        closeSavedGroup()
        return true
    else if key = "left" or key = "back"
        focusMenuList()
        return true
    else if key = "right"
        if m.current <> invalid then enterFullscreen()
        return true
    else if key = "options"
        idx = m.channelList.itemFocused
        chIdx = idx - rowsAbove()
        if chIdx >= 0 and chIdx < m.shownChannels.Count()
            target = m.shownChannels[chIdx]
            if target.tied <> true and m.activeGroupType <> "favorites" and streamCount(groupFor(target)) > 1
                openStreamChoices(m.shownChannels, chIdx, true)
            else
                m.optionsFromList = { list: m.shownChannels, idx: chIdx }
                openGroupsPage(favoriteEntry(target))
            end if
        end if
        return true
    end if
    return false
end function

' ------------------------------------------------------------------ remote keys

function onKeyEvent(key as String, press as Boolean) as Boolean
    if letterRunKey(key, press) then return true
    ' Handle OK key-up in full screen for short-press vs Hold OK (matches Android TV)
    if not press
        if m.fullscreen and not m.optionsOverlay.visible and key = "OK"
            m.holdOkTimer.control = "stop"
            if m.okDownInFs and not m.okHoldFired
                m.okDownInFs = false
                if retryStopped()
                else if m.infoBar.visible
                    hideInfoBar()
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
        else if m.pickerLetters
            if key = "left" or key = "rewind"
                jumpPickerLetter(-1)
                return true
            else if key = "right" or key = "fastforward"
                jumpPickerLetter(1)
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
            hideInfoBar()
            return true
        else if key = "back"
            backFromFullscreen()
            return true
        else if key = "left"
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
            if m.current = invalid or retryStopped() then return true
            ' While a playlist link is read the player still holds the stream before: Play would start that one
            ' under this channel's name.
            if m.loaded = invalid then return true
            player = activePlayer()
            if player.state = "playing"
                player.control = "stop"
                showPlayerStatus("Paused")
            else
                player.control = "play"
            end if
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
            if listHasRows()
                focusChannelList()
            else if key = "back" and groupShown()
                closeSavedGroup()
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
            focusModeSwitch()
            return true
        else if key = "rewind"
            m.menuList.jumpToItem = 0
            focusModeSwitch()
            return true
        else if key = "right"
            if listHasRows()
                focusChannelList()
            else if m.chipBar.visible
                focusChipBar()
            end if
            return true
        else if key = "back"
            if m.exitArmed and m.exitSpan.TotalMilliseconds() < 2500
                saveAllPending()
                return false
            end if
            m.exitArmed = true
            m.exitSpan.Mark()
            showToast(Loc("Press BACK again to exit"))
            return true
        end if
    end if

    ' Channel list
    if m.channelList.hasFocus() then return channelListKey(key)

    return false
end function
