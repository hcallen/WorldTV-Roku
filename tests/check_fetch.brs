' Checks for the fetch task's requests and parsers, and for country search and A-Z jumping.
' HttpGet and UrlEncode below stand in for the network (brs has no roUrlTransfer): don't also take the real ones from FetchTask.brs.

sub checkFetch()
    savedTop = m.top
    m.stopOnFetch = false
    m.cacheRoot = "tmp:/"
    checkDirectoryRecovery()
    checkTitleTransport()
    checkListCache()
    checkM3u()
    checkCountryLists()
    checkRequests()
    checkStop()
    checkFolding()
    checkSearch()
    checkLetterJumps()
    checkCatalog()
    checkKeptRows()
    checkOrder()
    checkNames()
    checkStopParsing()
    checkRadioHosts()
    checkStreamHeaders()
    checkIcyTitle()
    checkSongLinks()
    m.top = savedTop
end sub

function HttpGet(url as String, secs = 12 as Integer, headers = invalid as Dynamic) as String
    m.fetched.Push(url)
    if m.waits = invalid then m.waits = []
    m.waits.Push(secs.ToStr())
    m.sentHeaders = headers
    if m.stopOnFetch then m.top.control = "stop"
    if m.replies.DoesExist(url) then return m.replies[url]
    return ""
end function

function UrlEncode(s as String) as String
    return s.Replace(" ", "%20")
end function

function sampleM3u() as String
    q = Chr(34)
    nl = Chr(13) + Chr(10)
    return "#EXTM3U" + nl + "#EXTINF:-1 tvg-id=" + q + "News1.us" + q + " tvg-logo=" + q + "https://ex.org/n.png" + q + " group-title=" + q + "News;Undefined;Weather" + q + ",News One, Live (1080p) [Geo-blocked]" + nl + "#EXTVLCOPT:http-user-agent=Mozilla/5.0 Test" + nl + "#EXTVLCOPT:http-referrer=https://ref.example/" + nl + "https://ex.org/news1.m3u8" + nl + "#EXTINF:-1 tvg-id=" + q + q + " group-title=" + q + "undefined" + q + ",Plain" + nl + "https://ex.org/plain.m3u8" + nl + "#EXTINF:-1 tvg-id=" + q + "Dup.us" + q + ",Dup Name" + nl + "https://ex.org/news1.m3u8" + nl + "#EXTINF:-1 tvg-id=" + q + "After.us" + q + ",After (720p) [Not 24/7]" + nl + "http://ex.org/after.m3u8" + nl + "https://ex.org/bare.m3u8" + nl
end function

sub checkM3u()
    q = Chr(34)
    check(ExtractAttr("#EXTINF:-1 tvg-logo=" + q + "x.png" + q + " a", "tvg-logo") = "x.png", "attribute value")
    check(ExtractAttr("#EXTINF:-1 tvg-id=" + q + q + ",Name", "tvg-id") = "", "empty attribute")
    check(ExtractAttr("#EXTINF:-1,Name", "tvg-logo") = "", "missing attribute")

    items = ParseM3u(sampleM3u(), "US")
    check(items.Count() = 4, "M3U: repeated address listed once")
    a = items[0]
    check(a.id = "News1.us" and a.logo = "https://ex.org/n.png" and a.url = "https://ex.org/news1.m3u8", "M3U: id, logo, address")
    check(a.name = "News One, Live", "M3U: name keeps its comma, loses tags")
    check(a.group = "News / Weather", "M3U: groups without undefined, a slash between them")
    check(a.geoBlocked and a.meta = "US  ·  News / Weather  ·  1080p  ·  Region-locked", "M3U: country, group, resolution, region lock")
    check(a.userAgent = "Mozilla/5.0 Test" and a.referrer = "https://ref.example/", "M3U: browser and website for the stream")
    b = items[1]
    check(b.id = "https://ex.org/plain.m3u8" and b.name = "Plain" and b.group = "" and b.meta = "US", "M3U: address stands in for a missing id")
    check(b.userAgent = invalid and b.referrer = invalid and not b.geoBlocked, "M3U: stream options don't carry over")
    c = items[2]
    check(c.id = "After.us" and c.name = "After" and c.meta = "US  ·  720p" and c.url = "http://ex.org/after.m3u8", "M3U: Not 24/7 and resolution removed")
    check(items[3].name = "https://ex.org/bare.m3u8" and items[3].id = "https://ex.org/bare.m3u8", "M3U: address without a title")
    check(ParseM3u(sampleM3u(), "")[0].meta = "News / Weather  ·  1080p  ·  Region-locked", "M3U: worldwide lists have no country")
    check(a.streams = invalid and not a.DoesExist("first"), "M3U: a channel with one stream stays as it was")
    checkStreams()

    urls = ParseM3uUrls(sampleM3u())
    check(urls.Count() = 4 and urls[0] = "https://ex.org/news1.m3u8" and urls[2] = "http://ex.org/after.m3u8" and urls[3] = "https://ex.org/bare.m3u8", "language index addresses once each")
end sub

function tvCountriesJson() as String
    return "[{" + jsonPair("code", "zm") + "," + jsonPair("name", "Zambia") + "},{" + jsonPair("code", "ax") + "," + jsonPair("name", "åland") + "},{" + jsonPair("code", "bo") + "," + jsonPair("name", "bolivia") + "},{" + jsonPair("code", "USA") + "," + jsonPair("name", "Bad") + "},{" + jsonPair("name", "No code") + "},{" + jsonPair("code", "xx") + "}," + Chr(34) + "junk" + Chr(34) + ",{" + jsonPair("code", "ee") + "," + jsonPair("name", "") + "}]"
end function

function radioCountriesJson() as String
    q = Chr(34)
    return "[{" + jsonPair("iso_3166_1", "de") + "," + jsonPair("name", "germany") + "," + q + "stationcount" + q + ":5},{" + jsonPair("iso_3166_1", "AT") + "," + jsonPair("name", "Austria") + "," + q + "stationcount" + q + ":0},{" + jsonPair("iso_3166_1", "BR") + "," + jsonPair("name", "Brazil") + "," + q + "stationcount" + q + ":7},{" + jsonPair("iso_3166_1", "au") + "," + jsonPair("name", "australia") + "," + q + "stationcount" + q + ":2},{" + jsonPair("iso_3166_1", "fr") + "," + jsonPair("name", "") + "," + q + "stationcount" + q + ":3},{" + jsonPair("iso_3166_1", "es") + "," + jsonPair("name", "Spain") + "}]"
end function

function jsonPair(k as String, v as String) as String
    return Chr(34) + k + Chr(34) + ":" + Chr(34) + v + Chr(34)
end function

