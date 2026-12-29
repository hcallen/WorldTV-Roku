' Groups in place of favorites: saving, the favorites of 0.6.2, the list of groups and an open group, the groups
' pop-up, sorting by what was watched.
sub checkGroups()
    checkFavoritesBecomeGroups()
    checkLaterFavorites()
    checkGroupsSavedShort()
    checkGroupOrders()
    checkLongestFromStats()
    checkHistoryGrowsBack()
    checkSearchKeepsSaved()
    checkGroupList()
    checkOpenGroup()
    checkGroupNames()
    checkGroupsPopUp()
    checkDeleteAsksTwice()
    checkGroupRestored()
    checkSortedWhilePlaying()
    checkFiltersLeaveGroups()
    checkClearFailedLists()
    checkMarkerOnce()
    checkListHelpers()
    checkGroupRows()
    checkGroupsWithoutPrime()
    checkGroupsInOptions()
    checkClearGroups()
end sub

function groupTv(n as String) as Object
    return { id: n + ".us", name: n, url: "https://ex.org/" + n, meta: "US  ·  General", country: "US", group: "General", isRadio: false }
end function

function groupFm(n as String) as Object
    return { id: "uuid-" + n, name: n, url: "https://ex.org/" + n, meta: "FR  ·  jazz  ·  MP3 128 kbps", country: "FR", group: "jazz", codec: "MP3", isRadio: true }
end function

function tvGroup(name as String, items as Object, sort = "own" as String) as Object
    return { name: name, radio: false, sort: sort, items: items }
end function

' TV with these groups, the list of groups open.
sub freshGroups(groups as Object)
    freshBrowse()
    m.registry = { data: {}, full: false, fail: false, flushes: 0, exists: regExists, read: regRead, write: regWrite, delete: regDelete, flush: regFlush }
    m.historyStep = invalid
    m.settingCache = invalid
    useGroups(groups)
    m.stats = NewStats()
    m.playIndex = -1
    m.message = ""
    m.addStep = 0
    m.addDialog = invalid
    m.confirmKey = ""
    m.chipBarFocused = false
    m.chipFocusIdx = 0
    m.chips = []
    m.rowIndex = NewKeySet()
    m.optionsTitle = {}
    m.optionsHint = {}
    m.optionsKeys = {}
    m.optionsSub = ""
    m.optionsConfirm = ""
    m.optionsFromList = invalid
    m.optionsList = { itemSelected: 0, itemFocused: 0, setFocus: sub(on as Boolean)
        end sub }
    m.activeGroupType = "favorites"
    m.openedGroup = -1
    showFavorites()
end sub

' OK on a row of the drawer.
sub pick(idx as Integer)
    m.optionsList.itemSelected = idx
    m.optionsList.itemFocused = idx
    onOptionSelected()
end sub

function pageTitles() as String
    out = []
    for i = 0 to m.optionsList.content.getChildCount() - 1
        out.Push(m.optionsList.content.getChild(i).title)
    end for
    return out.Join(",")
end function

function chipIds() as String
    out = []
    for each c in filterChips()
        out.Push(c.id)
    end for
    return out.Join(",")
end function

function hintTexts() as String
    out = []
    for each h in m.listKeys.hints
        out.Push(h.keys + "=" + h.text)
    end for
    return out.Join(",")
end function

' A keyboard, typed in and closed with one of its buttons.
function openKeyboard(title as String, okLabel as String, onButton as String, onClosed as String, text = "" as String) as Object
    m.keyboard = { title: title, text: text, buttonSelected: 0, unobserveField: sub(f as String)
        end sub }
    m.top.dialog = m.keyboard
    return m.keyboard
end function

sub typeName(text as String, button = 0 as Integer)
    m.keyboard.text = text
    m.keyboard.buttonSelected = button
    onAddDialogButton()
end sub

sub openSearchDialog()
end sub

' What 0.6.2 saved: newest first, TV and radio in one list, streams of a channel tied, a station with its country's
' long name, a stream that needs its own headers.
function favorites062() as String
    rows = []
    rows.Push("{'country':'US','group':'Education','id':'PBS.us@KQED','logo':'https://img.example.org/pbs.png','meta':'US  ·  Education  ·  Stream 3 of 10  ·  1080p','name':'PBS KQED','tied':true,'url':'https://s.example.org/kqed.m3u8'}")
    rows.Push("{'codec':'MP3','country':'US','id':'u-1','isRadio':true,'logo':'https://img.example.org/v.png','meta':'The United States Of America  ·  jazz / soul  ·  MP3 320 kbps','name':'Vinyl','url':'https://s.example.org/vinyl'}")
    rows.Push("{'country':'US','group':'Education','id':'PBS.us@East','meta':'US  ·  Education  ·  Stream 1 of 10','name':'PBS East','tied':true,'url':'https://s.example.org/east.m3u8'}")
    rows.Push("{'id':'Arte.fr','meta':'Culture  ·  720p','name':'Arte','referrer':'https://arte.example/','url':'https://s.example.org/arte.m3u8','userAgent':'Agent/1'}")
    rows.Push("{'meta':'My channel','name':'Webcam','url':'https://cam.example.org/live.m3u8','id':'custom:1:Webcam'}")
    return ("[" + rows.Join(",") + "]").Replace("'", Chr(34))
end function

