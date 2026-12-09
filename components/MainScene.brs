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

    m.tvBtnBg = m.top.findNode("tvBtnBg")
    m.tvBtnIcon = m.top.findNode("tvBtnIcon")
    m.tvBtnLabel = m.top.findNode("tvBtnLabel")
    m.radioBtnBg = m.top.findNode("radioBtnBg")
    m.radioBtnIcon = m.top.findNode("radioBtnIcon")
    m.radioBtnLabel = m.top.findNode("radioBtnLabel")
    m.searchBtnBg = m.top.findNode("searchBtnBg")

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
    m.optionsList = m.top.findNode("optionsList")
    m.settingsOverlay = m.top.findNode("settingsOverlay")
    m.settingsList = m.top.findNode("settingsList")

    m.toastBox = m.top.findNode("toastBox")
    m.toastLabel = m.top.findNode("toastLabel")
    m.fsFocus = m.top.findNode("fsFocus")

    m.holdOkTimer = m.top.findNode("holdOkTimer")
    m.infoTimer = m.top.findNode("infoTimer")
    m.toastTimer = m.top.findNode("toastTimer")
    m.sleepTimer = m.top.findNode("sleepTimer")
    m.clockTimer = m.top.findNode("clockTimer")

    ' App state
    m.radioMode = (LoadSetting("radioMode", "false") = "true")
    m.fullscreen = false
    m.menuExpanded = true
    m.modeBtnFocus = 0 ' 0 = none, 1 = TV, 2 = Radio
    m.searchBtnFocus = false
    m.chipBarFocused = false
    m.chips = []
    m.chipNodes = []
    m.activeChipIdx = 0
    m.chipFocusIdx = 0
    m.countryAllChannels = []
    m.lastMenuIdx = 0
    m.lastSettingIdx = 1
    m.fetchToken = 0
    m.activeGroupKey = ""
    m.activeGroupType = ""
    m.focusListWhenLoaded = true
    m.lastTvCountry = "US"
    m.lastRadioCountry = "US"

    m.tvCountries = []
    m.radioCountries = []
    m.menuItems = []
    m.settingKeys = []
    m.shownChannels = []
    m.playlist = []
    m.playIndex = -1
    m.current = invalid
    m.prevChannel = invalid
    m.prevPlaylist = invalid
    m.prevPlayIndex = -1

    m.favorites = LoadChannelList("favorites")
    m.recents = LoadChannelList("recents")
    m.failedUrls = {}
    m.randomMode = false
    m.randomAttempts = 0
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
    m.clockTimer.control = "start"

    applyCaptionsSetting()
    updateModeButtons()
    buildMenu()
    applyBrowseLayout()
    updateHints("menu")
    m.menuList.setFocus(true)

    ' Kick off initial data loads
    startFetch("tv_countries", "")
    if m.radioMode
        startFetch("radio_countries", "")
        openGroup("radio_country", "US", "United States")
    else
        openGroup("tv_country", "US", "United States")
    end if
end sub

' ------------------------------------------------------------------ layout (collapsible menu + preview)

sub applyBrowseLayout()
    if m.fullscreen then return

    foldOn = (LoadSetting("foldMenu", "on") = "on")
    showMenu = (not foldOn) or m.menuExpanded
    m.menuColumn.visible = showMenu

    if showMenu
        ' 3-column layout: Menu (48..428), Channels (464..1304), Preview (1340..1872)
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
        ' 2-column folded layout: Channels (56..896), HUGE Preview (940..1864)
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

' ------------------------------------------------------------------ fetching

sub startFetch(reqType as String, param as String)
    m.fetchToken = m.fetchToken + 1
    task = CreateObject("roSGNode", "FetchTask")
    task.requestType = reqType
    task.param = param
    task.token = m.fetchToken
    task.observeField("result", "onFetchResult")
    if reqType = "tv_countries" or reqType = "radio_countries"
        m.countriesTask = task
    else
        m.listTask = task
        m.listToken = m.fetchToken
    end if
    task.control = "RUN"
end sub