' The streams of one channel (tvg-id before "@") make one row, as real iptv-org lists have them.
sub checkStreams()
    q = Chr(34)
    nl = Chr(10)
    body = "#EXTM3U" + nl + m3uRow("BBCOne.uk@SD", "BBC One (576p) [Geo-blocked]") + "#EXTVLCOPT:http-referrer=https://r.example/" + nl + "https://ex.org/b1" + nl
    body = body + "#EXTINF:-1 tvg-id=" + q + "Other.uk" + q + ",Other" + nl + "https://ex.org/o" + nl
    body = body + m3uRow("BBCOne.uk@East", "BBC One East (720p)") + "https://ex.org/b2" + nl
    body = body + m3uRow("BBCOne.uk@HD", "BBC One (1080p)") + "https://ex.org/b3" + nl
    body = body + m3uRow("BBCOne.uk@London", "BBC One (720p)") + "https://ex.org/b4" + nl
    items = ParseM3u(body, "UK")
    check(items.Count() = 2 and items[0].id = "BBCOne.uk" and items[1].id = "Other.uk", "M3U: one row per channel, in list order")
    c = items[0]
    check(c.name = "BBC One" and c.streams.Count() = 4, "M3U: the channel's name is what its streams' titles share")
    check(c.streams[3].url = "https://ex.org/b1" and c.streams[0].url = "https://ex.org/b2", "M3U: region-locked streams last")
    check(c.streams[0].label = "BBC One East" and c.streams[1].label = "" and c.streams[2].label = "London", "M3U: stream labels from the title, else the feed unless it is plain HD")
    check(c.url = "https://ex.org/b2" and c.referrer = invalid and not c.geoBlocked, "M3U: the row plays the first stream, with its own headers")
    check(c.streams[3].referrer = "https://r.example/", "M3U: each stream keeps its headers")
    check(c.meta = "UK  ·  General  ·  4 streams  ·  1080p / 720p / 576p", "M3U: streams and qualities, best first")
    check(not c.streams[0].DoesExist("title") and not c.streams[0].DoesExist("feed"), "M3U: no leftovers kept per stream")
end sub

function m3uRow(id as String, title as String) as String
    return "#EXTINF:-1 tvg-id=" + Chr(34) + id + Chr(34) + " group-title=" + Chr(34) + "General" + Chr(34) + "," + title + Chr(10)
end function

sub checkCountryLists()
    tv = ParseCountries(tvCountriesJson(), false)
    check(tv.Count() = 3, "TV countries: only two-letter codes with names")
    ' Upper and lower case sort together; letters with accents come after z, as on the Roku.
    check(tv[0].name = "bolivia" and tv[1].name = "Zambia" and tv[2].name = "åland", "TV countries sorted without regard to case")
    check(tv[0].code = "BO" and tv[1].code = "ZM" and tv[2].code = "AX" and not tv[0].DoesExist("count"), "TV countries: upper-case codes, no count")
    radio = ParseCountries(radioCountriesJson(), true)
    check(radio.Count() = 3, "radio countries: only those with stations")
    check(radio[0].name = "australia" and radio[1].name = "Brazil" and radio[2].name = "germany", "radio countries sorted without regard to case")
    check(radio[0].code = "AU" and radio[1].code = "BR" and not radio[1].DoesExist("count"), "radio countries: codes, no count (it can't match the filters)")
    ' Only countries with a playlist, when the site's file list is known.
    q = Chr(34)
    tree = "{" + q + "tree" + q + ":[{" + jsonPair("path", "bo.m3u") + "},{" + jsonPair("path", "uk.m3u") + "},{" + jsonPair("path", "undefined.m3u") + "}]}"
    check(ValidDirectory("/git/trees/countries", tree), "country tree accepted")
    ' Remove an input row after validation. Rebuilding the index would now lose Bolivia.
    m.directoryTree.data.tree.Delete(0)
    codes = PlaylistCodes(tree)
    check(codes.Count() = 3 and codes.DoesExist("BO") and codes.DoesExist("UK") and codes.DoesExist("GB") and not codes.DoesExist("UN"), "countries with a playlist")
    check(PlaylistCodes("") = invalid and PlaylistCodes("{}") = invalid, "no file list")
    only = ParseCountries(tvCountriesJson(), false, codes)
    check(only.Count() = 1 and only[0].code = "BO", "TV countries without channels are left out")
    names = {}
    ParseCountries(tvCountriesJson(), false, codes, names)
    check(names.Count() = 3 and names["ZM"] = "Zambia" and names["AX"] = "åland", "every country's name is kept, listed or not")
    check(ParseCountries("{}", false) = invalid, "a reply that isn't a list")
end sub

function stationsJson() as String
    q = Chr(34)
    return "[{" + jsonPair("name", "Jazz FM") + "," + jsonPair("url", "http://s.example/jazz") + "," + jsonPair("stationuuid", "u1") + "," + jsonPair("countrycode", "gb") + "," + jsonPair("country", "The United Kingdom Of Great Britain And Northern Ireland") + "," + jsonPair("tags", "jazz,smooth,soul") + "," + jsonPair("codec", "mp3") + "," + q + "bitrate" + q + ":128}]"
end function

' Runs one request against the stand-in network, with nothing kept from before, and returns its result.
function fetchAs(req as String, param as String, replies as Object, query = invalid as Dynamic) as Object
    emptyCache()
    return fetchKept(req, param, replies, query)
end function

' The same with the lists kept so far, as after a Refresh.
function fetchKept(req as String, param as String, replies as Object, query = invalid as Dynamic) as Object
    ' Kept lists are all older than this: these checks are about what is asked of the network.
    m.top = { requestType: req, param: param, token: 7, control: "run", newerThan: 2147483647, query: query }
    m.replies = replies
    m.fetched = []
    m.waits = []
    executeFetch()
    return m.top.result
end function

function oneReply(url as String, body as String) as Object
    r = NewKeySet()
    r[url] = body
    return r
end function

