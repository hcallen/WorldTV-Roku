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

sub SaveSetting(key as String, val as String)
    reg = WtvReg()
    reg.Write("set_" + key, val)
    reg.Flush()
end sub

function LoadChannelList(regKey as String) as Object
    reg = WtvReg()
    if not reg.Exists(regKey) then return []
    raw = reg.Read(regKey)
    if raw = invalid or raw = "" then return []
    parsed = ParseJson(raw)
    if type(parsed) = "roArray" then return parsed
    return []
end function

sub SaveChannelList(regKey as String, list as Object)
    maxKeep = 45
    if regKey = "recents" then maxKeep = 18
    if regKey = "customs" then maxKeep = 30
    slim = []
    for each c in list
        if slim.Count() >= maxKeep then exit for
        if type(c) = "roAssociativeArray" and c.url <> invalid and c.url <> ""
            codecVal = ""
            if c.codec <> invalid then codecVal = c.codec
            grpVal = ""
            if c.group <> invalid then grpVal = c.group
            slim.Push({
                id: c.id
                name: c.name
                url: c.url
                logo: c.logo
                meta: c.meta
                country: c.country
                group: grpVal
                codec: codecVal
                isRadio: c.isRadio = true
            })
        end if
    end for
    reg = WtvReg()
    reg.Write(regKey, FormatJson(slim))
    reg.Flush()
end sub

function LoadLastChannel() as Object
    reg = WtvReg()
    if not reg.Exists("last_ch") then return invalid
    raw = reg.Read("last_ch")
    if raw = invalid or raw = "" then return invalid
    parsed = ParseJson(raw)
    if type(parsed) = "roAssociativeArray" and parsed.url <> invalid and parsed.url <> "" then return parsed
    return invalid
end function

sub SaveLastChannel(c as Object)
    if c = invalid or c.url = invalid or c.url = "" then return
    codecVal = ""
    if c.codec <> invalid then codecVal = c.codec
    slim = {
        id: c.id
        name: c.name
        url: c.url
        logo: c.logo
        meta: c.meta
        country: c.country
        codec: codecVal
        isRadio: c.isRadio = true
    }
    reg = WtvReg()
    reg.Write("last_ch", FormatJson(slim))
    reg.Flush()
end sub

function LoadFailedUrls() as Object
    reg = WtvReg()
    if not reg.Exists("failed_urls") then return {}
    raw = reg.Read("failed_urls")
    if raw = invalid or raw = "" then return {}
    parsed = ParseJson(raw)
    out = {}
    if type(parsed) = "roArray"
        for each u in parsed
            if type(u) = "roString" or type(u) = "String" then out[u] = true
        end for
    end if
    return out
end function

sub SaveFailedUrls(map as Object)
    arr = []
    for each u in map
        arr.Push(u)
        if arr.Count() >= 40 then exit for
    end for
    reg = WtvReg()
    reg.Write("failed_urls", FormatJson(arr))
    reg.Flush()
end sub

function LoadStats() as Object
    def = { tvMins: 0, radioMins: 0, countries: {}, top: [] }
    reg = WtvReg()
    if not reg.Exists("stats_v1") then return def
    raw = reg.Read("stats_v1")
    if raw = invalid or raw = "" then return def
    parsed = ParseJson(raw)
    if type(parsed) <> "roAssociativeArray" then return def
    if parsed.tvMins = invalid then parsed.tvMins = 0
    if parsed.radioMins = invalid then parsed.radioMins = 0
    if type(parsed.countries) <> "roAssociativeArray" then parsed.countries = {}
    if type(parsed.top) <> "roArray" then parsed.top = []
    return parsed
end function

sub SaveStats(stats as Object)
    ' Trim top list to 12 most-played entries to keep registry compact
    if type(stats.top) = "roArray" and stats.top.Count() > 12
        stats.top.SortBy("plays", "r")
        trimmed = []
        for i = 0 to 11
            trimmed.Push(stats.top[i])
        end for
        stats.top = trimmed
    end if
    reg = WtvReg()
    reg.Write("stats_v1", FormatJson(stats))
    reg.Flush()
end sub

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
            found = true
            exit for
        end if
    end for
    if not found
        codecVal = ""
        if c.codec <> invalid then codecVal = c.codec
        stats.top.Push({
            key: k
            id: c.id
            name: c.name
            url: c.url
            logo: c.logo
            meta: c.meta
            country: c.country
            codec: codecVal
            isRadio: c.isRadio = true
            plays: 1
        })
    end if
    stats.top.SortBy("plays", "r")
    SaveStats(stats)
end sub

function ChannelKey(c as Object) as String
    if c = invalid then return ""
    prefix = "tv:"
    if c.isRadio = true then prefix = "radio:"
    if c.id <> invalid and c.id <> "" then return prefix + c.id
    return prefix + c.url
end function

function IsFavorite(favs as Object, c as Object) as Boolean
    if c = invalid then return false
    k = ChannelKey(c)
    for each f in favs
        if ChannelKey(f) = k then return true
    end for
    return false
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
    SaveChannelList("favorites", out)
    return { list: out, added: not removed }
end function

function AddRecentList(recents as Object, c as Object) as Object
    k = ChannelKey(c)
    out = [c]
    for each r in recents
        if ChannelKey(r) <> k and out.Count() < 18
            out.Push(r)
        end if
    end for
    SaveChannelList("recents", out)
    return out
end function
