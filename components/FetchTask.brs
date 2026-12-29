sub init()
    m.top.functionName = "executeFetch"
end sub

sub executeFetch()
    req = m.top.requestType
    param = m.top.param
    res = { ok: false, requestType: req, param: param, token: m.top.token, items: [], error: "" }
    byClicks = "hidebroken=true&order=clickcount&reverse=true&limit="
    ' Searches aren't kept (CountryListAge, ChannelListAge). Flags are in the package.
    LISTS = ChannelListAge()
    body = ""
    items = invalid
    parser = "stations"
    arg = ""
    errMsg = ""

    if req = "tv_countries"
        body = CachedGet(IptvUrl("api/countries.json"), CountryListAge(), false)
        ' The site has a playlist only for countries with channels (about 190 of 250).
        m.withChannels = PlaylistCodes(CachedGet("https://api.github.com/repos/iptv-org/iptv/git/trees/gh-pages:countries", CountryListAge(), false))
        parser = "countries"
        errMsg = "Couldn't load country list"
    else if req = "tv_country"
        cc = LCase(param)
        if cc = "gb" then cc = "uk"
        items = ChannelList(IptvUrl("iptv/countries/" + cc + ".m3u"), UCase(param), false)
        if items = invalid and cc = "uk" then items = ChannelList(IptvUrl("iptv/countries/gb.m3u"), UCase(param), false)
        parser = "parsed"
        errMsg = "Couldn't load channels for this country"
    else if req = "tv_category"
        items = ChannelList(IptvUrl("iptv/categories/" + LCase(param) + ".m3u"), "", false)
        parser = "parsed"
        errMsg = "Couldn't load channels for this category"
    else if req = "tv_language" or req = "tv_lang_index"
        ' The same list: whole channels for browsing, or only their addresses for the broadcast language filter
        ' (so the playlist itself is kept too).
        src = IptvUrl("iptv/languages/" + LCase(param) + ".m3u")
        if req = "tv_language"
            items = ChannelList(src, "", true)
            parser = "parsed"
        else
            body = CachedGet(src, LISTS, false)
            parser = "urls"
        end if
        errMsg = "Couldn't load channels for this language"
    else if req = "radio_language"
        body = CachedGet("/json/stations/bylanguageexact/" + UrlEncode(param) + "?" + byClicks + "250", LISTS, true)
        errMsg = "Couldn't load stations for this language"
    else if req = "radio_countries"
        body = CachedGet("/json/countries?hidebroken=true", CountryListAge(), true)
        parser = "countries"
        arg = "radio"
        errMsg = "Couldn't reach the radio directory"
    else if req = "radio_country"
        cc = IsoCountry(param)
        body = CachedGet("/json/stations/bycountrycodeexact/" + cc + "?" + byClicks + "250", LISTS, true)
        errMsg = "Couldn't load stations for this country"
    else if req = "radio_popular"
        body = CachedGet("/json/stations/search?" + byClicks + "200", LISTS, true)
        errMsg = "Couldn't load popular stations"
    else if req = "radio_search"
        ' "jazz", or "jazz" and the country chosen in the filters a line apart.
        parts = param.Split(SearchSep())
        query = "name=" + UrlEncode(parts[0])
        if parts.Count() > 1 then query = query + "&countrycode=" + IsoCountry(parts[1])
        body = RadioGet("/json/stations/search?" + query + "&" + byClicks + "150")
        errMsg = "Couldn't search radio directory"
    else if req = "radio_genre"
        body = CachedGet("/json/stations/search?tag=" + UrlEncode(param) + "&" + byClicks + "150", LISTS, true)
        errMsg = "Couldn't load stations for this genre"
    else if req = "resolve"
        ' A link to a playlist (.m3u, .pls) rather than to a stream: what in it to play.
        body = HttpGet(param, 12, QueryHeaders(m.top.query))
        parser = "playlist"
    else if req = "now_playing"
        ' The song a station is playing, from the title its stream sends between the sound.
        body = StreamSongTitle(param, QueryHeaders(m.top.query))
        parser = "song"
    else if req = "levels"
        ' The qualities an HLS stream offers, from its master playlist.
        body = HttpGet(param, 12, QueryHeaders(m.top.query))
        parser = "levels"
    else if req = "tv_counts"
        ' How many channels each choice of a filter list would show: the catalog is kept like the lists.
        text = CacheRead("tv-catalog", LISTS, m.top.newerThan)
        if text = ""
            text = MakeCatalog()
            if text <> "" and not taskStopped() then CacheWrite("tv-catalog", text)
        end if
        if text <> "" and not taskStopped()
            cat = ReadCatalog(text)
            text = ""
            if cat <> invalid
                res.counts = CatalogCounts(cat, m.top.query)
                res.ok = true
            end if
        end if
        parser = ""
    else if req = "latest_release"
        body = HttpGet("https://api.github.com/repos/hcallen/WorldTV-Roku/releases/latest")
        parser = "release"
    else
        parser = ""
    end if

    ' Nobody wants the result of a stopped task: don't spend time parsing it.
    if taskStopped() then return
    if parser = "parsed"
        ' Channel lists come parsed (ChannelList): invalid when the list didn't come.
        res.ok = (items <> invalid)
        if res.ok then res.items = items else res.error = errMsg
    else if parser <> ""
        fill(res, body, parser, arg, errMsg)
    end if
    ' The download failed and an older copy came instead: the scene says so and asks again next time.
    if m.gotOldCopy = true then res.old = true
    m.top.result = res
end sub

' The headers a stream wants (the scene's streamHeaders, as query.headers) for reading its playlist; invalid for none.
function QueryHeaders(q as Dynamic) as Dynamic
    if type(q) <> "roAssociativeArray" or type(q.headers) <> "roAssociativeArray" then return invalid
    return q.headers
end function

