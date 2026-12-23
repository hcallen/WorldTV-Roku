' Browsing and search bugs found in the review of 2026-12-22; each check failed before its fix.
sub checkBrowseFixes2()
    checkOneRowPerChannel()
    checkRadioSearchSaved()
    checkSearchKeepsHighlight()
    checkCountriesAskedAgain()
    checkBrowseNeverEmptyHanded()
    checkCountryFromSearch()
    checkRemoveCustom()
    checkLanguageChange()
    checkChangeOpensItsKind()
    checkBackToStats()
end sub

' TV with nothing saved, no filters and an empty Search & browse.
sub freshBrowse()
    resetTestOverlays()
    for each k in ["tvCategory", "radioGenre", "broadcastLang"]
        SaveSetting(k, "any")
    end for
    SaveSetting("hideGeo", "off")
    SaveSetting("hideFailed", "off")
    resetTvLangIndex()
    m.radioMode = false
    m.fullscreen = false
    m.fromStats = false
    m.failed = NewFailed()
    m.current = invalid
    m.playlist = []
    m.letterRun = invalid
    m.groups = invalid
    m.directoryCache = []
    m.directoryResults = []
    m.listTask = invalid
    m.listError = ""
    m.lastTvCountry = "ALL"
    m.lastRadioCountry = "ALL"
    m.tvCategories = []
    m.tvCountries = [{ code: "FR", name: "France" }]
    m.radioCountries = [{ code: "FR", name: "France" }]
    m.countryNames = {}
    useGroups([])
    m.openedGroup = -1
    m.recents = []
    m.customs = []
    m.countryAllChannels = []
    m.rawCountryItems = []
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    setListRows([], [], false, "")
    m.blocksLeft = 0
    m.listTitle = {}
    m.chipBar = { visible: true }
    m.pickSpan = CreateObject("roTimespan")
    m.channelList = { itemFocused: 0, itemSelected: 0, jumpToItem: -1, hasFocus: listUnfocused }
    m.started = []
    m.picked = []
    m.browseOpens = 0
    m.focusedList = false
    m.focusedMenu = false
    m.chipsFocused = false
    m.focusListWhenLoaded = false
end sub

function threeStreams() as Object
    return { id: "PBS.us", name: "PBS", url: "s1", meta: "US  ·  Education  ·  3 streams", country: "US", group: "Education", streams: [{ url: "s1" }, { url: "s2" }, { url: "s3" }] }
end function

sub checkOneRowPerChannel()
    freshBrowse()
    pbs = threeStreams()
    second = CompactChannel(withStream(pbs, 1))
    third = favoriteEntry(withStream(pbs, 2))
    check(second.url = "s2" and third.url = "s3", "saved entries carry their stream's link")
    m.countryAllChannels = [pbs]
    m.recents = [second]
    m.favorites = [third]
    runSearch("pbs")
    check(m.shownChannels.Count() = 1 and m.shownChannels[0].streams <> invalid, "a channel in the list, Recent and favorites is found once, as the list's row")
    m.countryAllChannels = []
    runSearch("pbs")
    check(m.shownChannels.Count() = 1 and m.shownChannels[0].url = "s3", "not in the list: one of its saved entries")

    ' The category found by its name has the channel too: its row, in the saved one's place.
    m.tvCategories = [{ id: "education", name: "Education" }]
    m.favorites = [third, { id: "Art.us", name: "Art", url: "art", meta: "US  ·  Education", group: "Education" }]
    runSearch("education")
    acceptResult({ token: m.listToken, requestType: "tv_category", param: "education", ok: true, items: [{ id: "Bee.us", name: "Bee", url: "bee", group: "Education" }, pbs] }, false)
    check(nameList(m.shownChannels) = "Art,PBS,Bee" and m.shownChannels[1].streams <> invalid, "a category's own rows replace saved ones: " + nameList(m.shownChannels))

    ' Two loaded rows that match one saved entry, by key and by link, both stay.
    both = mergeByUrl([{ id: "a", name: "Saved", url: "u" }], [{ id: "a", name: "A", url: "new" }, { id: "b", name: "B", url: "u" }])
    check(nameList(both) = "A,B", "no loaded row is lost: " + nameList(both))
end sub