sub checkRequests()
    none = NewKeySet()
    iptv = "https://iptv-org.github.io/"
    de1 = "https://de1.api.radio-browser.info"

    r = fetchAs("tv_countries", "", oneReply(iptv + "api/countries.json", tvCountriesJson()))
    check(r.ok and r.items.Count() = 3 and r.items[0].code = "BO" and r.error = "", "TV country list request (every country when the file list doesn't come)")
    check(m.fetched[1] = "https://api.github.com/repos/iptv-org/iptv/git/trees/gh-pages:countries", "the site's file list is asked for")
    both = oneReply(iptv + "api/countries.json", tvCountriesJson())
    both["https://api.github.com/repos/iptv-org/iptv/git/trees/gh-pages:countries"] = "{" + Chr(34) + "tree" + Chr(34) + ":[{" + jsonPair("path", "zm.m3u") + "}]}"
    r = fetchAs("tv_countries", "", both)
    check(r.ok and r.items.Count() = 1 and r.items[0].code = "ZM", "TV country list keeps countries with channels")
    check(r.requestType = "tv_countries" and r.param = "" and r.token = 7, "result names its request")
    r = fetchAs("tv_countries", "", none)
    check(not r.ok and r.error = "Couldn't load country list" and r.items.Count() = 0, "TV country list error")
    r = fetchAs("tv_countries", "", oneReply(iptv + "api/countries.json", "{}"))
    check(not r.ok and r.error = "Couldn't load country list", "TV country list that isn't a list")

    r = fetchAs("tv_country", "gb", oneReply(iptv + "iptv/countries/gb.m3u", sampleM3u()))
    check(m.fetched.Count() = 2 and m.fetched[0] = iptv + "iptv/countries/uk.m3u" and m.fetched[1] = iptv + "iptv/countries/gb.m3u", "Britain tried as uk, then gb")
    check(r.ok and r.items.Count() = 4 and r.items[0].country = "GB" and r.param = "gb", "country channels")
    check(r.items[0].searchName = FoldSearchText(r.items[0].name) and r.items[0].searchName <> "", "channel names come folded, for search, A-Z and letters")
    r = fetchAs("tv_country", "fr", none)
    check(m.fetched.Count() = 1 and m.fetched[0] = iptv + "iptv/countries/fr.m3u" and r.error = "Couldn't load channels for this country", "country channels error")

    r = fetchAs("tv_category", "News", none)
    check(m.fetched[0] = iptv + "iptv/categories/news.m3u" and not r.ok and r.error = "Couldn't load channels for this category", "category error")
    r = fetchAs("tv_category", "news", oneReply(iptv + "iptv/categories/news.m3u", sampleM3u()))
    check(r.ok and r.items[2].country = "" and r.items[2].name = "News One, Live", "category channels")

    r = fetchAs("tv_language", "ENG", oneReply(iptv + "iptv/languages/eng.m3u", sampleM3u()))
    check(r.ok and r.items.Count() = 4 and r.items[2].name = "News One, Live", "language channels")
    r = fetchAs("tv_lang_index", "eng", oneReply(iptv + "iptv/languages/eng.m3u", sampleM3u()))
    check(r.ok and r.items.Count() = 4 and type(r.items[0]) <> "roAssociativeArray", "language index is addresses only")
    check(r.items[0] = "https://ex.org/news1.m3u8", "language index first address")
    r = fetchAs("tv_lang_index", "eng", none)
    check(r.error = "Couldn't load channels for this language", "language index error")

    r = fetchAs("radio_language", "english", none)
    check(m.fetched.Count() = 4 and m.fetched[0] = de1 + "/json/stations/bylanguageexact/english?hidebroken=true&order=clickcount&reverse=true&limit=250", "radio language address")
    check(m.fetched[3] = "https://de2.api.radio-browser.info/json/stations/bylanguageexact/english?hidebroken=true&order=clickcount&reverse=true&limit=250", "all radio hosts tried")
    check(not r.ok and r.error = "Couldn't load stations for this language", "radio language error")

    r = fetchAs("radio_countries", "", oneReply(de1 + "/json/countries?hidebroken=true", radioCountriesJson()))
    check(r.ok and r.items.Count() = 3 and r.items[1].code = "BR", "radio country list")
    r = fetchAs("radio_countries", "", none)
    check(r.error = "Couldn't reach the radio directory", "radio country list error")

    r = fetchAs("radio_country", "uk", oneReply("https://all.api.radio-browser.info/json/stations/bycountrycodeexact/GB?hidebroken=true&order=clickcount&reverse=true&limit=250", stationsJson()))
    check(m.fetched.Count() = 2 and r.ok and r.items.Count() = 1, "next radio host after a failure, UK as GB")
    check(r.items[0].searchName = FoldSearchText(r.items[0].name), "station names come folded too")
    check(r.items[0].meta = "GB  ·  jazz / smooth  ·  MP3 128 kbps" and r.items[0].id = "u1" and r.items[0].isRadio, "radio station details: the country's code, as on TV rows, not its long name")
    check(RadioStation({ name: "X", url: "http://x.example/a", country: "Atlantis" }, {}).meta = "Atlantis", "a station without a country code shows the country's name")
    st = RadioStation({ name: "X", url: "http://x.example/b", favicon: 12, countrycode: invalid, language: "English" }, {})
    check(st.logo = "" and st.country = "" and st.lang = "english", "a station's field that isn't text counts as missing")
    r = fetchAs("radio_country", "us", none)
    check(r.error = "Couldn't load stations for this country", "radio country error")

    r = fetchAs("radio_popular", "", oneReply(de1 + "/json/stations/search?hidebroken=true&order=clickcount&reverse=true&limit=200", stationsJson()))
    check(r.ok and r.items.Count() = 1, "popular stations")
    r = fetchAs("radio_popular", "", none)
    check(r.error = "Couldn't load popular stations", "popular stations error")
    r = fetchAs("radio_search", "jazz fm", oneReply(de1 + "/json/stations/search?name=jazz%20fm&hidebroken=true&order=clickcount&reverse=true&limit=150", stationsJson()))
    check(r.ok and r.items.Count() = 1, "station search")
    r = fetchAs("radio_search", "jazz" + Chr(10) + "UK", oneReply(de1 + "/json/stations/search?name=jazz&countrycode=GB&hidebroken=true&order=clickcount&reverse=true&limit=150", stationsJson()))
    check(r.ok and r.items.Count() = 1, "a station search keeps to the country chosen (as ISO writes it)")
    r = fetchAs("radio_search", "x", none)
    check(r.error = "Couldn't search radio directory", "station search error")
    r = fetchAs("radio_genre", "rock", oneReply(de1 + "/json/stations/search?tag=rock&hidebroken=true&order=clickcount&reverse=true&limit=150", stationsJson()))
    check(r.ok and r.items.Count() = 1, "genre stations")
    r = fetchAs("radio_genre", "rock", none)
    check(r.error = "Couldn't load stations for this genre", "genre stations error")

    release = "https://api.github.com/repos/hcallen/WorldTV-Roku/releases/latest"
    r = fetchAs("latest_release", "", oneReply(release, "{" + jsonPair("tag_name", "v1.4.2") + "}"))
    check(r.ok and r.items.Count() = 1 and r.items[0] = "1.4.2", "latest release without its v")
    r = fetchAs("latest_release", "", none)
    check(not r.ok and r.error = "" and m.fetched[0] = release, "no release, no error text")
    r = fetchAs("unknown", "", none)
    check(not r.ok and r.error = "" and m.fetched.Count() = 0, "unknown request")
end sub

sub checkStop()
    m.top = { control: "STOP" }
    check(taskStopped(), "stop in upper case")
    m.top.control = "stop"
    check(taskStopped(), "stop in lower case")
    m.top.control = "run"
    check(not taskStopped(), "running task")

    m.stopOnFetch = true
    m.replies = NewKeySet()
    m.fetched = []
    check(RadioGet("/json/countries?hidebroken=true") = "" and m.fetched.Count() = 1, "no more radio hosts after a stop")
    m.top = { requestType: "tv_category", param: "news", token: 1, control: "run", newerThan: 2147483647 }
    m.replies = oneReply("https://iptv-org.github.io/iptv/categories/news.m3u", sampleM3u())
    executeFetch()
    check(m.top.result = invalid, "a stopped task leaves no result")
    m.stopOnFetch = false
end sub

sub checkFolding()
    ' Plain ASCII only changes case; accents fold to the plain letter; other scripts stay as they are.
    samples = [
        ["  Hello World  ", "hello world"]
        ["USA", "usa"]
        ["U.S.A", "u.s.a"]
        ["", ""]
        ["Réunion 2", "reunion 2"]
        ["Côte d'Ivoire", "cote d'ivoire"]
        ["ÅLAND", "aland"]
        ["São Tomé", "sao tome"]
        ["Türkiye", "turkiye"]
        ["Curaçao", "curacao"]
        ["Česko", "cesko"]
        ["Straße", "straße"]
        ["Ελλάδα", "ελλάδα"]
    ]
    for each s in samples
        check(FoldSearchText(s[0]) = s[1], "fold " + s[0])
    end for