' A channel list's rows, A-Z with their names folded (for search, A-Z and letters), off the screen's thread; invalid
' when it didn't come. The rows are kept on the cache drive as JSON, so opening the list again reads them back
' (native, many times faster than ParseM3u) instead of parsing the playlist. keepRaw keeps the playlist too, for
' another request that reads it (tv_lang_index).
function ChannelList(url as String, country as String, keepRaw as Boolean) as Dynamic
    key = url + "#rows2 " + country
    rows = KeptRows(CacheRead(key, ChannelListAge(), m.top.newerThan))
    if rows <> invalid then return rows
    m.gotOldCopy = false
    if keepRaw then body = CachedGet(url, ChannelListAge(), false) else body = HttpGet(url)
    rows = []
    if body <> "" and not m.gotOldCopy then rows = ParseM3u(body, country)
    if taskStopped() then return invalid
    if rows.Count() = 0
        ' The download failed: the rows kept before, however old, else those of an old playlist.
        kept = KeptRows(OldCopy(key))
        if kept <> invalid
            m.gotOldCopy = true
            return kept
        end if
        if m.gotOldCopy then rows = ParseM3u(body, country)
        if rows.Count() = 0 or taskStopped() then return invalid
    end if
    body = ""
    ' Folded first: the sort reads searchName. In order here, the scene's own A-Z sort finds nothing to do.
    FoldNames(rows)
    rows = SortedByName(rows, "name")
    ' Rows of an old playlist aren't kept as new ones.
    if m.gotOldCopy then return rows
    text = FormatJson(rows)
    if text <> "" then CacheWrite(key, text)
    return rows
end function

' A list's rows from its kept JSON; invalid when there are none.
function KeptRows(text as String) as Dynamic
    if text = "" then return invalid
    rows = ParseJson(text)
    if type(rows) = "roArray" and rows.Count() > 0 then return rows
    return invalid
end function

' Channels' or stations' names and details folded for search, A-Z and the letter jumps (searchName, searchMeta,
' letter), off the screen's thread.
sub FoldNames(items as Object)
    for each c in items
        c.searchName = FoldSearchText(c.name)
        c.searchMeta = FoldSearchText(c.meta)
        letterOf(c)
    end for
end sub

' Puts what a request fetched into its result: the parsed items, or the error text when nothing came back.
' A song (now_playing) is always ok, its title in items: "" with failed: true when the stream couldn't be read
' (no connection, no answer in time, a refusal, a redirect that leads nowhere: worth asking again), "" without
' failed when the stream answered and sends no title.
sub fill(res as Object, body as Dynamic, parser as String, arg as String, errMsg as String)
    if parser = "playlist"
        res.ok = true
        res.items = [PlaylistStream(body)]
        return
    end if
    if parser = "levels"
        res.ok = Instr(1, body, "#EXTM3U") > 0
        res.items = StreamLevels(body)
        return
    end if
    if parser = "song"
        ' "" is an answer too: the stream sent no title.
        res.ok = true
        if body = invalid
            res.failed = true
            body = ""
        end if
        song = ParseSong(body)
        res.items = [song.title]
        res.art = song.art
        res.sends = (body <> "")
        return
    end if
    if body = ""
        res.error = errMsg
        return
    end if
    if parser = "urls"
        items = ParseM3uUrls(body)
    else if parser = "stations"
        items = ParseRadioStations(body)
    else if parser = "countries"
        names = {}
        items = ParseCountries(body, arg = "radio", m.withChannels, names)
        if arg <> "radio" then res.names = names
    else
        items = ParseRelease(body)
    end if
    if items <> invalid
        ' Stations: their names folded here, off the screen's thread, for search and letters (channels: ChannelList).
        ' They stay in the directory's order: most listened first.
        if parser = "stations" then FoldNames(items)
        res.ok = true
        res.items = items
    end if
end sub

' The scene stops a task once it no longer wants the answer (control reads back in lower case on some firmware).
' Not stopped outside a task (the parsers are also used where no task runs them).
function taskStopped() as Boolean
    c = m.top.control
    if c = invalid then return false
    return LCase(c) = "stop"
end function

' A page's text, "" when it didn't come within secs seconds (or the task was stopped). headers (optional) are
' sent too, in place of ours of the same name (a stream's own User-Agent and Referer).
function HttpGet(url as String, secs = 12 as Integer, headers = invalid as Dynamic) as String
    if taskStopped() then return ""
    xfer = NewTransfer(url, RequestHeaders(headers))
    xfer.EnableEncodings(true)
    if not xfer.AsyncGetToString() then return ""
    msg = AwaitTransfer(xfer, secs * 1000)
    if msg = invalid then return ""
    code = msg.GetResponseCode()
    if code >= 200 and code < 300 then return msg.GetString()
    return ""
end function

' Our User-Agent, with a stream's own headers (User-Agent, Referer) in place of ours of the same name.
function RequestHeaders(headers as Dynamic) as Object
    sent = { "User-Agent": "WorldTV-Roku/1.0" }
    if headers <> invalid then sent.Append(headers)
    return sent
end function

' A transfer of url with these headers, answering on the task's one port: the transfer's reply and the scene
' stopping the task both wake it, without polling.
function NewTransfer(url as String, headers as Object) as Object
    xfer = CreateObject("roUrlTransfer")
    xfer.SetCertificatesFile("common:/certs/ca-bundle.crt")
    xfer.InitClientCertificates()
    AddHeaders(xfer, headers)
    xfer.SetUrl(url)
    if m.port = invalid
        m.port = CreateObject("roMessagePort")
        m.top.observeField("control", m.port)
    end if
    xfer.SetMessagePort(m.port)
    return xfer
end function

' The transfer's own reply (not one a transfer given up on before left behind) within ms milliseconds; invalid,
' and the transfer given up, when none came or the task was stopped.
function AwaitTransfer(xfer as Object, ms as Integer) as Dynamic
    id = xfer.GetIdentity()
    clock = CreateObject("roTimespan")
    remaining = ms
    while remaining > 0
        msg = wait(remaining, m.port)
        if type(msg) = "roUrlEvent" and msg.GetSourceIdentity() = id then return msg
        if taskStopped() then exit while
        remaining = ms - clock.TotalMilliseconds()
    end while
    xfer.AsyncCancel()
    return invalid
end function