sub onFetchResult(event as Object)
    res = event.getData()
    if res = invalid then return
    req = res.requestType

    if req = "tv_countries"
        if res.ok and res.items.Count() > 0
            m.tvCountries = res.items
            if not m.radioMode then buildMenu()
        end if
        return
    else if req = "radio_countries"
        if res.ok and res.items.Count() > 0
            m.radioCountries = res.items
            if m.radioMode then buildMenu()
        end if
        return
    end if

    if res.token <> m.listToken then return

    if not res.ok
        if m.randomMode
            m.randomMode = false
            showToast(res.error)
            return
        end if
        setChannels([], res.error)
        return
    end if

    items = filterChannels(res.items)
    if m.randomMode
        if items.Count() = 0
            m.randomMode = false
            showToast("No matching channels found")
            return
        end if
        playRandomFromList(items)
        return
    end if

    if m.activeGroupType = "tv_country" or m.activeGroupType = "radio_country"
        m.countryAllChannels = items
        buildCountryChips(items)
    else
        m.countryAllChannels = []
        clearChips()
    end if

    setChannels(items, "No channels found.")
    if m.focusListWhenLoaded and items.Count() > 0 and not m.fullscreen and not m.settingsOverlay.visible and not m.optionsOverlay.visible
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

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
                    if counts.DoesExist(gt)
                        counts[gt] = counts[gt] + 1
                    else
                        counts[gt] = 1
                    end if
                end if
            end for
        end if
    end for

    cats = []
    for each k in counts
        if not m.radioMode or counts[k] >= 2
            cats.Push({ label: k, count: counts[k] })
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
        text = ch.label + "  " + ch.count.ToStr()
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

    ' Keep focused (or active) chip smoothly inside the 840px viewport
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
        setChannels(m.countryAllChannels, "No channels found.")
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
    setChannels(out, "No channels in this category.")
end sub

function filterChannels(items as Object) as Object
    hideGeo = (LoadSetting("hideGeo", "off") = "on")
    if not hideGeo then return items
    out = []
    for each c in items
        if not (c.geoBlocked = true) then out.Push(c)
    end for
    return out
end function

' ------------------------------------------------------------------ menu & lists

sub updateModeButtons()
    if not m.radioMode
        ' TV active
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
        ' Radio active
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
    if m.searchBtnFocus
        m.searchBtnBg.uri = "pkg:/images/ui/pill_dark_focus.9.png"
    else
        m.searchBtnBg.uri = "pkg:/images/ui/card_idle.9.png"
    end if
end sub