end sub

sub checkSearch()
    check(sameCountry("GB", "GB") and sameCountry("UK", "GB") and sameCountry("US", "US"), "same country")
    check(not sameCountry("GB", "UK") and not sameCountry("US", "GB") and not sameCountry("", ""), "different country")
    pool = [{ code: "UK", name: "United Kingdom" }, { code: "US", name: "United States" }, { code: "DE", name: "Germany" }, { code: "BR", name: "Brazil" }]
    check(codesOf(SearchCountries(pool, "England")) = "UK", "alias for Britain finds UK")
    check(codesOf(SearchCountries(pool, "brit")) = "UK", "part of a Britain alias")
    check(codesOf(SearchCountries(pool, "deutsch")) = "DE", "part of an alias")
    check(codesOf(SearchCountries(pool, "united")) = "UK US", "names that start with the search")
    check(codesOf(SearchCountries(pool, "de")) = "DE", "country code")
    ' "an" is in Germany's name (contains) and in england/britain (aliases count as starts), so UK comes first.
    check(codesOf(SearchCountries(pool, "an")) = "UK DE", "alias matches before name contains")
end sub

function codesOf(list as Object) as String
    codes = []
    for each c in list
        codes.Push(c.code)
    end for
    return codes.Join(" ")
end function

sub checkLetterJumps()
    check(letterOf({ name: "(Radio) One" }) = "#" and letterOf({ name: "+1 TV" }) = "#" and letterOf({ name: "_x" }) = "#", "names starting with a sign go with the numbers")
    check(letterOf({ name: "Ярко" }) = "Я", "other alphabets keep their letter")
    check(letterOf({ name: "Zed", searchName: "alpha" }) = "A", "a folded name is used as it is")
    fresh = [{ name: "B", searchName: "a" }, { name: "A", searchName: "b" }]
    check(SortedByName(fresh, "name")[0].name = "B", "A-Z goes by the folded name")
    ' A-Z part: below what is played most; "#" rows fit anywhere; a ranking has none.
    played = []
    for each n in ["Cat", "Bat", "Dog", "Ant", "Ape", "Bee", "Cow", "Dog", "Eel"]
        played.Push({ name: n })
    end for
    check(AlphaStart(played) = 3, "the A-Z part starts below the channels played most")
    check(RunLetter(played, 1, 3) = "*" and RunLetter(played, 4, 3) = "A", "the rows above it are one stop, *")
    signs = []
    for each n in ["Zed", "24/7 Hits", "Ant", "Bat", "Cow", "Dog"]
        signs.Push({ name: n })
    end for
    check(AlphaStart(signs) = 1, "numbers at the top of the A-Z part belong to it")
    mid = []
    for each n in ["Ant", "Bat", "24/7 Hits", "Cow", "Dog"]
        mid.Push({ name: n })
    end for
    check(AlphaStart(mid) = 0, "a number among the letters doesn't break the A-Z part")
    ranked = []
    for each n in ["Cow", "Ant", "Dog", "Bat", "Eel", "Ape"]
        ranked.Push({ name: n })
    end for
    check(AlphaStart(ranked) = 6, "a ranking has no A-Z part")
    picker = []
    for each n in ["All countries", "Albania", "Belgium"]
        picker.Push({ title: n })
    end for
    check(AlphaStart(picker, 1) = 1, "All countries stays above the letters")
    sorted = SortedByName([{ title: "Zambia" }, { title: "Åland Islands" }, { title: "angola" }, { title: "Algeria" }], "title")
    check(sorted[0].title = "Åland Islands" and sorted[1].title = "Algeria" and sorted[2].title = "angola" and sorted[3].title = "Zambia", "A-Z as the letters read: accents folded, case ignored")
    one = { title: "Éire" }
    check(letterOf(one) = "E", "letter without accent")
    one.title = "Zed"
    check(letterOf(one) = "E", "letter worked out once")
    check(letterOf({ name: "ñandu" }) = "N", "letter from the name")
    check(letterOf({ id: "x" }) = "#", "no name: grouped with the numbers")

    ' 0 is the "All countries" row; then A A B C C Z and Åland, sorted last as on the Roku.
    items = []
    for each t in ["All countries", "Albania", "Algeria", "Belgium", "Chile", "Cuba", "Zambia", "Åland Islands"]
        items.Push({ title: t })
    end for
    check(JumpByLetterIndex(items, 1, 1, 1) = 3, "right: next letter")
    check(JumpByLetterIndex(items, 3, 1, 1) = 4, "right: B to C")
    check(JumpByLetterIndex(items, 4, 1, 1) = 6, "right: skip the rest of C")
    check(JumpByLetterIndex(items, 6, 1, 1) = 7, "right: Z to Åland")
    check(JumpByLetterIndex(items, 7, 1, 1) = 1, "right: wrap to the first country")
    check(JumpByLetterIndex(items, 0, 1, 1) = 1, "right from All countries: the first letter")
    check(JumpByLetterIndex(items, 4, -1, 1) = 3, "left: start of B")
    check(JumpByLetterIndex(items, 3, -1, 1) = 1, "left: start of A")
    check(JumpByLetterIndex(items, 6, -1, 1) = 4, "left: start of C")
    check(JumpByLetterIndex(items, 5, -1, 1) = 3, "left from inside C: start of B")
    check(JumpByLetterIndex(items, 1, -1, 1) = 7, "left: wrap to the last group")
    check(JumpByLetterIndex(items, 2, -1, 1) = 7, "left inside the first group wraps")
    check(items[0].letter = invalid, "All countries isn't a letter group")
    check(JumpByLetterIndex([{ title: "All countries" }], 0, 1, 1) = 0, "no countries")
end sub

