' Checks for the data layer's fixes: sorting, playlist tags, the registry's room, old copies, song titles.

sub checkDataFixes2()
    savedTop = m.top
    savedRegistry = m.registry
    savedStep = m.historyStep
    savedStreams = m.failed
    checkNameOrder()
    checkSizeTags()
    checkCombinedTags()
    checkRoomForLists("write")
    checkRoomForLists("flush")
    checkHistoryStep()
    checkCompactHistory()
    checkOldCopies()
    checkRedirectLinks()
    checkSpacedLevels()
    checkFoldedDetails()
    checkFailedTitles()
    m.top = savedTop
    m.registry = savedRegistry
    m.historyStep = savedStep
    m.failed = savedStreams
end sub

' A name comes before the same name with more after it, and a sorted list is left alone the next time.
sub checkNameOrder()
    items = []
    for each nm in ["ESPN 2", "BBC News", "ESPN", "BBC 1", "Alpha", "BBC", "alpha"]
        items.Push({ name: nm, n: items.Count() })
    end for
    items.Push({ name: "BBC", n: 7 })
    sorted = SortedByName(items, "name")
    check(nameList(sorted) = "Alpha,alpha,BBC,BBC,BBC 1,BBC News,ESPN,ESPN 2", "a name comes before the same name with a suffix")
    check(sorted[0].n = 4 and sorted[1].n = 6 and sorted[2].n = 5 and sorted[3].n = 7, "equal names keep the order they came in")
    ' The list itself comes back when it is in order (a new one when it was sorted).
    again = SortedByName(sorted, "name")
    again.Push({ name: "marker" })
    check(sorted.Count() = 9, "a sorted list isn't sorted again")
end sub

' Any "(<digits>p)" or "(<digits>i)" is the quality, and leaves the name.
sub checkSizeTags()
    m.top = { control: "run" }
    nl = Chr(10)
    body = "#EXTM3U" + nl
    sizes = ["1080i", "576i", "406p", "1440p", "396p", "1280p", "720p"]
    for each s in sizes
        body = body + m3uRow("C" + s + ".us", "Tele " + s + "x (" + s + ")") + "https://ex.org/" + s + nl
    end for
    rows = ParseM3u(body, "US")
    for i = 0 to sizes.Count() - 1
        check(rows[i].name = "Tele " + sizes[i] + "x" and rows[i].meta = "US  ·  General  ·  " + sizes[i], "the size " + sizes[i] + " moves from the name to the details")
    end for
    body = m3uRow("One.us@HD", "One (1080i)") + "https://ex.org/a" + nl + m3uRow("One.us@SD", "One (406p) [Not 24/7]") + "https://ex.org/b" + nl
    one = ParseM3u(body, "US")[0]
    check(one.name = "One" and one.streams[0].quality = "1080i" and one.streams[1].quality = "406p", "each stream to choose has its size")
    check(one.meta = "US  ·  General  ·  2 streams  ·  1080i / 406p", "the row names both sizes")
    other = ParseM3u(m3uRow("Two.us", "Two (Hip) (Hawaii)") + "https://ex.org/c" + nl, "US")[0]
    check(other.name = "Two (Hip) (Hawaii)", "other words in brackets stay in the name")
end sub

