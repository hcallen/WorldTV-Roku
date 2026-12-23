' Small helpers shared by the scene and the fetch task.

' An empty set of keys that tells upper and lower case apart (URLs, ids).
function NewKeySet() as Object
    keys = {}
    keys.SetModeCaseSensitive()
    return keys
end function

' A TV channel's id without its feed ("CBS.us@KBZK" -> "CBS.us"): the streams of one channel share it.
function FeedlessId(id as String) as String
    if Instr(1, id, "://") > 0 then return id
    at = Instr(1, id, "@")
    if at > 1 then return Left(id, at - 1)
    return id
end function

' The country an iptv-org id ends in ("CNN.us@HD": "US"), as ISO writes it; "" for an id that names none.
function IdCountry(id as String) as String
    id = FeedlessId(id)
    dot = id.Split(".")
    if Instr(1, id, "://") > 0 or dot.Count() < 2 or Len(dot.Peek()) <> 2 then return ""
    return IsoCountry(dot.Peek())
end function

' A TV channel's country by its iptv-org id; "" for a station, an own channel ("custom:…") and an id that names none.
function TvIdCountry(c as Object) as String
    if c.isRadio = true or not IsStr(c.id) or Left(c.id, 7) = "custom:" then return ""
    return IdCountry(c.id)
end function

' One of two values, by a condition.
function iifStr(cond as Boolean, a as String, b as String) as String
    if cond then return a
    return b
end function

function iifInt(cond as Boolean, a as Integer, b as Integer) as Integer
    if cond then return a
    return b
end function

function iifFloat(cond as Boolean, a as Float, b as Float) as Float
    if cond then return a
    return b
end function

' Seconds since 1970 (shared by the scene and its fetch tasks).
function nowEpoch() as Integer
    dt = CreateObject("roDateTime")
    return dt.AsSeconds()
end function

' Today where the Roku is, as a day number: one more each midnight there, also across months and years.
function LocalDay() as Integer
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    return dt.AsSeconds() \ 86400
end function

' Between kinds of information in a line ("United States  ·  Music  ·  720p"). Channel details are stored with it
' (FetchTask) and read back by it (LocMeta, metaFlag), so it is written only here.
function MetaSep() as String
    return "  ·  "
end function

' Between several values of one kind ("Music / Travel"): stored in channel details and categories, and split by it.
function ValueSep() as String
    return " / "
end function

' Between a station search and the country it keeps to ("jazz" + SearchSep() + "US"): a search has no line breaks.
function SearchSep() as String
    return Chr(10)
end function

' Several values of one kind, split: by " / ", or by ", " as in channels saved before.
function SplitValues(s as String) as Object
    return s.Replace(", ", ValueSep()).Split(ValueSep())
end function

' A country code as ISO writes it: iptv-org lists the United Kingdom as UK, ISO and radio-browser as GB.
function IsoCountry(code as String) as String
    c = UCase(code)
    if c = "UK" then return "GB"
    return c
end function

' Whether a value is a string (one from ParseJson or a literal: the two types the Roku gives them).
function IsStr(v as Dynamic) as Boolean
    t = type(v)
    return t = "roString" or t = "String"
end function

' A name as search, A-Z and the letter jumps compare it: trimmed, lower case, common accents dropped.
function FoldSearchText(s as String) as String
    if s = invalid then return ""
    ' Most names are plain ASCII, and most details too but for MetaSep()'s dot: one regex test spares the 34
    ' replacements below.
    if m.nonAsciiRe = invalid then m.nonAsciiRe = CreateObject("roRegex", "[^\x00-\x7F" + MetaSep().Trim() + "]", "")
    t = LCase(s.Trim())
    if not m.nonAsciiRe.IsMatch(t) then return t
    ' Common accented Latin letters -> ASCII
    t = t.Replace("á", "a").Replace("à", "a").Replace("â", "a").Replace("ä", "a").Replace("ã", "a").Replace("å", "a")
    t = t.Replace("é", "e").Replace("è", "e").Replace("ê", "e").Replace("ë", "e")
    t = t.Replace("í", "i").Replace("ì", "i").Replace("î", "i").Replace("ï", "i")
    t = t.Replace("ó", "o").Replace("ò", "o").Replace("ô", "o").Replace("ö", "o").Replace("õ", "o").Replace("ø", "o")
    t = t.Replace("ú", "u").Replace("ù", "u").Replace("û", "u").Replace("ü", "u")
    t = t.Replace("ñ", "n").Replace("ç", "c").Replace("ý", "y").Replace("ÿ", "y")
    t = t.Replace("ş", "s").Replace("ğ", "g").Replace("ı", "i").Replace("č", "c").Replace("ž", "z").Replace("š", "s")
    return t
