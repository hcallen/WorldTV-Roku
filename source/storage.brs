' Persistent storage backed by Roku roRegistrySection (analogous to Android SharedPreferences).
' Note: Roku limits each channel's total registry to ~16 KB, so lists are kept compact.

function WtvReg() as Object
    return CreateObject("roRegistrySection", "WorldTV")
end function

function LoadSetting(key as String, defVal as String) as String
    reg = WtvReg()
    if reg.Exists("set_" + key)
        v = reg.Read("set_" + key)
        if v <> invalid and v <> "" then return v
    end if
    return defVal
end function

function SafeRegWrite(regKey as String, val as String) as Boolean
    reg = WtvReg()
    existed = reg.Exists(regKey)
    if existed
        previous = reg.Read(regKey)
        if previous = val then return true
    end if
    if not reg.Write(regKey, val) then return false
    if reg.Flush() then return true
    ' A failed flush may leave the changed value in the pending registry.
    if existed
        reg.Write(regKey, previous)
    else
        reg.Delete(regKey)
    end if
    reg.Flush()
    return false
end function

function SaveSetting(key as String, val as String) as Boolean
    return SafeRegWrite("set_" + key, val)
end function

function LoadChannelList(regKey as String) as Object
    reg = WtvReg()
    if not reg.Exists(regKey) then return []
    raw = reg.Read(regKey)
    if raw = invalid or raw = "" then return []
    parsed = ParseJson(raw)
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
end sub

function CompactChannel(c as Object) as Object
    item = { name: c.name, url: c.url, isRadio: c.isRadio = true }
    if c.id <> invalid and c.id <> c.url then item.id = c.id
    for each field in ["logo", "meta", "country", "group", "codec"]
        if c[field] <> invalid and c[field] <> "" then item[field] = c[field]
    end for
    CopyHeaders(c, item)
    return item
end function

' The browser and website a stream asks for, when it does.
sub CopyHeaders(src as Object, dst as Object)
    if src.userAgent <> invalid and src.userAgent <> "" then dst.userAgent = src.userAgent
    if src.referrer <> invalid and src.referrer <> "" then dst.referrer = src.referrer
end sub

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
    reg = WtvReg()
    if not reg.Exists("last_ch") then return invalid
    raw = reg.Read("last_ch")
    if raw = invalid or raw = "" then return invalid
    parsed = ParseJson(raw)
    if type(parsed) = "roAssociativeArray" and parsed.url <> invalid and parsed.url <> ""
        ExpandChannel(parsed)
        return parsed
    end if
    return invalid
end function

function SavePlayback(c as Object, recents as Object, stats as Object) as Boolean
    ' One flush for a successful tune. A full registry must not evict user lists.
    reg = WtvReg()
    saved = reg.Write("stats_v1", FormatJson(stats))
    if not reg.Write("last_ch", FormatJson(CompactChannel(c))) then saved = false
    if not reg.Write("recents", StoredList(recents)) then saved = false
    if not reg.Flush() then return false
    return saved
end function

function LoadFailedUrls() as Object
    out = {}
    out.SetModeCaseSensitive()
    reg = WtvReg()
    if not reg.Exists("failed_urls") then return out
    raw = reg.Read("failed_urls")
    if raw = invalid or raw = "" then return out
    parsed = ParseJson(raw)
    if type(parsed) = "roArray"
        for each u in parsed
            if type(u) = "roString" or type(u) = "String" then out[u] = true
        end for
    end if
    return out
end function

function SaveFailedUrls(map as Object) as Boolean
    arr = []
    for each u in map
        arr.Push(u)
        if arr.Count() >= 25 then exit for
    end for
    return SafeRegWrite("failed_urls", FormatJson(arr))
end function

function LoadStats() as Object
    defCountries = {}
    defCountries.SetModeCaseSensitive()
    def = { tvMins: 0, radioMins: 0, countries: defCountries, top: [], more: [] }
    reg = WtvReg()
    if not reg.Exists("stats_v1") then return def
    raw = reg.Read("stats_v1")
    if raw = invalid or raw = "" then return def
    parsed = ParseJson(raw)
    if type(parsed) <> "roAssociativeArray" then return def
    if parsed.tvMins = invalid then parsed.tvMins = 0
    if parsed.radioMins = invalid then parsed.radioMins = 0
    if type(parsed.countries) <> "roAssociativeArray"
        parsed.countries = defCountries
    else
        cs = {}
        cs.SetModeCaseSensitive()
        for each k in parsed.countries
            cs[UCase(k)] = true
        end for
        parsed.countries = cs
    end if
    if type(parsed.top) <> "roArray" then parsed.top = []
    if type(parsed.more) <> "roArray" then parsed.more = []
    return parsed
end function

function SaveStats(stats as Object) as Boolean
    return SafeRegWrite("stats_v1", FormatJson(stats))
end function

sub RecordChannelPlay(stats as Object, c as Object)
    if stats = invalid or c = invalid or c.url = invalid or c.url = "" then return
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
            t.Delete("userAgent")
            t.Delete("referrer")
            CopyHeaders(c, t)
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
    if c.id <> invalid and c.id <> "" then return prefix + c.id
    if c.url <> invalid and c.url <> "" then return prefix + c.url
    return ""
end function

function FavoriteIndex(favs as Object) as Object
    keys = {}
    keys.SetModeCaseSensitive()
    for each c in favs
        keys[ChannelKey(c)] = true
    end for
    return keys
end function

function ToggleFavoriteList(favs as Object, c as Object) as Object
    k = ChannelKey(c)
    out = []
    removed = false
    for each f in favs
        if ChannelKey(f) = k
            removed = true
        else
            out.Push(f)
        end if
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