' "[Not 24/7;Geo-blocked]" says as much as the two tags apart, in the lists and in the catalog.
sub checkCombinedTags()
    m.top = { control: "run" }
    nl = Chr(10)
    for each tag in ["[Not 24/7;Geo-blocked]", "[Geo-blocked; Not 24/7]", "[Geo-blocked] [Not 24/7]", "[geo-blocked]"]
        c = ParseM3u(m3uRow("G.us", "Gee (720p) " + tag) + "https://ex.org/g" + nl, "US")[0]
        check(c.geoBlocked and c.name = "Gee" and c.meta = "US  ·  General  ·  720p  ·  Region-locked", "region-locked: " + tag)
    end for
    c = ParseM3u(m3uRow("N.us", "Nee [Not 24/7]") + "https://ex.org/n" + nl + m3uRow("K.us", "Kay [Kids]") + "https://ex.org/k" + nl, "US")
    check(not c[0].geoBlocked and c[0].name = "Nee" and not c[1].geoBlocked and c[1].name = "Kay [Kids]", "other tags don't lock a channel, and unknown ones stay")
    b = { lines: ["WTVCAT1"], at: NewKeySet(), groups: [] }
    CatalogAdd(b, m3uRow("G.us", "Gee [Not 24/7;Geo-blocked]") + "https://ex.org/g" + nl + m3uRow("N.us", "Nee [Not 24/7]") + "https://ex.org/n" + nl, "S", {})
    T = Chr(9)
    check(b.lines[1] = "S" + T + "G.us" + T + "/general/" + T + "1" + T + "https://ex.org/g" and b.lines[2].Split(T)[3] = "0", "the catalog reads the combined tag too")
end sub

' A registry that holds 16,384 bytes, refusing more when it is written or only when it is flushed.
function smallRegistry(refuses as String) as Object
    return { data: {}, refuses: refuses, flushes: 0, exists: regExists, read: regRead, write: smallWrite, delete: regDelete, flush: smallFlush, used: smallUsed }
end function

function smallUsed() as Integer
    n = 0
    for each k in m.data
        n = n + Len(k) + Len(m.data[k])
    end for
    return n
end function

function smallWrite(k as String, v as String) as Boolean
    had = m.data[k]
    m.data[k] = v
    if m.refuses = "write" and m.used() > 16384
        if had = invalid then m.data.Delete(k) else m.data[k] = had
        return false
    end if
    return true
end function

function smallFlush() as Boolean
    m.flushes = m.flushes + 1
    return m.used() <= 16384
end function

' Channels as the lists have them, about 300 bytes each when saved.
function someChannels(word as String, count as Integer) as Object
    out = []
    for i = 1 to count
        n = word + (100 + i).ToStr()
        out.Push({ id: n + ".us", name: "Channel " + n, url: "https://streams.example.org/live/" + String(60, "u") + "/" + n + ".m3u8", logo: "https://img.example.org/" + String(50, "l") + "/" + n + ".png", meta: "US  ·  General  ·  720p", country: "US", group: "General", isRadio: false })
    end for
    return out
end function

function oneGroup(items as Object) as Object
    return [{ name: "G", radio: false, sort: "own", items: items }]
end function

' A history as long as it gets: 12 recents, a top 10, 30 more, 25 failed addresses.
function longHistory() as Object
    h = { recents: someChannels("r", 12), stats: NewStats(), failed: NewFailed() }
    h.stats.tvMins = 321
    h.stats.countries["US"] = true
    for each c in someChannels("t", 40)
        RecordChannelPlay(h.stats, c)
    end for
    for each c in someChannels("f", 25)
        MarkFailed(h.failed, c.url, true)
    end for
    return h
end function

