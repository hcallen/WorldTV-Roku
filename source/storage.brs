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
            hideGeo: "off", hideFailed: "off", tvCategory: "any", radioGenre: "any", broadcastLang: "any"
            previewSound: "on", infoSecs: "5", skipBrokenZap: "on", stallSecs: "15", captions: "off", health: "off"
            primeOnly: "off", primeFrom: "20", primeTo: "23"
            healthCorner: "top-right", skipFailedDays: "7"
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

' Writes [key, value] pairs with one flush. When they don't fit, the history kept on its own (streams that failed,
' Recent, stats) gives way step by step, so what the owner chose to save always wins. False, with everything as it
' was, when that doesn't help either. How much fits isn't assumed: a write or flush that fails tells.
function SafeRegWriteMany(pairs as Object) as Boolean
    ' The step that fitted last: later saves of the history start there instead of failing their way to it again.
    if m.historyStep = invalid then m.historyStep = 0
    freed = m.historyStep > 0 and FreesRoom(pairs)
    if TryRegWrites(CutHistory(pairs, m.historyStep, false))
        if freed then m.historyStep = 0
        return true
    end if
    for k = m.historyStep + 1 to HistorySteps().Count()
        if TryRegWrites(CutHistory(pairs, k, true))
            m.historyStep = k
            return true
        end if
    end for
    return false
end function

' The groups or own channels get shorter: there may be room for more of the history, so its next save tries it whole.
function FreesRoom(pairs as Object) as Boolean
    reg = WtvReg()
    for each p in pairs
        if (p[0] = "groups" or p[0] = "customs") and reg.Exists(p[0])
            if Len(p[1]) < Len(reg.Read(p[0])) then return true
        end if
    end for
    return false
end function

' What each step keeps: failed streams, Recent, the stats' plays outside the top 10, the top 10.
function HistorySteps() as Object
    return [[8, 12, 30, 10], [0, 12, 30, 10], [0, 8, 10, 10], [0, 4, 0, 5], [0, 0, 0, 0]]
end function

' The pairs with their history cut to a step (0: as it is). stored: the saved history they leave alone is cut too.
' The history goes first, so its room is free when the rest is written.
function CutHistory(pairs as Object, k as Integer, stored as Boolean) as Object
    if k = 0 then return pairs
    keep = HistorySteps()[k - 1]
    reg = WtvReg()
    history = { failed_urls: "", recents: "", stats_v1: "" }
    others = []
    keys = ["failed_urls", "recents", "stats_v1"]
    for each key in keys
        if stored and reg.Exists(key) then history[key] = reg.Read(key)
    end for
    for each p in pairs
        if history.DoesExist(p[0]) then history[p[0]] = p[1] else others.Push(p)
    end for
    out = []
    for each key in keys
        if hasText(history[key])
            v = ParseJson(history[key])
            if key = "failed_urls"
                TrimList(v, keep[0], true)
            else if key = "recents"
                TrimList(v, keep[1], false)
            else if type(v) = "roAssociativeArray"
                TrimList(v.more, keep[2], true)
                TrimList(v.top, keep[3], false)
            end if
            out.Push([key, FormatJson(v)])
        end if
    end for
    out.Append(others)
    return out
end function

' Shortens a list to n, from its start (oldest first) or its end.
sub TrimList(list as Dynamic, n as Integer, fromStart as Boolean)
    if type(list) <> "roArray" then return
    while list.Count() > n
        if fromStart then list.Shift() else list.Pop()
    end while
end sub

' Writes pairs with one flush. If a write or the flush fails, every key goes back to
' what it was (a failed flush may leave changed values in the pending registry).
function TryRegWrites(pairs as Object) as Boolean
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
    ' Last first: what grew shrinks again before what was cut gets its room back.
    for i = undo.Count() - 1 to 0 step -1
        u = undo[i]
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

' Several ([key, value] each) in one write; those that are so already, by default too, aren't written.
function SaveSettings(values as Object) as Boolean
    pairs = []
    for each v in values
        if Setting(v[0]) <> v[1] then pairs.Push(["set_" + v[0], v[1]])
    end for
    return pairs.Count() = 0 or SafeRegWriteMany(pairs)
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
    c.isRadio = (c.isRadio = true)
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
    item = { name: c.name, url: c.url }
    if c.isRadio = true then item.isRadio = true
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
    ' Never discard a custom link to fit the registry.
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
    return SafeRegWriteMany([["stats_v1", StoredStats(stats)], ["last_ch", FormatJson(CompactChannel(c))], ["recents", StoredList(recents)]])
end function

' Streams that failed, newest last: at most 25, as many as are kept. urls: when each failed (FailedHour).
function NewFailed() as Object
    return { list: [], urls: NewKeySet() }
end function

function LoadFailed() as Object
    f = NewFailed()
    undated = false
    parsed = ReadRegJson("failed_urls")
    if type(parsed) = "roArray"
        for each u in parsed
            if IsStr(u)
                ' "499201 https://…"; up to 0.6.2 the address alone, which counts as failed now.
                gap = Instr(1, u, " ")
                at = 0
                if gap > 1 then at = Int(Val(Left(u, gap - 1)))
                if at > 0
                    u = Mid(u, gap + 1)
                else
                    at = FailedHour()
                    undated = true
                end if
                if not f.urls.DoesExist(u) then AddFailed(f, u, at)
            end if
        end for
    end if
    ' Saved with their time once, or they would count as failed now at every start.
    if undated then SaveFailed(f)
    return f
end function

' The time as failed streams keep it: whole hours, short enough for the registry.
function FailedHour() as Integer
    return Int(nowEpoch() / 3600)
end function

sub AddFailed(f as Object, url as String, at as Integer)
    f.list.Push(url)
    f.urls[url] = at
    if f.list.Count() > 25 then f.urls.Delete(f.list.Shift())
end sub

' Gives streams that failed days ago or more another chance (days 0: never); returns whether there were any. One
' dated in the future (the clock was ahead) goes too, or it could stay for years. The next save leaves them out.
function DropExpired(f as Object, days as Integer) as Boolean
    if days <= 0 then return false
    now = FailedHour()
    dropped = false
    for i = f.list.Count() - 1 to 0 step -1
        at = f.urls[f.list[i]]
        if at > now or now - at >= days * 24
            f.urls.Delete(f.list[i])
            f.list.Delete(i)
            dropped = true
        end if
    end for
    return dropped
end function

' Marks a stream as failed or working again; returns whether that changed anything. One that fails again a day or
' more later starts its time over.
function MarkFailed(f as Object, url as String, failed as Boolean) as Boolean
    known = f.urls.DoesExist(url)
    if known = failed
        if not failed then return false
        if FailedHour() - f.urls[url] < 24 then return false
    end if
    if known
        f.urls.Delete(url)
        for i = 0 to f.list.Count() - 1
            if f.list[i] = url
                f.list.Delete(i)
                exit for
            end if
        end for
    end if
    if failed then AddFailed(f, url, FailedHour())
    return true
end function

function SaveFailed(f as Object) as Boolean
    dated = []
    for each u in f.list
        dated.Push(f.urls[u].ToStr() + " " + u)
    end for
    return SafeRegWrite("failed_urls", FormatJson(dated))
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
    ' A list of codes; a set of them ({"US": true}) as saved up to 0.6.2.
    cs = NewKeySet()
    if type(parsed.countries) = "roArray" or type(parsed.countries) = "roAssociativeArray"
        for each k in parsed.countries
            cs[IsoCountry(k)] = true
        end for
    end if
    parsed.countries = cs
    parsed.top = MergeStatKeys(parsed.top)
    parsed.more = MergeStatKeys(parsed.more, parsed.top)
    parsed.top.SortBy("plays", "r")
    ' None in stats saved up to 0.6.2.
    if type(parsed.days) <> "roArray" or parsed.days.Count() <> 31 then parsed.Delete("days")
    return parsed
end function

' The channel's entry in the stats, among the most played or those only counted; invalid when there is none.
function StatEntry(stats as Object, key as String) as Dynamic
    for each list in [stats.top, stats.more]
        if list <> invalid
            for each t in list
                if t.key = key then return t
            end for
        end if
    end for
    return invalid
end function

' Adds minutes to a channel's entry; one without any keeps no number, to save space.
sub CountMins(entry as Object, mins as Dynamic)
    if mins = invalid then return
    if entry.mins = invalid then entry.mins = mins else entry.mins = entry.mins + mins
end sub

' Minutes a channel was watched.
sub AddChannelMinutes(stats as Object, key as String, mins as Integer)
    entry = StatEntry(stats, key)
    if entry <> invalid then CountMins(entry, mins)
end sub

' Minutes watched (field "tvMins") or listened ("radioMins") today: in all and for the day.
' stats.days is one short list: the last day with any (LocalDay), the days in a row up to it, the most in a row
' ever, then the minutes of TV on the 14 days up to it and those of radio, oldest first.
sub AddWatchMinutes(stats as Object, field as String, mins as Integer, today as Integer)
    ' Not stats[field]: what ParseJson gave has "radiomins" there, which only stats.radioMins finds.
    if field = "radioMins" then stats.radioMins = stats.radioMins + mins else stats.tvMins = stats.tvMins + mins
    streak = 1
    best = 0
    old = stats.days
    if old <> invalid
        today = StatsDay(stats, today)
        if today = old[0] then streak = old[1]
        if today = old[0] + 1 then streak = old[1] + 1
        best = old[2]
    end if
    if streak > best then best = streak
    days = [today, streak, best]
    days.Append(RecentDays(stats, today))
    last = iifInt(field = "radioMins", 30, 16)
    days[last] = days[last] + mins
    stats.days = days
end sub

' The day minutes count for: today, or the last day with any when that is tomorrow (a clock set back, or another
' time zone, loses no day). One further ahead was saved with a wrong clock: counting goes on from the real today.
function StatsDay(stats as Object, today as Integer) as Integer
    if stats.days <> invalid and stats.days[0] = today + 1 then return today + 1
    return today
end function

' The minutes of TV on the 14 days up to today, oldest first, then those of radio.
function RecentDays(stats as Object, today as Integer) as Object
    out = []
    for i = 0 to 27
        v = 0
        if stats.days <> invalid
            at = i mod 14 + today - stats.days[0]
            if at >= 0 and at < 14 then v = stats.days[3 + (i \ 14) * 14 + at]
        end if
        out.Push(v)
    end for
    return out
end function

' Days in a row with something played, up to today, or up to yesterday while today has nothing yet.
function CurrentStreak(stats as Object, today as Integer) as Integer
    if stats.days = invalid or Abs(today - stats.days[0]) > 1 then return 0
    return stats.days[1]
end function

function LongestStreak(stats as Object) as Integer
    if stats.days = invalid then return 0
    return stats.days[2]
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
        ' StoredStats leaves out a key that the channel itself gives.
        if type(t) = "roAssociativeArray" and t.key = invalid and hasText(t.url) then t.key = ChannelKey(t)
        if type(t) = "roAssociativeArray" and t.key <> invalid
            if Left(t.key, 3) = "tv:" then t.key = "tv:" + FeedlessId(Mid(t.key, 4))
            if t.plays = invalid then t.plays = 0
            if hasText(t.url) then ExpandChannel(t) else CountryCodeFirst(t)
            if byKey.DoesExist(t.key)
                entry = byKey[t.key]
                entry.plays = entry.plays + t.plays
                CountMins(entry, t.mins)
            else
                byKey[t.key] = t
                out.Push(t)
            end if
        end if
    end for
    return out
end function

function SaveStats(stats as Object) as Boolean
    return SafeRegWrite("stats_v1", StoredStats(stats))
end function

' The stats as saved: channels as compact as in the other lists, countries as a list of codes. LoadStats puts back
' what is left out.
function StoredStats(stats as Object) as String
    slim = { tvMins: stats.tvMins, radioMins: stats.radioMins, countries: [], top: [], more: stats.more }
    if stats.days <> invalid then slim.days = stats.days
    for each code in stats.countries
        slim.countries.Push(code)
    end for
    for each t in stats.top
        item = CompactChannel(t)
        item.plays = t.plays
        CountMins(item, t.mins)
        if ChannelKey(item) <> t.key then item.key = t.key
        slim.top.Push(item)
    end for
    return FormatJson(slim)
end function

' newPlay false: another stream of a channel already counted; its entry follows the stream, its plays stay.
sub RecordChannelPlay(stats as Object, c as Object, newPlay = true as Boolean)
    if stats = invalid or c = invalid or not hasText(c.url) then return
    ' A list by category or language says no country: the channel's id does. One spelling per country, so the
    ' United Kingdom's channels (UK) and stations (GB) count as one.
    code = ""
    if IsStr(c.country) then code = c.country
    if code = "" then code = TvIdCountry(c)
    if Len(code) = 2 then stats.countries[IsoCountry(code)] = true
    k = ChannelKey(c)
    found = false
    for each t in stats.top
        if t.key = k
            if newPlay then t.plays = t.plays + 1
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
        if not newPlay then return
        codecVal = ""
        if c.codec <> invalid then codecVal = c.codec
        ' Plays from before it made the list.
        if stats.more = invalid then stats.more = []
        plays = 1
        mins = invalid
        for i = 0 to stats.more.Count() - 1
            if stats.more[i].key = k
                plays = stats.more[i].plays + 1
                mins = stats.more[i].mins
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
        CountMins(entry, mins)
        CopyHeaders(c, entry)
        stats.top.Push(entry)
    end if
    stats.top.SortBy("plays", "r")
    if stats.top.Count() > 10
        ' Keep counting what isn't in the top 10, with only its key to save space.
        out = stats.top.Pop()
        counted = { key: out.key, plays: out.plays }
        CountMins(counted, out.mins)
        stats.more.Push(counted)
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

' What tells one favorite from another: its channel, and which stream of a channel with several ("tied": each of
' them can be one).
function SavedKey(c as Object) as String
    return ChannelKey(c) + iifStr(c.tied = true, Chr(10) + c.url, "")
end function

function SameFavorite(f as Object, c as Object) as Boolean
    return SavedKey(f) = SavedKey(c)
end function

function FavoriteIn(favs as Object, c as Object) as Boolean
    return FavoriteAt(favs, c) >= 0
end function

' Where it is in the list; -1 when it isn't.
function FavoriteAt(favs as Object, c as Object) as Integer
    k = SavedKey(c)
    for i = 0 to favs.Count() - 1
        if SavedKey(favs[i]) = k then return i
    end for
    return -1
end function

' Two lists hold the same favorites in the same order.
function SameOrder(a as Object, b as Object) as Boolean
    if a.Count() <> b.Count() then return false
    for i = 0 to a.Count() - 1
        if not SameFavorite(a[i], b[i]) then return false
    end for
    return true
end function

' A group's channels with this one added at the end, or without it when it is there. A stream added replaces its
' channel saved whole (before streams could be saved), and leaves the channel's other streams saved.
function ToggleFavoriteList(favs as Object, c as Object) as Object
    removed = FavoriteIn(favs, c)
    k = ChannelKey(c)
    out = []
    for each f in favs
        keep = not SameFavorite(f, c)
        if keep and not removed and c.tied = true and f.tied <> true and ChannelKey(f) = k then keep = false
        if keep then out.Push(f)
    end for
    if not removed then out.Push(c)
    return { list: out, added: not removed }
end function

' ---- Groups of channels (TV's) and stations (Radio's): { name, radio, sort, items }, items in the order added.

' The groups saved. The favorites of 0.6.2 and before go into a group of this name, made when there is none, A to Z
' as they were listed: at the first start, and those added by going back to 0.6.2 for a while.
function LoadGroups(favoritesName as String) as Object
    groups = []
    parsed = ReadRegJson("groups")
    if type(parsed) = "roAssociativeArray" then groups = UnpackGroups(parsed)
    old = LoadChannelList("favorites") ' newest first
    if old.Count() = 0 then return groups
    for each radio in [false, true]
        at = GroupNamed(groups, favoritesName, radio)
        for i = old.Count() - 1 to 0 step -1
            if old[i].isRadio = radio
                if at < 0
                    groups.Push({ name: favoritesName, radio: radio, sort: "az", items: [] })
                    at = groups.Count() - 1
                end if
                if not FavoriteIn(groups[at].items, old[i]) then groups[at].items.Push(old[i])
            end if
        end for
    end for
    ' Not saved (no room): the favorites are still there, and go into the groups again at the next start.
    SaveGroups(groups)
    return groups
end function

' The old favorites, if any, go in the same write: all of it is saved, or nothing changes. They go first, so their
' room is free for the groups.
function SaveGroups(groups as Object) as Boolean
    pairs = [["groups", StoredGroups(groups)]]
    if WtvReg().Exists("favorites") then pairs.Unshift(["favorites", "[]"])
    return SafeRegWriteMany(pairs)
end function

' As saved, short: s the streams, each once however many groups it is in; g the groups: n name, r Radio's, o the
' order chosen, i which streams.
function StoredGroups(groups as Object) as String
    streams = []
    known = NewKeySet()
    out = []
    for each g in groups
        picks = []
        for each c in g.items
            k = SavedKey(c)
            if not known.DoesExist(k)
                known[k] = streams.Count()
                streams.Push(PackedStream(c))
            end if
            picks.Push(known[k])
        end for
        packed = { n: g.name, i: picks }
        if g.radio then packed.r = 1
        if g.sort <> "own" then packed.o = g.sort
        out.Push(packed)
    end for
    return FormatJson({ g: out, s: streams })
end function

' The short names of a saved stream's fields, and what each is when it isn't stored: the country and the category
' are mostly what the details start with. The fields in lower case, as ParseJson gives them.
function PackedFields(meta as String) as Object
    parts = [""]
    if meta <> "" then parts = meta.Split(MetaSep())
    category = ""
    if parts.Count() > 1 then category = parts[1]
    return [["l", "logo", ""], ["k", "codec", ""], ["c", "country", parts[0]], ["g", "group", category], ["a", "useragent", ""], ["f", "referrer", ""]]
end function

function PackedStream(c as Object) as Object
    out = { n: c.name, u: c.url }
    if hasText(c.id) and c.id <> c.url then out.i = c.id
    if c.tied = true then out.t = 1
    meta = ""
    if hasText(c.meta) then meta = c.meta
    ' MetaSep() can take 10 characters in JSON, "|" takes 1. Details that have a "|" of their own are stored whole.
    if Instr(1, meta, "|") > 0
        out.w = meta
    else if meta <> ""
        out.m = meta.Replace(MetaSep(), "|")
    end if
    for each f in PackedFields(meta)
        v = c[f[1]]
        if v = invalid then v = ""
        if v <> f[2] then out[f[0]] = v
    end for
    return out
end function

function UnpackedStream(p as Object, radio as Boolean) as Object
    c = { name: p.n, url: p.u, id: p.i, isRadio: radio, meta: "" }
    if c.id = invalid then c.id = c.url
    if p.t = 1 then c.tied = true
    if p.m <> invalid then c.meta = p.m.Replace("|", MetaSep())
    if p.w <> invalid then c.meta = p.w
    for each f in PackedFields(c.meta)
        v = p[f[0]]
        if v = invalid then v = f[2]
        c[f[1]] = v
    end for
    return c
end function

function UnpackGroups(parsed as Object) as Object
    groups = []
    if type(parsed.g) <> "roArray" or type(parsed.s) <> "roArray" then return groups
    unpacked = {}
    for each p in parsed.g
        g = { name: p.n, radio: p.r = 1, sort: "own", items: [] }
        if p.o <> invalid then g.sort = p.o
        for each i in p.i
            k = i.ToStr()
            if unpacked[k] = invalid and parsed.s[i] <> invalid then unpacked[k] = UnpackedStream(parsed.s[i], g.radio)
            if unpacked[k] <> invalid then g.items.Push(unpacked[k])
        end for
        groups.Push(g)
    end for
    return groups
end function

' Groups to change and save before they take the place of those in use.
function CopyGroups(groups as Object) as Object
    out = []
    for each g in groups
        copy = { name: g.name, radio: g.radio, sort: g.sort, items: [] }
        copy.items.Append(g.items)
        out.Push(copy)
    end for
    return out
end function

' Which group has this name in its mode, upper or lower case alike; -1 when none.
function GroupNamed(groups as Object, name as String, radio as Boolean) as Integer
    for i = 0 to groups.Count() - 1
        if groups[i].radio = radio and LCase(groups[i].name) = LCase(name) then return i
    end for
    return -1
end function

' Every channel and station in a group, once.
function GroupedChannels(groups as Object) as Object
    out = []
    seen = NewKeySet()
    for each g in groups
        for each c in g.items
            k = SavedKey(c)
            if not seen.DoesExist(k)
                seen[k] = true
                out.Push(c)
            end if
        end for
    end for
    return out
end function

' An order that what is watched changes.
function SortsByWatching(sort as String) as Boolean
    return sort = "often" or sort = "longest"
end function

' A group's channels in an order: "own" (as added), "az", or most "often" or "longest" watched first. Those level,
' and those the stats don't know, stay as added.
function GroupSorted(items as Object, sort as String, stats as Object) as Object
    if sort = "az" then return SortedByName(items, "name")
    if not SortsByWatching(sort) then return items
    watched = NewKeySet()
    counted = iifStr(sort = "often", "plays", "mins")
    for each list in [stats.top, stats.more]
        for each t in list
            if t[counted] <> invalid then watched[t.key] = t[counted]
        end for
    end for
    out = []
    counts = []
    for each c in items
        n = watched[ChannelKey(c)]
        if n = invalid then n = 0
        at = out.Count()
        while at > 0
            if counts[at - 1] >= n then exit while
            at = at - 1
        end while
        ' Inserted at its place: the ones after it move down.
        out.Push(c)
        counts.Push(n)
        for i = out.Count() - 1 to at + 1 step -1
            out[i] = out[i - 1]
            counts[i] = counts[i - 1]
        end for
        out[at] = c
        counts[at] = n
    end for
    return out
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
