' Prime time: which countries it is prime time in, their marks, the filter and its counts, and the clock they follow.
sub checkPrimeTime()
    checkPrimeHours()
    checkPrimeSummer()
    checkPrimeRanges()
    checkPrimeClockChange()
    checkPrimeNextTurn()
    checkPrimeHome()
    checkPrimeTable()
    checkPrimeKept()
    checkPrimeFilter()
    checkPrimeChip()
    checkPrimeSearch()
    checkPrimePicker()
    checkPrimeCounts()
    checkPrimeTimer()
    checkPrimeNeverUnderHighlight()
    checkPrimeEndsUnderOptions()
    checkPrimeOfOneCountry()
    checkPrimeMarksInPlace()
    checkPrimeSettings()
    checkPrimeRow()
    checkEmptyListByMode()
end sub

' An empty list speaks of channels in TV and of stations in Radio, whatever emptied it.
sub checkEmptyListByMode()
    for each radio in [false, true]
        freshPrime("FR")
        m.radioMode = radio
        m.activeGroupType = iifStr(radio, "radio_country", "tv_country")
        m.lastTvCountry = "US"
        m.lastRadioCountry = "US"
        what = iifStr(radio, "No stations", "No channels")
        m.rawCountryItems = []
        reapplyCurrentCountryFilter()
        check(m.emptyMsg = what + " found.", "nothing for the country: " + m.emptyMsg)
        m.rawCountryItems = [{ id: "CBS.us", name: "CBS", url: "c", group: "Music", tags: "music", isRadio: radio, country: "US" }]
        SaveSetting(iifStr(radio, "radioGenre", "tvCategory"), "Comedy")
        reapplyCurrentCountryFilter()
        check(m.shownChannels.Count() = 0 and m.emptyMsg = what + iifStr(radio, " in this genre.", " in this category."), "nothing of the kind chosen: " + m.emptyMsg)
        SaveSetting(iifStr(radio, "radioGenre", "tvCategory"), "any")
        m.shownChannels = []
        m.message = ""
        triggerRandom()
        check(m.message = what + " found.", "Random with nothing to pick from: " + m.message)
    end for
    m.radioMode = false
end sub

' A moment in UTC ("2027-01-15T19:30:00") in seconds since 1970.
function utcSecs(t as String) as Integer
    dt = CreateObject("roDateTime")
    dt.FromISO8601String(t + ".000Z")
    return dt.AsSeconds()
end function

' The countries of list ("FR,GB") in prime time then, 8 to 11 PM unless other hours are given.
function primeOf(t as String, list as String, fromHour = 20 as Integer, toHour = 23 as Integer) as String
    codes = PrimeTimeAt(utcSecs(t), fromHour, toHour, "", 0).codes
    out = []
    for each c in list.Split(",")
        if codes.DoesExist(c) then out.Push(c)
    end for
    return out.Join(",")
end function

sub checkPrimeHours()
    check(utcSecs("2027-01-15T00:00:00") = 1799971200, "the test's own times are right")
    ' France keeps UTC+1 in winter, the United Kingdom UTC.
    check(primeOf("2027-01-15T18:59:59", "FR,GB") = "", "7:59 PM in Paris: not yet")
    check(primeOf("2027-01-15T19:00:00", "FR,GB") = "FR", "8 PM in Paris, 7 PM in London")
    check(primeOf("2027-01-15T19:30:00", "FR,GB") = "FR", "8:30 PM in Paris in January")
    check(primeOf("2027-01-15T21:59:59", "FR,GB") = "FR,GB", "the last second in Paris")
    check(primeOf("2027-01-15T22:00:00", "FR,GB") = "GB", "11 PM in Paris: over there")
    ' Half and quarter hours: India UTC+5:30, Nepal UTC+5:45.
    check(primeOf("2027-01-15T14:14:59", "IN,NP") = "" and primeOf("2027-01-15T14:15:00", "IN,NP") = "NP", "8 PM in Nepal is 14:15 UTC")
    check(primeOf("2027-01-15T14:29:59", "IN,NP") = "NP" and primeOf("2027-01-15T14:30:00", "IN,NP") = "IN,NP", "8 PM in India is 14:30 UTC")
    check(primeOf("2027-01-15T17:14:59", "IN,NP") = "IN,NP" and primeOf("2027-01-15T17:15:00", "IN,NP") = "IN", "11 PM in Nepal is 17:15 UTC")
    ' Several time zones: New York, Toronto, Moscow, Sydney, São Paulo.
    check(primeOf("2026-12-20T01:00:00", "US,CA") = "US,CA" and primeOf("2026-12-20T04:30:00", "US,CA") = "", "the US and Canada go by the East")
    check(primeOf("2026-12-19T17:30:00", "RU") = "RU" and primeOf("2026-12-19T09:00:00", "AU") = "AU" and primeOf("2026-12-19T23:00:00", "BR") = "BR", "so do Russia, Australia and Brazil by where most people live")
