sub Main()
    items = []
    for i = 1 to 40
        items.Push({ id: i.ToStr(), name: "Station", url: "https://example.org/" + i.ToStr(), isRadio: false })
    end for
    restored = ParseJson(StoredList(items))
    check(restored.Count() = 40, "saved lists retain all entries")
    check(ChannelKey(restored[39]) = "tv:40", "preserve channel identity")
    ExpandChannel(restored[0])
    check(restored[0].meta = "", "expand missing fields")
    index = FavoriteIndex(items)
    check(index.DoesExist("tv:40"), "favorite index")
    m.registry = { data: {}, full: false, fail: false, flushes: 0, exists: regExists, read: regRead, write: regWrite, flush: regFlush }
    check(SaveChannelList("favorites", items), "save favorites")
    check(LoadChannelList("favorites").Count() = 40, "favorite round trip")
    check(SaveChannelList("customs", items), "save custom links")
    check(LoadChannelList("customs").Count() = 40, "custom round trip")
    m.registry.full = true
    check(ToggleFavoriteList(items, items[0]) = invalid, "quota error returned")
    m.registry.full = false
    m.registry.fail = true
    check(not SaveChannelList("customs", []), "flush error returned")
    m.registry.fail = false
    check(LoadChannelList("customs").Count() = 40, "rollback failed write")

    m.stats = { tvMins: 0, radioMins: 0, countries: {}, top: [] }
    m.current = restored[0]
    m.failedUrls = {}
    m.recents = []
    m.sleepEnded = false
    m.playRecorded = false
    m.playerStatus = {}
    before = m.registry.flushes
    handlePlayerState("playing")
    handlePlayerState("buffering")
    handlePlayerState("playing")
    check(m.stats.top[0].plays = 1, "one play per tune")
    check(m.registry.flushes = before + 1, "one playback flush")
    check(LoadLastChannel().url = m.current.url, "resume channel")

    m.markedKey = "tv:2"
    m.favoriteKeys = index
    m.rowIndex = { "tv:1": [{}, {}], "tv:2": [{}], "tv:3": [{}] }
    refreshPlayingMarker()
    check(m.rowIndex["tv:1"][1].shortDescriptionLine2 = "fav|play", "duplicate row markers")
    check(m.rowIndex["tv:2"][0].shortDescriptionLine2 = "fav", "previous marker")
    check(m.rowIndex["tv:3"][0].shortDescriptionLine2 = invalid, "unrelated row untouched")

    check(matchesRandomGroup({isRadio: true, tags: "news,rock,jazz"}, "jazz"), "secondary genre")
    check(not matchesRandomGroup({isRadio: false, group: "Movies, News"}, "sports"), "TV group exclusion")
    check(SaveSetting("randomTvCategory", "sports"), "category setting")
    m.rawCountryItems = [items[0]]
    m.listToken = 3
    m.randomToken = 4
    m.picked = []
    m.directoryCache = []
    pool = [{group: "Movies", url: "a"}, {group: "Sports, News", url: "b"}, {group: "Sports", url: "c"}]
    res = { token: 4, requestType: "tv_country", param: "CA", ok: true, items: pool }
    acceptResult(res, false)
    check(m.rawCountryItems[0].url = items[0].url, "random leaves country intact")
    check(m.directoryCache.Count() = 1, "cache directory")
    playRandomFromList(m.playlist)
    check(m.picked.Count() = 2 and m.picked[0] <> m.picked[1], "retry without replacement")
    check(m.picked[0] <> "a" and m.picked[1] <> "a", "country and category together")

    m.sleepTimer = {}
    m.videoPlayer = {}
    m.audioPlayer = {}
    m.sleepEndEpoch = 99
    m.randomToken = 5
    res.token = 5
    onSleepTick()
    acceptResult(res, false)
    check(m.picked.Count() = 2 and m.sleepEnded, "sleep rejects late random result")
    m.fetchToken = 6
    m.randomToken = 6
    res.token = 6
    cancelListFetch()
    acceptResult(res, false)
    check(m.picked.Count() = 2 and not m.randomMode, "search cancels random")
    m.langToken = 8
    m.tvLangUrls = { active: true }
    acceptResult({ token: 7, requestType: "tv_lang_index", items: [], ok: true }, false)
    check(m.tvLangUrls.active = true, "ignore stale language")
    print "Checks passed"
end sub

sub check(condition as Boolean, label as String)
    if not condition
        print "FAILED " + label
        stop
    end if
end sub

function regExists(k as String) as Boolean
    return m.data.DoesExist(k)
end function

function regRead(k as String) as String
    return m.data[k]
end function

function regWrite(k as String, v as String) as Boolean
    if m.full then return false
    m.data[k] = v
    return true
end function

function regFlush() as Boolean
    m.flushes = m.flushes + 1
    return not m.fail
end function

sub showToast(text as String)
    m.message = text
end sub

function Loc(text as String) as String
    return text
end function

function nowEpoch() as Integer
    return 100
end function

function filterChannels(items as Object, req as String) as Object
    return items
end function

sub playChannel(items as Object, idx as Integer, full as Boolean, randomPick as Boolean)
    m.picked.Push(items[idx].url)
    m.playlist = items
end sub