' Lists downloaded before are used again from the cache drive, within their age, and the cache stays small.
sub checkListCache()
    url = "https://iptv-org.github.io/iptv/countries/fi.m3u"
    m.top = { control: "run", newerThan: 0 }
    m.replies = oneReply(url, sampleM3u())
    m.fetched = []
    check(CachedGet(url, 3600, false) = sampleM3u() and m.fetched.Count() = 1, "a list not kept yet is downloaded")
    check(CachedGet(url, 3600, false) = sampleM3u() and m.fetched.Count() = 1, "the second time it comes from the cache")
    check(CachedGet(url, 0, false) = sampleM3u() and m.fetched.Count() = 2, "a list that isn't to be kept is always downloaded")
    m.top.newerThan = nowEpoch() + 10
    check(CachedGet(url, 3600, false) = sampleM3u() and m.fetched.Count() = 3, "after a Refresh it is downloaded again")
    m.top.newerThan = 0

    ' Too old: downloaded again. A list written an hour ago, allowed half an hour.
    old = "https://iptv-org.github.io/iptv/categories/music.m3u"
    WriteAsciiFile(CacheDir() + CacheName(old) + (nowEpoch() - 3600).ToStr() + ".txt", old + Chr(10) + "stale")
    check(CacheRead(old, 7200, 0) = "stale", "a list within its age is used")
    check(CacheRead(old, 1800, 0) = "", "a list past its age isn't")

    ' Another address with the same file name only misses.
    WriteAsciiFile(CacheDir() + CacheName("x") + nowEpoch().ToStr() + ".txt", "y" + Chr(10) + "not x")
    check(CacheRead("x", 3600, 0) = "", "a file kept for another address isn't used")

    ' Nothing is kept when the download failed.
    m.replies = NewKeySet()
    gone = "https://iptv-org.github.io/iptv/countries/zz.m3u"
    check(CachedGet(gone, 3600, false) = "" and cacheFiles(gone) = 0, "a failed download isn't kept")

    ' Keeping a list again leaves one file for it; the oldest leave beyond CacheMaxFiles(); a list over 2 MB isn't kept.
    for i = 1 to CacheMaxFiles() + 5
        CacheWrite("list" + i.ToStr(), "body " + i.ToStr())
    end for
    CacheWrite("list3", "newer")
    files = ListDir(CacheDir())
    check(files.Count() = CacheMaxFiles(), "the cache holds at most CacheMaxFiles() lists")
    check(CacheRead("list3", 3600, 0) = "newer" and cacheFiles("list3") = 1, "keeping a list again replaces it")
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
    ' A full cache, lists a minute apart in age (written newest first, so the order of the files doesn't give
    ' their age away): three more lists push out the three oldest.
    for i = CacheMaxFiles() - 1 to 0 step -1
        k = "old" + i.ToStr()
        WriteAsciiFile(CacheDir() + CacheName(k) + (nowEpoch() - 1000 + i * 60).ToStr() + ".txt", k + Chr(10) + "kept")
    end for
    for i = 1 to 3
        CacheWrite("new" + i.ToStr(), "fresh")
    end for
    oldest = cacheFiles("old0") + cacheFiles("old1") + cacheFiles("old2")
    rest = 0
    for i = 3 to CacheMaxFiles() - 1
        rest = rest + cacheFiles("old" + i.ToStr())
    end for
    check(oldest = 0 and rest = CacheMaxFiles() - 3 and cacheFiles("new3") = 1, "the oldest lists leave first")
    big = String(2000001, "x")
    CacheWrite("big", big)
    check(CacheRead("big", 3600, 0) = "", "a list over 2 MB isn't kept")
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
end sub

' How many files the cache holds for a key.
function cacheFiles(key as String) as Integer
    n = 0
    prefix = CacheName(key)
    for each f in ListDir(CacheDir())
        if Left(f, Len(prefix)) = prefix then n = n + 1
    end for
    return n
end function

' An index line: id, categories and name, then the address.
function catEntry(id as String, group as String, name as String, url as String) as String
    q = Chr(34)
    return "#EXTINF:-1 tvg-id=" + q + id + q + " group-title=" + q + group + q + "," + name + Chr(10) + url + Chr(10)
end function

' Channel A has two streams: a1 (Music, Relax) and a2 (News, region-locked); the US list has a2 first, so there A
' is News, in France's list a1 comes first and A is Music. B is Music and region-locked; C has no id; D is French
' and Outdoor; E is only in the country index. a1 again under another id is the same stream.
function catalogReplies() as Object
    base = "https://iptv-org.github.io/iptv/"
    r = NewKeySet()
    r[base + "index.m3u"] = "#EXTM3U" + Chr(10) + catEntry("A.us@HD", "Music;Relax", "A HD", "http://a1") + catEntry("A.us@SD", "News", "A SD [Geo-blocked]", "http://a2") + catEntry("B.us", "Music", "B [Geo-blocked]", "http://b1") + catEntry("", "Undefined", "C", "http://c1") + catEntry("D.fr", "Outdoor", "D", "http://d1") + catEntry("X.us", "Kids", "X", "http://a1")
    r[base + "index.country.m3u"] = catEntry("A.us@SD", "United States", "A SD [Geo-blocked]", "http://a2") + catEntry("A.us@HD", "United States", "A HD", "http://a1") + catEntry("B.us", "United States", "B [Geo-blocked]", "http://b1") + catEntry("", "United States", "C", "http://c1") + catEntry("E.us", "United States", "E", "http://e1") + catEntry("D.fr", "France", "D", "http://d1") + catEntry("A.us@HD", "France", "A HD", "http://a1") + catEntry("", "International", "C", "http://c1")
    r[base + "index.language.m3u"] = catEntry("A.us@HD", "English", "A HD", "http://a1") + catEntry("B.us", "English", "B", "http://b1") + catEntry("E.us", "English", "E", "http://e1") + catEntry("D.fr", "French", "D", "http://d1")
    q = Chr(34)
    r["https://iptv-org.github.io/api/countries.json"] = "[{" + jsonPair("code", "US") + "," + jsonPair("name", "United States") + "},{" + jsonPair("code", "FR") + "," + jsonPair("name", "France") + "}]"
    return r
end function

function catQuery(picker as String, country as String, cat as String, lang as String, geo as Boolean) as Object
    return { picker: picker, country: country, cat: cat, lang: lang, langs: ["English", "French"], geo: geo, failed: {} }
end function