sub switchMode(toRadio as Boolean)
    if toRadio = m.radioMode then return
    m.radioMode = toRadio
    SaveSetting("radioMode", iifStr(m.radioMode, "true", "false"))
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
    items.Push({ type: "favorites", id: "fav", title: "Favorites", count: "", icon: "pkg:/images/ui/ic_star_gold.png" })
    items.Push({ type: "recent", id: "recent", title: "Recent", count: "", icon: "pkg:/images/ui/ic_recent.png" })
    items.Push({ type: "search", id: "search", title: "Search", count: "", icon: "pkg:/images/ui/ic_search.png" })
    if m.radioMode
        items.Push({ type: "random", id: "random", title: "Random station", count: "", icon: "pkg:/images/ui/ic_random.png" })
        items.Push({ type: "radio_popular", id: "popular", title: "Popular worldwide", count: "", icon: "pkg:/images/ui/ic_popular.png" })
    else
        items.Push({ type: "random", id: "random", title: "Random channel", count: "", icon: "pkg:/images/ui/ic_random.png" })
    end if
    items.Push({ type: "settings", id: "settings", title: "Settings", count: "", icon: "pkg:/images/ui/ic_settings.png" })

    if not m.radioMode
        items.Push({ type: "header", id: "h_cat", title: "TV CATEGORIES", count: "", icon: "" })
        for each cat in m.tvCategories
            items.Push({ type: "tv_category", id: cat.id, title: cat.name, count: "", icon: "" })
        end for
        items.Push({ type: "header", id: "h_ctry", title: "TV BY COUNTRY", count: "", icon: "" })
        if m.tvCountries.Count() = 0
            items.Push({ type: "tv_country", id: "US", title: "United States", count: "", icon: "" })
            items.Push({ type: "tv_country", id: "GB", title: "United Kingdom", count: "", icon: "" })
            items.Push({ type: "tv_country", id: "CA", title: "Canada", count: "", icon: "" })
            items.Push({ type: "tv_country", id: "DE", title: "Germany", count: "", icon: "" })
            items.Push({ type: "tv_country", id: "FR", title: "France", count: "", icon: "" })
            items.Push({ type: "tv_country", id: "JP", title: "Japan", count: "", icon: "" })
        else
            for each c in m.tvCountries
                items.Push({ type: "tv_country", id: c.code, title: c.name, count: "", icon: "" })
            end for
        end if
    else
        items.Push({ type: "header", id: "h_rgen", title: "RADIO GENRES", count: "", icon: "" })
        for each g in m.radioGenres
            items.Push({ type: "radio_genre", id: g.id, title: g.name, count: "", icon: "" })
        end for
        items.Push({ type: "header", id: "h_rctry", title: "RADIO BY COUNTRY", count: "", icon: "" })
        if m.radioCountries.Count() = 0
            items.Push({ type: "radio_country", id: "US", title: "United States", count: "", icon: "" })
            items.Push({ type: "radio_country", id: "GB", title: "United Kingdom", count: "", icon: "" })
            items.Push({ type: "radio_country", id: "CA", title: "Canada", count: "", icon: "" })
            items.Push({ type: "radio_country", id: "DE", title: "Germany", count: "", icon: "" })
            items.Push({ type: "radio_country", id: "FR", title: "France", count: "", icon: "" })
            items.Push({ type: "radio_country", id: "JP", title: "Japan", count: "", icon: "" })
        else
            for each c in m.radioCountries
                cnt = ""
                if c.count <> invalid then cnt = c.count.ToStr()
                items.Push({ type: "radio_country", id: c.code, title: c.name, count: cnt, icon: "" })
            end for
        end if
    end if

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
    else if it.type = "settings"
        openSettings()
        return
    end if

    m.focusListWhenLoaded = true
    openGroup(it.type, it.id, it.title)
    if m.shownChannels.Count() > 0
        m.focusListWhenLoaded = false
        focusChannelList()
    end if
end sub

sub openGroup(gType as String, gId as String, title as String)
    m.randomMode = false
    m.activeGroupType = gType
    m.activeGroupKey = gType + ":" + gId
    updateMenuActiveState()
    m.listTitle.text = title
    m.listCount.text = ""
    clearChips()

    if gType = "tv_country" then m.lastTvCountry = gId
    if gType = "radio_country" then m.lastRadioCountry = gId

    if gType = "favorites"
        list = []
        for each c in m.favorites
            if (c.isRadio = true) = m.radioMode then list.Push(c)
        end for
        setChannels(list, "No favorites yet. Press * on any channel to add it.")
        return
    else if gType = "recent"
        list = []
        for each c in m.recents
            if (c.isRadio = true) = m.radioMode then list.Push(c)
        end for
        setChannels(list, "Nothing played yet.")
        return
    end if

    setChannels([], "Loading...")
    startFetch(gType, gId)
end sub

sub setChannels(list as Object, emptyMsg as String)
    m.shownChannels = list
    rootNode = CreateObject("roSGNode", "ContentNode")
    curKey = ChannelKey(m.current)
    for i = 0 to list.Count() - 1
        c = list[i]
        node = rootNode.CreateChild("ContentNode")
        node.title = c.name
        node.description = c.meta
        if c.logo <> invalid
            node.HDPosterUrl = c.logo
        else
            node.HDPosterUrl = ""
        end if
        node.shortDescriptionLine1 = (i + 1).ToStr()

        flags = ""
        if IsFavorite(m.favorites, c) then flags = "fav"
        if curKey <> "" and ChannelKey(c) = curKey
            if flags <> "" then flags = flags + "|play" else flags = "play"
        end if
        node.shortDescriptionLine2 = flags
    end for
    m.channelList.content = rootNode
    if list.Count() = 0
        m.listStatus.text = emptyMsg
        m.listStatus.visible = true
        m.listCount.text = ""
    else
        m.listStatus.visible = false
        m.listCount.text = list.Count().ToStr()
    end if
