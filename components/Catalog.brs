' ---- How many channels each TV filter choice would list (FetchTask), without downloading every list.
' iptv-org's three indexes (every stream with its categories, the streams of each country, of each language) are
' condensed into a catalog of about 1 MB, kept like the lists. Counting groups streams into rows exactly as the
' lists do (ParseM3u): one row per channel, an address once, the categories of its first stream, region-locked
' only when all its streams are, failed only when all failed, in a language when any stream is.

' The catalog: "S" lines, one per stream (channel, categories, region-locked, address), then "C" lines with the
' streams of each country (by code) and "L" lines with those of each language (by name), in their lists' order.
' Each playlist is downloaded and condensed in turn, so only one is in memory at a time. "" when one didn't come.
function MakeCatalog() as String
    names = {}
    body = CachedGet(IptvUrl("api/countries.json"), CountryListAge(), false)
    if body = "" then return ""
    ParseCountries(body, false, invalid, names)
    body = ""
    codeOf = {}
    for each code in names
        codeOf[names[code]] = code
    end for
    ' Without the countries' names no stream would find its country.
    if codeOf.Count() = 0 then return ""
    b = { lines: ["WTVCAT1"], at: NewKeySet(), groups: [] }
    for each part in [["S", "index.m3u"], ["C", "index.country.m3u"], ["L", "index.language.m3u"]]
        ' Each index is a few MB: a minute for a slow connection.
        if not CatalogAdd(b, HttpGet(IptvUrl("iptv/" + part[1]), 60), part[0], codeOf) then return ""
    end for
    b.lines.Append(b.groups)
    return b.lines.Join(Chr(10))
end function

' Adds a playlist to the catalog being made: tag "S" the index (its streams with their categories), "C" the one by
' country (group-title a country's name, codeOf gives its code) or "L" the one by language.
function CatalogAdd(b as Object, body as String, tag as String, codeOf as Object) as Boolean
    if body = "" then return false
    T = Chr(9)
    members = {}
    order = []
    cur = invalid
    count = 0
    for each raw in body.Split(Chr(10))
        count = count + 1
        if count MOD 500 = 0 and taskStopped() then return false
        line = raw.Trim()
        if Left(line, 7) = "#EXTINF"
            cur = { id: ExtractAttr(line, "tvg-id"), group: ExtractAttr(line, "group-title"), geo: MarkedGeoBlocked(line) }
        else if cur <> invalid and IsStreamLine(line)
            if not b.at.DoesExist(line)
                b.at[line] = b.lines.Count() - 1
                key = FeedlessId(cur.id)
                if key = "" then key = line
                cats = ""
                if tag = "S" then cats = CatalogCategories(cur.group)
                b.lines.Push("S" + T + key + T + cats + T + iifStr(cur.geo, "1", "0") + T + line)
            end if
            g = cur.group
            if tag = "C" then g = codeOf[g]
            if tag <> "S" and hasText(g)
                if members[g] = invalid
                    members[g] = []
                    order.Push(g)
                end if
                members[g].Push(b.at[line].ToStr())
            end if
            cur = invalid
        end if
    end for
    for each g in order
        b.groups.Push(tag + T + g + T + members[g].Join(","))
    end for
    return true
end function

' A playlist's categories as the filters name them: "Music;Relax" is "/music/relax/" ("undefined" left out).
function CatalogCategories(group as String) as String
    cats = LCase(GroupList(group).Join("/"))
    if cats = "" then return "/"
    return "/" + cats + "/"
end function

' The catalog read back: per stream its channel, categories, region-locked and address; the streams of each
' country, language and category (numbers).
function ReadCatalog(text as String) as Object
    lines = text.Split(Chr(10))
    if lines.Count() = 0 or lines[0] <> "WTVCAT1" then return invalid
    cat = { keys: [], cats: [], geo: [], urls: [], countries: {}, languages: {}, categories: {} }
    for i = 1 to lines.Count() - 1
        if i MOD 500 = 0 and taskStopped() then return invalid
        p = lines[i].Split(Chr(9))
        if p[0] = "S" and p.Count() = 5
            n = cat.keys.Count()
            cat.keys.Push(p[1])
            cat.cats.Push(p[2])
            cat.geo.Push(p[3] = "1")
            cat.urls.Push(p[4])
            for each c in p[2].Split("/")
                if c <> ""
                    if cat.categories[c] = invalid then cat.categories[c] = []
                    cat.categories[c].Push(n)
                end if
            end for
        else if (p[0] = "C" or p[0] = "L") and p.Count() = 3
            nums = []
            for each s in p[2].Split(",")
                nums.Push(Int(Val(s)))
            end for
            if p[0] = "C" then cat.countries[p[1]] = nums else cat.languages[p[1]] = nums
        end if
    end for
    return cat
end function