end function

' The A-Z group of a picker row: the first letter of its title (or name) without accents, worked out once per row.
function letterOf(item as Object) as String
    if item.letter = invalid
        ' A channel or station has its name folded already (searchName, from the fetch task).
        nm = item.searchName
        if nm = invalid
            nm = item.title
            if nm = invalid or nm = "" then nm = item.name
            if nm <> invalid then nm = FoldSearchText(nm)
        end if
        item.letter = ""
        if nm <> invalid then item.letter = UCase(Left(nm, 1))
        ' Names starting with a digit or a sign are one group, "#", so a held key doesn't stop at every number.
        if item.letter = "" or (Asc(item.letter) < 128 and (item.letter < "A" or item.letter > "Z")) then item.letter = "#"
    end if
    return item.letter
end function

' Items sorted A-Z by their name field as the letter jump reads names: accents folded, case ignored; the same
' names stay in the order they came.
function SortedByName(items as Object, field as String) as Object
    ' Channels and stations come with their names folded (searchName); a list already in order (iptv-org's) is
    ' kept as it is.
    names = []
    inOrder = true
    for i = 0 to items.Count() - 1
        k = invalid
        if field = "name" then k = items[i].searchName
        if k = invalid
            nm = items[i][field]
            if nm = invalid then nm = ""
            k = FoldSearchText(nm)
        end if
        if inOrder and i > 0 then inOrder = (names[i - 1] <= k)
        names.Push(k)
    end for
    if inOrder then return items
    keyed = []
    for i = 0 to items.Count() - 1
        ' Its place in four letters (A-Z, any number of rows a Roku can list), after a character lower than any in a
        ' name: "ESPN" comes before "ESPN 2", as the test above has it.
        at = Chr(65 + Int(i / 17576) mod 26) + Chr(65 + Int(i / 676) mod 26) + Chr(65 + Int(i / 26) mod 26) + Chr(65 + i mod 26)
        keyed.Push({ k: names[i] + Chr(1) + at, it: items[i] })
    end for
    keyed.SortBy("k")
    out = []
    for each w in keyed
        out.Push(w.it)
    end for
    return out
end function

' Puts headers ({name: value}) on a transfer or a player's agent: the scene's streams and the task's downloads.
sub AddHeaders(target as Object, headers as Object)
    for each name in headers
        target.AddHeader(name, headers[name])
    end for
end sub

' The browser and website a stream asks for, when it does.
sub CopyHeaders(src as Object, dst as Object)
    if hasText(src.userAgent) then dst.userAgent = src.userAgent
    if hasText(src.referrer) then dst.referrer = src.referrer
end sub

' dst asks for what src asks for, and nothing it asked for before (src can be dst itself).
sub ReplaceHeaders(src as Object, dst as Object)
    headers = {}
    CopyHeaders(src, headers)
    ' Lower case, as every name set with a dot: what ParseJson gave tells the case apart.
    dst.Delete("useragent")
    dst.Delete("referrer")
    CopyHeaders(headers, dst)
end sub

' x rounded to this many decimals, all of them shown ("3.5" from 3.47 with 1, "2.60" from 2.6 with 2).
function DecimalText(x as Dynamic, places as Integer) as String
    scale = 1
    for i = 1 to places
        scale = scale * 10
    end for
    n = Int(x * scale + 0.5)
    frac = (n mod scale).ToStr()
    while Len(frac) < places
        frac = "0" + frac
    end while
    return (n \ scale).ToStr() + "." + frac
end function

' Bits a second as Mbps with two decimals ("4.20 Mbps"): stream health and the qualities to choose.
function mbpsText(bps as Dynamic) as String
    return DecimalText(bps / 1000000.0, 2) + " Mbps"
end function

' "07" from 7: clock times.
function Pad2(n as Integer) as String
    if n < 10 then return "0" + n.ToStr()
    return n.ToStr()
end function

' A text that is there: neither missing nor empty.
function hasText(s as Dynamic) as Boolean
    return s <> invalid and s <> ""
end function

' Shows an icon or flag when there is one (loaded again only when it changed); returns whether there is.
function showIcon(icon as Object, url as Dynamic) as Boolean
    has = hasText(url)
    if has and icon.uri <> url then icon.uri = url
    icon.visible = has
    return has
end function

' A channel's details: "country · category · (quality or its streams) · Region-locked", each when known.
function M3uMeta(country as String, group as String, middle as Object, geo as Boolean) as String
    parts = []
    if country <> "" then parts.Push(country)
    if group <> "" then parts.Push(group)
    parts.Append(middle)
    if geo then parts.Push("Region-locked")
    return parts.Join(MetaSep())
end function