' The counts a list would show, worked out by hand from the lists above.
sub checkCatalog()
    text = ""
    m.replies = catalogReplies()
    m.fetched = []
    m.top = { control: "run", newerThan: 2147483647 }
    text = MakeCatalog()
    check(Left(text, 7) = "WTVCAT1" and m.fetched.Count() = 4, "the catalog is made from the three indexes")
    cat = ReadCatalog(text)
    check(cat.urls.Count() = 6, "each address once, the one only in a country's list too")
    check(cat.countries.Count() = 2 and cat.countries["US"] <> invalid and cat.countries["FR"] <> invalid, "countries by code; a group that isn't a country is left out")
    check(ReadCatalog("something else") = invalid, "not a catalog")

    r = CatalogCounts(cat, catQuery("browse", "ALL", "any", "", false))
    check(r.counts["US"] = 4 and r.counts["FR"] = 2 and r.all = -1, "rows per country: A, B, C, E and D, A")
    r = CatalogCounts(cat, catQuery("browse", "ALL", "any", "", true))
    check(r.counts["US"] = 3 and r.counts["FR"] = 2, "region-locked hidden: B goes, A has an open stream")
    r = CatalogCounts(cat, catQuery("browse", "ALL", "music", "", false))
    check(r.counts["US"] = 1 and r.counts["FR"] = 1, "a category goes by the first stream in that country's list")
    check(r.all = 2, "All countries in Music: A and B")
    r = CatalogCounts(cat, catQuery("browse", "ALL", "music", "", true))
    check(r.counts["US"] = 0 and r.counts["FR"] = 1 and r.all = 1, "music, region-locked hidden")
    r = CatalogCounts(cat, catQuery("browse", "ALL", "any", "English", false))
    check(r.counts["US"] = 3 and r.counts["FR"] = 1 and r.all = 3, "a language: a channel with any stream in it")
    q = catQuery("browse", "ALL", "any", "", false)
    q.failed = { "http://a1": true }
    check(CatalogCounts(cat, q).counts["US"] = 4, "one stream failed: the channel still shows")
    q.failed["http://a2"] = true
    check(CatalogCounts(cat, q).counts["US"] = 3, "all its streams failed: it doesn't")

    r = CatalogCounts(cat, catQuery("category", "ALL", "any", "", false))
    check(r.counts["music"] = 2 and r.counts["relax"] = 1 and r.counts["news"] = 1 and r.counts["outdoor"] = 1 and r.counts["undefined"] = invalid and r.all = -1, "categories worldwide")
    r = CatalogCounts(cat, catQuery("category", "ALL", "any", "English", false))
    check(r.counts["music"] = 2 and r.counts["news"] = 0 and r.all = 3, "categories in a language (a2 isn't English)")

    r = CatalogCounts(cat, catQuery("broadcastLang", "US", "any", "", false))
    check(r.counts["English"] = 3 and r.counts["French"] = 0 and r.all = 4, "languages in a country")
    r = CatalogCounts(cat, catQuery("broadcastLang", "US", "music", "", false))
    check(r.counts["English"] = 1 and r.all = 1, "languages in a country and category")
    r = CatalogCounts(cat, catQuery("broadcastLang", "ALL", "any", "", false))
    check(r.counts["English"] = 3 and r.counts["French"] = 1 and r.all = -1, "languages worldwide")
    r = CatalogCounts(cat, catQuery("broadcastLang", "ALL", "music", "", false))
    check(r.counts["English"] = 2 and r.counts["French"] = 0 and r.all = 2, "languages in a category")
    r = CatalogCounts(cat, catQuery("broadcastLang", "ALL", "woman", "", false))
    check(r.counts["English"] = 0 and r.all = 0, "languages in a category without streams")
    r = CatalogCounts(cat, catQuery("browse", "ALL", "woman", "", false))
    check(r.counts["US"] = 0 and r.all = 0, "countries in a category without streams")
    ' Languages counted in one pass over the country's (or category's) rows: the same as each language counted alone.
    failedSets = [{}, { "http://a1": true }, { "http://a1": true, "http://a2": true, "http://d1": true }]
    for each country in ["US", "FR", "ALL", "XX"]
        for each catId in ["any", "music", "news", "relax", "outdoor", "woman"]
            for each geo in [false, true]
                for each failed in failedSets
                    q = catQuery("broadcastLang", country, catId, "", geo)
                    q.langs = ["English", "French", "Klingon"]
                    q.failed = failed
                    r = CatalogCounts(cat, q)
                    same = (r.all = CatalogCount(cat, country, catId, "", q))
                    for each name in q.langs
                        if r.counts[name] <> CatalogCount(cat, country, catId, name, q) then same = false
                    end for
                    check(same and r.counts.Count() = 3, "languages in one pass: " + country + " " + catId + " " + geo.ToStr() + " " + failed.Count().ToStr())
                end for
            end for
        end for
    end for
    ' The filters' catalog is never the one pushed out of a full cache.
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
    WriteAsciiFile(CacheDir() + CacheName("tv-catalog") + (nowEpoch() - 5000).ToStr() + ".txt", "tv-catalog" + Chr(10) + "WTVCAT1")
    for i = 1 to CacheMaxFiles() + 3
        CacheWrite("list" + i.ToStr(), "body")
    end for
    check(cacheFiles("tv-catalog") = 1 and ListDir(CacheDir()).Count() = CacheMaxFiles() and cacheFiles("list" + (CacheMaxFiles() + 3).ToStr()) = 1, "the catalog stays in a full cache, which still holds at most CacheMaxFiles()")
    m.replies.Delete("https://iptv-org.github.io/api/countries.json")
    m.top = { control: "run", newerThan: 2147483647 }
    check(MakeCatalog() = "", "no catalog without the countries' names")
    m.replies["https://iptv-org.github.io/api/countries.json"] = "[]"
    check(MakeCatalog() = "", "no catalog when the countries' list names none")
    m.replies = catalogReplies()

    ' The request: counted, and the catalog kept so the next one doesn't download.
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
    m.top = { requestType: "tv_counts", param: "k", token: 7, control: "run", newerThan: 0, query: catQuery("browse", "ALL", "any", "", false) }
    m.fetched = []
    executeFetch()
    check(m.top.result.ok and m.top.result.counts.counts["US"] = 4 and m.top.result.param = "k", "counts request")
    m.top.result = invalid
    m.fetched = []
    executeFetch()
    check(m.top.result.ok and m.top.result.counts.counts["FR"] = 2 and m.fetched.Count() = 0, "the second time from the kept catalog")
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
    r = catalogReplies()
    r.Delete("https://iptv-org.github.io/iptv/index.language.m3u")
    r2 = fetchAs("tv_counts", "k", r, catQuery("browse", "ALL", "any", "", false))
    check(not r2.ok and r2.counts = invalid and cacheFiles("tv-catalog") = 0, "an index that didn't come: no counts, nothing kept")
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
end sub

' A channel list opened again comes from its rows kept as JSON, exactly as parsed, without downloading or parsing.
sub checkKeptRows()
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
    q = Chr(34)
    nl = Chr(10)
    url = "https://iptv-org.github.io/iptv/categories/news.m3u"
    body = sampleM3u() + m3uRow("BBCOne.uk@SD", "BBC One (576p) [Geo-blocked]") + "https://ex.org/b1" + nl + m3uRow("BBCOne.uk@HD", "BBC One (1080p)") + "#EXTVLCOPT:http-referrer=https://r.example/" + nl + "https://ex.org/b3" + nl
    m.top = { requestType: "tv_category", param: "news", token: 1, control: "run", newerThan: 0 }
    m.replies = oneReply(url, body)
    m.fetched = []
    executeFetch()
    first = m.top.result
    check(first.ok and first.items.Count() = 5 and m.fetched.Count() = 1 and cacheFiles(url) = 0, "a channel list is downloaded once; only its rows are kept")
    m.top.result = invalid
    m.fetched = []
    executeFetch()
    again = m.top.result
    check(again.ok and m.fetched.Count() = 0, "opened again, its rows come from the cache")
    check(FormatJson(again.items) = FormatJson(ParseJson(FormatJson(first.items))) and again.items.Count() = 5, "the kept rows are the same rows")
    bbc = again.items[1]
    check(bbc.name = "BBC One" and bbc.streams.Count() = 2 and bbc.streams[0].referrer = "https://r.example/" and bbc.streams[1].geo and bbc.geoBlocked = false and bbc.searchName = "bbc one" and bbc.letter = "B", "kept rows keep their streams, flags, folded names and letters")
    check(type(again.items[3].geoBlocked) = type(true) and again.items[3].geoBlocked and again.items[3].isRadio = false, "kept rows keep true and false")

    ' A language's playlist is kept as well: its address list (broadcast language filter) reads it without downloading.
    lang = "https://iptv-org.github.io/iptv/languages/eng.m3u"
    r = fetchAs("tv_language", "eng", oneReply(lang, body))
    m.top.newerThan = 0
    m.fetched = []
    executeFetch()
    m.top.requestType = "tv_lang_index"
    executeFetch()
    check(r.ok and m.fetched.Count() = 0 and m.top.result.ok and m.top.result.items.Count() = 6, "a language's rows and its address list come from the cache")
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
end sub

' TV lists come A-Z by folded name with each row's letter, so the screen has nothing to sort; stations keep the
' directory's order (most listened first).
sub checkOrder()
    r = fetchAs("tv_category", "news", oneReply("https://iptv-org.github.io/iptv/categories/news.m3u", sampleM3u() + m3uRow("Z.us", "Äpfel TV") + "https://ex.org/z" + Chr(10)))
    names = []
    letters = []
    for each c in r.items
        names.Push(c.searchName)
        letters.Push(c.letter)
    end for
    check(names.Join("|") = "after|apfel tv|https://ex.org/bare.m3u8|news one, live|plain" and letters.Join("") = "AAHNP", "TV rows come A-Z by folded name, with their letters")
    q = Chr(34)
    two = "[{" + jsonPair("name", "Zeta FM") + "," + jsonPair("url", "http://s.example/z") + "},{" + jsonPair("name", "Alpha FM") + "," + jsonPair("url", "http://s.example/a") + "}]"
    r = fetchAs("radio_popular", "", oneReply("https://de1.api.radio-browser.info/json/stations/search?hidebroken=true&order=clickcount&reverse=true&limit=200", two))
    check(r.ok and r.items[0].name = "Zeta FM" and r.items[1].name = "Alpha FM" and r.items[0].letter = "Z" and r.items[1].letter = "A", "stations keep their order, with their letters")
end sub

' A name is what follows the attributes, with its own commas and quotes.
sub checkNames()
    q = Chr(34)
    check(M3uName("#EXTINF:-1 tvg-id=" + q + "x" + q + " group-title=" + q + "a,b" + q + ",Say " + q + "Hi" + q + ", Bob") = "Say " + q + "Hi" + q + ", Bob", "a name keeps its quotes and commas")
    check(M3uName("#EXTINF:-1 tvg-id=" + q + "a,b" + q + " ,Name") = "Name", "a space before the comma: commas inside attributes don't count")
    check(M3uName("#EXTINF:-1,Plain, Too") = "Plain, Too", "no attributes")
    check(M3uName("#EXTINF:-1 tvg-id=" + q + "x" + q) = "", "no name")
    check(GroupList("News").Join("|") = "News" and GroupList(" Undefined ").Count() = 0 and GroupList("").Count() = 0, "one category, or none")
end sub

' A stopped task stops reading long lists, and keeps nothing.
sub checkStopParsing()
    nl = Chr(10)
    rows = []
    for i = 1 to 600
        rows.Push(m3uRow("C" + i.ToStr() + ".us", "Channel " + i.ToStr()) + "https://ex.org/" + i.ToStr())
    end for
    body = "#EXTM3U" + nl + rows.Join(nl) + nl
    m.top = { control: "run" }
    check(ParseM3u(body, "").Count() = 600, "a long list is read whole")
    m.top.control = "stop"
    check(ParseM3u(body, "").Count() = 0, "a stopped task stops parsing")
    check(not CatalogAdd({ lines: ["WTVCAT1"], at: NewKeySet(), groups: [] }, body, "S", {}), "a stopped task stops making the catalog")
    lines = ["WTVCAT1"]
    for i = 1 to 600
        lines.Push("S" + Chr(9) + "k" + Chr(9) + "/" + Chr(9) + "0" + Chr(9) + "http://x/" + i.ToStr())
    end for
    check(ReadCatalog(lines.Join(nl)) = invalid, "a stopped task stops reading the catalog")
    m.top.control = "run"
    check(ReadCatalog(lines.Join(nl)).urls.Count() = 600, "a running one reads it whole")
end sub

' The radio server that answered last is asked first; each gets 6 seconds, the last one tried 12.
sub checkRadioHosts()
    DeleteFile(CacheRoot() + "radio-host.txt")
    path = "/json/stations/search?hidebroken=true&order=clickcount&reverse=true&limit=200"
    m.top = { control: "run" }
    m.fetched = []
    m.waits = []
    m.replies = NewKeySet()
    check(RadioGet(path) = "" and m.fetched.Count() = 4 and m.waits.Join(",") = "6,6,6,12", "every server tried, with a short wait but the last")
    m.replies = oneReply("https://fi1.api.radio-browser.info" + path, "[]")
    m.fetched = []
    RadioGet(path)
    check(m.fetched.Count() = 3, "fi1 answers third")
    m.fetched = []
    check(RadioGet(path) = "[]" and m.fetched.Count() = 1 and m.fetched[0] = "https://fi1.api.radio-browser.info" + path, "next time it is asked first")
    m.replies = oneReply("https://de1.api.radio-browser.info" + path, stationsJson())
    m.fetched = []
    check(RadioGet(path) = stationsJson() and m.fetched.Count() = 2 and m.fetched[0] = "https://fi1.api.radio-browser.info" + path, "then the others, in their order")
    m.fetched = []
    RadioGet(path)
    check(m.fetched.Count() = 1 and m.fetched[0] = "https://de1.api.radio-browser.info" + path, "and the one that answered then is first")
    DeleteFile(CacheRoot() + "radio-host.txt")
end sub

' A stream's playlist is read with the stream's own headers (from the scene's streamHeaders).
' A string's bytes (ASCII), as a stream's bytes come.
function asciiBytes(t as String) as Object
    out = []
    for i = 1 to Len(t)
        out.Push(Asc(Mid(t, i, 1)))
    end for
    return out