end sub

sub refreshChannelListMarkers()
    if m.shownChannels.Count() = 0 then return
    idx = m.channelList.itemFocused
    setChannels(m.shownChannels, "")
    if idx >= 0 and idx < m.shownChannels.Count()
        m.channelList.jumpToItem = idx
    end if
end sub

sub focusChannelList()
    m.modeBtnFocus = 0
    m.searchBtnFocus = false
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
    m.searchBtnFocus = false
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
    m.searchBtnFocus = false
    m.chipBarFocused = true
    m.chipFocusIdx = m.activeChipIdx
    m.fsFocus.setFocus(true)
    updateChipStyles()
    updateHints("chips")
end sub

' ------------------------------------------------------------------ playback

sub onChannelSelected()
    if m.fullscreen or m.optionsOverlay.visible or m.settingsOverlay.visible then return
    idx = m.channelList.itemSelected
    if idx < 0 or idx >= m.shownChannels.Count() then return
    c = m.shownChannels[idx]
    if m.current <> invalid and ChannelKey(c) = ChannelKey(m.current)
        enterFullscreen()
    else
        m.randomMode = false
        m.zapDir = 0
        m.zapSkips = 0
        playChannel(m.shownChannels, idx, false)
    end if
end sub

sub playChannel(list as Object, idx as Integer, goFullscreen as Boolean)
    if list = invalid or idx < 0 or idx >= list.Count() then return
    nextCh = list[idx]
    if m.current <> invalid and ChannelKey(m.current) <> ChannelKey(nextCh)
        m.prevChannel = m.current
        m.prevPlaylist = m.playlist
        m.prevPlayIndex = m.playIndex
    end if
    m.playlist = list
    m.playIndex = idx
    m.current = nextCh

    m.nowName.text = nextCh.name
    m.nowMeta.text = nextCh.meta
    updateNowPlayingTitleLayout(m.nowDivider.width)
    m.playerStatus.text = "Loading..."
    m.playerStatus.visible = true

    ' Stop both players first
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
        m.audioPlayer.control = "play"
        updateRadioStage()
    else
        content.streamFormat = guessVideoFormat(nextCh.url)
        m.radioStage.visible = false
        m.videoPlayer.visible = true
        m.videoPlayer.content = content
        m.videoPlayer.control = "play"
    end if

    refreshChannelListMarkers()
    if goFullscreen and not m.fullscreen
        enterFullscreen()
    else if m.fullscreen
        showInfoBar()
    end if
    updateHints(iifStr(m.channelList.hasFocus(), "list", "menu"))
end sub

function guessVideoFormat(url as String) as String
    u = LCase(url)
    if Instr(1, u, ".mpd") > 0 then return "dash"
    if Instr(1, u, ".mp4") > 0 then return "mp4"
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
    if st = "buffering"
        m.streamFailed = false
        m.playerStatus.text = "Loading..."
        m.playerStatus.visible = true
    else if st = "playing"
        m.streamFailed = false
        m.playerStatus.visible = false
        m.randomMode = false
        m.randomAttempts = 0
        m.zapDir = 0
        m.zapSkips = 0
        m.recents = AddRecentList(m.recents, m.current)
        if m.current.isRadio = true then updateRadioStage()
    else if st = "error" or st = "finished"
        m.streamFailed = true
        if m.current <> invalid then m.failedUrls[m.current.url] = true
        if m.randomMode and m.randomAttempts < 15
            m.randomAttempts = m.randomAttempts + 1
            m.playerStatus.text = "Stream offline. Trying another..."
            m.playerStatus.visible = true
            playRandomFromList(m.playlist)
            return
        end if
        if m.fullscreen and m.zapDir <> 0 and m.zapSkips < 10 and m.playlist.Count() > 1
            m.zapSkips = m.zapSkips + 1
            m.playerStatus.text = "Stream offline. Skipping to next..."
            m.playerStatus.visible = true
            zapChannel(m.zapDir, true)
            return
        end if
        m.randomMode = false
        m.zapDir = 0
        m.zapSkips = 0
        m.playerStatus.text = "This stream isn't working right now."
        m.playerStatus.visible = true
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
        showToast("No previous channel yet")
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
    m.zapDir = 0
    m.zapSkips = 0
    m.infoTimer.control = "stop"
    m.infoBar.visible = false
    m.browseGroup.visible = true
    if openMenu or m.shownChannels.Count() = 0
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

    favMark = iifStr(IsFavorite(m.favorites, m.current), "   ★", "")
    m.radioStageName.text = m.current.name + favMark
    m.radioStageMeta.text = m.current.meta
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
    if leftMin > 0 then clock = clock + "   ·   Sleep " + leftMin.ToStr() + " min"
    m.radioStageClock.text = clock
