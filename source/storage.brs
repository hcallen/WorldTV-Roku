' Persistent storage backed by Roku roRegistrySection (analogous to Android SharedPreferences).
' Note: Roku limits each channel's total registry to ~16 KB, so lists are kept compact.

function WtvReg() as Object
    return CreateObject("roRegistrySection", "WorldTV")
end function

' What each setting is when it was never changed: the one place for these values.
function SettingDefault(key as String) as Dynamic
    if m.settingDefaults = invalid
        m.settingDefaults = {
            lang: "auto", startMode: "last", opensWith: "menu", radioMode: "false", lastFull: "off", lastTvCountry: "US", lastRadioCountry: "US"
            sortOrder: "az", hideGeo: "off", hideFailed: "off", tvCategory: "any", radioGenre: "any", broadcastLang: "any"
            previewSound: "on", infoSecs: "5", skipBrokenZap: "on", stallSecs: "15", captions: "off", health: "off"
            autoUpdate: "on", updateChecked: "0", updateVersion: ""
        }
    end if
    return m.settingDefaults[key]
end function

' A setting's value, or its default.
function Setting(key as String) as String
    return LoadSetting(key, SettingDefault(key))
end function

' Settings are read from the registry once, then from memory (SafeRegWriteMany forgets one that is written).
function LoadSetting(key as String, defVal as String) as String
    if m.settingCache = invalid then m.settingCache = {}
    v = m.settingCache[key]
    if v = invalid
        v = ""
        reg = WtvReg()
        if reg.Exists("set_" + key)
            v = reg.Read("set_" + key)
            if v = invalid then v = ""
        end if
        m.settingCache[key] = v
    end if
    if v = "" then return defVal
    return v
end function

function SafeRegWrite(regKey as String, val as String) as Boolean
    return SafeRegWriteMany([[regKey, val]])
end function

' Writes [key, value] pairs with one flush. If a write or the flush fails, every key goes back to
' what it was (a failed flush may leave changed values in the pending registry).
function SafeRegWriteMany(pairs as Object) as Boolean
    reg = WtvReg()
    undo = []
    for each p in pairs
        if m.settingCache <> invalid and Left(p[0], 4) = "set_" then m.settingCache.Delete(Mid(p[0], 5))
        existed = reg.Exists(p[0])
        previous = ""
        if existed then previous = reg.Read(p[0])
        if not existed or previous <> p[1]
            undo.Push({ key: p[0], existed: existed, previous: previous })
            if not reg.Write(p[0], p[1])
                UndoRegWrites(reg, undo)
                return false
            end if
        end if
    end for
    if undo.Count() = 0 or reg.Flush() then return true
    UndoRegWrites(reg, undo)
    return false
end function

sub UndoRegWrites(reg as Object, undo as Object)
    for each u in undo
        if u.existed
            reg.Write(u.key, u.previous)
        else
            reg.Delete(u.key)
        end if
    end for
    reg.Flush()
end sub

function SaveSetting(key as String, val as String) as Boolean
    return SafeRegWrite("set_" + key, val)
end function

' What a registry key holds, parsed from JSON; invalid when it is missing or unreadable.
function ReadRegJson(regKey as String) as Dynamic
    reg = WtvReg()
    if not reg.Exists(regKey) then return invalid
    raw = reg.Read(regKey)
    if not hasText(raw) then return invalid
    return ParseJson(raw)
end function

function LoadChannelList(regKey as String) as Object
    parsed = ReadRegJson(regKey)
    if type(parsed) = "roArray"
        for each c in parsed
            ExpandChannel(c)
        end for
        return parsed
    end if
    return []
end function

sub ExpandChannel(c as Object)
    if c.id = invalid then c.id = c.url
    for each field in ["logo", "meta", "country", "group", "codec"]
        if c[field] = invalid then c[field] = ""
    end for
    CountryCodeFirst(c)
end sub

