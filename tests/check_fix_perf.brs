' Work done once instead of again and again (review of 2026-12-22). A stand-in node keeps whatever a check wrote on
' it, so a value left alone proves that nothing was written.
sub checkPerfFixes2()
    checkHintsOnce()
    checkChipsKept()
    checkCountsKept()
    checkCoveredHidden()
    checkKeptLists()
    checkRowInOneGo()
end sub

' Key hints are laid out when "shown" changes (KeyHints.xml, checked in run.py): once per move between menu and list.
sub checkHintsOnce()
    keys = [keyHint("ok", "Open")]
    node = { maxWidth: 440 }
    showKeys(node, keys)
    first = node.shown
    node.maxWidth = 892
    check(node.shown = first, "a new width alone lays nothing out")
    showKeys(node, keys)
    second = node.shown
    check(second <> first, "the same keys in another width are laid out again, to wrap there")
    node.hints = "untouched"
    showKeys(node, keys)
    check(node.shown = second and node.hints = "untouched", "the same keys in the same width aren't")
end sub

' A stand-in for the filter row and its chips; m.chipRow.made counts the chips ever made.
function fakeChipNode() as Object
    return { kids: [], made: 0, translation: [0, 0]
        createChild: function(kind as String) as Object
            m.made = m.made + 1
            k = fakeChipNode()
            m.kids.Push(k)
            return k
        end function
        removeChildIndex: function(i as Integer) as Boolean
            return m.kids.Delete(i)
        end function
    }
end function

sub checkChipsKept()
    m.radioMode = false
    m.fullscreen = false
    m.chips = []
    m.chipNodes = []
    m.chipFocusIdx = 0
    m.chipBarFocused = false
    m.chipRow = fakeChipNode()
    m.chipRuler = { text: "", measured: 0, boundingRect: function() as Object
        m.measured = m.measured + 1
        return { width: Len(m.text) * 10 }
    end function }
    syncChips([{ id: "search", text: "Search", chosen: false }, { id: "country", text: "United States", chosen: true }, { id: "random", text: "Random", chosen: false }, { id: "clear", text: "Clear", chosen: false }])
    n = m.chipNodes
    check(n.Count() = 4 and m.chipRow.made = 4 and m.chipRuler.measured = 4, "a chip for each filter, measured once")
    check(n[0].w = 84 and n[1].x = 92 and n[1].w = 154 and n[2].x = 254 and n[1].grp.translation[0] = 92, "chips as wide as their text, 8 apart")
    check(n[1].lbl.text = "United States" and n[1].lbl.width = 134 and n[1].bg.uri = pillUri(true, false) and n[0].bg.uri = "pkg:/images/ui/card_idle.9.png", "each with its text and look")

    ' One text changes: only that chip is measured, those after it move, and nothing is written on the others.
    n[0].lbl.text = "untouched"
    n[0].bg.uri = "untouched"
    n[2].lbl.text = "untouched"
    syncChips([{ id: "search", text: "Search", chosen: false }, { id: "country", text: "France", chosen: true }, { id: "random", text: "Random", chosen: false }])
    check(m.chipRow.made = 4 and m.chipRuler.measured = 5, "one text changed: one chip measured, none made")
    check(n[0].lbl.text = "untouched" and n[0].bg.uri = "untouched" and n[2].lbl.text = "untouched", "the other chips are left alone")
    check(n[1].lbl.text = "France" and n[1].w = 84 and n[2].x = 184 and n[2].grp.translation[0] = 184, "the chips after it move over")
    check(n.Count() = 3 and m.chipRow.kids.Count() = 3 and m.chips.Count() = 3, "the Clear chip goes with the filters")
    syncChips([{ id: "search", text: "Search", chosen: true }, { id: "country", text: "France", chosen: false }, { id: "random", text: "Random", chosen: false }])
    check(n[0].bg.uri = pillUri(true, false) and n[1].bg.uri = "pkg:/images/ui/card_idle.9.png" and m.chipRuler.measured = 5, "chosen or not changes only the look")

    ' The highlight: its chip brightens; a highlight past the last chip goes back to the first.
    m.chipBarFocused = true
    m.chipFocusIdx = 1
    updateChipStyles()
    check(n[1].bg.uri = pillUri(false, true) and n[0].bg.uri = pillUri(true, false), "the chip with the highlight")
    m.chipFocusIdx = 2
    syncChips([{ id: "search", text: "Search", chosen: true }, { id: "country", text: "France", chosen: false }])
    check(m.chipFocusIdx = 0 and n[0].bg.uri = pillUri(true, true), "a chip that went gives the highlight to the first")

    ' Opening another country keeps the row and the list's place; a list without filters hides the row.
    m.chipBar = { visible: true }
    m.listTitle = {}
    m.listCount = {}
    m.channelList = { itemFocused: 0, hasFocus: listUnfocused, numRows: 0, translation: [0, 0], clippingRect: [] }
    placeChannelList(true)
    m.channelList.clippingRect = "untouched"
    m.listTask = invalid
    m.lastTvCountry = "US"
    SaveSetting("broadcastLang", "any")
    openGroup("tv_country", "FR", "France")
    check(m.chipBar.visible and m.channelList.clippingRect = "untouched" and m.chipNodes.Count() = 2, "another country: the filters stay up and the list isn't moved away and back")
    check(not m.chipBarFocused, "a list opened takes the highlight off the filters")
    openGroup("recent", "recent", "Recent")
    check(not m.chipBar.visible and m.channelList.numRows = 9 and m.channelList.translation[1] = 102, "Recent has no filters: the list takes their place")