sub checkRoomForLists(refuses as String)
    how = " (" + refuses + " refused)"
    m.registry = smallRegistry(refuses)
    m.historyStep = invalid
    h = longHistory()
    check(SavePlayback(h.recents[0], h.recents, h.stats) and SaveFailed(h.failed), "a long history fits on its own" + how)
    check(LoadChannelList("recents").Count() = 12 and LoadFailed().list.Count() = 25 and LoadStats().more.Count() = 30, "and is saved whole" + how)

    ' A little too much: only the oldest failed addresses go.
    favs = someChannels("v", 1)
    while m.registry.used() + Len(StoredGroups(oneGroup(favs))) + Len("groups") <= 16384
        favs = someChannels("v", favs.Count() + 1)
    end while
    check(SaveGroups(oneGroup(favs)) and LoadGroups("x")[0].items.Count() = favs.Count(), "a group that doesn't fit is saved" + how)
    f = LoadFailed()
    check(f.list.Count() = 8 and f.list[7] = h.failed.list[24], "the newest failed addresses stay" + how)
    check(LoadChannelList("recents").Count() = 12 and LoadStats().top.Count() = 10 and LoadStats().more.Count() = 30, "Recent and the stats aren't touched yet" + how)

    ' A big group: they are all kept, the newest of Recent too.
    favs = someChannels("v", 50)
    check(SaveGroups(oneGroup(favs)), "fifty channels in a group are saved" + how)
    check(LoadGroups("x")[0].items.Count() = 50 and LoadGroups("x")[0].items[49].url = favs[49].url, "all of them" + how)
    r = LoadChannelList("recents")
    check(r.Count() < 12 and (r.Count() = 0 or r[0].name = "Channel r101"), "Recent gave its oldest" + how)
    check(LoadStats().tvMins = 321 and LoadStats().countries.DoesExist("US"), "the time watched stays" + how)

    ' The history saved again, long as it is in memory, gives way itself.
    check(SavePlayback(h.recents[0], h.recents, h.stats) and SaveFailed(h.failed) and SaveStats(h.stats), "a play is saved in what room is left" + how)
    check(LoadGroups("x")[0].items.Count() = 50 and LoadLastChannel().name = "Channel r101", "without taking from a group" + how)
    check(h.recents.Count() = 12 and h.stats.more.Count() = 30, "the history on screen isn't cut" + how)

    ' Own channels count as much; what can't fit at all changes nothing.
    check(SaveChannelList("customs", someChannels("o", 2)) and LoadGroups("x")[0].items.Count() = 50, "own channels are saved as well" + how)
    before = FormatJson(m.registry.data)
    check(not SaveChannelList("customs", someChannels("o", 60)), "more than the registry holds can't be saved" + how)
    check(FormatJson(m.registry.data) = before, "and leaves everything as it was" + how)
end sub

' Once the history had to give way, it is saved short straight away, not by failing first each time.
sub checkHistoryStep()
    m.registry = smallRegistry("flush")
    m.historyStep = invalid
    h = longHistory()
    SavePlayback(h.recents[0], h.recents, h.stats)
    SaveGroups(oneGroup(someChannels("v", 50)))
    SavePlayback(h.recents[1], h.recents, h.stats)
    before = m.registry.flushes
    check(SavePlayback(h.recents[2], h.recents, h.stats) and m.registry.flushes = before + 1, "a play in a full registry takes one flush")

    ' A write refused halfway: what had grown gives its room back before what had shrunk needs it.
    m.registry = smallRegistry("write")
    m.registry.data = { recents: String(8000, "r"), customs: String(8000, "c") }
    check(not TryRegWrites([["recents", "[]"], ["customs", String(15000, "c")], ["last_ch", String(3000, "l")]]), "the last of three writes doesn't fit")
    check(Len(m.registry.data["recents"]) = 8000 and Len(m.registry.data["customs"]) = 8000 and not m.registry.data.DoesExist("last_ch"), "all three are undone")
end sub