sub checkMigrated(groups as Object, how as String)
    check(groups.Count() = 2 and groups[0].name = "Favoriti" and groups[1].name = "Favoriti" and not groups[0].radio and groups[1].radio, "a TV group and a Radio group" + how)
    check(nameList(groups[0].items) = "Webcam,Arte,PBS East,PBS KQED" and nameList(groups[1].items) = "Vinyl", "everything is there, in the order added" + how + ": " + nameList(groups[0].items))
    kqed = groups[0].items[3]
    check(kqed.tied = true and kqed.id = "PBS.us@KQED" and kqed.url = "https://s.example.org/kqed.m3u8" and kqed.logo = "https://img.example.org/pbs.png" and kqed.meta = "US  ·  Education  ·  Stream 3 of 10  ·  1080p" and kqed.country = "US" and kqed.group = "Education" and not kqed.isRadio, "a stream comes back whole" + how)
    arte = groups[0].items[1]
    check(arte.userAgent = "Agent/1" and arte.referrer = "https://arte.example/" and arte.tied <> true and arte.country = "" and arte.group = "" and arte.meta = "Culture  ·  720p" and arte.logo = "", "a channel's headers do, and fields it hadn't stay empty" + how)
    fm = groups[1].items[0]
    check(fm.isRadio and fm.codec = "MP3" and fm.meta = "US  ·  jazz / soul  ·  MP3 320 kbps" and fm.country = "US" and fm.group = "" and fm.id = "u-1", "a station does" + how)
    check(groups[0].sort = "az", "listed A to Z, as favorites were" + how)
end sub

sub checkFavoritesBecomeGroups()
    freshGroups([])
    check(LoadGroups("Favoriti").Count() = 0 and m.registry.flushes = 0, "nothing saved: no groups, nothing written")
    m.registry.data["favorites"] = favorites062()
    checkMigrated(LoadGroups("Favoriti"), " at the first start")
    check(m.registry.flushes = 1 and m.registry.data["favorites"] = "[]" and m.registry.data.DoesExist("groups"), "saved as groups in one write, the old list emptied")
    checkMigrated(LoadGroups("Other"), " at the next")
    check(m.registry.flushes = 1, "which writes nothing")

    ' Not saved: the favorites stay as they were, and are tried again.
    for each fault in ["fail", "full"]
        m.registry.data = { favorites: favorites062() }
        m.registry[fault] = true
        checkMigrated(LoadGroups("Favoriti"), " when they can't be saved (" + fault + ")")
        check(m.registry.data["favorites"] = favorites062() and not m.registry.data.DoesExist("groups"), "the old list isn't touched then")
        m.registry[fault] = false
    end for
    checkMigrated(LoadGroups("Favoriti"), " once they can")

    ' Every group deleted stays so: the favorites don't come back.
    check(SaveGroups([]) and LoadGroups("Favoriti").Count() = 0, "no groups is a choice too")
end sub

' Back to 0.6.2 for a while, with groups saved already: the favorites added there join the Favorites group.
sub checkLaterFavorites()
    freshGroups([])
    own = { id: "custom:1:Cam", name: "Cam", url: "https://ex.org/cam", meta: "My channel", isRadio: false }
    check(SaveGroups([tvGroup("Kids", [groupTv("New")]), tvGroup("favorites", [groupTv("Had")])]), "groups saved")
    groupsBefore = m.registry.data["groups"]
    ' As 0.6.2 writes them, newest first: New is in another group, Had in this one already.
    later = StoredList([own, groupFm("Fip"), groupTv("Had"), groupTv("New")])

    ' Not saved: both stay as they were, and are tried again.
    m.registry.data["favorites"] = later
    for each fault in ["fail", "full"]
        m.registry[fault] = true
        check(nameList(LoadGroups("Favorites")[1].items) = "Had,New,Cam", "in the group already (" + fault + ")")
        check(m.registry.data["favorites"] = later and m.registry.data["groups"] = groupsBefore, "neither is touched when it can't be saved (" + fault + ")")
        m.registry[fault] = false
    end for

    before = m.registry.flushes
    for each time in ["first", "second"]
        g = LoadGroups("Favorites")
        check(nameList(g) = "Kids,favorites,Favorites" and nameList(g[0].items) = "New" and nameList(g[1].items) = "Had,New,Cam", "TV's join the group of that name, each once (" + time + "): " + nameList(g[1].items))
        check(g[1].sort = "own" and g[1].items[2].url = own.url and g[2].radio and nameList(g[2].items) = "Fip" and g[2].items[0].isRadio, "Radio has none: it is made (" + time + ")")
        check(m.registry.flushes = before + 1 and m.registry.data["favorites"] = "[]", "one write, which empties the old list (" + time + ")")
    end for

    ' All there already: only the old list goes.
    m.registry.data["favorites"] = StoredList([groupTv("Had")])
    check(nameList(LoadGroups("Favorites")[1].items) = "Had,New,Cam" and m.registry.data["favorites"] = "[]", "none twice")
end sub