sub checkRadioSearchSaved()
    freshBrowse()
    m.radioMode = true
    m.customs = [{ id: "custom:1", name: "Garden FM", url: "g", meta: "My station", isRadio: true }, { id: "custom:2", name: "Garden TV", url: "gt", meta: "My channel", isRadio: false }]
    m.favorites = [{ id: "uuid1", name: "Rose Garden", url: "old", meta: "FR  ·  pop", isRadio: true }]
    m.recents = [{ id: "uuid1", name: "Rose Garden", url: "old", meta: "FR  ·  pop", isRadio: true }]
    runSearch("garden")
    check(nameList(m.shownChannels) = "Garden FM,Rose Garden" and m.focusedList, "radio search shows the owner's stations at once, no TV channels: " + nameList(m.shownChannels))
    check(m.started.Count() = 1 and m.started[0].req = "radio_search", "and asks the directory")
    acceptResult({ token: m.listToken, requestType: "radio_search", ok: true, items: [{ id: "uuid2", name: "Garden Jazz", url: "j", country: "FR", isRadio: true }, { id: "uuid1", name: "Rose Garden", url: "moved", country: "FR", isRadio: true }] }, false)
    check(nameList(m.shownChannels) = "Garden FM,Rose Garden,Garden Jazz" and m.shownChannels[1].url = "moved", "one row per station, the directory's own")
    runSearch("zzz")
    check(m.emptyMsg = "Searching radio directory...", "still searching")
    acceptResult({ token: m.listToken, requestType: "radio_search", ok: false, error: "Couldn't search radio directory", items: [] }, false)
    check(m.emptyMsg = "Couldn't search radio directory", "the search failed")
end sub

sub checkSearchKeepsHighlight()
    freshBrowse()
    m.radioMode = true
    m.radioCountries = [{ code: "GN", name: "Guinea" }, { code: "GW", name: "Guinea-Bissau" }, { code: "PG", name: "Papua New Guinea" }]
    runSearch("guinea")
    check(m.shownCountries.Count() = 3 and m.focusedList, "matching countries take the highlight at once")
    m.channelList.itemFocused = 2
    acceptResult({ token: m.listToken, requestType: "radio_search", ok: true, items: [{ id: "r", name: "Radio Guinea", url: "r", isRadio: true }] }, false)
    check(m.shownChannels.Count() = 1 and m.channelList.jumpToItem = 2, "the highlight stays on its country when the stations come")
end sub

sub checkCountriesAskedAgain()
    for each radio in [false, true]
        freshBrowse()
        m.radioMode = radio
        m.tvCountries = []
        m.radioCountries = []
        m.tvCounts = invalid
        m.tvCountsAsked = tvCountQuery("browse").key
        m.countsTask = invalid
        m.countryPickerList = { itemFocused: 0, currFocusRow: 0.0, content: invalid, setFocus: sub(on as Boolean)
            end sub }
        m.top = { dialog: invalid, nodes: {}, findNode: function(id as String) as Object
                if m.nodes[id] = invalid then m.nodes[id] = {}
                return m.nodes[id]
            end function }
        req = iifStr(radio, "radio_countries", "tv_countries")
        slot = iifStr(radio, "radioCountriesTask", "tvCountriesTask")
        m[slot] = invalid
        openCountryPicker("browse")
        check(m.started.Count() = 1 and m.started[0].req = req, "the country list opened without countries asks for them: " + req)
        m[slot] = {}
        openCountryPicker("browse")
        check(m.started.Count() = 1, "one request at a time")
        check(m.countryPickerItems.Count() = 1, "only All countries meanwhile")
        acceptResult({ requestType: req, ok: false, error: "x", items: [] }, false)
        openCountryPicker("browse")
        check(m.started.Count() = 2, "asked again after it failed")
        m.countryPickerList.jumpToItem = -1
        m.activeGroupType = "favorites"
        acceptResult({ requestType: req, ok: true, items: [{ code: "FR", name: "France" }, { code: "PE", name: "Peru" }] }, false)
        check(m.countryPickerItems.Count() = 3 and m.countryPickerItems[2].title = "Peru", "the open list is filled when they come")
        check(m.countryPickerList.jumpToItem = 0, "with the highlight where it was")
        openCountryPicker("browse")
        check(m.started.Count() = 2, "countries that are there aren't asked for")
        ' The other mode's countries, or another list open: nothing changes on screen.
        m.countryPickerItems = [{ id: "ALL" }]
        fillCountryPicker(not radio)
        check(m.countryPickerItems.Count() = 1, "the other mode's countries don't fill it")
        m.countryPickerMode = "category"
        fillCountryPicker(radio)
        check(m.countryPickerItems.Count() = 1, "nor do countries fill a list of categories")
    end for