end sub

sub onClockTick()
    if m.radioStage.visible then updateRadioClock()
end sub

sub showInfoBar()
    if m.current = invalid or not m.fullscreen then return
    numPrefix = ""
    if m.playlist.Count() > 1 then numPrefix = (m.playIndex + 1).ToStr() + "   "
    favMark = iifStr(IsFavorite(m.favorites, m.current), "   ★", "")
    sleepTag = ""
    leftMin = sleepMinutesLeft()
    if leftMin > 0 then sleepTag = "    ·    Sleep " + leftMin.ToStr() + "m"
    m.infoName.text = numPrefix + m.current.name + favMark + sleepTag
    m.infoMeta.text = m.current.meta
    kind = iifStr(m.current.isRadio = true, "station", "channel")
    prevHint = iifStr(m.prevChannel <> invalid, "      REPLAY  previous", "")
    m.infoHint.text = "UP / DOWN  change " + kind + "      Hold OK  options" + prevHint + "      LEFT  menu      BACK  list"
    m.infoBar.visible = true
    m.infoTimer.control = "stop"
    m.infoTimer.control = "start"
end sub

sub onInfoTimer()
    m.infoBar.visible = false
end sub

' ------------------------------------------------------------------ random

sub triggerRandom()
    m.randomMode = true
    m.randomAttempts = 0
    scope = LoadSetting("randomFrom", "all")
    if m.radioMode
        genre = LoadSetting("randomRadioGenre", "any")
        if scope = "country"
            startFetch("radio_country", m.lastRadioCountry)
        else if genre <> "any"
            startFetch("radio_genre", genre)
        else
            startFetch("radio_popular", "")
        end if
    else
        cat = LoadSetting("randomTvCategory", "any")
        if scope = "country"
            startFetch("tv_country", m.lastTvCountry)
        else if cat <> "any"
            startFetch("tv_category", cat)
        else
            cats = ["news", "movies", "sports", "music", "entertainment", "documentary"]
            pickCat = cats[Rnd(cats.Count()) - 1]
            startFetch("tv_category", pickCat)
        end if
    end if
end sub

sub playRandomFromList(list as Object)
    if list = invalid or list.Count() = 0
        m.randomMode = false
        showToast("No channels available")
        return
    end if
    candidates = []
    for i = 0 to list.Count() - 1
        if not m.failedUrls.DoesExist(list[i].url) then candidates.Push(i)
    end for
    if candidates.Count() = 0
        m.randomMode = false
        showToast("Couldn't find a working stream")
        return
    end if
    pick = candidates[Rnd(candidates.Count()) - 1]
    playChannel(list, pick, true)
end sub

' ------------------------------------------------------------------ search

sub openSearchDialog()
    dlg = CreateObject("roSGNode", "StandardKeyboardDialog")
    dlg.title = iifStr(m.radioMode, "Search radio stations", "Search TV channels")
    dlg.buttons = ["Search", "Cancel"]
    dlg.observeField("buttonSelected", "onSearchDialogButton")
    dlg.observeField("wasClosed", "onSearchDialogClosed")
    m.searchDialog = dlg
    m.top.dialog = dlg
end sub

