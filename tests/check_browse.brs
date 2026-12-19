sub checkBrowseFixes()
    m.fullscreen = false
    resetTestOverlays()
    m.channelList = { itemFocused: 0 }
    m.rowsRoot = { rows: [], getChild: testGetChild }
    m.blocksLeft = 0
    m.listTitle = {}
    m.showAddRow = false
    m.started = []
    m.failed = NewFailed()
    m.tvCategories = []
    m.lastTvCountry = "US"
    m.lastRadioCountry = "US"
    m.favorites = []
    m.recents = []
    m.customs = []
    m.radioMode = false
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    m.focusListWhenLoaded = false
    SaveSetting("tvCategory", "any")
    SaveSetting("radioGenre", "any")
    SaveSetting("broadcastLang", "any")
    SaveSetting("hideGeo", "on")
    SaveSetting("hideFailed", "off")
    resetTvLangIndex()
    m.rawCountryItems = [{ name: "Sea", url: "wave", country: "US", meta: "", geoBlocked: true }]
    reapplyCurrentCountryFilter()
    check(m.shownChannels.Count() = 0, "blocked channel initially hidden")
    runSearch("Sea")
    SaveSetting("hideGeo", "off")
    reapplyCurrentListSettings()
    check(nameList(m.shownChannels) = "Sea", "search restores hidden country matches with no download")
    SaveSetting("sortOrder", "az")
    m.searchLocalMatches = [{ name: "Zoo", url: "z", country: "US" }, { name: "Sea", url: "wave", country: "US" }]
    m.directoryResults = [{ name: "Beach", url: "b", country: "US" }]
    reapplyCurrentListSettings()
    check(nameList(m.shownChannels) = "Sea,Zoo,Beach", "sort saved matches before appending category results")
    SaveSetting("broadcastLang", "es")
    runSearch("Sea")
    m.langToken = 77
    acceptResult({ token: 77, requestType: "tv_lang_index", ok: false, error: "Couldn't load channels for this language", items: [] }, false)
    check(m.shownChannels.Count() = 0 and m.emptyMsg = "Couldn't load channels for this language", "failed language lookup removes unverified search matches")
    SaveSetting("broadcastLang", "any")
    resetTvLangIndex()
    m.radioMode = true
    runSearch("Jazz")
    m.focusListWhenLoaded = false
    m.focusedList = false
    stations = [{ name: "Jazz", url: "j", country: "US", isRadio: true }]
    acceptResult({ token: m.listToken, requestType: "radio_search", ok: true, items: stations }, true)
    check(not m.focusedList and nameList(m.shownChannels) = "Jazz", "late radio results leave focus in menu")
    MarkFailed(m.failed, "j", true)
    SaveSetting("hideFailed", "on")
    reapplyCurrentListSettings()
    check(m.shownChannels.Count() = 0, "search hides failed stations immediately")
    m.activeGroupType = "popular"
    acceptResult({ token: m.listToken, requestType: "radio_popular", ok: true, items: stations }, true)
    check(m.shownChannels.Count() = 0, "popular respects hidden failures")
    SaveSetting("hideFailed", "off")
    reapplyCurrentListSettings()
    check(nameList(m.shownChannels) = "Jazz" and m.started.Count() = 2, "popular restores stations without refetching")
    m.activeGroupType = "radio_country"
    m.countryPickerMode = "browse"
    m.countryPickerItems = [{ id: "US" }]
    m.countryPickerList = { itemSelected: 0 }
    m.browseOpens = 0
    m.pickSpan = CreateObject("roTimespan")
    m.focusedList = false
    onCountryPickerSelected()
    check(m.browseOpens = 0 and m.focusedList, "reselecting the same country returns to the loaded rows")
end sub