end sub

sub checkBrowseNeverEmptyHanded()
    ' The list failed to load: chosen again, it loads again.
    freshBrowse()
    m.listToken = 60
    acceptResult({ token: 60, requestType: "tv_country", ok: false, error: "Couldn't load channels", items: [] }, false)
    check(m.emptyMsg = "Couldn't load channels", "the list says why it's empty")
    showBrowse()
    check(m.browseOpens = 1, "OK on Search & browse loads a failed list again")

    ' A search that failed searches again.
    freshBrowse()
    m.radioMode = true
    runSearch("zzz")
    acceptResult({ token: m.listToken, requestType: "radio_search", ok: false, error: "Couldn't search radio directory", items: [] }, false)
    m.started = []
    showBrowse()
    check(m.browseOpens = 0 and m.started.Count() = 1 and m.started[0].req = "radio_search" and m.started[0].param = "zzz", "a failed search searches again")

    ' Empty but not failed (after Clear): the filters.
    freshBrowse()
    m.browseReq = ""
    showBrowse()
    check(m.browseOpens = 0 and m.chipsFocused, "an empty list gives the highlight to the filters")

    ' Still loading: the menu keeps the highlight, the list takes it when it comes; an empty list never has it.
    freshBrowse()
    m.listTask = {}
    showBrowse()
    check(m.browseOpens = 0 and not m.chipsFocused and m.focusListWhenLoaded, "a list still loading leaves the menu the highlight")
    m.channelList.hasFocus = listFocused
    showBrowse()
    check(m.chipsFocused and m.focusListWhenLoaded, "but the filters take it from an empty list")
    m.listTask = invalid
end sub

sub checkCountryFromSearch()
    freshBrowse()
    runSearch("france")
    check(m.shownCountries.Count() = 1, "the country is found")
    m.chipsFocused = false
    onChannelSelected()
    check(m.openedCountry = "FR" and m.chipsFocused and m.focusListWhenLoaded, "a country opened from a search: the filters have the highlight while it loads")
    ' One kept on the Roku shows at once and has the highlight already.
    runSearch("france")
    m.chipsFocused = false
    m.countryIsCached = true
    onChannelSelected()
    m.countryIsCached = false
    check(not m.chipsFocused, "a country shown at once keeps the highlight in the list")
end sub

sub checkRemoveCustom()
    freshBrowse()
    m.optionsTitle = {}
    m.optionsHint = {}
    m.optionsKeys = {}
    m.activeGroupType = "customs"
    for each n in ["A", "B", "C"]
        m.customs.Push({ id: "custom:" + n, name: n, url: n, isRadio: false })
    end for
    showCustoms()
    ' Row 0 is Add a channel: B is row 2.
    m.channelList.itemFocused = 2
    deleteFromPopUp()
    check(nameList(m.shownChannels) = "A,C" and m.channelList.jumpToItem = 2, "removing B leaves the highlight on C")
    deleteFromPopUp()
    check(nameList(m.shownChannels) = "A" and m.channelList.jumpToItem = 1, "removing the last one, on the one before")
end sub

' * on the highlighted row, then Delete twice, the last row.
sub deleteFromPopUp()
    m.optionsList = { itemSelected: 1, setFocus: sub(on as Boolean)
        end sub }
    channelListKey("options")
    onOptionSelected()
    onOptionSelected()
end sub