end sub

sub checkCountsKept()
    m.radioMode = true
    m.lastRadioCountry = "DE"
    m.activeGroupType = "radio_country"
    m.browseReq = "radio_country"
    m.genreWords = invalid
    m.radioGenres = [{ id: "jazz", name: "Jazz" }, { id: "rock", name: "Rock" }]
    m.failed = NewFailed()
    m.directoryCache = []
    SaveSetting("radioGenre", "any")
    SaveSetting("broadcastLang", "any")
    SaveSetting("hideFailed", "on")
    SaveSetting("hideGeo", "off")
    list = [{ url: "1", name: "A", isRadio: true, lang: "german", langCodes: "", tags: "jazz" }, { url: "2", name: "B", isRadio: true, lang: "american english", langCodes: "es", tags: "rock" }, { url: "3", name: "C", isRadio: true, lang: "german", tags: "jazz" }]
    m.listToken = 90
    acceptResult({ token: 90, requestType: "radio_country", param: "DE", ok: true, items: list }, false)
    genres = categoryCounts()
    langs = languageCounts()
    check(genres.all = 3 and genres.counts.jazz = 2 and genres.counts.rock = 1, "stations per genre")
    check(langs.any = 3 and langs.de = 2 and langs.en = 1 and langs.es = 1, "stations per language: by name, also inside a longer one, and by code")

    ' Opened again with nothing changed: not counted again (a station changed behind its back doesn't show).
    list[0].tags = "rock"
    list[0].lang = "french"
    check(categoryCounts().counts.jazz = 2 and languageCounts().de = 2, "the same list and filters aren't counted again")

    ' Everything the counts depend on has them counted again.
    MarkFailed(m.failed, "3", true)
    check(categoryCounts().all = 2 and languageCounts().any = 2 and languageCounts().fr = 1, "a stream that failed")
    MarkFailed(m.failed, "3", false)
    check(categoryCounts().all = 3 and languageCounts().any = 3, "one that plays again")
    MarkFailed(m.failed, "3", true)
    SaveSetting("hideFailed", "off")
    check(categoryCounts().all = 3 and languageCounts().any = 3, "failed streams shown")
    SaveSetting("broadcastLang", "de")
    check(categoryCounts().all = 1, "the language, for genres")
    SaveSetting("radioGenre", "jazz")
    check(languageCounts().any = 1, "the genre, for languages")
    SaveSetting("radioGenre", "any")
    SaveSetting("broadcastLang", "any")
    check(categoryCounts().counts.rock = 2 and languageCounts().de = 1, "both counted with every filter off")
    fresh = [{ url: "7", name: "X", isRadio: true, lang: "", langCodes: "", tags: "rock" }, { url: "8", name: "Y", isRadio: true, lang: "", langCodes: "", tags: "rock" }, { url: "9", name: "Z", isRadio: true, lang: "", langCodes: "", tags: "rock" }]
    m.listToken = 91
    acceptResult({ token: 91, requestType: "radio_country", param: "DE", ok: true, items: fresh }, false)
    check(categoryCounts().counts.rock = 3 and languageCounts().de = invalid, "a list downloaded again, as long as the old one")

    ' TV: region-locked channels, and the language's addresses once they come.
    m.radioMode = false
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    m.lastTvCountry = "CA"
    m.tvCategories = [{ id: "news", name: "News" }]
    m.rawCountryItems = [{ url: "a", group: "News", geoBlocked: true }, { url: "b", group: "News / Kids" }, { url: "c", group: "Kids" }]
    check(categoryCounts().counts.news = 2 and categoryCounts().counts.kids = 2, "channels per category")
    SaveSetting("hideGeo", "on")
    check(categoryCounts().counts.news = 1, "region-locked channels hidden")
    SaveSetting("hideGeo", "off")
    SaveSetting("broadcastLang", "es")
    m.tvLangCode = "es"
    m.tvLangUrls = invalid
    check(categoryCounts().all = 0, "nothing to count before the language's addresses")
    m.tvLangUrls = { c: true }
    check(categoryCounts().all = 1, "counted once they've come")
    m.langToken = 92
    m.channelList = { itemFocused: 0, hasFocus: listUnfocused }
    m.rowsRoot = { rows: [], getChild: testGetChild }
    acceptResult({ token: 92, requestType: "tv_lang_index", ok: true, items: ["a", "b"] }, false)
    check(categoryCounts().all = 2, "and again when they're downloaded again")
    SaveSetting("broadcastLang", "any")
    resetTvLangIndex()
    m.rawCountryItems = []
    m.failed = NewFailed()