' Icecast and Shoutcast can interleave the song title with the audio when asked (Icy-MetaData).
' Only HTTP streams can use a plain socket. Keep HTTPS requests, including redirects, on TLS.
' "" when the stream answers without a title; invalid when it couldn't be read.
function StreamSongTitle(url as String, headers as Object) as Dynamic
    link = url
    for hop = 1 to 2
        u = UrlParts(link)
        if u = invalid then return invalid
        if u.secure then exit for
        got = SocketGet(u, headers, 80000)
        if got = invalid then exit for
        if got.cut = true then return invalid
        if got.location = "" then return got.title
        link = ResolveLink(u, got.location)
    end for
    if UrlParts(link) = invalid then return invalid
    bytes = RangeGet(link, headers)
    if bytes = invalid then return invalid
    return IcyTitle(bytes)
end function

' Where a redirect leads: its Location, which may leave out the scheme, the host or the folder of the address that
' was asked (u, its UrlParts).
function ResolveLink(u as Object, location as String) as String
    scheme = iifStr(u.secure, "https:", "http:")
    if Left(location, 2) = "//" then return scheme + location
    if Left(location, 1) = "/" then return scheme + "//" + HostWithPort(u) + location
    if CreateObject("roRegex", "^[a-z][a-z0-9+.-]*://", "i").IsMatch(location) then return location
    path = u.path.Split("?")[0]
    if Left(location, 1) <> "?"
        while Right(path, 1) <> "/"
            path = Left(path, Len(path) - 1)
        end while
    end if
    return scheme + "//" + HostWithPort(u) + path + location
end function

' An address's host, with its port when that isn't the scheme's own.
function HostWithPort(u as Object) as String
    if u.port = iifInt(u.secure, 443, 80) then return u.host
    return u.host + ":" + u.port.ToStr()
end function

' Scheme, host, port and path of a link; invalid when it isn't http(s).
function UrlParts(url as String) as Dynamic
    lower = LCase(url)
    if Left(lower, 7) = "http://"
        rest = Mid(url, 8)
        port = 80
        secure = false
    else if Left(lower, 8) = "https://"
        rest = Mid(url, 9)
        port = 443
        secure = true
    else
        return invalid
    end if
    slash = Instr(1, rest, "/")
    path = "/"
    hostPort = rest
    if slash > 0
        hostPort = Left(rest, slash - 1)
        path = Mid(rest, slash)
    end if
    host = hostPort
    colon = Instr(1, hostPort, ":")
    if colon > 0
        host = Left(hostPort, colon - 1)
        port = Val(Mid(hostPort, colon + 1))
    end if
    if host = "" or port <= 0 then return invalid
    return { host: host, port: port, path: path, secure: secure }
end function

' The request sent over the plain connection, with the stream's own headers.
function SocketRequest(u as Object, headers as Object) as String
    nl = Chr(13) + Chr(10)
    sent = RequestHeaders(headers)
    out = "GET " + u.path + " HTTP/1.0" + nl + "Host: " + HostWithPort(u) + nl + "Icy-MetaData: 1" + nl
    for each name in sent
        if LCase(name) <> "host" and LCase(name) <> "icy-metadata" then out = out + name + ": " + sent[name] + nl
    end for
    return out + nl
end function

' The status and Location of a reply's head (the bytes up to the first empty line), and whether the stream sends
' titles: { ok, location, titles }.
function ReplyHead(bytes as Object) as Object
    text = ""
    n = bytes.Count()
    if n > 4096 then n = 4096
    for i = 0 to n - 1
        if i >= 3 and bytes[i] = 10 and bytes[i - 1] = 13 and bytes[i - 2] = 10 then exit for
        text = text + Chr(bytes[i])
    end for
    lines = text.Split(Chr(10))
    first = ""
    if lines.Count() > 0 then first = lines[0]
    out = { ok: (Instr(1, first, " 200") > 0), location: "", titles: Instr(1, LCase(text), Chr(10) + "icy-metaint:") > 0 }
    if Instr(1, first, " 301") > 0 or Instr(1, first, " 302") > 0 or Instr(1, first, " 303") > 0 or Instr(1, first, " 307") > 0
        for each l in lines
            if LCase(Left(l, 9)) = "location:" then out.location = Mid(l, 10).Trim()
        end for
    end if
    return out
end function

' Stop at the first complete title, redirect or refusal.
function SocketGet(u as Object, headers as Object, limit as Integer) as Dynamic
    if u.secure or taskStopped() then return invalid
    addr = CreateObject("roSocketAddress")
    addr.SetHostName(u.host)
    addr.SetPort(u.port)
    sock = CreateObject("roStreamSocket")
    sock.SetSendToAddress(addr)
    port = CreateObject("roMessagePort")
    sock.SetMessagePort(port)
    sock.NotifyReadable(true)
    sock.Connect()
    ' It connects in the background: the request goes once it's open, writable (4 seconds at most; the Roku
    ' doesn't update IsConnected for a socket connecting so).
    clock = CreateObject("roTimespan")
    while not sock.IsWritable() and not sock.IsException() and clock.TotalMilliseconds() < 4000 and not taskStopped()
        wait(100, port)
    end while
    if not sock.IsWritable() or sock.SendStr(SocketRequest(u, headers)) <= 0
        sock.Close()
        return invalid
    end if
    bytes = CreateObject("roByteArray")
    bytes[limit - 1] = 0
    got = 0
    head = invalid
    scan = { at: 0, done: false }
    title = ""
    clock.Mark()
    while got < limit and clock.TotalMilliseconds() < 6000 and not taskStopped()
        ' The event wakes it early; without one the socket is checked anyway.
        wait(200, port)
        if sock.IsReadable()
            want = limit - got
            if want > 16384 then want = 16384
            n = sock.Receive(bytes, got, want)
            if n <= 0 then exit while
            previous = got
            got = got + n
            if head = invalid
                for i = iifInt(previous > 3, previous, 3) to got - 1
                    if bytes[i] = 10 and bytes[i-1] = 13 and bytes[i-2] = 10 and bytes[i-3] = 13
                        head = ReplyHead(bytes)
                        scan.at = i + 1
                        exit for
                    end if
                end for
                if head = invalid and got >= 4096 then exit while
            end if
            if head <> invalid
                if not head.ok then exit while
                title = IcyTitle(bytes, scan, got)
                if scan.done then exit while
            end if
        end if
    end while
    sock.Close()
    return SocketAnswer(head, title, scan.done or got >= limit)