sub checkGroupsSavedShort()
    freshGroups([])
    both = groupTv("Both")
    odd = { id: "Odd.us", name: "Odd", url: "https://ex.org/odd", meta: "US  ·  News", country: "", group: "Kids", isRadio: false }
    check(SaveGroups([tvGroup("One", [both, odd]), tvGroup("Two", [both], "often"), { name: "One", radio: true, sort: "own", items: [groupFm("Fip")] }]), "saved")
    raw = m.registry.data["groups"]
    check(raw.Split("https://ex.org/Both").Count() = 2, "a channel in two groups is stored once")
    back = LoadGroups("x")
    check(back.Count() = 3 and nameList(back[0].items) = "Both,Odd" and nameList(back[1].items) = "Both" and back[1].sort = "often" and back[2].radio and back[2].items[0].isRadio, "and is in both again")
    check(back[0].items[1].country = "" and back[0].items[1].group = "Kids" and back[0].items[0].country = "US" and back[0].items[0].group = "General", "a country and category the details don't give are kept as they were")

    piped = { id: "p", name: "P", url: "https://ex.org/p", meta: "US  ·  pop|rock  ·  MP3", country: "US", group: "pop|rock", isRadio: true }
    SaveGroups([{ name: "Pipe", radio: true, sort: "own", items: [piped] }])
    back = LoadGroups("x")[0].items[0]
    check(back.meta = piped.meta and back.group = "pop|rock", "details with a | in them come back as they were: " + back.meta)

    ' Ten streams as iptv-org has them: well under what favorites took.
    ten = []
    for i = 1 to 10
        n = i.ToStr()
        ten.Push({ id: "PublicTelevision" + n + ".us@SD", name: "Public Television " + n, url: "https://streams.example.org/live/channel" + n + "/index.m3u8", logo: "https://i.imgur.com/AbCdE" + n + ".png", meta: "US  ·  Education  ·  Stream " + n + " of 10  ·  1080p", country: "US", group: "Education", tied: true, isRadio: false })
    end for
    size = Len(StoredGroups([tvGroup("Favorites", ten)]))
    old = Len(StoredList(ten))
    check(size < 2300 and size < old * 0.8, "ten streams in " + size.ToStr() + " characters, " + old.ToStr() + " as favorites")
    ' On the Roku a "·" may be written in six characters: none is left.
    check(Instr(1, StoredGroups([tvGroup("Favorites", ten)]), "·") = 0, "without separators")

    ' A group is what the owner chose: automatic history gives way to it.
    m.registry = smallRegistry("write")
    h = longHistory()
    SavePlayback(h.recents[0], h.recents, h.stats)
    big = tvGroup("Big", someChannels("v", 50))
    check(SaveGroups([big]) and LoadGroups("x")[0].items.Count() = 50 and LoadChannelList("recents").Count() < 12, "Recent gives way to a big group")
end sub

sub checkGroupOrders()
    items = [groupTv("Delta"), groupTv("alpha"), groupTv("Charlie"), groupTv("Bravo"), groupTv("Echo")]
    stats = NewStats()
    stats.top = [{ key: "tv:Bravo.us", plays: 9, mins: 3 }, { key: "tv:Charlie.us", plays: 4, mins: 50 }]
    stats.more = [{ key: "tv:Echo.us", plays: 4 }]
    check(nameList(GroupSorted(items, "own", stats)) = "Delta,alpha,Charlie,Bravo,Echo", "Custom is the order added")
    check(nameList(GroupSorted(items, "az", stats)) = "alpha,Bravo,Charlie,Delta,Echo", "A to Z")
    check(nameList(GroupSorted(items, "often", stats)) = "Bravo,Charlie,Echo,Delta,alpha", "most often: level ones and unknown ones as added: " + nameList(GroupSorted(items, "often", stats)))
    check(nameList(GroupSorted(items, "longest", stats)) = "Charlie,Bravo,Delta,alpha,Echo", "longest: " + nameList(GroupSorted(items, "longest", stats)))
    check(nameList(items) = "Delta,alpha,Charlie,Bravo,Echo", "the group itself keeps its order")
end sub

' "Watched longest" goes by the minutes the stats count, whether a channel is among the most played or not.
sub checkLongestFromStats()
    s = NewStats()
    items = []
    for i = 1 to 12
        c = groupTv("N" + i.ToStr())
        items.Push(c)
        RecordChannelPlay(s, c)
        RecordChannelPlay(s, c)
    end for
    once = groupTv("Once")
    items.Push(once)
    RecordChannelPlay(s, once)
    AddWatchMinutes(s, "tvMins", 5, 100)
    AddChannelMinutes(s, "tv:N2.us", 5)
    AddWatchMinutes(s, "tvMins", 90, 100)
    AddChannelMinutes(s, ChannelKey(once), 90)
    AddWatchMinutes(s, "tvMins", 6, 101)
    AddChannelMinutes(s, "tv:N2.us", 6)
    AddWatchMinutes(s, "tvMins", 20, 101)
    AddChannelMinutes(s, "tv:N12.us", 20)
    check(s.top.Count() = 10 and s.more.Count() = 3, "some are outside the most played")
    longest = GroupSorted(items, "longest", s)
    check(longest[0].name = "Once" and longest[1].name = "N12" and longest[2].name = "N2" and longest[3].name = "N1", "most minutes first: " + nameList(longest))
end sub

' Recent and the stats were cut while a big group filled the registry; they are saved whole again once it is gone.
sub checkHistoryGrowsBack()
    for each way in ["group", "customs", "clear"]
        freshGroups([])
        m.registry = smallRegistry("flush")
        h = longHistory()
        big = someChannels("v", 50)
        if way = "customs" then SaveChannelList("customs", big) else saveNewGroups([tvGroup("Big", big)])
        SavePlayback(h.recents[0], h.recents, h.stats)
        check(LoadChannelList("recents").Count() < 12, "Recent is cut (" + way + ")")
        before = m.registry.flushes
        SavePlayback(h.recents[1], h.recents, h.stats)
        SavePlayback(h.recents[2], h.recents, h.stats)
        check(m.registry.flushes = before + 2 and LoadChannelList("recents").Count() < 12, "and stays so while nothing else changed")
        if way = "group"
            saveNewGroups([tvGroup("Big", [big[0]])])
        else if way = "customs"
            SaveChannelList("customs", [big[0]])
        else
            ' The group is gone without a save telling: clearing a kind of history tries again too.
            m.registry.data.Delete("groups")
            clearData("clearFailed")
        end if
        before = m.registry.flushes
        SavePlayback(h.recents[3], h.recents, h.stats)
        check(LoadChannelList("recents").Count() = 12 and LoadStats().more.Count() = 30 and LoadStats().top.Count() = 10, "saved whole again (" + way + ")")
        check(m.registry.flushes = before + 1, "in one flush")
        SavePlayback(h.recents[3], h.recents, h.stats)
        check(m.registry.flushes = before + 1, "and nothing is written when nothing changed")
    end for
end sub