' What the history repeats isn't stored, and data saved by 0.6.2 loads as before.
sub checkCompactHistory()
    m.registry = smallRegistry("write")
    m.historyStep = invalid
    stats = NewStats()
    tv = { id: "One.us@HD", name: "One", url: "https://ex.org/one", logo: "", meta: "US  ·  News", country: "US", group: "News", isRadio: false }
    fm = { id: "u1", name: "Jazz FM", url: "https://ex.org/jazz", logo: "https://ex.org/j.png", meta: "GB  ·  jazz", country: "GB", codec: "MP3", isRadio: true, userAgent: "A/1" }
    own = { name: "Mine", url: "https://ex.org/mine", isRadio: false }
    RecordChannelPlay(stats, tv)
    RecordChannelPlay(stats, tv)
    RecordChannelPlay(stats, fm)
    RecordChannelPlay(stats, own)
    check(SaveStats(stats) and SaveChannelList("recents", [tv]), "saved")
    raw = m.registry.data["stats_v1"]
    q = Chr(34)
    check(Instr(1, raw, q + "key" + q) = 0 and Instr(1, raw, "false") = 0 and Instr(1, raw, q + q) = 0, "keys the channel gives, false and empty fields aren't stored")
    check(SavePlayback(tv, [tv], stats) and m.registry.data["stats_v1"] = raw, "a play saves the stats as compactly")
    check(Instr(1, m.registry.data["recents"], "isRadio") = 0, "Recent doesn't say a TV channel isn't radio")
    s = LoadStats()
    check(s.top.Count() = 3 and s.countries.Count() = 2 and s.countries.DoesExist("GB"), "the stats come back")
    check(s.top[0].key = "tv:One.us" and s.top[0].plays = 2 and s.top[0].id = "One.us@HD" and s.top[0].isRadio = false and s.top[0].logo = "", "a TV channel's entry comes back whole")
    for each t in s.top
        if t.isRadio then check(t.key = "radio:u1" and t.codec = "MP3" and t.userAgent = "A/1" and t.meta = "GB  ·  jazz", "a station's entry comes back whole")
        if t.name = "Mine" then check(t.key = "tv:https://ex.org/mine" and t.id = "https://ex.org/mine", "a link's entry comes back whole")
    end for
    RecordChannelPlay(s, fm)
    check(s.top.Count() = 3, "a loaded entry goes on counting")

    ' As 0.6.2 wrote them.
    old = "{'countries':{'US':true,'fr':true},'more':[{'key':'tv:Old.us','plays':3}],'radioMins':5,'top':[{'codec':'','country':'US','id':'Two.us','isRadio':false,'key':'tv:Two.us','logo':'','meta':'US  ·  Music','name':'Two','plays':7,'url':'https://ex.org/two'},{'codec':'AAC','country':'FR','id':'u9','isRadio':true,'key':'radio:u9','logo':'','meta':'FR  ·  pop','name':'Pop','plays':4,'url':'https://ex.org/pop'}],'tvMins':60}"
    m.registry.data["stats_v1"] = old.Replace("'", q)
    s = LoadStats()
    check(s.tvMins = 60 and s.radioMins = 5 and s.countries.Count() = 2 and s.countries.DoesExist("FR"), "0.6.2's minutes and countries load")
    check(s.top.Count() = 2 and s.top[0].key = "tv:Two.us" and s.top[0].plays = 7 and s.top[1].isRadio and s.top[1].codec = "AAC" and s.more[0].plays = 3, "0.6.2's plays load")
    m.registry.data["recents"] = "[{'isRadio':false,'id':'Two.us','name':'Two','url':'https://ex.org/two'},{'isRadio':true,'name':'Pop','url':'https://ex.org/pop'}]".Replace("'", q)
    r = LoadChannelList("recents")
    check(r.Count() = 2 and r[0].isRadio = false and r[1].isRadio and r[0].id = "Two.us" and r[1].id = "https://ex.org/pop", "0.6.2's Recent loads")
end sub

sub emptyCache()
    for each f in ListDir(CacheDir())
        DeleteFile(CacheDir() + f)
    end for
end sub

' Puts what is kept for a key in the cache as if written that many seconds ago.
sub keepOld(key as String, text as String, secs as Integer)
    for each f in ListDir(CacheDir())
        if Left(f, Len(CacheName(key))) = CacheName(key) then DeleteFile(CacheDir() + f)
    end for
    WriteAsciiFile(CacheDir() + CacheName(key) + (nowEpoch() - secs).ToStr() + ".txt", key + Chr(10) + text)
end sub

