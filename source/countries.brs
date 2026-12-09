' Country search, alias matching, accent folding, and A-Z letter jumping.

function FoldSearchText(s as String) as String
    if s = invalid then return ""
    t = LCase(s.Trim())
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

    exact = []
    starts = []
    contains = []
    seen = {}

    for each c in countries
        code = UCase(c.code)
        if seen.DoesExist(code) then continue for
        cname = FoldSearchText(c.name)

        matched = 0 ' 1=exact, 2=startsWith, 3=contains
        if code = UCase(q) or (aliasCode <> "" and (code = aliasCode or (aliasCode = "GB" and code = "UK")))
            matched = 1
        else if cname = q
            matched = 1
        else if Left(cname, Len(q)) = q
            matched = 2
        else if Instr(1, cname, q) > 0
            matched = 3
        else
            ' Check if query matches prefix of an alias for this country
            for each ak in aliases
                ac = aliases[ak]
                if (ac = code or (ac = "GB" and code = "UK")) and (Left(ak, Len(q)) = q or Instr(1, ak, q) > 0)
                    matched = 2
                    exit for
                end if
            end for
        end if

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

function JumpByLetterIndex(items as Object, curIdx as Integer, delta as Integer, minIdx = 0 as Integer) as Integer
    n = items.Count()
    if n <= minIdx then return curIdx
    if curIdx < minIdx then curIdx = minIdx
    curName = ""
    if curIdx < n and items[curIdx].title <> invalid then curName = UCase(FoldSearchText(items[curIdx].title))
    if curName = "" and curIdx < n and items[curIdx].name <> invalid then curName = UCase(FoldSearchText(items[curIdx].name))
    curLetter = Left(curName, 1)

    if delta > 0
        for i = curIdx + 1 to n - 1
            nm = ""
            if items[i].title <> invalid then nm = UCase(FoldSearchText(items[i].title)) else if items[i].name <> invalid then nm = UCase(FoldSearchText(items[i].name))
            ltr = Left(nm, 1)
            if ltr <> "" and ltr <> curLetter then return i
        end for
        return minIdx
    else
        ' First move back to the start of the previous letter group
        prevLetter = ""
        foundIdx = -1
        for i = curIdx - 1 to minIdx step -1
            nm = ""
            if items[i].title <> invalid then nm = UCase(FoldSearchText(items[i].title)) else if items[i].name <> invalid then nm = UCase(FoldSearchText(items[i].name))
            ltr = Left(nm, 1)
            if prevLetter = ""
                if ltr <> "" and ltr <> curLetter
                    prevLetter = ltr
                    foundIdx = i
                end if
            else
                if ltr = prevLetter
                    foundIdx = i
                else
                    exit for
                end if
            end if
        end for
        if foundIdx >= minIdx then return foundIdx
        ' Wrap to first item of the last letter group
        lastName = ""
        if items[n - 1].title <> invalid then lastName = UCase(FoldSearchText(items[n - 1].title)) else if items[n - 1].name <> invalid then lastName = UCase(FoldSearchText(items[n - 1].name))
        lastLtr = Left(lastName, 1)
        firstOfLast = n - 1
        for i = n - 2 to minIdx step -1
            nm = ""
            if items[i].title <> invalid then nm = UCase(FoldSearchText(items[i].title)) else if items[i].name <> invalid then nm = UCase(FoldSearchText(items[i].name))
            if Left(nm, 1) = lastLtr
                firstOfLast = i
            else
                exit for
            end if
        end for
        return firstOfLast
    end if
end function