' A search with filters keeps the saved channels and stations they may be about.
sub checkSearchKeepsSaved()
    freshGroups([{ name: "Mine", radio: true, sort: "own", items: [groupFm("Fip"), { id: "r", name: "Fip Rock", url: "r", meta: "FR", group: "Rock", isRadio: true }] }])
    ' As a new start of the app has them.
    useGroups(UnpackGroups(ParseJson(StoredGroups(m.savedGroups))))
    m.radioMode = true
    m.recents = []
    m.customs = []
    SaveSetting("radioGenre", "jazz")
    runSearch("fip")
    check(nameList(m.shownChannels) = "Fip", "a saved station by its group: " + nameList(m.shownChannels))
    SaveSetting("radioGenre", "any")
    SaveSetting("broadcastLang", "de")
    runSearch("fip")
    check(nameList(m.shownChannels) = "Fip,Fip Rock", "its language isn't known: " + nameList(m.shownChannels))
    ' The directory knows one is French only.
    live = groupFm("Fip")
    live.lang = "french"
    live.langCodes = "fr"
    live.tags = "jazz"
    m.directoryResults = [live]
    renderDirectoryResults()
    check(nameList(m.shownChannels) = "Fip Rock", "until the directory tells: " + nameList(m.shownChannels))
    check(not radioMatchesLang({ lang: "", langCodes: "" }, BroadcastLangInfo("de")), "a directory's station without a language doesn't pass")

    m.radioMode = false
    m.directoryResults = []
    m.tvLangCode = "de"
    m.tvLangUrls = NewKeySet()
    own = { id: "custom:1:Fip TV", name: "Fip TV", url: "own", meta: "My channel", group: "", country: "", isRadio: false }
    m.searchLocalMatches = [own, groupTv("Fip US")]
    renderDirectoryResults()
    check(nameList(m.shownChannels) = "Fip TV", "an own channel too, not one the catalog knows: " + nameList(m.shownChannels))
    m.tvLangCode = ""
    m.tvLangUrls = invalid
    SaveSetting("broadcastLang", "any")
end sub

sub checkGroupList()
    freshGroups([tvGroup("Kids", [groupTv("A")]), { name: "Jazz", radio: true, sort: "own", items: [groupFm("Fip")] }, tvGroup("Art", [])])
    check(nameList(m.shownCountries) = "Kids,Art" and m.showAddRow and m.shownChannels.Count() = 0, "TV's groups in their own order, New group above them")
    check(rowKind(0) = "add" and rowKind(1) = "group", "their rows")
    m.radioMode = true
    showFavorites()
    check(nameList(m.shownCountries) = "Jazz", "Radio's apart")
    m.radioMode = false
    showFavorites()

    m.browseGroup = { visible: true }
    m.chipBar = { visible: false }
    m.listKeys = {}
    m.listAlphaStart = invalid
    m.current = invalid
    updateHints("list")
    check(hintTexts() = "ok=New group,left or back=Show menu", "keys on New group: " + hintTexts())
    m.channelList.itemFocused = 1
    updateHints("list")
    check(hintTexts() = "ok=Open,left or back=Show menu", "keys on a group: " + hintTexts())

    m.channelList.itemSelected = 2
    onChannelSelected()
    check(m.openedGroup = 2 and m.listTitle.text = "Art" and m.chipsFocused, "OK opens the group; an empty one gives the highlight to its row of actions")
    check(m.emptyMsg = "This group is empty. Press * on a channel to add it.", "and says so")
    m.chipBarFocused = true
    onKeyEvent("back", true)
    check(m.openedGroup = -1 and m.channelList.jumpToItem = 2 and m.listTitle.text = "Groups" and m.focusedList, "BACK goes to the list of groups, on that group")
end sub

sub checkOpenGroup()
    items = [groupTv("Zed"), groupTv("Abe"), groupTv("Moe")]
    freshGroups([{ name: "Jazz", radio: true, sort: "own", items: [] }, tvGroup("Mix", items), tvGroup("Solo", [groupTv("One")])])
    m.focusedList = false
    m.channelList.itemSelected = 1
    onChannelSelected()
    check(nameList(m.shownChannels) = "Zed,Abe,Moe" and m.focusedList and not m.showAddRow, "a group opens in the order added, the highlight in it")
    check(chipIds() = "sort,edit,random" and filterChips()[0].text = "Sort" and not filterChips()[0].chosen, "its row: " + chipIds())
    m.picked = []
    m.channelList.itemSelected = 1
    onChannelSelected()
    check(m.picked[0] = "https://ex.org/Abe" and nameList(m.playlist) = "Zed,Abe,Moe", "OK plays, and surfing stays in the group")

    ' Sort: this group alone, remembered.
    m.chipFocusIdx = 0
    m.chips = filterChips()
    onChipSelected()
    check(m.optionsOverlay.visible and pageTitles() = "Custom,A to Z,Watched most often,Watched longest" and m.optionsList.jumpToItem = 0, "the orders, on the one in use: " + pageTitles())
    m.focusedList = false
    pick(1)
    check(nameList(m.shownChannels) = "Abe,Moe,Zed" and not m.optionsOverlay.visible and not m.focusedList, "A to Z")
    check(filterChips()[0].text = "A to Z" and filterChips()[0].chosen, "shows as chosen")
    saved = LoadGroups("x")
    check(saved[1].sort = "az" and saved[2].sort = "own" and nameList(saved[1].items) = "Zed,Abe,Moe", "saved for this group only, its own order kept")
    before = m.registry.flushes
    onChipSelected()
    check(m.optionsList.jumpToItem = 1, "opened again on A to Z")
    m.emptyMsg = "untouched"
    pick(1)
    check(m.registry.flushes = before and m.emptyMsg = "untouched", "the same order again writes nothing and lists nothing again")
    onChipSelected()
    m.focusedList = false
    backInOptions()
    check(not m.optionsOverlay.visible and not m.focusedList, "BACK closes it, back to the row of actions")
    m.radioMode = true
    check(groupSorts()[2][1] = "Played most often" and groupSorts()[3][1] = "Played longest", "Radio's are played")
    m.radioMode = false

    ' Letter jumps only A to Z, though these channels happen to be in order.
    long = holdItems("Ant,Ape,Bat,Bee,Cat,Cod,Cow,Dog,Eel,Elk")
    for each c in long
        c.url = c.name
        c.id = c.name
    end for
    freshGroups([tvGroup("Long", long)])
    openSavedGroup(0)
    m.listAlphaStart = invalid
    check(not listJumps(), "no letter jumps in Custom")
    m.savedGroups[0].sort = "az"
    m.listAlphaStart = invalid
    check(listJumps(), "but in A to Z")
    m.listKeys = {}
    m.browseGroup = { visible: true }
    updateHints("list")
    check(hintTexts() = "ok=Play, then full screen,star=Add to or remove from a group,hold updown=Jump by letter,replay=Sort and edit,left=Show menu,back=Groups", "an open group's keys: " + hintTexts())
    updateHints("chips")
    check(hintTexts() = "leftright=Pick what to do,ok=Choose,down or back=Back to the list,left=Show menu, from the first one", "its row of actions' keys: " + hintTexts())
    ' The same keys serve Radio, where nothing is called a channel.
    wasRadio = m.radioMode
    m.radioMode = true
    for each where in ["list", "chips"]
        updateHints(where)
        check(Instr(1, LCase(hintTexts()), "channel") = 0, "Radio's keys (" + where + ") don't speak of channels: " + hintTexts())
    end for
    m.radioMode = wasRadio
    updateHints("chips")
    check(channelListKey("back") and m.openedGroup = -1, "BACK in the list: the list of groups")
    openSavedGroup(0)
    m.focusedMenu = false
    channelListKey("left")
    check(m.focusedMenu and m.openedGroup = 0, "LEFT: the menu")

    freshGroups([tvGroup("Solo", [groupTv("One")])])
    openSavedGroup(0)
    check(chipIds() = "edit", "one channel: nothing to sort or pick from")
