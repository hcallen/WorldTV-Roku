sub init()
    m.top.functionName = "executeFetch"
end sub

sub executeFetch()
    req = m.top.requestType
    param = m.top.param
    tok = m.top.token
    res = { ok: false, requestType: req, param: param, token: tok, items: [], error: "" }

    if req = "tv_countries"
        body = HttpGet("https://iptv-org.github.io/api/countries.json")
        if body <> ""
            arr = ParseJson(body)
            if type(arr) = "roArray"
                countries = []
                for each c in arr
                    if type(c) = "roAssociativeArray" and c.code <> invalid and c.name <> invalid and Len(c.code) = 2
                        countries.Push({
                            code: UCase(c.code)
                            name: c.name
                        })
                    end if
                end for
                countries.SortBy("name")
                res.ok = true
                res.items = countries
            end if
        else
            res.error = "Couldn't load country list"
        end if

    else if req = "tv_country"
        cc = LCase(param)
        if cc = "gb" then cc = "uk"
        body = HttpGet("https://iptv-org.github.io/iptv/countries/" + cc + ".m3u")
        if body = "" and cc = "uk"
            body = HttpGet("https://iptv-org.github.io/iptv/countries/gb.m3u")
        end if
        if body <> ""
            res.ok = true
            res.items = ParseM3u(body, UCase(param))
        else
            res.error = "Couldn't load channels for this country"
        end if

    else if req = "tv_category"
        cat = LCase(param)
        body = HttpGet("https://iptv-org.github.io/iptv/categories/" + cat + ".m3u")
        if body <> ""
            res.ok = true
            res.items = ParseM3u(body, "")
        else
            res.error = "Couldn't load channels for this category"
        end if

    else if req = "tv_language"
        iso3 = LCase(param)
        body = HttpGet("https://iptv-org.github.io/iptv/languages/" + iso3 + ".m3u")
        if body <> ""
            res.ok = true
            res.items = ParseM3u(body, "")
        else
            res.error = "Couldn't load channels for this language"
        end if

    else if req = "tv_lang_index"
        iso3 = LCase(param)
        body = HttpGet("https://iptv-org.github.io/iptv/languages/" + iso3 + ".m3u")
        if body <> ""
            res.ok = true
            res.items = ParseM3uUrls(body)
        else
            res.error = "Couldn't load channels for this language"
        end if

    else if req = "radio_language"
        q = UrlEncode(param)
        body = RadioGet("/json/stations/bylanguageexact/" + q + "?hidebroken=true&order=clickcount&reverse=true&limit=250")
        if body <> ""
            res.ok = true
            res.items = ParseRadioStations(body)
        else
            res.error = "Couldn't load stations for this language"
        end if

    else if req = "radio_countries"
        body = RadioGet("/json/countries?hidebroken=true")
        if body <> ""
            arr = ParseJson(body)
            if type(arr) = "roArray"
                countries = []
                for each c in arr
                    if type(c) = "roAssociativeArray" and c.iso_3166_1 <> invalid and Len(c.iso_3166_1) = 2 and c.name <> invalid and c.name <> "" and c.stationcount <> invalid and c.stationcount > 0
                        countries.Push({
                            code: UCase(c.iso_3166_1)
                            name: c.name
                            count: c.stationcount
                        })
                    end if
                end for
                countries.SortBy("name")
                res.ok = true
                res.items = countries
            end if
        else
            res.error = "Couldn't reach the radio directory"
        end if

    else if req = "radio_country"
        cc = UCase(param)
        if cc = "UK" then cc = "GB"
        body = RadioGet("/json/stations/bycountrycodeexact/" + cc + "?hidebroken=true&order=clickcount&reverse=true&limit=250")
        if body <> ""
            res.ok = true
            res.items = ParseRadioStations(body)
        else
            res.error = "Couldn't load stations for this country"
        end if

    else if req = "radio_popular"
        body = RadioGet("/json/stations/search?hidebroken=true&order=clickcount&reverse=true&limit=200")
        if body <> ""
            res.ok = true
            res.items = ParseRadioStations(body)
        else
            res.error = "Couldn't load popular stations"
        end if

    else if req = "radio_search"
        q = UrlEncode(param)
        body = RadioGet("/json/stations/search?name=" + q + "&hidebroken=true&order=clickcount&reverse=true&limit=150")
        if body <> ""
            res.ok = true
            res.items = ParseRadioStations(body)
        else
            res.error = "Couldn't search radio directory"
        end if

    else if req = "radio_genre"
        q = UrlEncode(param)
        body = RadioGet("/json/stations/search?tag=" + q + "&hidebroken=true&order=clickcount&reverse=true&limit=150")
        if body <> ""
            res.ok = true
            res.items = ParseRadioStations(body)
        else
            res.error = "Couldn't load stations for this genre"
        end if

    else if req = "latest_release"
        info = ParseJson(HttpGet("https://api.github.com/repos/hcallen/WorldTV-Roku/releases/latest"))
        if type(info) = "roAssociativeArray" and info.tag_name <> invalid
            tag = info.tag_name
            if LCase(Left(tag, 1)) = "v" then tag = Mid(tag, 2)
            res.ok = true
            res.items = [tag]
        end if
    end if

    m.top.result = res