' A download that fails gives the copy kept before, however old; one that works replaces it.
sub checkOldCopies()
    emptyCache()
    month = 30 * 86400
    none = NewKeySet()
    path = "/json/stations/search?hidebroken=true&order=clickcount&reverse=true&limit=200"
    keepOld(path, stationsJson(), month)
    r = fetchKept("radio_popular", "", none)
    check(r.ok and r.items.Count() = 1 and r.items[0].name = "Jazz FM" and m.fetched.Count() = 4, "no radio server answers after a Refresh: the old stations")
    check(OldCopy(path) = stationsJson() and CacheRead(path, 86400, 0) = "", "an old copy stays old")

    ' A channel list, whose rows are kept; its download comes back as an error page.
    url = IptvUrl("iptv/countries/fr.m3u")
    fetchKept("tv_country", "fr", oneReply(url, sampleM3u()))
    key = url + "#rows2 FR"
    keepOld(key, OldCopy(key), month)
    for each reply in ["", "<html>Sorry</html>"]
        r = fetchKept("tv_country", "fr", oneReply(url, reply))
        check(r.ok and r.items.Count() = 4 and m.fetched.Count() = 1, "the old channels when the download fails")
        check(r.old = true, "and the answer says they are an old copy")
    end for
    r = fetchKept("tv_country", "fr", oneReply(url, m3uRow("New.fr", "Nouveau") + "https://ex.org/new" + Chr(10)))
    check(r.items.Count() = 1 and r.items[0].name = "Nouveau", "a good download is used")
    check(r.old <> true, "and isn't called old")
    r = fetchKept("tv_country", "fr", none)
    check(r.items.Count() = 1 and r.items[0].name = "Nouveau", "and replaced the old copy")

    ' Only the playlist was kept (by the language filter): its rows are used, but not kept as new ones.
    emptyCache()
    lang = IptvUrl("iptv/languages/fra.m3u")
    keepOld(lang, sampleM3u(), month)
    r = fetchKept("tv_language", "fra", none)
    check(r.ok and r.items.Count() = 4 and cacheFiles(lang + "#rows2 ") = 0, "rows of an old playlist don't pass for new")
    check(r.old = true, "and are called old")
    ' With rows kept too, those are used, and the old playlist isn't read (ParseM3u makes sizeTagRe).
    keepOld(lang + "#rows2 ", FormatJson([{ name: "Kept", url: "https://ex.org/kept" }]), month)
    m.sizeTagRe = invalid
    r = fetchKept("tv_language", "fra", none)
    check(r.ok and r.old = true and r.items.Count() = 1 and r.items[0].name = "Kept" and m.sizeTagRe = invalid, "the kept rows spare reading the old playlist")
    r = fetchKept("tv_country", "zz", none)
    check(not r.ok and r.error = "Couldn't load channels for this country", "without an old copy it is still an error")
    emptyCache()
end sub

' Where a redirect without a whole address leads.
sub checkRedirectLinks()
    u = UrlParts("http://ice.example:8000/radio/jazz?from=a/b")
    check(ResolveLink(u, "/live") = "http://ice.example:8000/live", "a path on the same server")
    check(ResolveLink(u, "live.mp3") = "http://ice.example:8000/radio/live.mp3", "a file in the same folder")
    check(ResolveLink(u, "?id=2") = "http://ice.example:8000/radio/jazz?id=2", "the same file, asked differently")
    check(ResolveLink(u, "//cdn.example/x") = "http://cdn.example/x", "another server, the same scheme")
    check(ResolveLink(u, "https://cdn.example/x") = "https://cdn.example/x", "a whole address")
    check(ResolveLink(UrlParts("https://ice.example"), "/go?to=http://x.example/") = "https://ice.example/go?to=http://x.example/", "an address inside a path isn't where it leads")
end sub