end sub

sub checkGroupNames()
    freshGroups([])
    m.channelList.itemSelected = 0
    onChannelSelected()
    check(m.keyboard.title = "New group" and m.keyboard.text = "Favorites", "New group asks for a name, the first one offered as Favorites")
    typeName("  Movies ")
    check(nameList(m.shownCountries) = "Movies" and m.channelList.jumpToItem = 1 and m.message = "Saved Movies" and LoadGroups("x")[0].name = "Movies", "the group is made, and highlighted")
    before = m.registry.flushes
    onChannelSelected()
    check(m.keyboard.text = "", "the next one has no name yet")
    typeName("movies")
    check(m.savedGroups.Count() = 1 and m.message = "A group with this name already exists", "not the same name twice, whatever its case")
    onChannelSelected()
    typeName("   ")
    check(m.savedGroups.Count() = 1 and m.message = "Type a name for the group", "nor none")
    m.message = ""
    onChannelSelected()
    typeName("Other", 1)
    check(m.savedGroups.Count() = 1 and m.message = "" and m.registry.flushes = before, "Cancel makes none")
    m.radioMode = true
    showFavorites()
    onChannelSelected()
    typeName("Movies")
    check(m.savedGroups.Count() = 2 and m.savedGroups[1].radio, "Radio may have one of the same name")
    m.radioMode = false

    ' Rename.
    openSavedGroup(0)
    openGroupEdit()
    check(pageTitles() = "Rename,Delete group" and m.optionsTitle.text = "Movies", "Edit: " + pageTitles())
    pick(0)
    check(m.keyboard.title = "Rename" and m.keyboard.text = "Movies", "the name to change")
    typeName("MOVIES")
    check(m.savedGroups[0].name = "MOVIES" and m.listTitle.text = "MOVIES" and m.savedGroups.Count() = 2 and not m.optionsOverlay.visible, "its own name in capitals is no other group's")
    m.registry.fail = true
    openGroupEdit()
    pick(0)
    typeName("Films")
    check(m.savedGroups[0].name = "MOVIES" and m.listTitle.text = "MOVIES" and m.message = "Could not save. Check available storage.", "not saved: nothing changes")
    m.registry.fail = false
end sub