end sub

' A list that notes whether the lists under a panel were on screen when it took the highlight.
sub checkCoveredHidden()
    resetTestOverlays()
    m.fullscreen = false
    m.browseGroup = { visible: true }
    m.rootBg = { visible: true }
    m.browseGroupAt = invalid
    m.statsOverlay.visible = true
    syncCovered()
    check(not m.browseGroup.visible and not m.rootBg.visible, "Stats covers the lists and the background: neither is drawn")
    m.listKeys = { maxWidth: 440 }
    updateHints("menu")
    check(m.listKeys.shown = invalid, "keys that can't be seen aren't laid out")
    m.statsOverlay.visible = false
    stubLayoutNodes()
    list = { group: m.browseGroup, setFocus: sub(on as Boolean)
        m.shownThen = m.group.visible
    end sub }
    focusArea("menu", list)
    check(list.shownThen and m.rootBg.visible, "back to the menu: both show before it takes the highlight")
    check(m.listKeys.shown <> invalid and m.listKeys.maxWidth = 440, "and its keys are laid out, in the menu's width")
    for each panel in [m.countryOverlay, m.settingsOverlay]
        panel.visible = true
        syncCovered()
        check(not m.browseGroup.visible, "the lists to choose from and Settings cover them too")
        panel.visible = false
        syncCovered()
        check(m.browseGroup.visible, "and give them back")
    end for
    m.optionsOverlay.visible = true
    syncCovered()
    check(m.browseGroup.visible and m.rootBg.visible, "the options drawer is see-through: what is under it stays")
    m.optionsOverlay.visible = false
    m.fullscreen = true
    syncCovered()
    check(not m.browseGroup.visible and not m.rootBg.visible, "full screen covers both")
    m.fullscreen = false
    syncCovered()
end sub