end sub

sub checkPrimeSummer()
    check(primeOf("2027-07-15T17:59:59", "FR") = "" and primeOf("2027-07-15T18:30:00", "FR") = "FR" and primeOf("2027-07-15T21:00:00", "FR") = "", "8:30 PM in Paris in July is 18:30 UTC; it ends at 21:00")
    check(primeOf("2027-01-15T00:30:00", "US") = "" and primeOf("2027-01-15T01:30:00", "US") = "US", "8:30 PM in New York in January is 1:30 UTC")
    check(primeOf("2027-07-15T00:30:00", "US") = "US" and primeOf("2027-07-15T03:00:00", "US") = "", "and 0:30 in July")
    ' South of the equator January is summer: Sydney UTC+11, Auckland UTC+13, Santiago UTC-3; an hour less in July.
    check(primeOf("2027-01-15T08:59:59", "AU") = "" and primeOf("2027-01-15T09:00:00", "AU") = "AU", "8 PM in Sydney in January is 9:00 UTC")
    check(primeOf("2027-07-15T09:59:59", "AU") = "" and primeOf("2027-07-15T10:00:00", "AU") = "AU", "and 10:00 in July")
    check(primeOf("2027-01-15T07:00:00", "NZ") = "NZ" and primeOf("2027-07-15T07:00:00", "NZ") = "" and primeOf("2027-07-15T08:00:00", "NZ") = "NZ", "New Zealand")
    check(primeOf("2027-01-15T23:00:00", "CL") = "CL" and primeOf("2027-07-15T23:00:00", "CL") = "" and primeOf("2027-07-16T00:00:00", "CL") = "CL", "Chile")
    ' Cuba didn't put its clocks back in 2026: UTC-4 through that winter and the next summer, then UTC-5 from
    ' 7 November 2027 and -4 in summer again.
    check(primeOf("2026-12-19T23:59:59", "CU") = "" and primeOf("2026-12-20T00:00:00", "CU") = "CU" and primeOf("2026-12-20T03:00:00", "CU") = "", "8 PM in Havana in December 2026 is 0:00 UTC")
    check(primeOf("2027-07-14T23:59:59", "CU") = "" and primeOf("2027-07-15T00:00:00", "CU") = "CU" and primeOf("2027-07-15T03:00:00", "CU") = "", "and in July 2027")
    check(primeOf("2027-11-07T04:30:00", "CU", 0, 1) = "CU" and primeOf("2027-11-07T05:30:00", "CU", 0, 1) = "CU" and primeOf("2027-11-07T06:00:00", "CU", 0, 1) = "", "midnight to 1 AM comes twice in Havana on 7 November 2027")
    check(primeOf("2027-12-20T00:59:59", "CU") = "" and primeOf("2027-12-20T01:00:00", "CU") = "CU" and primeOf("2028-07-15T00:00:00", "CU") = "CU", "from then on winter and summer time")
    ' No summer time any more: Mexico UTC-6, Turkey UTC+3.
    check(primeOf("2027-07-15T02:00:00", "MX") = "MX" and primeOf("2027-07-15T01:59:59", "MX") = "" and primeOf("2027-07-15T17:00:00", "TR") = "TR", "Mexico and Turkey keep one time all year")
end sub

sub checkPrimeRanges()
    ' 10 PM to 2 AM in Paris (UTC+1): 21:00 to 1:00 UTC.
    check(primeOf("2026-12-19T20:59:59", "FR", 22, 2) = "" and primeOf("2026-12-19T21:00:00", "FR", 22, 2) = "FR", "a range past midnight starts")
    check(primeOf("2026-12-19T23:30:00", "FR", 22, 2) = "FR" and primeOf("2026-12-20T00:59:59", "FR", 22, 2) = "FR" and primeOf("2026-12-20T01:00:00", "FR", 22, 2) = "", "goes on after midnight, and ends")
    check(primeOf("2026-12-19T05:59:59", "FR,GB", 7, 9) = "" and primeOf("2026-12-19T06:00:00", "FR,GB", 7, 9) = "FR", "a morning")
    check(PrimeTimeAt(utcSecs("2026-12-19T05:00:00"), 20, 20, "", 0).codes.Count() = 244, "the same start and end: all day, everywhere")
    check(primeOf("2026-12-19T05:00:00", "EU,INT,ALL,UK", 0, 0) = "", "but nowhere that is no country (rows ask for the United Kingdom as GB)")
end sub