sub checkGroupsPopUp()
    pbs = threeStreams()
    one = groupTv("One")
    freshGroups([{ name: "Jazz", radio: true, sort: "own", items: [] }, tvGroup("Kids", []), tvGroup("Art", [one])])
    m.activeGroupType = "tv_country"
    m.shownCountries = []
    m.showAddRow = false
    m.shownChannels = [one, pbs]
    m.channelList.itemFocused = 0
    row = { url: "" }
    m.rowIndex["tv:PBS.us"] = [row]
    channelListKey("options")
    check(m.optionsSub = "groups" and pageTitles() = "Kids,Art   ✓,New group" and m.optionsTitle.text = "One", "a channel's groups, its own mode's, marked where it is in: " + pageTitles())
    content = m.optionsList.content
    pick(0)
    check(pageTitles() = "Kids   ✓,Art   ✓,New group" and m.message = "Added to Kids" and content.isSameNode(m.optionsList.content), "OK adds it, in the page as it is")
    pick(1)
    check(pageTitles() = "Kids   ✓,Art,New group" and m.message = "Removed from Art" and m.favorites.Count() = 1, "OK again takes it out")
    backInOptions()
    check(not m.optionsOverlay.visible, "BACK closes it")

    ' A channel with several streams: which one, then a new group with it in.
    m.channelList.itemFocused = 1
    channelListKey("options")
    pick(1)
    check(pageTitles() = "Kids,Art,New group", "the second stream's groups: " + pageTitles())
    pick(2)
    typeName("Learning")
    check(pageTitles() = "Kids,Art,Learning   ✓,New group" and m.optionsList.jumpToItem = 2 and m.message = "Added to Learning", "a new group has it, and the page stays: " + pageTitles())
    g = m.savedGroups[3]
    check(g.name = "Learning" and not g.radio and g.items.Count() = 1 and g.items[0].url = "s2" and g.items[0].tied = true, "that stream alone")
    check(row.shortDescriptionLine2 = "fav", "the channel's row has its star")
    backInOptions()
    pick(2)
    pick(2)
    check(m.savedGroups[3].items.Count() = 2 and m.savedGroups[3].items[1].url = "s3", "another of its streams goes in the same group")
    pick(2)
    pick(3)
    typeName("kids")
    check(m.savedGroups.Count() = 4 and m.optionsSub = "groups" and m.optionsOverlay.visible, "a name taken: the page is still there")
    m.registry.fail = true
    pick(0)
    check(pageTitles() = "Kids,Art,Learning,New group" and m.savedGroups[1].items.Count() = 1, "not saved: nothing changes")
    m.registry.fail = false
    closeOptions()

    ' From an open group, only what changes that group lists it again.
    m.activeGroupType = "favorites"
    m.channelList.itemFocused = 0
    openSavedGroup(1)
    m.emptyMsg = "untouched"
    channelListKey("options")
    pick(1)
    check(m.emptyMsg = "untouched", "added to another group: the open one isn't listed again")
    pick(0)
    check(m.shownChannels.Count() = 0, "taken out of the open one: gone from the list")
    closeOptions()

    ' A station playing in full screen over TV's lists has Radio's groups.
    m.fullscreen = true
    m.fsFocus = m.optionsList
    m.current = groupFm("Fip")
    m.radioStage = { visible: false }
    openGroupsPage(favoriteEntry(m.current))
    check(pageTitles() = "Jazz,New group", "Radio's groups for a station")
    m.fullscreen = false
    m.current = invalid
    pick(1)
    check(m.keyboard.text = "", "Radio has a group already")
    typeName("Paris")
    check(m.savedGroups.Peek().radio and pageTitles() = "Jazz,Paris   ✓,New group", "a new one for it is Radio's too: " + pageTitles())
    m.optionsOverlay.visible = false
end sub

sub checkDeleteAsksTwice()
    freshGroups([tvGroup("Kids", [groupTv("A")]), tvGroup("Art", [groupTv("B")]), tvGroup("Sea", [])])
    openSavedGroup(1)
    openGroupEdit()
    pick(1)
    check(m.savedGroups.Count() = 3 and m.optionsList.content.getChild(1).shortDescriptionLine1 = "Press OK again", "Delete group asks first")
    m.optionsList.itemFocused = 0
    onOptionFocused()
    check(m.optionsList.content.getChild(1).shortDescriptionLine1 = "", "moving away takes it back")
    pick(1)
    check(m.savedGroups.Count() = 3, "so it asks again")
    pick(1)
    check(m.savedGroups.Count() = 2 and m.savedGroups[1].name = "Sea" and m.message = "Removed Art" and not m.optionsOverlay.visible, "the second OK deletes")
    check(m.openedGroup = -1 and nameList(m.shownCountries) = "Kids,Sea" and m.channelList.jumpToItem = 2 and m.focusedList, "back in the list of groups")
    check(nameList(m.favorites) = "A", "its channels are in no group now")

    ' The owner's own channels: Delete below their groups, there only.
    m.customs = [{ id: "custom:1", name: "Cam", url: "cam", meta: "My channel", isRadio: false }]
    m.activeGroupType = "customs"
    showCustoms()
    m.channelList.itemFocused = 1
    channelListKey("options")
    check(pageTitles() = "Kids,Sea,New group,Delete", "Delete is the last row: " + pageTitles())
    pick(0)
    check(m.savedGroups[0].items.Peek().name = "Cam", "an own channel goes in a group like any other")
    pick(3)
    check(m.customs.Count() = 1, "Delete asks first")
    pick(3)
    check(m.customs.Count() = 0 and m.message = "Removed Cam" and not m.optionsOverlay.visible, "then deletes")
    m.activeGroupType = "tv_country"
    m.showAddRow = false
    m.shownChannels = [groupTv("A")]
    m.channelList.itemFocused = 0
    channelListKey("options")
    check(pageTitles() = "Kids   ✓,Sea,New group", "nothing to delete in other lists")
    closeOptions()
end sub

' Listed by what was watched: put in order again in the menu and after full screen, and surfing goes on in it.
sub checkGroupRestored()
    freshGroups([tvGroup("Mix", [groupTv("A"), groupTv("B"), groupTv("C")], "often")])
    m.stats.top = [{ key: "tv:A.us", plays: 5 }, { key: "tv:B.us", plays: 4 }]
    openSavedGroup(0)
    check(nameList(m.shownChannels) = "A,B,C", "by times watched")
    m.playlist = m.shownChannels
    m.playIndex = 1
    m.current = m.shownChannels[1]
    m.channelList.itemFocused = 2
    m.emptyMsg = "untouched"
    resortGroup()
    check(m.emptyMsg = "untouched", "the same order isn't listed again")
    m.stats.top[1].plays = 6
    resortGroup()
    check(nameList(m.shownChannels) = "B,A,C" and m.playIndex = 0 and nameList(m.playlist) = "B,A,C", "B first, and still the one playing")
    m.stats.top.Push({ key: "tv:C.us", plays: 9 })
    m.fullscreen = true
    m.infoBar = { visible: false }
    exitFullscreen()
    check(nameList(m.shownChannels) = "C,B,A" and m.channelList.jumpToItem = 1, "back from full screen: in order, on what plays")
    m.current = invalid
    m.savedGroups[0].sort = "own"
    resortGroup()
    check(nameList(m.shownChannels) = "C,B,A", "another order isn't changed by watching")