' What focusArea lays out.
sub stubLayoutNodes()
    for each id in ["menuColumn", "listColumn", "previewFrame", "playerBox", "playerBg", "videoPlayer", "playerStatus", "nowPanel", "nowDivider", "nowMeta", "nowSong", "nowName", "radioStage"]
        m[id] = { translation: [0, 0], width: 0, height: 0, visible: false }
    end for
    m.metaLines = { nowMeta: { x: 0, w: 920 } }
    m.current = invalid
end sub

sub updateModeButtons()
end sub

sub checkKeptLists()
    soon = nowEpoch() + 1000
    old = { req: "tv_country", param: "FR", items: [{ url: "f", name: "F" }], expires: nowEpoch() - 1 }
    copy = { req: "tv_country", param: "US", items: [{ url: "u", name: "U" }], expires: soon }
    other = { req: "tv_country", param: "CA", items: [{ url: "c", name: "C" }], expires: soon }
    m.directoryCache = [old, copy, other]
    m.activeGroupType = "tv_country"
    m.browseReq = "tv_country"
    m.listToken = 95
    acceptResult({ token: 95, requestType: "tv_country", param: "US", ok: true, items: [{ url: "u2", name: "U2" }] }, false)
    check(m.directoryCache.Count() = 2 and m.directoryCache[0].items[0].url = "u2" and m.directoryCache[1].param = "CA", "a list downloaded again replaces its old copy, and expired ones go")
    pools = loadedPools()
    check(pools.Count() = 2 and pools[0][0].url = "u2" and pools[1][0].url = "c", "the list on screen is gone through once, though it is kept too")
    m.directoryCache.Shift()
    pools = loadedPools()
    check(pools.Count() = 2 and pools[0][0].url = "u2", "and still is once the kept copy went")
    ' An old copy that came because the download failed is shown and said to be old, but not kept as a fresh
    ' list: opening it again asks for it again.
    m.directoryCache = [other]
    m.listToken = 96
    m.message = ""
    acceptResult({ token: 96, requestType: "tv_country", param: "US", ok: true, old: true, items: [{ url: "u3", name: "U3" }] }, false)
    check(m.directoryCache.Count() = 1 and m.directoryCache[0].param = "CA", "an old copy isn't kept as a fresh list")
    check(m.rawCountryItems.Count() = 1 and m.rawCountryItems[0].url = "u3", "it is still the list shown")
    check(m.message = "Couldn't update this list. Showing the saved one.", "and a message says it is the saved one")
    m.message = ""
    m.listToken = 97
    acceptResult({ token: 97, requestType: "tv_country", param: "US", ok: true, items: [{ url: "u4", name: "U4" }] }, false)
    check(m.message = "" and m.directoryCache.Count() = 2, "a fresh list is kept, with no message")
    m.directoryCache = []
end sub

' A row the list may be showing takes all its fields in one go: one update instead of seven.
sub checkRowInOneGo()
    row = { sets: 0, setFields: sub(fields as Object)
        m.sets = m.sets + 1
        m.got = fields
    end sub }
    m.shownCountries = []
    m.showAddRow = false
    m.shownChannels = [{ id: "a", name: "Arte", url: "s1", tied: true, logo: "l.png", meta: "FR  ·  Culture" }]
    m.rowIndex = NewKeySet()
    m.favoriteKeys = NewKeySet()
    m.markedKey = "tv:a"
    m.markedUrl = "s2"
    m.countryNames = {}
    m.rowsRoot = { row: row, getChild: function(i as Integer) as Object
        return m.row
    end function }
    fillRows(0, 0)
    check(row.sets = 1 and row.title = invalid and row.url = invalid, "a channel's row is written once, whole")
    check(row.got.title = "Arte" and row.got.url = "s1" and row.got.shortDescriptionLine1 = "1" and row.got.HDPosterUrl = "l.png" and row.got.SDPosterUrl = "pkg:/images/flags/fr.png", "with its name, stream, number, logo and flag")
    check(row.got.shortDescriptionLine2 = "", "a saved stream that isn't the one playing has no mark")
    row.sets = 0
    countryRow(row, { code: "PA", name: "Panama" })
    check(row.sets = 1 and row.got.title = "Panama" and row.got.shortDescriptionLine2 = "country", "so is a country's")
end sub