sub checkPrimeClockChange()
    ' France, 28 March 2027: 1:59:59 is followed by 3:00, at 1:00 UTC.
    check(primeOf("2027-03-28T00:59:59", "FR", 3, 4) = "" and primeOf("2027-03-28T01:00:00", "FR", 3, 4) = "FR" and primeOf("2027-03-28T02:00:00", "FR", 3, 4) = "", "3 AM comes an hour early the night the clocks go forward")
    ' And 31 October 2027: 2:00 to 3:00 comes twice, 0:00 to 2:00 UTC.
    check(primeOf("2027-10-31T00:30:00", "FR", 2, 3) = "FR" and primeOf("2027-10-31T01:30:00", "FR", 2, 3) = "FR" and primeOf("2027-10-31T02:00:00", "FR", 2, 3) = "", "2 AM comes twice the night they go back")
    ' That evening: 8 PM is 18:00 UTC the day after they go forward, 19:00 the day before.
    check(primeOf("2027-03-27T18:30:00", "FR") = "" and primeOf("2027-03-28T18:30:00", "FR") = "FR", "the evenings before and after")
    ' The US, 14 March 2027, 2 AM in New York (7:00 UTC); 7 November, 2 AM summer time (6:00 UTC).
    check(primeOf("2027-03-14T06:59:59", "US", 3, 4) = "" and primeOf("2027-03-14T07:00:00", "US", 3, 4) = "US", "the US forward")
    check(primeOf("2027-03-11T00:30:00", "US") = "" and primeOf("2027-03-11T01:00:00", "US") = "US", "not yet the week before: the second Sunday of March")
    check(primeOf("2027-11-07T05:59:59", "US", 1, 2) = "US" and primeOf("2027-11-07T06:59:59", "US", 1, 2) = "US" and primeOf("2027-11-07T07:00:00", "US", 1, 2) = "", "and back: 1 AM twice")
    ' Australia, 4 April 2027, 3 AM summer time (3 April 16:00 UTC), and 3 October, 2 AM (2 October 16:00 UTC).
    check(primeOf("2027-04-03T15:59:59", "AU", 3, 4) = "" and primeOf("2027-04-03T16:59:59", "AU", 2, 3) = "AU" and primeOf("2027-04-03T17:00:00", "AU", 3, 4) = "AU", "Australia goes back in April")
    check(primeOf("2027-10-02T15:59:59", "AU", 3, 4) = "" and primeOf("2027-10-02T16:00:00", "AU", 3, 4) = "AU", "and forward in October")
end sub

sub checkPrimeNextTurn()
    ' 14:10 UTC: Nepal is next, at 14:15. 14:20: India, at 14:30. 18:50: the hour (Paris).
    for each t in [["14:10:07", "14:15:00"], ["14:15:00", "14:30:00"], ["18:50:00", "19:00:00"]]
        p = PrimeTimeAt(utcSecs("2027-01-15T" + t[0]), 20, 23, "", 0)
        check(p.until = utcSecs("2027-01-15T" + t[1]), "the next country after " + t[0] + " turns at " + t[1])
    end for
    a = PrimeTimeAt(utcSecs("2027-01-15T14:15:00"), 20, 23, "", 0).key
    check(a = PrimeTimeAt(utcSecs("2027-01-15T14:29:59"), 20, 23, "", 0).key and a <> PrimeTimeAt(utcSecs("2027-01-15T14:30:00"), 20, 23, "", 0).key, "the same countries until then, others from then on")
    ' 6 PM to 4 PM: no country turns at 1:00 UTC, but the EU's clocks change then on 28 March 2027.
    check(PrimeTimeAt(utcSecs("2027-03-28T00:50:00"), 18, 16, "", 0).until = utcSecs("2027-03-28T01:00:00") and PrimeTimeAt(utcSecs("2027-03-27T00:50:00"), 18, 16, "", 0).until > utcSecs("2027-03-27T01:00:00"), "a clock change is looked at too")
    ' All day long only a clock change counts, and changes nothing: once a day is enough.
    check(PrimeTimeAt(utcSecs("2027-01-15T14:10:00"), 20, 20, "", 0).until = utcSecs("2027-01-16T14:10:00"), "all day: nothing turns")
end sub

' The Roku's own country goes by the Roku's clock.
sub checkPrimeHome()
    ' 5:30 UTC: 9:30 PM in Los Angeles (UTC-8), 0:30 AM in New York.
    now = utcSecs("2026-12-20T05:30:00")
    check(not PrimeTimeAt(now, 20, 23, "", 0).codes.DoesExist("US"), "0:30 AM in New York")
    p = PrimeTimeAt(now, 20, 23, "US", -480)
    check(p.codes.DoesExist("US") and not p.codes.DoesExist("CA"), "a Roku in Los Angeles: 9:30 PM; Canada stays as it was")
    check(p.until = utcSecs("2026-12-20T06:00:00"), "the next turn stays on time")
    check(not PrimeTimeAt(utcSecs("2026-12-20T01:30:00"), 20, 23, "US", -480).codes.DoesExist("US"), "5:30 PM there")
    ' The clock can be a day ahead of UTC's: 1:30 AM of the next day less 5:30 PM is -16 hours, or +8.
    check(PrimeTimeAt(utcSecs("2026-12-20T12:30:00"), 20, 23, "CN", -960).codes.DoesExist("CN"), "the hour counts, not the day")
    check(not PrimeTimeAt(now, 20, 23, "OT", -480).codes.DoesExist("OT"), "a Roku of no country in the list adds none")