' Stations saved before 0.6 start their details with the directory's long country name ("The United States Of
' America"): the code instead, as stations have now, so they show the short name and the flag.
sub CountryCodeFirst(c as Object)
    if c.isRadio <> true or not IsStr(c.meta) or not IsStr(c.country) or Len(c.country) <> 2 then return
    parts = c.meta.Split(MetaSep())
    parts[0] = UCase(c.country)
    c.meta = parts.Join(MetaSep())
end sub

function CompactChannel(c as Object) as Object
    item = { name: c.name, url: c.url, isRadio: c.isRadio = true }
    if c.id <> invalid and c.id <> c.url then item.id = c.id
    for each field in ["logo", "meta", "country", "group", "codec"]
        if hasText(c[field]) then item[field] = c[field]
    end for
    CopyHeaders(c, item)
    if c.tied = true then item.tied = true
    return item
end function

function StoredList(list as Object) as String
    slim = []
    for each c in list
        slim.Push(CompactChannel(c))
    end for
    return FormatJson(slim)
end function

function SaveChannelList(regKey as String, list as Object) as Boolean
    ' Never discard a favorite or custom link to fit the registry.
    return SafeRegWrite(regKey, StoredList(list))
end function

function LoadLastChannel() as Object
    parsed = ReadRegJson("last_ch")
    if type(parsed) = "roAssociativeArray" and hasText(parsed.url)
        ExpandChannel(parsed)
        return parsed
    end if
    return invalid
end function

function SavePlayback(c as Object, recents as Object, stats as Object) as Boolean
    ' One flush for a successful tune. A full registry must not evict user lists.
    return SafeRegWriteMany([["stats_v1", FormatJson(stats)], ["last_ch", FormatJson(CompactChannel(c))], ["recents", StoredList(recents)]])
end function

' Streams that failed, newest last: at most 25, as many as are kept.
function NewFailed() as Object
    return { list: [], urls: NewKeySet() }
end function

function LoadFailed() as Object
    f = NewFailed()
    parsed = ReadRegJson("failed_urls")
    if type(parsed) = "roArray"
        for each u in parsed
            if IsStr(u) then MarkFailed(f, u, true)
        end for
    end if
    return f
end function

' Marks a stream as failed or working again; returns whether that changed anything.
function MarkFailed(f as Object, url as String, failed as Boolean) as Boolean
    if f.urls.DoesExist(url) = failed then return false
    if failed
        f.list.Push(url)
        f.urls[url] = true
        if f.list.Count() > 25 then f.urls.Delete(f.list.Shift())
    else
        f.urls.Delete(url)
        for i = 0 to f.list.Count() - 1
            if f.list[i] = url
                f.list.Delete(i)
                exit for
            end if
        end for
    end if
    return true
end function

function SaveFailed(f as Object) as Boolean
    return SafeRegWrite("failed_urls", FormatJson(f.list))
end function

' Stats with nothing counted yet.
function NewStats() as Object
    return { tvMins: 0, radioMins: 0, countries: NewKeySet(), top: [], more: [] }
end function

function LoadStats() as Object
    parsed = ReadRegJson("stats_v1")
    if type(parsed) <> "roAssociativeArray" then return NewStats()
    if parsed.tvMins = invalid then parsed.tvMins = 0
    if parsed.radioMins = invalid then parsed.radioMins = 0
    if type(parsed.countries) <> "roAssociativeArray"
        parsed.countries = NewKeySet()
    else
        cs = NewKeySet()
        for each k in parsed.countries
            cs[UCase(k)] = true
        end for
        parsed.countries = cs
    end if
    parsed.top = MergeStatKeys(parsed.top)
    parsed.more = MergeStatKeys(parsed.more, parsed.top)
    parsed.top.SortBy("plays", "r")
    return parsed
end function

' Stats saved per stream before channels were grouped ("tv:CBS.us@KBZK") count for the channel.
function MergeStatKeys(list as Dynamic, ranked = invalid as Dynamic) as Object
    out = []
    if type(list) <> "roArray" then return out
    byKey = NewKeySet()
    if ranked <> invalid
        for each entry in ranked
            byKey[entry.key] = entry
        end for
    end if
    for each t in list
        if type(t) = "roAssociativeArray" and t.key <> invalid
            if Left(t.key, 3) = "tv:" then t.key = "tv:" + FeedlessId(Mid(t.key, 4))
            if t.plays = invalid then t.plays = 0
            CountryCodeFirst(t)
            if byKey.DoesExist(t.key)
                entry = byKey[t.key]
                entry.plays = entry.plays + t.plays
            else
                byKey[t.key] = t
                out.Push(t)
            end if
        end if
    end for
    return out
end function

function SaveStats(stats as Object) as Boolean
    return SafeRegWrite("stats_v1", FormatJson(stats))
end function

sub RecordChannelPlay(stats as Object, c as Object)
    if stats = invalid or c = invalid or not hasText(c.url) then return
    if c.country <> invalid and Len(c.country) = 2
        stats.countries[UCase(c.country)] = true
    end if
    k = ChannelKey(c)
    found = false
    for each t in stats.top
        if t.key = k
            t.plays = t.plays + 1
            t.name = c.name
            t.url = c.url
            t.meta = c.meta
            t.logo = c.logo
            ReplaceHeaders(c, t)
            found = true
            exit for
        end if
    end for
    if not found
        codecVal = ""
        if c.codec <> invalid then codecVal = c.codec
        ' Plays from before it made the list.
        if stats.more = invalid then stats.more = []
        plays = 1
        for i = 0 to stats.more.Count() - 1
            if stats.more[i].key = k
                plays = stats.more[i].plays + 1
                stats.more.Delete(i)
                exit for
            end if
        end for
        entry = {
            key: k
            id: c.id
            name: c.name
            url: c.url
            logo: c.logo
            meta: c.meta
            country: c.country
            codec: codecVal
            isRadio: c.isRadio = true
            plays: plays
        }
        CopyHeaders(c, entry)
        stats.top.Push(entry)
    end if
    stats.top.SortBy("plays", "r")
    if stats.top.Count() > 10
        ' Keep counting what isn't in the top 10, with only its key to save space.
        out = stats.top.Pop()
        stats.more.Push({ key: out.key, plays: out.plays })
        if stats.more.Count() > 30
            least = 0
            for i = 1 to stats.more.Count() - 2
                if stats.more[i].plays < stats.more[least].plays then least = i
            end for
            stats.more.Delete(least)
        end if
    end if
end sub

function ChannelKey(c as Object) as String
    if c = invalid then return ""
    prefix = "tv:"
    if c.isRadio = true then prefix = "radio:"
    if hasText(c.id)
        if c.isRadio = true then return prefix + c.id
        return prefix + FeedlessId(c.id)
    end if
    if hasText(c.url) then return prefix + c.url
    return ""
end function

function FavoriteIndex(favs as Object) as Object
    keys = NewKeySet()
    for each c in favs
        keys[ChannelKey(c)] = true
    end for
    return keys
end function

' The list without the channel that has this key.
function WithoutKey(list as Object, k as String) as Object
    out = []
    for each c in list
        if ChannelKey(c) <> k then out.Push(c)
    end for
    return out
end function

' The same favorite: a channel, or one stream of a channel with several ("tied": each of them can be one).
function SameFavorite(f as Object, c as Object) as Boolean
    if ChannelKey(f) <> ChannelKey(c) or (f.tied = true) <> (c.tied = true) then return false
    return c.tied <> true or f.url = c.url
end function

function FavoriteIn(favs as Object, c as Object) as Boolean
    for each f in favs
        if SameFavorite(f, c) then return true
    end for
    return false
end function

' Adds the favorite, or removes it when it is one. A stream added replaces its channel saved whole (before
' streams could be saved), and leaves the channel's other streams saved.
function ToggleFavoriteList(favs as Object, c as Object) as Object
    removed = FavoriteIn(favs, c)
    k = ChannelKey(c)
    out = []
    for each f in favs
        keep = not SameFavorite(f, c)
        if keep and not removed and c.tied = true and f.tied <> true and ChannelKey(f) = k then keep = false
        if keep then out.Push(f)
    end for
    if not removed then out.Unshift(c)
    if not SaveChannelList("favorites", out) then return invalid
    return { list: out, added: not removed }
end function

function AddRecentList(recents as Object, c as Object) as Object
    k = ChannelKey(c)
    out = [c]
    for each r in recents
        if ChannelKey(r) <> k and out.Count() < 12
            out.Push(r)
        end if
    end for
    return out
end function