sub onSearchDialogClosed()
    m.searchDialog = invalid
    if not m.fullscreen and not m.settingsOverlay.visible and not m.optionsOverlay.visible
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

    m.listTitle.text = "Search: " + q
    if m.radioMode
        m.focusListWhenLoaded = true
        setChannels([], "Searching radio directory...")
        startFetch("radio_search", q)
    else
        lq = LCase(q)
        matches = []
        for each c in m.shownChannels
            if Instr(1, LCase(c.name), lq) > 0 or Instr(1, LCase(c.meta), lq) > 0
                matches.Push(c)
            end if
        end for
        setChannels(matches, "No channels in this list match '" + q + "'.")
        if matches.Count() > 0
            focusChannelList()
        else
            focusMenuList()
        end if
    end if
end sub

' ------------------------------------------------------------------ * Options drawer

sub openOptions()
    if m.current = invalid then return
    m.infoBar.visible = false
    m.infoTimer.control = "stop"
    m.optionActions = []
    rootNode = CreateObject("roSGNode", "ContentNode")

    if m.prevChannel <> invalid
        addOptionRow(rootNode, "prev", "Previous channel", m.prevChannel.name, "", "pkg:/images/ui/ic_prev.png")
    end if
    if not (m.current.isRadio = true)
        ccVal = iifStr(LoadSetting("captions", "off") = "on", "On", "Off")
        addOptionRow(rootNode, "captions", "Closed captions", "", ccVal, "pkg:/images/ui/ic_captions.png")
    end if
    leftMin = sleepMinutesLeft()
    sleepVal = iifStr(leftMin > 0, leftMin.ToStr() + " min left", "Off")
    addOptionRow(rootNode, "sleep", "Sleep timer", "", sleepVal, "pkg:/images/ui/ic_sleep.png")

    isFav = IsFavorite(m.favorites, m.current)
    favLabel = iifStr(isFav, "Remove from favorites", "Add to favorites")
    favIcon = iifStr(isFav, "pkg:/images/ui/ic_star_gold.png", "pkg:/images/ui/ic_star_outline.png")
    addOptionRow(rootNode, "fav", favLabel, "", "", favIcon)

    addOptionRow(rootNode, "random", iifStr(m.radioMode, "Random station", "Random channel"), "", "", "pkg:/images/ui/ic_random.png")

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
    else if m.shownChannels.Count() > 0
        focusChannelList()
    else
        focusMenuList()
    end if
end sub

sub onOptionSelected()
    idx = m.optionsList.itemSelected
    if idx < 0 or idx >= m.optionActions.Count() then return
    act = m.optionActions[idx]
    if act = "prev"
        closeOptions()
        switchToPrevious()
    else if act = "fav"
        res = ToggleFavoriteList(m.favorites, m.current)
        m.favorites = res.list
        showToast(iifStr(res.added, "Added to favorites", "Removed from favorites"))
        refreshChannelListMarkers()
        updateRadioStage()
        openOptions()
        m.optionsList.jumpToItem = idx
    else if act = "captions"
        cur = LoadSetting("captions", "off")
        SaveSetting("captions", iifStr(cur = "on", "off", "on"))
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

    addSettingHeader(rootNode, "BROWSING")
    addSettingRow(rootNode, "foldMenu", "Fold menu while browsing", "Hide left sidebar for a larger live preview",
        iifStr(LoadSetting("foldMenu", "on") = "on", "On", "Off"))
    addSettingRow(rootNode, "hideGeo", "Hide region-locked TV", "Skip channels marked geo-blocked",
        iifStr(LoadSetting("hideGeo", "off") = "on", "On", "Off"))

    addSettingHeader(rootNode, "RANDOM")
    addSettingRow(rootNode, "randomFrom", "Random picks from", "Scope for Random channel and station",
        iifStr(LoadSetting("randomFrom", "all") = "country", "Current country", "All countries"))
    addSettingRow(rootNode, "randomTvCategory", "Random TV category", "Category for Random channel",
        tvCatLabel(LoadSetting("randomTvCategory", "any")))
    addSettingRow(rootNode, "randomRadioGenre", "Random radio genre", "Genre for Random station",
        radioGenreLabel(LoadSetting("randomRadioGenre", "any")))

    addSettingHeader(rootNode, "PLAYBACK")
    addSettingRow(rootNode, "captions", "Closed captions", "Shown when a stream includes captions",
        iifStr(LoadSetting("captions", "off") = "on", "On", "Off"))
    leftMin = sleepMinutesLeft()
    addSettingRow(rootNode, "sleep", "Sleep timer", "Automatically stop playback",
        iifStr(leftMin > 0, leftMin.ToStr() + " min left", "Off"))

    addSettingHeader(rootNode, "DATA")
    addSettingRow(rootNode, "clearFavs", "Clear favorites", "Remove all saved favorites (press OK)", m.favorites.Count().ToStr())
    addSettingRow(rootNode, "clearRecents", "Clear recent", "Remove recently played history (press OK)", m.recents.Count().ToStr())

    prev = m.settingsList.itemFocused
    if prev < 1 or prev >= m.settingKeys.Count() or m.settingKeys[prev] = "__header__"
        prev = 1
    end if
    m.lastSettingIdx = prev
    m.settingsList.content = rootNode
    m.settingsOverlay.visible = true
    m.settingsList.setFocus(true)
    m.settingsList.jumpToItem = prev