end sub

sub checkPrimeTable()
    seen = {}
    for each z in PrimeZones()
        check(z.rule = "-" or SummerRules()[z.rule] <> invalid, "a known rule: " + z.rule)
        for each c in z.codes
            check(Len(c) = 2 and not seen.DoesExist(c), "each country once: " + c)
            seen[c] = true
        end for
    end for
    check(seen.Count() = 244, "every country the Android app has: " + seen.Count().ToStr())
end sub

' Only these countries are in prime time, until told otherwise.
sub setPrime(list as String)
    m.prime = { codes: {}, key: list, until: 2147483647 }
    for each c in list.Split(",")
        m.prime.codes[c] = true
    end for
end sub

sub checkPrimeKept()
    SaveSetting("primeFrom", "0")
    SaveSetting("primeTo", "0")
    m.homeCountry = "US"
    m.prime = invalid
    p = primeNow()
    check(p.codes.Count() = 244 and p.until > nowEpoch(), "worked out with the hours in Settings")
    p.mine = true
    check(primeNow().mine = true, "and kept, not worked out for every row")
    m.prime.until = nowEpoch()
    check(primeNow().mine = invalid, "until a country turns")
    SaveSetting("primeFrom", "20")
    SaveSetting("primeTo", "23")
end sub

sub freshPrime(list as String)
    freshBrowse()
    setPrime(list)
    SaveSetting("primeOnly", "off")
    m.browseGroup = { visible: true }
    m.keptCounts = {}
    m.searchQuery = ""
    m.primeTimer = {}
    m.primeTickAt = invalid
    m.tvLangTask = invalid
    m.rowsRoot = { rows: [], getChild: testGetChild }
end sub

' Music worldwide: France (by its id), the UK, the US, and one that says no country.
function worldMusic() as Object
    return [{ id: "Arte.fr@HD", name: "Arte", url: "a", group: "Music" }, { id: "BBC.uk", name: "BBC", url: "b", group: "Music" }, { id: "CBS.us", name: "CBS", url: "c", group: "Music" }, { id: "", name: "Web", url: "http://x.fr", group: "Music" }]
end function

sub checkPrimeFilter()
    freshPrime("FR,GB")
    check(nameList(filterChannels(worldMusic())) = "Arte,BBC,CBS,Web", "off: every channel")
    SaveSetting("primeOnly", "on")
    check(nameList(filterChannels(worldMusic())) = "Arte,BBC", "on: only channels from countries in prime time")
    stations = [{ name: "R1", url: "1", isRadio: true, country: "US" }, { name: "R2", url: "2", isRadio: true, country: "GB" }]
    m.radioMode = true
    m.activeGroupType = "radio_country"
    check(nameList(filterChannels(stations, "radio_popular")) = "R2", "stations too")
    m.activeGroupType = "popular"
    check(nameList(filterChannels(stations, "radio_popular", false)) = "R1,R2", "Popular worldwide has no filters")
    ' One country chosen: all of it or nothing, also channels whose id names another country.
    m.radioMode = false
    m.activeGroupType = "tv_country"
    m.lastTvCountry = "UK"
    check(filterChannels(worldMusic()).Count() = 4, "a country in prime time: its whole list")
    m.lastTvCountry = "US"
    check(filterChannels(worldMusic()).Count() = 0, "one that isn't: nothing")
    m.rawCountryItems = worldMusic()
    reapplyCurrentCountryFilter()
    check(m.shownChannels.Count() = 0 and m.emptyMsg = "No channels from countries in prime time now.", "and the list says why")
end sub