end sub

function HttpGet(url as String) as String
    xfer = CreateObject("roUrlTransfer")
    xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    xfer.InitClientCertificates()
    xfer.EnableEncodings(true)
    xfer.AddHeader("User-Agent", "WorldTV-Roku/1.0")
    xfer.SetUrl(url)
    port = CreateObject("roMessagePort")
    xfer.SetMessagePort(port)
    if xfer.AsyncGetToString()
        msg = wait(12000, port)
        if type(msg) = "roUrlEvent"
            code = msg.GetResponseCode()
            if code >= 200 and code < 300
                return msg.GetString()
            end if
        else
            xfer.AsyncCancel()
        end if
    end if
    return ""
end function

function RadioGet(path as String) as String
    hosts = [
        "https://de1.api.radio-browser.info"
        "https://all.api.radio-browser.info"
        "https://fi1.api.radio-browser.info"
        "https://de2.api.radio-browser.info"
    ]
    for each h in hosts
        body = HttpGet(h + path)
        if body <> "" then return body
    end for
    return ""
end function

function UrlEncode(s as String) as String
    xfer = CreateObject("roUrlTransfer")
    return xfer.Escape(s)
end function

function ExtractAttr(line as String, attr as String) as String
    key = attr + "=" + Chr(34)
    idx = Instr(1, line, key)
    if idx <= 0 then return ""
    startPos = idx + Len(key)
    endPos = Instr(startPos, line, Chr(34))
    if endPos <= startPos then return ""
    return Mid(line, startPos, endPos - startPos)
end function

' Lightweight URL extractor for broadcast language index filtering.
function ParseM3uUrls(body as String) as Object
    out = []
    seen = {}
    seen.SetModeCaseSensitive()
    lines = body.Split(Chr(10))
    for each rawLine in lines
        line = rawLine.Trim()
        if Left(line, 7) = "http://" or Left(line, 8) = "https://"
            if not seen.DoesExist(line)
                seen[line] = true
                out.Push(line)
            end if
        end if
    end for
    return out
end function

