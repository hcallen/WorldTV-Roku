' Country search, alias matching, accent folding, and A-Z letter jumping.


function CountryAliases() as Object
    return {
        "usa": "US"
        "u.s.a": "US"
        "u.s.": "US"
        "america": "US"
        "united states of america": "US"
        "uk": "GB"
        "u.k.": "GB"
        "britain": "GB"
        "great britain": "GB"
        "england": "GB"
        "scotland": "GB"
        "wales": "GB"
        "holland": "NL"
        "turkey": "TR"
        "turkiye": "TR"
        "czech republic": "CZ"
        "czechia": "CZ"
        "south korea": "KR"
        "korea": "KR"
        "north korea": "KP"
        "russia": "RU"
        "uae": "AE"
        "emirates": "AE"
        "dubai": "AE"
        "deutschland": "DE"
        "espana": "ES"
        "brasil": "BR"
        "italia": "IT"
        "nippon": "JP"
        "nihon": "JP"
        "mexico": "MX"
        "canada": "CA"
        "aussie": "AU"
        "nz": "NZ"
        "hk": "HK"
        "taiwan": "TW"
        "ivory coast": "CI"
        "swaziland": "SZ"
        "burma": "MM"
        "persia": "IR"
    }
end function

function SearchCountries(countries as Object, query as String) as Object
    out = []
    if countries = invalid or countries.Count() = 0 then return out
    q = FoldSearchText(query)
    if q = "" then return out

    aliases = CountryAliases()
    aliasCode = ""
    if aliases.DoesExist(q) then aliasCode = aliases[q]

    ' Countries with another name that contains the search (worked out once, not per country)
    aliasHits = []
    for each ak in aliases
        if Instr(1, ak, q) > 0 then aliasHits.Push(aliases[ak])
    end for

    exact = []
    starts = []
    contains = []
    seen = {}

    for each c in countries
        code = UCase(c.code)
        matched = 0
        if not seen.DoesExist(code) then matched = countryMatch(c.name, code, q, aliasCode, aliasHits)

        if matched > 0
            seen[code] = true
            if matched = 1
                exact.Push(c)
            else if matched = 2
                starts.Push(c)
            else
                contains.Push(c)
            end if
        end if
    end for

    for each c in exact
        out.Push(c)
    end for
    for each c in starts
        out.Push(c)
    end for
    for each c in contains
        out.Push(c)
    end for
    return out
end function

' How well a country fits a folded search: 1 exact (code, name or alias), 2 its name or another name starts with it, 3 its name contains it, 0 not at all.
function countryMatch(name as String, code as String, q as String, aliasCode as String, aliasHits as Object) as Integer
    if code = UCase(q) or sameCountry(code, aliasCode) then return 1
    cname = FoldSearchText(name)
    if cname = q then return 1
    if Left(cname, Len(q)) = q then return 2
    if Instr(1, cname, q) > 0 then return 3
    for each ac in aliasHits
        if sameCountry(code, ac) then return 2
    end for
    return 0
end function

' Whether a country code is the one an alias stands for (iptv-org lists Britain as UK, ISO as GB).
function sameCountry(code as String, aliasCode as String) as Boolean
    return aliasCode <> "" and IsoCountry(code) = aliasCode
end function



' Where a list's A-Z part starts: from there on the rows go by first letter ("#" rows, digits and signs, fit
' anywhere). Rows above it (what you play most) are one stop for the letter jump, "*". A list mostly not in
' A-Z order (a ranking) has none: the row count. floor: rows that are always above it (All countries).
function AlphaStart(items as Object, floor = 0 as Integer) as Integer
    n = items.Count()
    start = floor
    lo = ""
    for i = n - 1 to floor step -1
        l = letterOf(items[i])
        if l <> "#"
            if lo <> "" and l > lo
                start = i + 1
                exit for
            end if
            lo = l
        end if
    end for
    if n - start < start - floor then return n
    return start
end function

' The letter shown for a row while jumping: "*" above the A-Z part.
function RunLetter(items as Object, idx as Integer, minIdx as Integer) as String
    if idx < minIdx or idx >= items.Count() then return "*"
    return letterOf(items[idx])
end function

function JumpByLetterIndex(items as Object, curIdx as Integer, delta as Integer, minIdx = 0 as Integer) as Integer
    n = items.Count()
    if n <= minIdx then return curIdx
    ' From the rows above the letters, the first letter is next.
    if curIdx < minIdx and delta > 0 then return minIdx
    if curIdx < minIdx then curIdx = minIdx
    curLetter = ""
    if curIdx < n then curLetter = letterOf(items[curIdx])

    if delta > 0
        for i = curIdx + 1 to n - 1
            ltr = letterOf(items[i])
            if ltr <> "" and ltr <> curLetter then return i
        end for
        return minIdx
    end if

    ' First move back to the start of the previous letter group
    prevLetter = ""
    foundIdx = -1
    for i = curIdx - 1 to minIdx step -1
        ltr = letterOf(items[i])
        if prevLetter = ""
            if ltr <> "" and ltr <> curLetter
                prevLetter = ltr
                foundIdx = i
            end if
        else if ltr = prevLetter
            foundIdx = i
        else
            exit for
        end if
    end for
    if foundIdx >= minIdx then return foundIdx
    ' Wrap to first item of the last letter group
    lastLtr = letterOf(items[n - 1])
    firstOfLast = n - 1
    for i = n - 2 to minIdx step -1
        if letterOf(items[i]) <> lastLtr then exit for
        firstOfLast = i
    end for
    return firstOfLast
end function

' The flag image bundled for a country code, or "" when there is none. iptv-org writes the United Kingdom as UK.
function flagUri(code as Dynamic) as String
    if code = invalid or Len(code) <> 2 then return ""
    c = LCase(IsoCountry(code))
    if m.flagCodes = invalid then m.flagCodes = " ad ae af ag ai al am ao aq ar as at au aw ax az ba bb bd be bf bg bh bi bj bl bm bn bo bq br bs bt bv bw by bz ca cc cd cf cg ch ci ck cl cm cn co cr cu cv cw cx cy cz de dj dk dm do dz ec ee eg eh er es et eu fi fj fk fm fo fr ga gb gd ge gf gg gh gi gl gm gn gp gq gr gs gt gu gw gy hk hm hn hr ht hu id ie il im in io iq ir is it je jm jo jp ke kg kh ki km kn kp kr kw ky kz la lb lc li lk lr ls lt lu lv ly ma mc md me mf mg mh mk ml mm mn mo mp mq mr ms mt mu mv mw mx my mz na nc ne nf ng ni nl no np nr nu nz om pa pe pf pg ph pk pl pm pn pr ps pt pw py qa re ro rs ru rw sa sb sc sd se sg sh si sj sk sl sm sn so sr ss st sv sx sy sz tc td tf tg th tj tk tl tm tn to tr tt tv tw tz ua ug um un us uy uz va vc ve vg vi vn vu wf ws xk ye yt za zm zw "
    if Instr(1, m.flagCodes, " " + c + " ") = 0 then return ""
    return "pkg:/images/flags/" + c + ".png"
end function