end sub

' Sorting the group that plays: surfing and the highlight follow. Sorting one that shares the channel: they don't.
sub checkSortedWhilePlaying()
    freshGroups([tvGroup("Mix", [groupTv("Zed"), groupTv("Abe"), groupTv("Moe")]), tvGroup("Other", [groupTv("Zoe"), groupTv("Abe"), groupTv("Bob")])])
    openSavedGroup(0)
    m.playlist = m.shownChannels
    m.playIndex = 0
    m.current = m.shownChannels[0]
    sortGroup("az")
    check(nameList(m.shownChannels) = "Abe,Moe,Zed" and nameList(m.playlist) = "Abe,Moe,Zed" and m.playIndex = 2, "surfing goes on in the new order, from what plays")
    m.fullscreen = true
    m.infoBar = { visible: false }
    exitFullscreen()
    check(m.channelList.jumpToItem = 2, "back from full screen: on what plays")

    ' Abe plays from Mix; Other has it in the same place, among as many.
    sortGroup("own")
    m.playIndex = 1
    m.current = m.shownChannels[1]
    openSavedGroup(1)
    sortGroup("az")
    check(nameList(m.shownChannels) = "Abe,Bob,Zoe" and nameList(m.playlist) = "Zed,Abe,Moe" and m.playIndex = 1, "another group sorted: surfing stays in the one that plays")
    m.savedGroups[1].sort = "often"
    showFavorites()
    m.stats.top = [{ key: "tv:Bob.us", plays: 5 }]
    resortGroup()
    check(nameList(m.shownChannels) = "Bob,Zoe,Abe" and nameList(m.playlist) = "Zed,Abe,Moe" and m.playIndex = 1, "nor when it is put in order by what was watched")
    m.current = invalid
end sub

' Groups show all they hold: what the settings hide elsewhere lists nothing again here.
sub checkFiltersLeaveGroups()
    freshGroups([tvGroup("Kids", [groupTv("A"), groupTv("B")])])
    for each opened in [-1, 0]
        if opened = 0 then openSavedGroup(0)
        m.emptyMsg = "untouched"
        m.channelList.jumpToItem = -1
        for each key in ["hideFailed", "hideGeo"]
            applySetting(key, "on")
        end for
        MarkFailed(m.failed, "https://ex.org/A", true)
        m.failed.urls["https://ex.org/A"] = hoursAgo(24 * 40)
        applySetting("skipFailedDays", "30")
        check(m.failed.list.Count() = 0, "its time is over")
        clearData("clearFailed")
        for each key in ["hideFailed", "hideGeo"]
            applySetting(key, "off")
        end for
        check(m.emptyMsg = "untouched" and m.channelList.jumpToItem = -1, "nothing is listed again: " + opened.ToStr())
        SaveSetting("skipFailedDays", "7")
    end for
end sub

' Clear failed streams lists the channels again only where those that failed are hidden.
sub checkClearFailedLists()
    for each hide in ["off", "on"]
        freshBrowse()
        SaveSetting("hideFailed", hide)
        m.rawCountryItems = [groupTv("A")]
        MarkFailed(m.failed, "https://ex.org/A", true)
        reapplyCurrentCountryFilter()
        check(m.shownChannels.Count() = iifInt(hide = "on", 0, 1), "hidden or not: " + hide)
        m.emptyMsg = "untouched"
        clearData("clearFailed")
        check((m.emptyMsg = "untouched") = (hide = "off") and m.shownChannels.Count() = 1, "listed again only when that changes it: " + hide)
    end for
    SaveSetting("hideFailed", "off")
end sub