sub checkPrimeChip()
    freshPrime("FR,GB")
    ids = []
    for each c in filterChips()
        ids.Push(c.id)
    end for
    check(ids.Join(",") = "search,country,category,language,prime,random", "Prime time comes right after language: " + ids.Join(","))
    check(not filterChips()[4].chosen, "off at first")
    m.rawCountryItems = worldMusic()
    m.browseReq = "tv_category"
    reapplyCurrentCountryFilter()
    m.chips = filterChips()
    m.chipFocusIdx = 4
    m.channelList.itemFocused = 1
    onChipSelected()
    check(Setting("primeOnly") = "on" and m.registry.data["set_primeOnly"] = "on", "OK turns it on, and it is remembered")
    check(nameList(m.shownChannels) = "Arte,BBC" and m.started.Count() = 0 and m.browseOpens = 0, "the list is filtered without a download")
    check(m.channelList.jumpToItem = 1 and not m.focusedList, "the list stays on BBC, the highlight on the filter")
    chips = filterChips()
    check(chips[4].chosen and chips.Peek().id = "clear", "shown as chosen, with Clear to reset it")
    onChipSelected()
    check(Setting("primeOnly") = "off" and m.shownChannels.Count() = 4, "OK again turns it off")
    SaveSetting("primeOnly", "on")
    m.radioMode = true
    check(filterChips()[4].id = "prime" and filterChips()[4].chosen, "the same one for Radio")
    clearFilters()
    check(Setting("primeOnly") = "off", "Clear turns it off")
    ' The row highlighted moves up when others above it go.
    freshPrime("GB,US")
    m.rawCountryItems = worldMusic()
    m.browseReq = "tv_category"
    reapplyCurrentCountryFilter()
    m.channelList.itemFocused = 1
    m.chips = filterChips()
    onChipSelected()
    check(nameList(m.shownChannels) = "BBC,CBS" and m.channelList.jumpToItem = 0, "BBC keeps the list's highlight at its new place")
end sub

sub checkPrimeSearch()
    freshPrime("FR,GB")
    m.tvCountries = [{ code: "FR", name: "France" }, { code: "PF", name: "French Polynesia" }, { code: "UK", name: "United Kingdom" }]
    m.recents = [{ id: "A.fr", name: "French Art", url: "a", meta: "" }, { id: "B.pf", name: "French Isles", url: "b", meta: "" }]
    runSearch("fr")
    check(nameList(m.shownCountries) = "France,French Polynesia" and nameList(m.shownChannels) = "French Art,French Isles", "off: every match")
    SaveSetting("primeOnly", "on")
    runSearch("fr")
    check(nameList(m.shownCountries) = "France" and nameList(m.shownChannels) = "French Art", "on: countries and channels in prime time: " + nameList(m.shownCountries))
    runSearch("united")
    check(nameList(m.shownCountries) = "United Kingdom", "iptv-org's UK is GB")
end sub

' The country picker's rows: "FR*" with the mark, "[FR]" chosen.
function pickerRows() as String
    out = []
    root = m.countryPickerList.content
    for i = 0 to root.getChildCount() - 1
        row = m.countryPickerItems[i].id
        flags = root.getChild(i).shortDescriptionLine2
        if Instr(1, flags, "prime") > 0 then row = row + "*"
        if Instr(1, flags, "selected") > 0 then row = "[" + row + "]"
        out.Push(row)
    end for
    return out.Join(",")
end function

sub freshPicker()
    m.countryOverlayTitle = {}
    m.countryLetterBadge = {}
    m.countryPickerList = { itemFocused: 0, currFocusRow: 0.0, content: invalid, setFocus: sub(on as Boolean)
        end sub }
    m.top = { dialog: invalid, nodes: {}, findNode: function(id as String) as Object
            if m.nodes[id] = invalid then m.nodes[id] = {}
            return m.nodes[id]
        end function }
    m.tvCountries = [{ code: "FR", name: "France" }, { code: "UK", name: "United Kingdom" }, { code: "US", name: "United States" }]
    m.radioCountries = [{ code: "FR", name: "France" }, { code: "GB", name: "United Kingdom" }, { code: "US", name: "United States" }]
end sub

sub checkPrimePicker()
    for each radio in [false, true]
        freshPrime("FR,GB")
        freshPicker()
        m.radioMode = radio
        m.lastTvCountry = "US"
        m.lastRadioCountry = "US"
        uk = iifStr(radio, "GB", "UK")
        openCountryPicker("browse")
        check(pickerRows() = "ALL,FR*," + uk + "*,[US]", "countries in prime time are marked: " + pickerRows())
        SaveSetting("primeOnly", "on")
        openCountryPicker("browse")
        check(pickerRows() = "ALL,FR*," + uk + "*", "with the filter on, only those: " + pickerRows())
        ' France leaves and the US comes in while France has the highlight.
        m.countryPickerList.currFocusRow = 1.0
        setPrime("GB,US")
        onPrimeTick()
        check(pickerRows() = "ALL,FR," + uk + "*,[US*]" and m.countryPickerList.jumpToItem = 1, "listed again with the highlight still on France, unmarked: " + pickerRows())
        content = m.countryPickerList.content
        content.title = "same"
        onPrimeTick()
        check(m.countryPickerList.content.title = "same", "not made again while the same countries are in prime time")
        openCountryPicker("lang")
        check(Instr(1, pickerRows(), "*") = 0 and not primeShows(), "other lists have no marks and follow no clock")
    end for