' Spaces after the commas of a master playlist's lines.
sub checkSpacedLevels()
    nl = Chr(10)
    q = Chr(34)
    levels = StreamLevels("#EXTM3U" + nl + "#EXT-X-STREAM-INF:PROGRAM-ID=1, BANDWIDTH=2000000, RESOLUTION=1280x720" + nl + "a" + nl + "#EXT-X-STREAM-INF: BANDWIDTH=900000, RESOLUTION=640x360" + nl + "b")
    check(levels.Count() = 2 and levels[0].label = "720p" and levels[0].kbps = 2000 and levels[1].label = "360p" and levels[1].kbps = 900, "qualities after a comma and a space")
    line = "#EXT-X-STREAM-INF:AVERAGE-BANDWIDTH=5,CODECS=" + q + "avc1, mp4a" + q + ",BANDWIDTH=7"
    check(levelAttr(line, "BANDWIDTH") = "7" and levelAttr(line, "CODECS") = "avc1, mp4a" and levelAttr(line, "RESOLUTION") = "", "whole names only, and commas inside quotes")
end sub

' Details are folded with the names, and their separators alone don't cost the accents' replacements.
sub checkFoldedDetails()
    list = [{ name: "Télé", meta: "FR  ·  Música" }]
    FoldNames(list)
    check(list[0].searchName = "tele" and list[0].searchMeta = "fr  ·  musica", "names and details come folded")
    check(FoldSearchText("US  ·  News") = "us  ·  news", "details without accents")
    check(not m.nonAsciiRe.IsMatch("us  ·  news  ·  720p"), "the separators alone take the short way")
    check(m.nonAsciiRe.IsMatch("us  ·  café") and m.nonAsciiRe.IsMatch("ş"), "accents don't")
end sub

' Stand-ins for the transfer under the real RangeGet: m.rangeCode is the reply's code, 0 for none.
function NewTransfer(url as String, headers as Object) as Object
    return { AsyncGetToFile: startsTransfer }
end function

function startsTransfer(path as String) as Boolean
    return true
end function

function AwaitTransfer(xfer as Object, ms as Integer) as Dynamic
    if m.rangeCode = 0 then return invalid
    return { code: m.rangeCode, GetResponseCode: replyCode }
end function

function replyCode() as Integer
    return m.code
end function

' A stream that couldn't be read isn't one that sends no titles.
sub checkFailedTitles()
    m.top = { control: "run", token: 7 }
    for each code in [0, 404, 503]
        m.rangeCode = code
        check(RealRangeGet("https://ex.org/s", {}) = invalid, "no good answer: " + code.ToStr())
    end for
    m.rangeCode = 200
    check(RealRangeGet("https://ex.org/s", {}) <> invalid, "an answer without a range is one")
    first = SongFile()
    m.top.token = 8
    check(SongFile() <> first, "the next question doesn't share the file of one that may still be ending")

    m.plainRequests = 0
    r = fetchAs("now_playing", "rtmp://ex.org/s", NewKeySet())
    check(r.ok and r.failed = true and r.items[0] = "", "a link that can't be read failed")
    r = fetchAs("now_playing", "https://ex.org/s", NewKeySet())
    check(r.ok and r.failed <> true and r.items[0] = "Demo", "a title read didn't")
    ' Through redirects without a whole address, two at most, then read over a range.
    m.redirectTo = "/live"
    r = fetchAs("now_playing", "http://ice.example:8000/a", NewKeySet())
    check(r.items[0] = "Demo" and m.plainRequests = 2 and m.rangeUrl = "http://ice.example:8000/live", "a relative redirect is followed")
    m.redirectTo = "rtmp://ice.example/a"
    r = fetchAs("now_playing", "http://ice.example/a", NewKeySet())
    check(r.failed = true, "a redirect that leads nowhere failed")
    m.redirectTo = ""
    r = fetchAs("now_playing", "http://ice.example/a", NewKeySet())
    check(r.ok and r.failed <> true and r.items[0] = "", "a stream that answered without a title didn't")
    m.redirectTo = invalid
    m.rangeFails = true
    r = fetchAs("now_playing", "https://ex.org/s", NewKeySet())
    check(r.ok and r.failed = true and r.items[0] = "", "a secure stream that didn't answer failed")
    m.rangeFails = false
    r = {}
    fill(r, "", "song", "", "")
    check(r.ok and r.failed <> true and r.items[0] = "", "nor did a stream without titles")
end sub