end function

' The song a station sends between its sound: StreamTitle='...'; in its bytes.
sub checkIcyTitle()
    noise = [255, 251, 144, 0, 83, 116, 114, 0, 12, 39]
    bytes = []
    bytes.Append(noise)
    bytes.Push(4)
    bytes.Append(asciiBytes("StreamTitle='Miles Davis - So What';StreamUrl='';"))
    bytes.Append([0, 0, 255, 251])
    check(IcyTitle(bytes) = "Miles Davis - So What", "the title between the sound")
    check(IcyTitle(asciiBytes("StreamTitle='Guns N' Roses - Patience';")) = "Guns N' Roses - Patience", "an apostrophe in a title doesn't end it")
    check(IcyTitle(noise) = "" and IcyTitle([]) = "", "no title in a stream that sends none")
    check(IcyTitle(asciiBytes("StreamTitle='';")) = "" and IcyTitle(asciiBytes("StreamTitle=' - ';")) = "", "an empty title, or only a separator, isn't one")
    ' The block ends with zeros when the title has no closing quote.
    cut = asciiBytes("StreamTitle='Nina Simone")
    cut.Append([0, 0, 0, 255, 251, 65, 66])
    check(IcyTitle(cut) = "Nina Simone", "a title cut short by the block's end")
    ' UTF-8, and Latin-1 from older servers.
    utf = asciiBytes("StreamTitle='Beyonc")
    utf.Append([195, 169])
    utf.Append(asciiBytes(" - Halo';"))
    check(IcyTitle(utf) = "Beyonc" + Chr(233) + " - Halo", "UTF-8 letters")
    latin = asciiBytes("StreamTitle='Caf")
    latin.Push(233)
    latin.Append(asciiBytes(" del Mar';"))
    check(IcyTitle(latin) = "Caf" + Chr(233) + " del Mar", "a Latin-1 letter")
    check(Utf8Text([226, 130, 172], 0, 3) = Chr(8364) and Utf8Text([240, 159, 142, 181], 0, 4) = Chr(127925), "three- and four-byte letters")
    check(Utf8Text([226, 130], 0, 2) = Chr(226) + Chr(130), "a letter cut short is read byte by byte")