end sub

sub checkPrimeCounts()
    ' Two streams from France, one from the UK and one US channel, all Music; the list of France has the US one too.
    t = Chr(9)
    nl = Chr(10)
    text = "WTVCAT1" + nl + "S" + t + "Arte.fr" + t + "/music/" + t + "0" + t + "a" + nl + "S" + t + "Mezzo.fr" + t + "/music/news/" + t + "0" + t + "m" + nl
    text = text + "S" + t + "BBC.uk" + t + "/music/" + t + "0" + t + "b" + nl + "S" + t + "CBS.us" + t + "/music/" + t + "0" + t + "c" + nl
    text = text + "C" + t + "FR" + t + "0,1,3" + nl + "C" + t + "UK" + t + "2" + nl + "C" + t + "US" + t + "3" + nl + "L" + t + "English" + t + "2,3" + nl + "L" + t + "French" + t + "0,1"
    cat = ReadCatalog(text)
    q = catQuery("category", "ALL", "any", "", false)
    check(CatalogCounts(cat, q).counts["music"] = 4, "off: all four")
    q.prime = { FR: true, GB: true }
    r = CatalogCounts(cat, q)
    check(r.counts["music"] = 3 and r.counts["news"] = 1, "categories worldwide: without the US channel")
    q = catQuery("browse", "ALL", "music", "", false)
    q.prime = { FR: true, GB: true }
    r = CatalogCounts(cat, q)
    check(r.counts["FR"] = 3 and r.counts["UK"] = 1 and r.counts["US"] = 0 and r.all = 3, "countries: a list in prime time whole, as it shows, others empty")
    q = catQuery("broadcastLang", "ALL", "music", "", false)
    q.prime = { US: true }
    r = CatalogCounts(cat, q)
    check(r.all = 1 and r.counts["English"] = 1 and r.counts["French"] = 0, "languages")

    ' The scene asks with the countries in prime time, again when they change, and only with the filter on.
    freshPrime("FR,GB")
    before = tvCountQuery("category")
    check(before.prime = invalid, "off: the clock isn't in the question")
    setPrime("US")
    check(tvCountQuery("category").key = before.key, "nor does it ask again")
    SaveSetting("primeOnly", "on")
    q = tvCountQuery("category")
    check(q.prime.DoesExist("US") and q.key <> before.key, "on: it is")
    setPrime("FR,GB")
    check(tvCountQuery("category").key <> q.key, "and other countries ask again")

    ' Counted by the scene from the list loaded: France's categories, then the same with France out of prime time.
    m.tvCategories = [{ id: "music", name: "Music" }]
    m.lastTvCountry = "FR"
    m.rawCountryItems = [{ id: "Arte.fr", name: "Arte", url: "a", group: "Music" }, { id: "M.fr", name: "M", url: "m", group: "Music" }]
    check(categoryCounts().all = 2, "a country in prime time counts whole")
    setPrime("US")
    check(categoryCounts().all = 0, "out of it, nothing: as its list shows")
end sub

sub checkPrimeTimer()
    freshPrime("FR")
    syncPrime()
    check(m.primeTimer.control = invalid and m.primeTickAt = invalid, "a list of channels, filter off: nothing to follow")
    SaveSetting("primeOnly", "on")
    m.prime.until = nowEpoch() + 600
    syncPrime()
    check(m.primeTimer.control = "start" and m.primeTimer.duration >= 598 and m.primeTimer.duration <= 600, "filter on: one timer, to when the next country turns")
    m.primeTimer.control = "running"
    syncPrime()
    check(m.primeTimer.control = "running", "not started again for the same moment")
    m.fullscreen = true
    syncCovered()
    check(m.primeTimer.control = "stop" and m.primeTickAt = invalid, "full screen: stopped")
    m.primeTimer.control = "none"
    syncCovered()
    check(m.primeTimer.control = "none", "once")
    m.fullscreen = false
    syncCovered()
    check(m.primeTimer.control = "start", "back in the lists: it goes on")
    m.settingsOverlay.visible = true
    syncCovered()
    check(m.primeTimer.control = "stop", "Settings covers the lists: stopped")
    m.settingsOverlay.visible = false
    SaveSetting("primeOnly", "off")
    m.shownCountries = [{ code: "FR", name: "France" }]
    m.listPrime = m.prime.key
    syncCovered()
    check(m.primeTimer.control = "start", "countries on screen, marked: followed without the filter too")
    m.shownCountries = []
    m.activeGroupType = "favorites"
    SaveSetting("primeOnly", "on")
    syncPrime()
    check(m.primeTimer.control = "stop", "Favorites has neither")
    SaveSetting("primeOnly", "off")
end sub