end sub

sub addSettingHeader(rootNode as Object, title as String)
    m.settingKeys.Push("__header__")
    node = rootNode.CreateChild("ContentNode")
    node.title = title
    node.description = "__header__"
    node.shortDescriptionLine1 = ""
end sub

sub addSettingRow(rootNode as Object, key as String, title as String, desc as String, val as String)
    m.settingKeys.Push(key)
    node = rootNode.CreateChild("ContentNode")
    node.title = title
    node.description = desc
    if key = "clearFavs" or key = "clearRecents"
        node.shortDescriptionLine1 = val + " saved"
    else
        node.shortDescriptionLine1 = "<  " + val + "  >"
    end if
end sub

sub onSettingsFocused()
    idx = m.settingsList.itemFocused
    if idx < 0 or idx >= m.settingKeys.Count() then return
    if m.settingKeys[idx] = "__header__"
        if idx = 0
            m.settingsList.jumpToItem = 1
        else if idx > m.lastSettingIdx and idx + 1 < m.settingKeys.Count()
            m.settingsList.jumpToItem = idx + 1
        else if idx > 1
            m.settingsList.jumpToItem = idx - 1
        else
            m.settingsList.jumpToItem = 1
        end if
        return
    end if
    m.lastSettingIdx = idx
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

    if key = "foldMenu"
        cur = LoadSetting("foldMenu", "on")
        SaveSetting("foldMenu", iifStr(cur = "on", "off", "on"))
        applyBrowseLayout()
    else if key = "randomFrom"
        cur = LoadSetting("randomFrom", "all")
        SaveSetting("randomFrom", iifStr(cur = "all", "country", "all"))
    else if key = "randomTvCategory"
        vals = ["any"]
        for each c in m.tvCategories
            vals.Push(c.id)
        end for
        SaveSetting("randomTvCategory", cycleValue(vals, LoadSetting("randomTvCategory", "any"), delta))
    else if key = "randomRadioGenre"
        vals = ["any"]
        for each g in m.radioGenres
            vals.Push(g.id)
        end for
        SaveSetting("randomRadioGenre", cycleValue(vals, LoadSetting("randomRadioGenre", "any"), delta))
    else if key = "hideGeo"
        cur = LoadSetting("hideGeo", "off")
        SaveSetting("hideGeo", iifStr(cur = "on", "off", "on"))
    else if key = "captions"
        cur = LoadSetting("captions", "off")
        SaveSetting("captions", iifStr(cur = "on", "off", "on"))
        applyCaptionsSetting()
    else if key = "sleep"
        cycleSleepTimer()
    else if key = "clearFavs"
        if not fromOk then return
        m.favorites = []
        SaveChannelList("favorites", [])
        refreshChannelListMarkers()
        showToast("Favorites cleared")
    else if key = "clearRecents"
        if not fromOk then return
        m.recents = []
        SaveChannelList("recents", [])
        showToast("Recent cleared")
    end if
    openSettings()
    m.settingsList.jumpToItem = idx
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
    presets = [0, 15, 30, 60]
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
        m.sleepTimer.control = "stop"
        showToast("Sleep timer off")
    else
        m.sleepEndEpoch = nowEpoch() + nextMin * 60
        m.sleepTimer.control = "start"
        showToast("Sleep timer: " + nextMin.ToStr() + " min")
    end if
    updateRadioClock()
