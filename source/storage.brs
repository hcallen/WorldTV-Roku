' Persistent storage backed by Roku roRegistrySection (analogous to Android SharedPreferences).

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
    maxKeep = 60
    if regKey = "recents" then maxKeep = 20
    slim = []
    for each c in list
        if slim.Count() >= maxKeep then exit for
        if type(c) = "roAssociativeArray" and c.url <> invalid and c.url <> ""
            codecVal = ""
            if c.codec <> invalid then codecVal = c.codec
            slim.Push({
                id: c.id
                name: c.name
                url: c.url
                logo: c.logo
                meta: c.meta
                country: c.country
                codec: codecVal
                isRadio: c.isRadio = true
            })
        end if
    end for
    reg = WtvReg()
    reg.Write(regKey, FormatJson(slim))
    reg.Flush()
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
        if ChannelKey(r) <> k and out.Count() < 20
            out.Push(r)
        end if
    end for
    SaveChannelList("recents", out)
    return out
end function