sub checkPrimeNeverUnderHighlight()
    freshPrime("FR,US")
    SaveSetting("primeOnly", "on")
    m.rawCountryItems = worldMusic()
    m.browseReq = "tv_category"
    reapplyCurrentCountryFilter()
    check(nameList(m.shownChannels) = "Arte,CBS", "France and the US")
    m.channelList.itemFocused = 1
    m.channelList.hasFocus = listFocused
    setPrime("GB,US")
    onPrimeTick()
    check(nameList(m.shownChannels) = "Arte,CBS", "the highlight is in the list: nothing moves under it")
    check(m.primeTimer.control = "start", "the clock goes on")
    m.channelList.hasFocus = listUnfocused ' the options have it
    m.optionsOverlay.visible = true
    onPrimeTick()
    check(nameList(m.shownChannels) = "Arte,CBS", "nor under the options of one of its rows")
    m.optionsOverlay.visible = false
    m.channelList.hasFocus = listFocused
    ' LEFT: the menu takes the highlight.
    stubLayoutNodes()
    m.listKeys = { maxWidth: 440 }
    m.rootBg = { visible: true }
    focusArea("menu", { list: m.channelList, setFocus: sub(on as Boolean)
            m.list.hasFocus = listUnfocused
        end sub })
    check(nameList(m.shownChannels) = "BBC,CBS" and m.channelList.jumpToItem = 1, "once it has left, the list is made again, still on CBS: " + nameList(m.shownChannels))
    m.shownChannels.Push({ name: "mark", url: "x" })
    onPrimeTick()
    check(m.shownChannels.Count() = 3, "not again while the same countries are in prime time")
    ' While the list loads there is nothing to filter: it is when it comes.
    setPrime("FR")
    m.listTask = {}
    m.focusListWhenLoaded = true
    onPrimeTick()
    check(m.shownChannels.Count() = 3 and m.focusListWhenLoaded, "a list still loading is left alone")
    m.listTask = invalid
    m.listToken = 70
    acceptResult({ token: 70, requestType: "tv_category", param: "music", ok: true, items: worldMusic() }, false)
    check(nameList(m.shownChannels) = "Arte", "and filtered when it comes")
    SaveSetting("primeOnly", "off")
end sub

' Prime time ends in the country chosen while the options of one of its channels are open.
sub checkPrimeEndsUnderOptions()
    for each after in ["GB,US", "FR"]
        freshPrime("US")
        SaveSetting("primeOnly", "on")
        m.browseReq = "tv_country"
        m.activeGroupType = "tv_country"
        m.lastTvCountry = "US"
        m.rawCountryItems = [{ id: "CBS.us", name: "CBS", url: "c", group: "Music" }]
        reapplyCurrentCountryFilter()
        check(m.shownChannels.Count() = 1, "the US is in prime time")
        m.channelList.hasFocus = listUnfocused ' the options have it
        m.optionsOverlay.visible = true
        m.optionsFromList = invalid
        m.fullscreen = false
        m.focusedList = false
        setPrime(after)
        onPrimeTick()
        check(m.shownChannels.Count() = 1, "nothing moves under the options")
        closeOptions()
        check(not m.optionsOverlay.visible and m.focusedList = (after <> "FR"), "BACK goes to the list only while it has rows: " + after)
        check(m.shownChannels.Count() = iifInt(after = "FR", 0, 1), "which is up to date by then")
    end for
    SaveSetting("primeOnly", "off")
end sub