sub checkLanguageChange()
    freshBrowse()
    m.i18nMap = { "Popular worldwide": "Popolari", "Groups": "Gruppi", "This group is empty. Press * on a channel to add it.": "Gruppo vuoto", "Nothing played yet.": "Niente", "Loading...": "Carico", "Couldn't load channels": "Errore", "No countries or channels match '{0}'.": "Nulla per '{0}'", "No channels found.": "Nessun canale", "Choose a category or language to see channels from every country.": "Scegli" }
    m.radioMode = true
    m.activeGroupType = "popular"
    m.listTask = {}
    refreshLocalizedUi()
    check(m.listTitle.text = "Popolari" and m.emptyMsg = "Carico", "Popular worldwide in the new language")
    m.listTask = invalid
    m.radioMode = false
    m.activeGroupType = "favorites"
    refreshLocalizedUi()
    check(m.listTitle.text = "Gruppi", "the list of groups in the new language")
    useGroups([{ name: "G", radio: false, sort: "own", items: [] }])
    openSavedGroup(0)
    refreshLocalizedUi()
    check(m.emptyMsg = "Gruppo vuoto" and m.listTitle.text = "G", "an empty group in the new language, its name as it is")
    m.openedGroup = -1
    useGroups([])
    setListRows([], [], false, "")
    m.activeGroupType = "recent"
    refreshLocalizedUi()
    check(m.emptyMsg = "Niente", "empty Recent in the new language")
    m.activeGroupType = "tv_country"
    refreshLocalizedUi()
    check(m.emptyMsg = "Nessun canale", "a country without channels")
    m.listError = "Couldn't load channels"
    refreshLocalizedUi()
    check(m.emptyMsg = "Errore", "a list that failed")
    m.listError = ""
    m.browseReq = ""
    refreshLocalizedUi()
    check(m.emptyMsg = "Scegli", "no filter chosen")
    m.i18nMap = invalid
    runSearch("zzz")
    check(m.emptyMsg = "No countries or channels match 'zzz'.", "a search without results")
    m.i18nMap = { "No countries or channels match '{0}'.": "Nulla per '{0}'" }
    refreshLocalizedUi()
    check(m.emptyMsg = "Nulla per 'zzz'", "in the new language too")
    m.i18nMap = invalid
end sub

sub checkChangeOpensItsKind()
    freshBrowse()
    m.radioMode = true
    m.activeGroupType = "radio_country"
    m.shownChannels = [{ id: "r", name: "R", url: "r", isRadio: true }]
    m.current = { id: "t", name: "T", url: "t", isRadio: false }
    m.fullscreen = true
    m.optionsSub = ""
    m.optionsFromList = invalid
    m.optionActions = ["change"]
    m.optionsList = { itemSelected: 0 }
    onOptionSelected()
    check(not m.radioMode and Setting("radioMode") = "false" and m.browseOpens = 1 and not m.fullscreen, "Change channel in Radio, with a TV channel playing, opens TV")
    m.browseOpens = 0
    m.fullscreen = true
    onOptionSelected()
    check(not m.radioMode and m.browseOpens = 0 and not m.fullscreen, "in the same mode the list is only shown again")
end sub

sub checkBackToStats()
    freshBrowse()
    m.radioMode = false
    m.shownChannels = [{ id: "z", name: "Z", url: "z" }]
    m.stats = NewStats()
    m.stats.top = [{ id: "a", name: "A", url: "a", plays: 3 }, { id: "b", name: "B", url: "b", plays: 2 }]
    m.statsEntries = [m.stats.top[1], m.stats.top[0]]
    m.statsList = { itemSelected: 0, jumpToItem: -1 }
    m.infoBar = { visible: false }
    m.statsOverlay.visible = true
    onStatsSelected()
    check(m.picked.Peek() = "b" and not m.statsOverlay.visible, "a channel starts from Stats")
    m.current = m.stats.top[1]
    m.fullscreen = true
    check(onKeyEvent("back", true) and not m.fullscreen and m.statsOverlay.visible, "BACK from full screen goes back to Stats")
    check(m.statsList.jumpToItem = 1, "on the channel that plays")
    m.statsOverlay.visible = false
    m.fullscreen = true
    onKeyEvent("back", true)
    check(not m.fullscreen and not m.statsOverlay.visible, "full screen opened from the list later goes back to the list")
    onStatsSelected()
    m.fullscreen = true
    onKeyEvent("left", true)
    check(not m.fullscreen and not m.statsOverlay.visible, "LEFT goes to the list")
    m.current = invalid
end sub

function listFocused() as Boolean
    return true
end function

' Opening a country downloads its list: here it's only noted, or shown at once when it's kept on the Roku.
sub openCountry(code as String, name as String)
    m.openedCountry = code
    m.activeGroupType = "tv_country"
    setListRows([], [], false, "Loading...")
    if m.countryIsCached = true then focusLoadedItems([{}])
end sub

' Stats is a SceneGraph list, which brs can't build.
sub openStats()
    m.statsEntries = m.stats.top
    m.statsOverlay.visible = true
end sub

sub applyStaticTranslations()
end sub

sub refreshBrowseLabels()
end sub

sub buildMenu()
end sub