end function

' What was read of a stream: { title, location, cut }, invalid when it was refused or nothing came. cut: it sends
' titles, but the time or the connection ended before one was read whole, which says nothing about the song.
function SocketAnswer(head as Dynamic, title as String, whole as Boolean) as Dynamic
    if head = invalid or (not head.ok and head.location = "") then return invalid
    return { title: title, location: head.location, cut: head.ok and head.titles and not whole }
end function

' A song from the title its stream sent, read as in the Android app (RadioTrack): { title, art }. Most stations send
' "Artist - Title"; iHeartRadio's pack the name, the kind of spot and the cover's address into it:
' Artist - text="Song" song_spot="M" … amgArtworkURL="https://…", or title="Song",artist="Artist",url="song_spot="F" …".
' art is "" unless the station sent a cover. An ad or a station's own spot is no song: both "".
function ParseSong(raw as String) as Object
    none = { title: "", art: "" }
    q = Chr(34)
    if CreateObject("roRegex", "^[\s-]*(adContext=" + q + "|text=" + q + "Spot Block)", "").IsMatch(raw) then return none
    name = CreateObject("roRegex", "^(.*?)(^|[\s,])(text|title)=" + q + "([^" + q + "]*)" + q, "").Match(raw)
    packed = CreateObject("roRegex", "(song_spot|MediaBaseId|amgArtworkURL|cartcutId|spotInstanceId)=" + q, "").IsMatch(raw)
    if name.Count() < 5 or not packed then return { title: raw, art: "" }

    ' Music is "M"; stations mark some songs otherwise, and those name a recording by its number.
    spot = ExtractAttr(raw, "song_spot").Trim()
    recording = CreateObject("roRegex", "(TPID|MediaBaseId|amgTrackId|itunesTrackId)=" + q + "[1-9][0-9]*" + q, "")
    if spot <> "" and UCase(spot) <> "M" and not recording.IsMatch(raw) then return none

    artist = SongText(ExtractAttr(raw, "artist"))
    if artist = "" then artist = SongText(CreateObject("roRegex", "[\s-]+$", "").Replace(name[1], ""))
    title = SongText(name[4])
    if title = ""
        title = artist
    else if artist <> "" and Instr(1, LCase(title), LCase(artist)) = 0
        title = artist + " - " + title
    end if
    ' Covers are asked for over HTTPS only (an address with a port stays as it is). iHeartRadio's stand-in for a
    ' song without one isn't a cover.
    art = CreateObject("roRegex", "^http://(?=[^/:]+/)", "").Replace(ExtractAttr(raw, "amgArtworkURL").Trim(), "https://")
    if title = "" or not IsPublicHttps(art) or Instr(1, LCase(art), "assets.iheart.com/default/") > 0 then art = ""
    return { title: title, art: art }
end function

' An https address on a named public server: no user name or password, no IP address, no name of the home network.
' For addresses that anyone may have written (a station's title).
function IsPublicHttps(url as String) as Boolean
    ' The name's last part starts with a letter, which no IPv4 address does; IPv6 has "[" and ":".
    host = CreateObject("roRegex", "^https://((?:[a-z0-9_-]+\.)+[a-z][a-z0-9-]*)(?::[0-9]+)?(?:[/?#]\S*)?$", "i").Match(url)
    if host.Count() < 2 then return false
    return not CreateObject("roRegex", "\.(local|localhost|lan|home|internal)$", "i").IsMatch(host[1])
end function

' Not the file of the question before, which may still be ending: the next few have their own.
function SongFile() as String
    return "tmp:/song" + (m.top.token mod 4).ToStr() + ".bin"
end function

' The first 64 KB of a stream from a server that honours a range (the transfer then ends); nothing from one
' that answers without a range, invalid when no good answer came in time.
function RangeGet(url as String, headers as Object) as Dynamic
    bytes = CreateObject("roByteArray")
    if taskStopped() then return bytes
    path = SongFile()
    DeleteFile(path)
    sent = RequestHeaders(headers)
    sent["Icy-MetaData"] = "1"
    sent["Range"] = "bytes=0-65535"
    xfer = NewTransfer(url, sent)
    if not xfer.AsyncGetToFile(path) then return invalid
    msg = AwaitTransfer(xfer, 6000)
    code = 0
    if msg <> invalid then code = msg.GetResponseCode()
    if code = 206 then bytes.ReadFile(path)
    DeleteFile(path)
    if code < 200 or code >= 300 then return invalid
    return bytes
end function

' The text after the first StreamTitle=' up to its closing "';" in a stream's bytes (a byte array, or an array of
' numbers in the tests).
function IcyTitle(bytes as Object, scan = invalid as Dynamic, n = -1 as Integer) as String
    key = [83, 116, 114, 101, 97, 109, 84, 105, 116, 108, 101, 61, 39]
    if n < 0 then n = bytes.Count()
    last = n - key.Count()
    i = 0
    if scan <> invalid then i = scan.at
    while i < last
        if bytes[i] = 83
            j = 1
            while j < 13 and bytes[i + j] = key[j]
                j = j + 1
            end while
            if j = 13
                first = i + 13
                k = first
                while k < n and bytes[k] <> 0 and not (bytes[k] = 39 and k + 1 < n and bytes[k + 1] = 59)
                    k = k + 1
                end while
                if scan <> invalid
                    if k = n or (bytes[k] = 39 and k + 1 = n)
                        scan.at = i
                        return ""
                    end if
                    scan.done = true
                end if
                return SongText(Utf8Text(bytes, first, k))
            end if
        end if
        i = i + 1
    end while
    if scan <> invalid then scan.at = i
    return ""
end function

' Bytes from first up to (not with) last as text: UTF-8, or one character a byte (Latin-1) when they aren't.
function Utf8Text(bytes as Object, first as Integer, last as Integer) as String
    out = ""
    i = first
    while i < last
        b = bytes[i]
        size = 0
        if b >= 240 and b < 248
            size = 3
            code = b and 7
        else if b >= 224
            size = 2
            code = b and 15
        else if b >= 192
            size = 1
            code = b and 31
        end if
        ok = b >= 192 and b < 248 and i + size < last
        for j = 1 to size
            if ok
                c = bytes[i + j]
                if c < 128 or c >= 192 then ok = false
                code = code * 64 + (c and 63)
            end if
        end for
        if ok
            out = out + Chr(code)
            i = i + size + 1
        else
            out = out + Chr(b)
            i = i + 1
        end if
    end while
    return out