' With one country chosen only its own prime time counts: others coming and going list and count nothing again.
sub checkPrimeOfOneCountry()
    for each radio in [false, true]
        freshPrime("US,GB")
        m.radioMode = radio
        m.activeGroupType = iifStr(radio, "radio_country", "tv_country")
        m.browseReq = m.activeGroupType
        m.lastTvCountry = "US"
        m.lastRadioCountry = "US"
        SaveSetting("primeOnly", "on")
        m.rawCountryItems = [{ id: "CBS.us", name: "CBS", url: "c", group: "Music", country: "US", isRadio: radio, tags: "" }]
        reapplyCurrentCountryFilter()
        check(m.shownChannels.Count() = 1, "the US list")
        counts = countsKey("category")
        langs = tvCountQuery("broadcastLang").key
        browse = tvCountQuery("browse").key
        worldwide = tvCountQuery("category").key
        m.emptyMsg = "untouched"
        setPrime("FR,US")
        onPrimeTick()
        m.fullscreen = true
        syncCovered()
        m.fullscreen = false
        syncCovered()
        check(m.emptyMsg = "untouched", "France for the UK: the US list isn't made again")
        check(countsKey("category") = counts and tvCountQuery("broadcastLang").key = langs, "nor counted again")
        check(tvCountQuery("browse").key <> browse and tvCountQuery("category").key <> worldwide, "lists of every country are")
        setPrime("FR")
        onPrimeTick()
        check(m.emptyMsg = iifStr(radio, "No stations", "No channels") + " from countries in prime time now.", "the empty list says so, of channels or stations: " + m.emptyMsg)
        check(m.shownChannels.Count() = 0 and countsKey("category") <> counts and tvCountQuery("broadcastLang").key <> langs, "the US itself: listed and counted again")
        setPrime("US")
        onPrimeTick()
        check(m.shownChannels.Count() = 1, "and back")

        ' The filter off and on: the same rows while it is prime time there.
        m.chips = [{ id: "prime" }]
        m.chipFocusIdx = 0
        m.emptyMsg = "untouched"
        onChipSelected()
        check(not primeOnly() and m.emptyMsg = "untouched", "turned off, the list stays as it is")
        onChipSelected()
        onPrimeTick()
        check(primeOnly() and m.emptyMsg = "untouched", "and on again")
        setPrime("FR")
        onPrimeTick()
        check(m.shownChannels.Count() = 0, "it still follows the US")
        ' Back in prime time, but the list on screen is still the empty one: off lists it.
        setPrime("US")
        onChipSelected()
        check(not primeOnly() and m.shownChannels.Count() = 1, "an outdated list is made again")
        setPrime("FR")
        onChipSelected()
        check(primeOnly() and m.shownChannels.Count() = 0, "out of prime time the filter empties it")
        SaveSetting("primeOnly", "off")
    end for
    m.radioMode = false
end sub

sub checkPrimeMarksInPlace()
    freshPrime("FR")
    m.shownCountries = [{ code: "FR", name: "France" }, { code: "UK", name: "United Kingdom" }, { code: "US", name: "United States" }]
    m.rowsRoot = { rows: [{ shortDescriptionLine2: "country|prime" }, { shortDescriptionLine2: "country" }, { shortDescriptionLine2: "country" }], getChild: function(i as Integer) as Object
            return m.rows[i]
        end function }
    m.listPrime = "FR"
    m.emptyMsg = "untouched"
    setPrime("GB")
    m.channelList.hasFocus = listFocused
    onPrimeTick()
    rows = m.rowsRoot.rows
    check(rows[0].shortDescriptionLine2 = "country" and rows[1].shortDescriptionLine2 = "country|prime" and rows[2].shortDescriptionLine2 = "country", "countries found by a search: marked again where they are, under the highlight too")
    check(m.emptyMsg = "untouched", "the list isn't made again for it")
    check(countryFlags("UK") = "country|prime" and countryFlags("FR") = "country" and countryFlags("ALL") = "country", "a country's flags")
    m.shownCountries = []
end sub

sub checkPrimeSettings()
    freshPrime("FR")
    rows = settingsSections()[2].rows
    check(settingsSections()[2].title = "Browsing" and rows.Pop() = "primeTo" and rows.Pop() = "primeFrom", "two rows at the end of Browsing")
    m.clock24 = false
    check(settingChoices("primeFrom").Count() = 24 and settingChoices("primeFrom")[0][1] = "12:00 AM" and settingChoices("primeTo")[23][1] = "11:00 PM", "every hour, by a 12-hour clock")
    check(settingLabel("primeFrom") = "8:00 PM  >" and settingLabel("primeTo") = "11:00 PM  >", "8 to 11 PM")
    check(SettingDefault("primeFrom") = "20" and SettingDefault("primeTo") = "23" and SettingDefault("primeOnly") = "off", "which are the defaults, with the filter off")
    m.clock24 = true
    check(settingLabel("primeFrom") = "20:00  >", "or a 24-hour one")
    m.clock24 = false
    applySetting("primeFrom", "6")
    check(m.prime = invalid and Setting("primeFrom") = "6", "other hours are worked out anew")
    SaveSetting("primeFrom", "20")
end sub

' A country's row draws its mark in the colour of its text, and only with it leaves room for it.
sub checkPrimeRow()
    icon = { visible: false }
    showPrimeMark(icon, false, { color: "0x1" })
    check(not icon.visible and icon.blendColor = invalid, "no mark")
    showPrimeMark(icon, true, { color: "0xBFDBFEFF" })
    check(icon.visible and icon.blendColor = "0xBFDBFEFF", "the mark in the text's colour")
    m.textEnd = 814
    m.nameLabel = {}
    m.metaLabel = {}
    m.isPrime = false
    placeSpecialText()
    check(m.nameLabel.width = 724 and m.metaLabel.width = 724, "a search's country has the row's whole width")
    m.isPrime = true
    placeSpecialText()
    ' The mark is at 788.
    check(m.nameLabel.translation[0] + m.nameLabel.width <= 780 and m.metaLabel.width = m.nameLabel.width, "with the mark, its text ends before it")
end sub