function ParseM3u(body as String, defaultCountry as String) as Object
    out = []
    seen = {}
    seen.SetModeCaseSensitive()
    lines = body.Split(Chr(10))
    curName = ""
    curId = ""
    curLogo = ""
    curGroup = ""
    curRes = ""
    curGeo = false
    curAgent = ""
    curReferrer = ""

    for each rawLine in lines
        line = rawLine.Trim()
        if Left(line, 7) = "#EXTINF"
            curId = ExtractAttr(line, "tvg-id")
            curLogo = ExtractAttr(line, "tvg-logo")
            curAgent = ""
            curReferrer = ""
            rawGroup = ExtractAttr(line, "group-title")
            gParts = []
            for each gp in rawGroup.Split(";")
                gt = gp.Trim()
                if gt <> "" and LCase(gt) <> "undefined" then gParts.Push(gt)
            end for
            curGroup = gParts.Join(", ")
            comma = Instr(1, line, ",")
            ' Find comma after last quote so commas inside attributes do not split the name
            lastQ = 0
            qPos = Instr(1, line, Chr(34))
            while qPos > 0
                lastQ = qPos
                qPos = Instr(qPos + 1, line, Chr(34))
            end while
            if lastQ > 0
                comma = Instr(lastQ, line, ",")
            end if
            if comma > 0
                curName = Mid(line, comma + 1).Trim()
            else
                curName = ""
            end if
            curGeo = (Instr(1, LCase(curName), "[geo-blocked]") > 0)
            curName = curName.Replace("[Geo-blocked]", "").Replace("[geo-blocked]", "").Replace("[Not 24/7]", "").Trim()
            curRes = ""
            resTags = ["(2160p)", "(1080p)", "(720p)", "(576p)", "(540p)", "(480p)", "(360p)", "(240p)"]
            for each rt in resTags
                if Instr(1, curName, rt) > 0
                    curRes = Mid(rt, 2, Len(rt) - 2)
                    curName = curName.Replace(rt, "").Trim()
                    exit for
                end if
            end for
        else if Left(line, 27) = "#EXTVLCOPT:http-user-agent="
            curAgent = Mid(line, 28).Trim()
        else if Left(line, 25) = "#EXTVLCOPT:http-referrer="
            curReferrer = Mid(line, 26).Trim()
        else if Left(line, 1) = "#"
            ' Ignore other M3U directives
        else if seen.DoesExist(line)
            curName = ""
        else if Left(line, 7) = "http://" or Left(line, 8) = "https://"
            seen[line] = true
            displayName = curName
            if displayName = "" then displayName = line
            metaParts = []
            if defaultCountry <> "" then metaParts.Push(defaultCountry)
            if curGroup <> "" then metaParts.Push(curGroup)
            if curRes <> "" then metaParts.Push(curRes)
            if curGeo then metaParts.Push("Region-locked")
            metaStr = metaParts.Join("  ·  ")
            chId = curId
            if chId = "" then chId = line
            item = {
                id: chId
                name: displayName
                url: line
                logo: curLogo
                meta: metaStr
                country: defaultCountry
                group: curGroup
                geoBlocked: curGeo
                isRadio: false
            }
            ' Some streams only answer a certain browser or website.
            if curAgent <> "" then item.userAgent = curAgent
            if curReferrer <> "" then item.referrer = curReferrer
            out.Push(item)
            curName = ""
            curId = ""
            curLogo = ""
            curGroup = ""
            curRes = ""
            curGeo = false
            curAgent = ""
            curReferrer = ""
        end if
    end for
    return out
end function

function ParseRadioStations(body as String) as Object
    out = []
    seen = {}
    seen.SetModeCaseSensitive()
    arr = ParseJson(body)
    if type(arr) <> "roArray" then return out
    for each s in arr
        if type(s) <> "roAssociativeArray" then continue for
        url = ""
        if s.url_resolved <> invalid and s.url_resolved <> ""
            url = s.url_resolved
        else if s.url <> invalid
            url = s.url
        end if
        name = ""
        if s.name <> invalid then name = s.name.Trim()
        if url = "" or name = "" then continue for
        if seen.DoesExist(url) then continue for
        seen[url] = true
        uuid = url
        if s.stationuuid <> invalid and s.stationuuid <> "" then uuid = s.stationuuid
        logo = ""
        if s.favicon <> invalid then logo = s.favicon
        country = ""
        if s.countrycode <> invalid then country = UCase(s.countrycode)
        countryName = ""
        if s.country <> invalid then countryName = s.country

        metaParts = []
        if countryName <> ""
            metaParts.Push(countryName)
        else if country <> ""
            metaParts.Push(country)
        end if
        genreTag = ""
        tags = ""
        if s.tags <> invalid and s.tags <> ""
            tags = LCase(s.tags)
            tArr = s.tags.Split(",")
            tOut = []
            for each t in tArr
                tt = t.Trim()
                if tt <> "" and tOut.Count() < 2 then tOut.Push(tt)
            end for
            if tOut.Count() > 0
                metaParts.Push(tOut.Join(", "))
                genreTag = tOut[0]
            end if
        end if
        codecName = ""
        if s.codec <> invalid and s.codec <> "" then codecName = UCase(s.codec.Trim())
        if s.bitrate <> invalid and (type(s.bitrate) = "roInt" or type(s.bitrate) = "Integer") and s.bitrate > 0
            codecPrefix = ""
            if codecName <> "" then codecPrefix = codecName + " "
            metaParts.Push(codecPrefix + s.bitrate.ToStr() + " kbps")
        else if codecName <> ""
            metaParts.Push(codecName)
        end if

        langStr = ""
        if s.language <> invalid then langStr = LCase(s.language)
        langCodes = ""
        if s.languagecodes <> invalid then langCodes = LCase(s.languagecodes)

        out.Push({
            id: uuid
            name: name
            url: url
            logo: logo
            meta: metaParts.Join("  ·  ")
            country: country
            tags: tags
            group: genreTag
            codec: codecName
            lang: langStr
            langCodes: langCodes
            geoBlocked: false
            isRadio: true
        })
    end for
    return out
end function