end function

' A title worth showing: trimmed, and not only separators.
function SongText(t as String) as String
    t = t.Trim()
    if t.Replace("-", "").Replace("|", "").Trim() = "" then return ""
    return t
end function

' A radio-browser path asked of its servers in turn, the one that answered last time first (remembered on the
' cache drive). Their replies are small: a server that doesn't answer within 6 seconds is passed over, the last
' one tried gets the usual 12.
function RadioGet(path as String) as String
    hosts = [
        "https://de1.api.radio-browser.info"
        "https://all.api.radio-browser.info"
        "https://fi1.api.radio-browser.info"
        "https://de2.api.radio-browser.info"
    ]
    file = CacheRoot() + "radio-host.txt"
    last = ""
    for each f in ListDir(CacheRoot())
        if f = "radio-host.txt" then last = ReadAsciiFile(file)
    end for
    for i = 1 to hosts.Count() - 1
        if hosts[i] = last
            hosts.Delete(i)
            hosts.Unshift(last)
            exit for
        end if
    end for
    for i = 0 to hosts.Count() - 1
        body = HttpGet(hosts[i] + path, iifInt(i < hosts.Count() - 1, 6, 12))
        if taskStopped() then return body
        if ValidDirectory(path, body)
            if hosts[i] <> last then WriteAsciiFile(file, hosts[i])
            return body
        end if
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
    seen = NewKeySet()
    lines = body.Split(Chr(10))
    for each rawLine in lines
        line = rawLine.Trim()
        if IsStreamLine(line)
            if not seen.DoesExist(line)
                seen[line] = true
                out.Push(line)
            end if
        end if
    end for
    return out
end function

' A playlist's group-title as its categories: "News;Undefined;Weather" is ["News", "Weather"].
function GroupList(raw as String) as Object
    out = []
    ' Most have one: no Split for those.
    parts = [raw]
    if Instr(1, raw, ";") > 0 then parts = raw.Split(";")
    for each part in parts
        name = part.Trim()
        if name <> "" and LCase(name) <> "undefined" then out.Push(name)
    end for
    return out
end function

' A stream iptv-org marks as working only in some countries ("[Geo-blocked]" after its name, or with another
' tag: "[Not 24/7;Geo-blocked]").
function MarkedGeoBlocked(text as String) as Boolean
    ' Asked of every line of the catalog's playlists: most have no bracket at all.
    if Instr(1, text, "[") = 0 then return false
    if m.geoTagRe = invalid then m.geoTagRe = CreateObject("roRegex", "\[[^\]]*geo-blocked[^\]]*\]", "i")
    return m.geoTagRe.IsMatch(text)
end function

' A playlist line that is a stream's address.
function IsStreamLine(line as String) as Boolean
    return Left(line, 7) = "http://" or Left(line, 8) = "https://"
end function

' What a playlist says about the stream that follows, before it has said anything.
function BlankM3uEntry() as Object
    return { name: "", id: "", logo: "", group: "", res: "", geo: false, agent: "", referrer: "" }
end function

' One row per channel: the streams of a channel (same tvg-id before "@") go together, the first one's details on the row.
function ParseM3u(body as String, defaultCountry as String) as Object
    out = []
    seen = NewKeySet()
    groups = NewKeySet()
    lines = body.Split(Chr(10))
    cur = BlankM3uEntry()
    if m.sizeTagRe = invalid
        m.sizeTagRe = CreateObject("roRegex", "\((\d+[pi])\)", "")
        m.noteTagRe = CreateObject("roRegex", "\[[^\]]*(geo-blocked|not 24/7)[^\]]*\]", "i")
    end if
    count = 0

    for each rawLine in lines
        count = count + 1
        ' A stopped task stops here too: nobody wants the rows.
        if count MOD 500 = 0 and taskStopped() then return []
        line = rawLine.Trim()
        if Left(line, 1) = "#"
            if Left(line, 7) = "#EXTINF"
                cur.id = ExtractAttr(line, "tvg-id")
                cur.logo = ExtractAttr(line, "tvg-logo")
                cur.agent = ""
                cur.referrer = ""
                cur.group = GroupList(ExtractAttr(line, "group-title")).Join(ValueSep())
                cur.name = M3uName(line)
                cur.geo = false
                ' Tags after the name: "[Geo-blocked]", "[Not 24/7]", "[Not 24/7;Geo-blocked]", "(720p)", "(1080i)".
                if Instr(1, cur.name, "[") > 0
                    cur.geo = MarkedGeoBlocked(cur.name)
                    cur.name = m.noteTagRe.ReplaceAll(cur.name, "").Trim()
                end if
                cur.res = ""
                if Instr(1, cur.name, "p)") > 0 or Instr(1, cur.name, "i)") > 0
                    size = m.sizeTagRe.Match(cur.name)
                    if size.Count() > 1
                        cur.res = size[1]
                        cur.name = m.sizeTagRe.ReplaceAll(cur.name, "").Trim()
                    end if
                end if
            else if Left(line, 27) = "#EXTVLCOPT:http-user-agent="
                cur.agent = Mid(line, 28).Trim()
            else if Left(line, 25) = "#EXTVLCOPT:http-referrer="
                cur.referrer = Mid(line, 26).Trim()
            end if
            ' Other M3U directives are ignored.
        else if seen.DoesExist(line)
            cur.name = ""
        else if IsStreamLine(line)
            seen[line] = true
            displayName = cur.name
            if displayName = "" then displayName = line
            middle = []
            if cur.res <> "" then middle.Push(cur.res)
            metaStr = M3uMeta(defaultCountry, cur.group, middle, cur.geo)
            key = FeedlessId(cur.id)
            stream = { url: line, quality: cur.res, title: displayName, feed: Mid(cur.id, Len(key) + 2), geo: cur.geo }
            ' Some streams only answer a certain browser or website.
            if cur.agent <> "" then stream.userAgent = cur.agent
            if cur.referrer <> "" then stream.referrer = cur.referrer
            if key <> "" and groups.DoesExist(key)
                g = out[groups[key]]
                if g.streams = invalid then g.streams = [g.first]
                g.streams.Push(stream)
            else
                if key <> "" then groups[key] = out.Count()
                item = {
                    id: iifStr(key <> "", key, line)
                    name: displayName
                    url: line
                    logo: cur.logo
                    meta: metaStr
                    country: defaultCountry
                    group: cur.group
                    geoBlocked: cur.geo
                    isRadio: false
                    first: stream
                }
                CopyHeaders(stream, item)
                out.Push(item)
            end if
            cur = BlankM3uEntry()
        end if
    end for
    for each c in out
        if c.streams <> invalid then JoinStreams(c, defaultCountry)
        c.Delete("first")
    end for
    return out