end sub

' The plain connection a song title is read over: its address, request and the reply's head.
sub checkSongLinks()
    u = UrlParts("https://a3.example.com/listen/80s/radio.mp3?x=1")
    check(u.host = "a3.example.com" and u.port = 443 and u.secure and u.path = "/listen/80s/radio.mp3?x=1", "an https link's parts")
    u = UrlParts("http://ice.example:8000/jazz")
    check(u.host = "ice.example" and u.port = 8000 and not u.secure and u.path = "/jazz", "a port and no file")
    check(UrlParts("http://ice.example").path = "/" and UrlParts("rtmp://x/y") = invalid and UrlParts("http://:80/") = invalid, "no path is /, other schemes and no host aren't read")
    nl = Chr(13) + Chr(10)
    req = SocketRequest(UrlParts("http://ice.example:8000/jazz"), { "User-Agent": "Agent/3", "Referer": "https://r.example/" })
    check(Left(req, Len("GET /jazz HTTP/1.0" + nl + "Host: ice.example:8000" + nl + "Icy-MetaData: 1" + nl)) = "GET /jazz HTTP/1.0" + nl + "Host: ice.example:8000" + nl + "Icy-MetaData: 1" + nl, "the request asks for titles")
    check(Instr(1, req, "User-Agent: Agent/3" + nl) > 0 and Instr(1, req, "Referer: https://r.example/" + nl) > 0 and Right(req, 4) = nl + nl and Instr(1, req, "WorldTV-Roku") = 0, "with the stream's own headers, and ends with an empty line")
    check(Instr(1, SocketRequest(UrlParts("http://ice.example/a"), {}), "Host: ice.example" + nl) > 0, "port 80 isn't named")
    check(Instr(1, SocketRequest(UrlParts("http://ice.example/a"), {}), "User-Agent: WorldTV-Roku/1.0" + nl) > 0, "ours when the stream names none")
    sent = RequestHeaders({ "Referer": "https://r.example/" })
    check(sent["User-Agent"] = "WorldTV-Roku/1.0" and sent["Referer"] = "https://r.example/" and RequestHeaders(invalid).Count() = 1 and RequestHeaders({ "User-Agent": "A/1" })["User-Agent"] = "A/1", "requests carry our agent unless the stream has its own")
    ok = asciiBytes("HTTP/1.0 200 OK" + nl + "Content-Type: audio/mpeg" + nl + nl)
    ok.Append([255, 251])
    check(ReplyHead(ok).ok and ReplyHead(ok).location = "", "a stream that plays")
    check(ReplyHead(asciiBytes("ICY 200 OK" + nl + nl)).ok, "an old Shoutcast reply")
    moved = ReplyHead(asciiBytes("HTTP/1.1 302 Found" + nl + "Location: https://new.example/s.mp3" + nl + nl))
    check(not moved.ok and moved.location = "https://new.example/s.mp3", "a redirect gives its new address")
    check(not ReplyHead(asciiBytes("HTTP/1.1 400 Bad Request" + nl + nl)).ok and ReplyHead(asciiBytes("HTTP/1.1 400 Bad Request" + nl + nl)).location = "", "a refusal is neither")
end sub

sub checkStreamHeaders()
    url = "https://ex.org/master.m3u8"
    h = { "User-Agent": "Mozilla/5.0 Test", "Referer": "https://ref.example/" }
    fetchAs("levels", url, NewKeySet(), { headers: h })
    check(m.sentHeaders <> invalid and m.sentHeaders["Referer"] = "https://ref.example/" and m.sentHeaders["User-Agent"] = "Mozilla/5.0 Test", "qualities asked with the stream's headers")
    fetchAs("resolve", url, NewKeySet(), { headers: h })
    check(m.sentHeaders <> invalid and m.sentHeaders["Referer"] = "https://ref.example/", "a playlist link read with the stream's headers")
    fetchAs("levels", url, NewKeySet())
    check(m.sentHeaders = invalid, "no headers when the stream has none")
end sub

sub checkDirectoryRecovery()
    badCount = FormatJson([{ name: "Sweden", iso_3166_1: "SE", stationcount: "unknown" }])
    check(not ValidDirectory("/json/countries", badCount), "unusable country counts cannot validate a mirror")
    station = RadioStation({ name: "Demo", url: "https://example.org", tags: 3 }, NewKeySet())
    check(station.tags = "", "non-text station tags are ignored")
    url = IptvUrl("iptv/countries/xx.m3u")
    bad = "<html>Temporary failure</html>"
    r = fetchAs("tv_country", "xx", oneReply(url, bad))
    check(not r.ok and cacheFiles(url + "#rows2 XX") = 0, "an HTML error is not a successful empty TV list")
    m.top.newerThan = 0
    m.replies = oneReply(url, sampleM3u())
    executeFetch()
    check(m.top.result.ok and m.top.result.items.Count() = 4, "retry after a bad TV response fetches real rows")
    path = "/json/stations/search?name=demo"
    m.replies = oneReply("https://de1.api.radio-browser.info" + path, "[{}]")
    m.replies["https://all.api.radio-browser.info" + path] = stationsJson()
    CacheWrite(path, bad)
    check(CachedGet(path, 3600, true) = stationsJson(), "bad cached data and malformed station responses fall through to a working mirror")
    DeleteFile(CacheRoot() + "radio-host.txt")
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
    r = fetchAs("levels", url, NewKeySet())
    check(not r.ok, "a missing quality response can be retried")
    r = fetchAs("levels", url, oneReply(url, "#EXTM3U" + Chr(10) + "#EXTINF:5," + Chr(10) + "seg.ts"))
    check(r.ok and r.items.Count() = 0, "a valid media playlist needs no quality retry")
end sub

function SocketGet(u as Dynamic, headers as Dynamic, limit as Integer) as Object
    m.plainRequests = m.plainRequests + 1
    if m.cutTitle = true then return { title: "", location: "", cut: true }
    if m.redirectTo <> invalid then return { title: "", location: m.redirectTo }
    return { location: "https://example.org/redirect", bytes: [] }
end function

function RangeGet(url as String, headers as Dynamic) as Dynamic
    m.rangeUrl = url
    if m.rangeFails = true then return invalid
    return asciiBytes("StreamTitle='Demo';")
end function

sub checkTitleTransport()
    m.plainRequests = 0
    url = "https://example.org/station?test=1"
    check(StreamSongTitle(url, {}) = "Demo" and m.plainRequests = 0 and m.rangeUrl = url, "HTTPS title requests never touch the plain socket")
    check(StreamSongTitle("http://example.org/station", {}) = "Demo" and m.plainRequests = 1 and m.rangeUrl = "https://example.org/redirect", "a secure redirect switches to TLS")
    scan = { at: 0, done: false }
    bytes = asciiBytes("noiseStreamTitle='Demo';")
    n = bytes.Count()
    bytes.Append([0, 0, 0])
    check(IcyTitle(bytes, scan, 9) = "" and not scan.done, "a partial title marker waits for more data")
    check(IcyTitle(bytes, scan, n - 1) = "" and not scan.done, "a split terminator waits for more data")
    check(IcyTitle(bytes, scan, n) = "Demo" and scan.done, "stop reading as soon as the complete title arrives")
end sub