' A channel added to a second group has its star already: its row isn't written again. (A text object set before
' stays one while nothing is set.)
sub checkMarkerOnce()
    one = groupTv("One")
    freshGroups([tvGroup("Kids", [one]), tvGroup("Art", [])])
    m.activeGroupType = "tv_country"
    star = CreateObject("roString")
    star.SetString("fav")
    row = { url: "", shortDescriptionLine2: star }
    m.rowIndex["tv:One.us"] = [row]
    toggleFavorite(one, 1)
    check(m.savedGroups[1].items.Count() = 1 and type(row.shortDescriptionLine2) = "roString", "in a second group: the same star")
    toggleFavorite(one, 1)
    toggleFavorite(one, 0)
    check(type(row.shortDescriptionLine2) <> "roString" and row.shortDescriptionLine2 = "", "in none: it goes")
end sub

sub checkListHelpers()
    a = groupTv("A")
    b = groupTv("B")
    c = groupTv("C")
    check(FavoriteAt([a, b, c], c) = 2 and FavoriteAt([a, b], c) = -1 and FavoriteAt([], a) = -1, "where a channel is")
    check(SameOrder([a, b], [a, b]) and not SameOrder([a, b], [b, a]) and not SameOrder([a, b], [a]) and SameOrder([], []), "the same order")
    check(pairName([["x", "Ex"], ["y", "Why"]], "y") = "Why" and pairName([["x", "Ex"]], "z") = "z", "a value's name, or itself")
    check(countText(1, "1 play", "{0} plays") = "1 play" and countText(0, "1 play", "{0} plays") = "0 plays" and countText(12, "1 play", "{0} plays") = "12 plays", "counts")
    node = { translation: [5, 7] }
    node.translation.Push("same")
    moveNode(node, 5, 7)
    check(node.translation.Count() = 3, "a node in its place isn't moved")
    moveNode(node, 5, 8)
    check(FormatJson(node.translation) = "[5,8]", "down")
    moveNode(node, 6, 8)
    check(FormatJson(node.translation) = "[6,8]", "or to the side")
    freshGroups([])
    openChoicesPage("page", "Title", [["x", "Ex"], ["y", "Why"]], "y")
    check(m.optionsSub = "page" and m.optionActions.Join(",") = "x,y" and pageTitles() = "Ex,Why" and m.optionsList.jumpToItem = 1, "a page of choices, on the one in use")
    m.optionsOverlay.visible = false
end sub

' The list of groups has no countries: prime time has no timer there, with its filter on.
sub checkGroupsWithoutPrime()
    freshGroups([tvGroup("Kids", [groupTv("A")]), tvGroup("Art", [])])
    m.browseGroup = { visible: true }
    m.rootBg = { visible: true }
    m.primeTimer = { control: "none" }
    SaveSetting("primeOnly", "on")
    m.rowsRoot = { rows: [{ shortDescriptionLine2: "add" }, { shortDescriptionLine2: "country|group" }, { shortDescriptionLine2: "country|group" }], getChild: testGetChild }
    ' A country comes into prime time while the list is open.
    m.listPrime = "US"
    setPrime("FR,US")
    m.primeTickAt = 5
    onPrimeTick()
    check(m.rowsRoot.rows[1].shortDescriptionLine2 = "country|group" and m.primeTimer.control = "none", "the rows stay, no timer")
    ' Or while full screen covers it.
    m.fullscreen = true
    syncCovered()
    setPrime("GB")
    m.fullscreen = false
    syncCovered()
    check(m.browseGroup.visible and m.primeTimer.control = "none" and m.primeTickAt = invalid, "back from full screen: the same")
    ' Or Groups is the first list opened.
    m.listPrime = invalid
    m.listStatus = { visible: true }
    m.listCount = {}
    real_setListRows(m.shownCountries, [], true, "")
    check(m.channelList.content.getChild(1).title = "Kids" and m.primeTimer.control = "none", "the first list")
    ' A timer another list started ends.
    m.primeTickAt = 5
    syncPrime()
    check(m.primeTimer.control = "stop" and m.primeTickAt = invalid, "no timer runs on for nothing")
    SaveSetting("primeOnly", "off")
end sub

sub checkGroupRows()
    row = { setFields: testSetFields }
    groupRow(row, tvGroup("Kids", [groupTv("A"), groupTv("B")]))
    check(row.title = "Kids" and row.description = "2 channels" and Instr(1, row.shortDescriptionLine2, "group") > 0, "a group's row says what it holds")
    groupRow(row, tvGroup("Kids", [groupTv("A")]))
    check(row.description = "1 channel", "one")
    groupRow(row, { name: "Jazz", radio: true, sort: "own", items: [] })
    check(row.description = "0 stations", "stations in Radio's")

    freshGroups([tvGroup("Kids", [groupTv("A")]), tvGroup("Art", [])])
    m.listStatus = { visible: true }
    m.listCount = {}
    m.markedKey = ""
    saved = m.channelList
    m.channelList = { itemFocused: 0, hasFocus: listUnfocused }
    real_setListRows(m.shownCountries, [], true, "")
    root = m.channelList.content
    check(root.getChildCount() = 3 and root.getChild(0).title = "New group" and root.getChild(1).title = "Kids" and root.getChild(2).description = "0 channels", "the list of groups as drawn")
    check(m.listCount.text = "2" and not m.listStatus.visible, "with how many there are")
    m.activeGroupType = "customs"
    real_setListRows([], [], true, "")
    check(m.channelList.content.getChild(0).title = "Add a channel", "My channels still adds a channel")
    m.channelList = saved
end sub

' Full screen's options: Groups right below Switch stream, with the groups the stream is in.
sub checkGroupsInOptions()
    pbs = threeStreams()
    freshGroups([tvGroup("Kids", []), tvGroup("Art", []), tvGroup("Sea", [])])
    m.current = withStream(pbs, 1)
    groups = CopyGroups(m.savedGroups)
    groups[0].items.Push(favoriteEntry(m.current))
    groups[2].items.Push(favoriteEntry(m.current))
    useGroups(groups)
    m.prevChannel = groupTv("Before")
    m.infoBar = { visible: false }
    m.levels = { url: "s2", items: [] }
    m.quality = { url: "", kbps: 0 }
    real_openOptions()
    check(m.optionActions[0] = "change" and m.optionActions[1] = "stream" and m.optionActions[2] = "groups" and m.optionActions[3] = "prev", "Groups comes right below Switch stream: " + m.optionActions.Join(","))
    check(m.optionsList.content.getChild(2).shortDescriptionLine1 = "Kids / Sea", "with those it is in")
    pick(2)
    check(m.optionsSub = "groups" and pageTitles() = "Kids   ✓,Art,Sea   ✓,New group", "it opens the pop-up for the stream playing")
    backInOptions()
    check(m.optionsSub = "" and m.optionsOverlay.visible, "BACK: the options")
    m.optionsOverlay.visible = false
    m.current = invalid
    m.prevChannel = invalid
end sub

sub checkClearGroups()
    freshGroups([tvGroup("Kids", [groupTv("A")]), tvGroup("Art", [])])
    openSavedGroup(0)
    SaveGroups(m.savedGroups)
    check(settingLabel("clearFavs") = "Clear" and settingTitle("clearFavs") = "Clear groups", "Settings can clear them")
    clearData("clearFavs")
    check(m.savedGroups.Count() = 0 and m.favorites.Count() = 0 and m.favoriteKeys.Count() = 0 and m.message = "Groups cleared", "all groups are gone")
    check(m.openedGroup = -1 and m.listTitle.text = "Groups" and m.showAddRow and m.shownCountries.Count() = 0, "the open one is left")
    check(LoadGroups("x").Count() = 0 and settingLabel("clearFavs") = "", "for good")
    m.activeGroupType = "tv_country"
    m.favoriteKeys = NewKeySet()
end sub