end function

' An #EXTINF line's name: what follows its attributes. They end at the first quote with a comma after it, so
' commas inside them don't split the name and a name keeps its own commas and quotes; without one, the first
' comma after the last quote.
function M3uName(line as String) as String
    Q = Chr(34)
    comma = Instr(1, line, Q + ",")
    if comma > 0
        comma = comma + 1
    else
        lastQ = 1
        at = Instr(1, line, Q)
        while at > 0
            lastQ = at
            at = Instr(at + 1, line, Q)
        end while
        comma = Instr(lastQ, line, ",")
    end if
    if comma = 0 then return ""
    return Mid(line, comma + 1).Trim()
end function

' A channel with several streams: region-locked ones last, the channel's name (the words all their titles start
' with), a label for each, and the row's details: "US  ·  News  ·  3 streams  ·  1080p / 720p".
sub JoinStreams(c as Object, country as String)
    open = []
    locked = []
    for each s in c.streams
        if s.geo then locked.Push(s) else open.Push(s)
    end for
    c.geoBlocked = (open.Count() = 0)
    open.Append(locked)
    c.streams = open

    words = c.streams[0].title.Split(" ")
    n = words.Count()
    for each s in c.streams
        w = s.title.Split(" ")
        k = 0
        while k < n and k < w.Count()
            if w[k] <> words[k] then exit while
            k = k + 1
        end while
        n = k
    end for
    name = ""
    for k = 0 to n - 1
        name = name + iifStr(k > 0, " ", "") + words[k]
    end for
    if name = "" then name = c.streams[0].title
    c.name = name

    qualities = []
    seenQ = {}
    plain = { sd: true, hd: true, fhd: true, uhd: true, "4k": true }
    for each s in c.streams
        if s.title <> name
            s.label = s.title
        else if s.feed <> "" and not plain.DoesExist(s.feed)
            s.label = s.feed
        else
            s.label = ""
        end if
        if s.quality <> "" and not seenQ.DoesExist(s.quality)
            ' Best first.
            seenQ[s.quality] = true
            at = 0
            while at < qualities.Count() and Val(qualities[at]) >= Val(s.quality)
                at = at + 1
            end while
            qualities.Push(s.quality)
            for k = qualities.Count() - 1 to at + 1 step -1
                qualities[k] = qualities[k - 1]
            end for
            qualities[at] = s.quality
        end if
        s.Delete("title")
        s.Delete("feed")
    end for

    first = c.streams[0]
    c.url = first.url
    ReplaceHeaders(first, c)
    middle = [c.streams.Count().ToStr() + " streams"]
    if qualities.Count() > 0 then middle.Push(qualities.Join(ValueSep()))
    c.meta = M3uMeta(country, c.group, middle, c.geoBlocked)
end sub

' A country list from either directory as {code, name[, count]} sorted by name, or invalid when the reply isn't a list.
' iptv-org countries have "code"; radio-browser ones have "iso_3166_1" and a station count, and only those with stations stay.
' What a playlist link plays: { hls: true } when it is an HLS stream itself, else { url } of the first stream it
' lists (M3U or PLS); { url: "" } when it has none. Blank lines and a byte order mark before it are skipped,
' as the Android app does.
function PlaylistStream(body as String) as Object
    t = body.Trim()
    if Left(t, 1) = Chr(65279) then t = Mid(t, 2).Trim()
    if Left(t, 7) = "#EXTM3U" and Instr(1, t, "#EXT-X-") > 0 then return { hls: true, url: "" }
    for each raw in t.Split(Chr(10))
        line = raw.Trim()
        low = LCase(line)
        eq = Instr(1, line, "=")
        if Left(low, 4) = "file" and eq > 0
            line = Mid(line, eq + 1).Trim()
            low = LCase(line)
        end if
        if Left(low, 7) = "http://" or Left(low, 8) = "https://" then return { hls: false, url: line }
    end for
    return { hls: false, url: "" }
end function

' The qualities to choose from in an HLS master playlist, best first: { label, kbps } each, where kbps caps the
' stream at that level. By height ("720p"); by bitrate ("2.65 Mbps") when the levels don't all give their size
' (Pluto TV), as the Android app does. Empty with fewer than two.
function StreamLevels(body as String) as Object
    heights = {}
    rates = {}
    missingHeight = false
    for each raw in body.Split(Chr(10))
        line = raw.Trim()
        if Left(line, 18) = "#EXT-X-STREAM-INF:"
            bw = Int(Val(levelAttr(line, "BANDWIDTH")))
            res = levelAttr(line, "RESOLUTION")
            x = Instr(1, LCase(res), "x")
            h = 0
            if x > 0 then h = Int(Val(Mid(res, x + 1)))
            if bw > 0
                rates[bw.ToStr()] = bw
                if h > 0
                    k = h.ToStr()
                    if heights[k] = invalid or heights[k] < bw then heights[k] = bw
                end if
            end if
            if h <= 0 then missingHeight = true
        end if
    end for
    out = []
    byRate = rates.Count() > 1 and (missingHeight or heights.Count() < 2)
    if byRate
        for each k in rates
            bw = rates[k]
            out.Push({ label: mbpsText(bw), kbps: Int((bw + 999) / 1000), n: bw })
        end for
    else if heights.Count() > 1
        for each k in heights
            out.Push({ label: k + "p", kbps: Int((heights[k] + 999) / 1000), n: Val(k) })
        end for
    end if
    ' Best first (a few levels: a simple insertion sort).
    for i = 1 to out.Count() - 1
        j = i
        while j > 0 and out[j - 1].n < out[j].n
            t = out[j - 1]
            out[j - 1] = out[j]
            out[j] = t
            j = j - 1
        end while
    end for
    return out
end function

' One attribute of an #EXT-X-STREAM-INF line, without quotes; "" when it isn't there.
function levelAttr(line as String, name as String) as String
    if m.levelRe = invalid then m.levelRe = {}
    ' After the tag's ":" or a comma, spaces or not; the value is quoted, or ends at the next comma.
    if m.levelRe[name] = invalid then m.levelRe[name] = CreateObject("roRegex", "[:,]\s*" + name + "\s*=\s*(" + Chr(34) + "[^" + Chr(34) + "]*|[^,]*)", "")
    got = m.levelRe[name].Match(line)
    if got.Count() < 2 then return ""
    return got[1].Replace(Chr(34), "").Trim()
end function

' The country codes that have a playlist, from the site's file list ("us.m3u"...); invalid when unknown.
function PlaylistCodes(body as String) as Dynamic
    if body = "" then return invalid
    listing = DirectoryJson(body)
    if type(listing) <> "roAssociativeArray" or type(listing.tree) <> "roArray" then return invalid
    if m.directoryTree.codes <> invalid then return m.directoryTree.codes
    codes = NewKeySet()
    for each f in listing.tree
        if type(f) = "roAssociativeArray" and IsStr(f.path) and Len(f.path) = 6 and Right(f.path, 4) = ".m3u"
            codes[UCase(Left(f.path, 2))] = true
        end if
    end for
    if codes.Count() = 0 then return invalid
    if codes.DoesExist("UK") then codes["GB"] = true
    m.directoryTree.codes = codes
    return codes
end function

' TV countries (only those with channels when withChannels is known) or radio countries with stations, A-Z.
' The countries to list. names (when given) gets every country's name by code, listed or not.
function ParseCountries(body as String, radio as Boolean, withChannels = invalid as Dynamic, names = invalid as Dynamic) as Object
    arr = DirectoryJson(body)
    if type(arr) <> "roArray" then return invalid
    codeKey = "code"
    if radio then codeKey = "iso_3166_1"
    out = []
    for each c in arr
        if type(c) = "roAssociativeArray" and IsStr(c[codeKey]) and IsStr(c.name)
            if Len(c[codeKey]) = 2 and c.name <> ""
                code = UCase(c[codeKey])
                if names <> invalid then names[code] = c.name
                if radio
                    include = positiveCount(c.stationcount)
                else
                    include = withChannels = invalid or withChannels.DoesExist(code)
                end if
                if include then out.Push({ code: code, name: c.name })
            end if
        end if
    end for
    out.SortBy("name", "i")
    return out
end function

' The newest release's version without its "v" (["1.2.3"]), or invalid.
function ParseRelease(body as String) as Object
    info = ParseJson(body)
    if type(info) <> "roAssociativeArray" or info.tag_name = invalid then return invalid
    tag = info.tag_name
    if LCase(Left(tag, 1)) = "v" then tag = Mid(tag, 2)
    return [tag]
end function

function ParseRadioStations(body as String) as Object
    out = []
    seen = NewKeySet()
    arr = DirectoryJson(body)
    if type(arr) <> "roArray" then return out
    for each s in arr
        station = RadioStation(s, seen)
        if station <> invalid then out.Push(station)
    end for
    return out
end function

' A text field of a parsed JSON object, or "" when it is missing, empty or not a text (a number, null).
function fieldText(s as Object, key as String) as String
    v = s[key]
    if IsStr(v) then return v
    return ""
end function

' One radio-browser station as a list item, or invalid when it has no name or address, or its address came earlier.
function RadioStation(s as Object, seen as Object) as Object
    if type(s) <> "roAssociativeArray" then return invalid
    url = fieldText(s, "url_resolved")
    if url = "" then url = fieldText(s, "url")
    name = fieldText(s, "name").Trim()
    if url = "" or name = "" then return invalid
    if seen.DoesExist(url) then return invalid
    seen[url] = true
    uuid = fieldText(s, "stationuuid")
    if uuid = "" then uuid = url
    logo = fieldText(s, "favicon")
    country = UCase(fieldText(s, "countrycode"))
    countryName = fieldText(s, "country")

    ' The code, as on TV rows: the directory's names run long ("The United States Of America").
    metaParts = []
    if country <> ""
        metaParts.Push(country)
    else if countryName <> ""
        metaParts.Push(countryName)
    end if
    genreTag = ""
    tags = ""
    if IsStr(s.tags) and s.tags <> ""
        tags = LCase(s.tags)
        tArr = s.tags.Split(",")
        tOut = []
        for each t in tArr
            tt = t.Trim()
            if tt <> "" and tOut.Count() < 2 then tOut.Push(tt)
        end for
        if tOut.Count() > 0
            metaParts.Push(tOut.Join(ValueSep()))
            genreTag = tOut[0]
        end if
    end if
    codecName = UCase(fieldText(s, "codec").Trim())
    if positiveCount(s.bitrate)
        codecPrefix = ""
        if codecName <> "" then codecPrefix = codecName + " "
        metaParts.Push(codecPrefix + s.bitrate.ToStr() + " kbps")
    else if codecName <> ""
        metaParts.Push(codecName)
    end if

    langStr = LCase(fieldText(s, "language"))
    langCodes = LCase(fieldText(s, "languagecodes"))

    return {
        id: uuid
        name: name
        url: url
        logo: logo
        meta: metaParts.Join(MetaSep())
        country: country
        tags: tags
        group: genreTag
        codec: codecName
        lang: langStr
        langCodes: langCodes
        geoBlocked: false
        isRadio: true
    }
end function

' ---------------------------------------------------------------- list cache
' Lists downloaded before are kept on the Roku's cache drive (cachefs:, which outlives the app and which the Roku
' empties itself when it needs room), so opening one again doesn't wait on the network. It takes no memory: at most
' CacheMaxFiles() lists (about 3 MB usually), the oldest leave first, and a list over 2 MB isn't kept.

' A list from the cache when one younger than maxAge seconds (and than the last Refresh) is there; otherwise
' downloaded, and kept when it came. A radio-browser path is asked of its servers in turn (RadioGet).
' iptv-org's site: lists, the API and the indexes.
function IptvUrl(path as String) as String
    return "https://iptv-org.github.io/" + path
end function

' How long kept lists are used (seconds): country lists a week (they rarely change), channel and station lists
' 12 hours (iptv-org rebuilds them daily).
function CountryListAge() as Integer
    return 7 * 86400
end function

function ChannelListAge() as Integer
    return 12 * 3600
end function

' Reuse the validated JSON when parsing this task's directory. The TV country task also reads a tree.
function DirectoryJson(body as String) as Dynamic
    slot = "directoryRows"
    if Left(body.Trim(), 1) = "{" then slot = "directoryTree"
    last = m[slot]
    if last <> invalid and last.body = body then return last.data
    data = ParseJson(body)
    m[slot] = { body: body, data: data }
    return data
end function

function positiveCount(value as Dynamic) as Boolean
    t = type(value)
    return (t = "Integer" or t = "roInt" or t = "LongInteger" or t = "roLongInteger") and value > 0
end function

function ValidDirectory(target as String, body as String) as Boolean
    if body = "" then return false
    if Right(target, 4) = ".m3u" then return Instr(1, body, "#EXTINF:") > 0 and (Instr(1, body, Chr(10) + "https://") > 0 or Instr(1, body, Chr(10) + "http://") > 0)
    if Instr(1, target, "/git/trees/") > 0 then return Left(body.Trim(), 1) = "{" and PlaylistCodes(body) <> invalid
    if Left(body.Trim(), 1) <> "[" then return false
    rows = DirectoryJson(body)
    if type(rows) <> "roArray" then return false
    stations = Instr(1, target, "/stations/") > 0
    if rows.Count() = 0 then return stations
    for each row in rows
        if type(row) = "roAssociativeArray" and fieldText(row, "name").Trim() <> ""
            if stations
                if fieldText(row, "url") <> "" or fieldText(row, "url_resolved") <> "" then return true
            else if Left(target, 6) = "/json/"
                if Len(fieldText(row, "iso_3166_1")) = 2 and positiveCount(row.stationcount) then return true
            else if Len(fieldText(row, "code")) = 2
                return true
            end if
        end if
    end for
    return false
end function

function CachedGet(target as String, maxAge as Integer, radio as Boolean) as String
    body = CacheRead(target, maxAge, m.top.newerThan)
    if ValidDirectory(target, body) then return body
    if radio
        body = RadioGet(target)
    else
        body = HttpGet(target)
        if not ValidDirectory(target, body) then body = ""
    end if
    if taskStopped() then return ""
    if body <> ""
        CacheWrite(target, body)
        return body
    end if
    ' The download failed: the copy kept before, however old (even after a Refresh), rather than nothing.
    body = OldCopy(target)
    if not ValidDirectory(target, body) then return ""
    m.gotOldCopy = true
    return body
end function

' The list kept for key whatever its age; "" when there is none.
function OldCopy(key as String) as String
    return CacheRead(key, 2147483647, 0)
end function

' The app's folder on the cache drive (the lists are in lists/ inside it).
function CacheRoot() as String
    if m.cacheRoot = invalid then m.cacheRoot = "cachefs:/"
    return m.cacheRoot
end function

function CacheDir() as String
    return CacheRoot() + "lists/"
end function

function CacheMaxFiles() as Integer
    return 12
end function

' A file name for a list: two small hashes of its address. The file starts with the whole address, so two
' addresses that hash alike only miss each other.
function CacheName(key as String) as String
    a = 0
    b = 0
    for i = 1 to Len(key)
        c = Asc(Mid(key, i, 1))
        a = (a * 31 + c) MOD 65521
        b = (b * 37 + c) MOD 65519
    end for
    return a.ToStr() + "_" + b.ToStr() + "-"
end function

' When a cache file was written, from its name (name-<seconds>.txt).
function CacheFileTime(file as String) as Integer
    rest = Mid(file, Instr(1, file, "-") + 1)
    return Left(rest, Instr(1, rest, ".") - 1).ToInt()
end function

' The list kept for key, or "" when there is none written after newerThan and younger than maxAge seconds.
function CacheRead(key as String, maxAge as Integer, newerThan as Dynamic) as String
    if maxAge <= 0 then return ""
    if newerThan = invalid then newerThan = 0
    prefix = CacheName(key)
    for each f in ListDir(CacheDir())
        if Left(f, Len(prefix)) = prefix
            at = CacheFileTime(f)
            if at < newerThan or nowEpoch() - at > maxAge then return ""
            text = ReadAsciiFile(CacheDir() + f)
            nl = Instr(1, text, Chr(10))
            if nl = 0 or Left(text, nl - 1) <> key then return ""
            return Mid(text, nl + 1)
        end if
    end for
    return ""
end function

' Keeps a downloaded list, in place of the one kept before for the same key; the oldest lists leave when there
' are more than CacheMaxFiles(), never the filters' catalog (tv-catalog: 8 MB of downloads to make again).
sub CacheWrite(key as String, body as String)
    if Len(body) > 2000000 then return
    dir = CacheDir()
    CreateDirectory(Left(dir, Len(dir) - 1))
    prefix = CacheName(key)
    pinned = CacheName("tv-catalog")
    kept = 0
    others = []
    for each f in ListDir(dir)
        if Left(f, Len(prefix)) = prefix
            DeleteFile(dir + f)
        else if Left(f, Len(pinned)) = pinned
            kept = 1
        else
            others.Push({ name: f, at: CacheFileTime(f) })
        end if
    end for
    if not WriteAsciiFile(dir + prefix + nowEpoch().ToStr() + ".txt", key + Chr(10) + body) then return
    others.SortBy("at")
    for i = 0 to others.Count() + kept - CacheMaxFiles()
        DeleteFile(dir + others[i].name)
    end for
end sub