end sub

sub onSleepTick()
    if m.sleepEndEpoch <= 0 then return
    remainingSec = m.sleepEndEpoch - nowEpoch()
    if remainingSec <= 0
        m.sleepEndEpoch = 0
        m.sleepTimer.control = "stop"
        m.videoPlayer.control = "stop"
        m.audioPlayer.control = "stop"
        m.playerStatus.text = "Sleep timer ended"
        m.playerStatus.visible = true
        showToast("Sleep timer ended")
        return
    end if
    if remainingSec <= 60 and not m.sleepWarned
        m.sleepWarned = true
        showToast("Sleep timer: stopping in 1 minute")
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
        txt = "OK   ·   play, then full screen" + Chr(10)
        if m.current <> invalid then txt = txt + "RIGHT   ·   full screen" + Chr(10)
        txt = txt + "*   ·   add / remove favorite" + Chr(10)
        if m.chipBar.visible then txt = txt + "UP at top   ·   category filters" + Chr(10)
        txt = txt + "LEFT   ·   show menu"
    else if where = "chips"
        txt = "LEFT / RIGHT   ·   pick a filter" + Chr(10)
        txt = txt + "OK   ·   apply filter" + Chr(10)
        txt = txt + "DOWN   ·   back to channel list" + Chr(10)
        txt = txt + "LEFT at edge   ·   show menu"
    else if where = "mode"
        txt = "OK   ·   switch between TV and Radio" + Chr(10)
        txt = txt + "UP   ·   search" + Chr(10)
        txt = txt + "DOWN   ·   back to menu"
    else if where = "searchBtn"
        txt = "OK   ·   open search" + Chr(10)
        txt = txt + "DOWN   ·   TV / Radio switch"
    else
        txt = "OK   ·   open" + Chr(10)
        txt = txt + "RIGHT   ·   go into channel list" + Chr(10)
        txt = txt + "UP at top   ·   TV / Radio switch"
    end if
    m.hintsLabel.text = txt
end sub

function iifStr(cond as Boolean, a as String, b as String) as String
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
                if m.streamFailed and m.current <> invalid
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
            ' BACK -> return to channel list (menu folded)
            exitFullscreen(false)
            return true
        else if key = "left"
            ' LEFT -> return to guide with left menu open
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
                        m.playerStatus.text = "Paused"
                        m.playerStatus.visible = true
                    else
                        m.audioPlayer.control = "play"
                    end if
                else
                    if m.videoPlayer.state = "playing"
                        m.videoPlayer.control = "stop"
                        m.playerStatus.text = "Paused"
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

    ' Top Search icon button beside WorldTV title
    if m.searchBtnFocus
        if key = "OK"
            openSearchDialog()
            return true
        else if key = "down" or key = "back"
            m.searchBtnFocus = false
            m.modeBtnFocus = iifStr(m.radioMode, "2", "1").ToInt()
            updateModeButtons()
            updateHints("mode")
            return true
        else if key = "right"
            if m.shownChannels.Count() > 0 then focusChannelList()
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
            m.searchBtnFocus = true
            updateModeButtons()
            updateHints("searchBtn")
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
            if m.shownChannels.Count() > 0 then focusChannelList()
            return true
        else if key = "back"
            if m.exitArmed and m.exitSpan.TotalMilliseconds() < 2500
                return false
            end if
            m.exitArmed = true
            m.exitSpan.Mark()
            showToast("Press BACK again to exit")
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
            if idx >= 0 and idx < m.shownChannels.Count()
                res = ToggleFavoriteList(m.favorites, m.shownChannels[idx])
                m.favorites = res.list
                showToast(iifStr(res.added, "Added to favorites", "Removed from favorites"))
                refreshChannelListMarkers()
            end if
            return true
        end if
    end if

    return false
end function