' The rows a list of streams (numbers) makes, one per channel as the lists have them: { shown, langs } each, shown
' when the filters let it show (f.cat: "any" or a category its first stream has; f.geo: hide it when all its streams
' are region-locked; f.prime: the countries it may be from, when the Prime time filter is on; f.failed: addresses, hidden when all its streams failed), langs the languages any of its streams
' is in (langsOf: CatalogLangsOf; invalid for none). A stream listed twice changes nothing the second time.
function CatalogRows(cat as Object, nums as Object, f as Object, langsOf as Object) as Object
    rows = NewKeySet()
    order = []
    ' None of it is in prime time.
    if f.prime <> invalid and f.prime.Count() = 0 then return order
    for each n in nums
        k = cat.keys[n]
        r = rows[k]
        if r = invalid
            r = { shown: (f.cat = "any" or Instr(1, cat.cats[n], "/" + f.cat + "/") > 0) and (f.prime = invalid or f.prime.DoesExist(IdCountry(k))), geo: true, failed: true, langs: invalid }
            rows[k] = r
            order.Push(r)
        end if
        if not cat.geo[n] then r.geo = false
        if r.failed and not f.failed.DoesExist(cat.urls[n]) then r.failed = false
        ls = langsOf[n]
        if ls <> invalid
            if r.langs = invalid then r.langs = {}
            r.langs.Append(ls)
        end if
    end for
    for each r in order
        r.shown = r.shown and not (f.geo and r.geo) and not r.failed
    end for
    return order
end function

' The languages (of names) each stream is in, by stream number: { name: true } or invalid. With nums, only for those
' streams.
function CatalogLangsOf(cat as Object, names as Object, nums = invalid as Dynamic) as Object
    wanted = invalid
    if nums <> invalid
        wanted = []
        for each n in nums
            wanted[n] = true
        end for
    end if
    out = []
    for each name in names
        list = cat.languages[name]
        if list <> invalid
            for each n in list
                if wanted = invalid or wanted[n] <> invalid
                    if out[n] = invalid then out[n] = {}
                    out[n][name] = true
                end if
            end for
        end if
    end for
    return out
end function

' Counts for one filter list, the others applied (q: picker "browse", "category" (worldwide only: in a country the
' scene counts the list it has) or "broadcastLang"; country "ALL" or a code; cat "any" or an id; lang "" or a
' language's name; langs, the names the language list offers; geo; prime, with the Prime time filter on the codes of the
' countries in prime time; failed, a set of addresses).
' Returns { counts: {choice: rows}, all: rows of its "All …" entry, -1 where that lists nothing }.
function CatalogCounts(cat as Object, q as Object) as Object
    out = { counts: {}, all: -1 }
    if q.picker = "browse"
        for each code in cat.countries
            out.counts[code] = CatalogCount(cat, code, q.cat, q.lang, q)
        end for
        out.all = CatalogCount(cat, "ALL", q.cat, q.lang, q)
    else if q.picker = "category"
        for each c in cat.categories
            out.counts[c] = CatalogCount(cat, "ALL", c, q.lang, q)
        end for
        out.all = CatalogCount(cat, "ALL", "any", q.lang, q)
    else if q.country = "ALL" and q.cat = "any"
        ' Every language loads its own list.
        for each name in q.langs
            out.counts[name] = CatalogCount(cat, "ALL", "any", name, q)
        end for
    else
        ' One list (the country's or the category's) for every language: its rows made once, each counted in every
        ' language it is in.
        nums = CatalogNums(cat, q.country, q.cat, "")
        rows = CatalogRows(cat, nums, CatalogFilters(q.country, q.cat, q), CatalogLangsOf(cat, q.langs, nums))
        for each name in q.langs
            out.counts[name] = 0
        end for
        out.all = 0
        for each r in rows
            if r.shown
                out.all = out.all + 1
                if r.langs <> invalid
                    for each name in r.langs
                        out.counts[name] = out.counts[name] + 1
                    end for
                end if
            end if
        end for
    end if
    return out
end function

' The rows these filters would list: the list they load (browseRequest: the country's, else the category's, else
' the language's) with the others applied; -1 when they load none (every country, category and language).
function CatalogCount(cat as Object, country as String, catId as String, lang as String, q as Object) as Integer
    whole = (country = "ALL" and catId = "any")
    if whole and lang = "" then return -1
    ' Every row is in the language: none is chosen, or the list is the language's own.
    whole = whole or lang = ""
    langsOf = []
    if not whole
        ' The same language for every country or category: worked out once.
        if cat.langsOf = invalid then cat.langsOf = {}
        if cat.langsOf[lang] = invalid then cat.langsOf[lang] = CatalogLangsOf(cat, [lang])
        langsOf = cat.langsOf[lang]
    end if
    count = 0
    for each r in CatalogRows(cat, CatalogNums(cat, country, catId, lang), CatalogFilters(country, catId, q), langsOf)
        if r.shown and (whole or (r.langs <> invalid and r.langs.DoesExist(lang))) then count = count + 1
    end for
    return count
end function

function CatalogFilters(country as String, catId as String, q as Object) as Object
    prime = q.prime
    ' A country's own list is in prime time as a whole, or not at all.
    if prime <> invalid and country <> "ALL"
        if prime.DoesExist(IsoCountry(country)) then prime = invalid else prime = {}
    end if
    return { cat: catId, geo: q.geo, failed: q.failed, prime: prime }
end function

' The streams of the list those filters load (see CatalogCount); [] for none.
function CatalogNums(cat as Object, country as String, catId as String, lang as String) as Object
    if country <> "ALL"
        nums = cat.countries[country]
    else if catId <> "any"
        nums = cat.categories[catId]
    else
        nums = cat.languages[lang]
    end if
    if nums = invalid then return []
    return nums
end function
