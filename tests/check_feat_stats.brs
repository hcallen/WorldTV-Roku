' The 14-day chart and the streaks in Stats, and the time watched under the preview.
sub checkStatsFeatures()
    checkDayMinutes()
    checkStreaks()
    checkClockAhead()
    checkDaysSaved()
    checkChannelMinutes()
    checkMinutesOnSavedStats()
    checkCountedMinute()
    checkDayChart()
    checkWatchedLine()
    checkClearedWhilePlaying()
end sub

' The 14 days up to today as text, TV then radio: "0 0 … 5 | 0 … 0".
function daysLine(stats as Object, today as Integer) as String
    out = ""
    days = RecentDays(stats, today)
    for i = 0 to 27
        out = out + iifStr(i = 14, "| ", "") + days[i].ToStr() + " "
    end for
    return out.Trim()
end function

' Day 20452 is December 30, 2025; 20454 is January 1, 2026.
sub checkDayMinutes()
    s = NewStats()
    check(daysLine(s, 20452) = "0 0 0 0 0 0 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 0 0 0 0 0 0", "nothing played: 14 empty days")
    AddWatchMinutes(s, "tvMins", 2, 20452)
    AddWatchMinutes(s, "tvMins", 3, 20452)
    AddWatchMinutes(s, "radioMins", 7, 20452)
    check(daysLine(s, 20452) = "0 0 0 0 0 0 0 0 0 0 0 0 0 5 | 0 0 0 0 0 0 0 0 0 0 0 0 0 7", "a day's minutes add up, TV and radio apart: " + daysLine(s, 20452))
    check(s.tvMins = 5 and s.radioMins = 7, "and count in all")
    ' Past midnight, then a day without anything, into the new year.
    AddWatchMinutes(s, "tvMins", 1, 20453)
    AddWatchMinutes(s, "radioMins", 4, 20455)
    check(daysLine(s, 20455) = "0 0 0 0 0 0 0 0 0 0 5 1 0 0 | 0 0 0 0 0 0 0 0 0 0 7 0 0 4", "each day keeps its own: " + daysLine(s, 20455))
    check(daysLine(s, 20457) = "0 0 0 0 0 0 0 0 5 1 0 0 0 0 | 0 0 0 0 0 0 0 0 7 0 0 4 0 0", "days pass without playing: " + daysLine(s, 20457))
    check(daysLine(s, 20465) = "5 1 0 0 0 0 0 0 0 0 0 0 0 0 | 7 0 0 4 0 0 0 0 0 0 0 0 0 0", "the 14th day back is still there")
    AddWatchMinutes(s, "tvMins", 9, 20466)
    check(daysLine(s, 20466) = "1 0 0 0 0 0 0 0 0 0 0 0 0 9 | 0 0 4 0 0 0 0 0 0 0 0 0 0 0", "the 15th is gone: " + daysLine(s, 20466))
    check(daysLine(s, 20480) = "0 0 0 0 0 0 0 0 0 0 0 0 0 0 | 0 0 0 0 0 0 0 0 0 0 0 0 0 0", "two weeks away: empty again")
    AddWatchMinutes(s, "tvMins", 1, 20465)
    check(daysLine(s, 20466) = "1 0 0 0 0 0 0 0 0 0 0 0 0 10 | 0 0 4 0 0 0 0 0 0 0 0 0 0 0", "a clock set back loses no day")
    check(s.tvMins = 16 and s.radioMins = 11, "the totals keep everything")

    ' Local days: the same day number all day, one more at midnight (roDateTime gives the local clock).
    dt = CreateObject("roDateTime")
    dt.ToLocalTime()
    shown = CreateObject("roDateTime")
    shown.FromSeconds(LocalDay() * 86400)
    check(shown.GetYear() = dt.GetYear() and shown.GetMonth() = dt.GetMonth() and shown.GetDayOfMonth() = dt.GetDayOfMonth(), "today is the day on the Roku's clock")
end sub

sub checkStreaks()
    s = NewStats()
    check(CurrentStreak(s, 100) = 0 and LongestStreak(s) = 0, "none yet")
    for each day in [100, 100, 101, 102]
        AddWatchMinutes(s, "tvMins", 1, day)
    end for
    check(CurrentStreak(s, 102) = 3 and LongestStreak(s) = 3, "three days in a row, one of them twice")
    check(CurrentStreak(s, 103) = 3, "today has nothing yet: still going")
    check(CurrentStreak(s, 104) = 0 and LongestStreak(s) = 3, "a missed day ends it, the longest stays")
    AddWatchMinutes(s, "radioMins", 1, 104)
    AddWatchMinutes(s, "tvMins", 1, 105)
    check(CurrentStreak(s, 105) = 2 and LongestStreak(s) = 3, "a new one starts, radio counts too")
    for day = 106 to 121
        AddWatchMinutes(s, "tvMins", 1, day)
    end for
    check(CurrentStreak(s, 121) = 18 and LongestStreak(s) = 18, "longer than the 14 days kept")
end sub

' Minutes saved while the Roku's clock was wrong, a month or a few days ahead.
sub checkClockAhead()
    for each ahead in [30, 5]
        s = NewStats()
        for day = 97 to 99
            AddWatchMinutes(s, "tvMins", 1, day + ahead)
        end for
        check(CurrentStreak(s, 99 + ahead) = 3 and CurrentStreak(s, 97) = 0, "days still to come are no streak")
        AddWatchMinutes(s, "tvMins", 4, 97)
        AddWatchMinutes(s, "radioMins", 2, 98)
        days = RecentDays(s, 98)
        check(s.days[0] = 98 and days[12] = 4 and days[27] = 2, "the clock is right again: today counts: " + daysLine(s, 98))
        check(CurrentStreak(s, 98) = 2 and LongestStreak(s) = 3 and s.tvMins = 7, "a new streak goes on, the longest and the totals stay")
    end for
    ' One day ahead is another time zone: that day goes on, on the chart and in the streak.
    s = NewStats()
    AddWatchMinutes(s, "tvMins", 1, 100)
    AddWatchMinutes(s, "tvMins", 1, 101)
    AddWatchMinutes(s, "tvMins", 1, 100)
    check(s.days[0] = 101 and CurrentStreak(s, 100) = 2 and RecentDays(s, 101)[13] = 2, "a day ahead loses no day")
end sub

sub checkDaysSaved()
    s = NewStats()
    SaveStats(s)
    bare = Len(m.registry.data["stats_v1"])
    ' The most it takes: every day of two weeks, over ten hours of each.
    for day = 20809 to 20822
        AddWatchMinutes(s, "tvMins", 600, day)
        AddWatchMinutes(s, "radioMins", 601, day)
    end for
    SaveStats(s)
    size = Len(m.registry.data["stats_v1"]) - bare
    check(size <= 145, "two full weeks are small: " + size.ToStr())
    again = LoadStats()
    check(daysLine(again, 20822) = "600 600 600 600 600 600 600 600 600 600 600 600 600 600 | 601 601 601 601 601 601 601 601 601 601 601 601 601 601", "they load as they were")
    check(CurrentStreak(again, 20822) = 14 and LongestStreak(again) = 14, "so do the streaks")
    ' 0.6.2 kept none; a list of another length is left out.
    m.registry.data["stats_v1"] = FormatJson({ tvMins: 60, radioMins: 5, countries: { US: true }, top: [{ key: "tv:a", id: "a", name: "A", url: "a", plays: 3 }], more: [{ key: "tv:b", plays: 2 }] })
    old = LoadStats()
    check(old.tvMins = 60 and CurrentStreak(old, 20822) = 0 and StatEntry(old, "tv:a").plays = 3 and StatEntry(old, "tv:a").mins = invalid, "0.6.2's stats load, without days")
    AddWatchMinutes(old, "tvMins", 1, 20822)
    AddChannelMinutes(old, "tv:b", 1)
    check(CurrentStreak(old, 20822) = 1 and old.tvMins = 61 and StatEntry(old, "tv:b").mins = 1, "and go on from there")
    m.registry.data["stats_v1"] = FormatJson({ tvMins: 1, radioMins: 0, days: [1, 2, 3] })
    check(LoadStats().days = invalid, "a broken list of days is left out")
    m.registry.data.Delete("stats_v1")
end sub

sub checkChannelMinutes()
    s = NewStats()
    a = { id: "A.us", name: "A", url: "a1", isRadio: false }
    RecordChannelPlay(s, a)
    AddWatchMinutes(s, "tvMins", 4, 100)
    AddChannelMinutes(s, ChannelKey(a), 4)
    AddWatchMinutes(s, "tvMins", 2, 100)
    AddChannelMinutes(s, "tv:other", 2)
    check(StatEntry(s, "tv:A.us").mins = 4 and s.tvMins = 6, "a channel's minutes; one the stats don't have only counts in all")
    ' Ten others push A out of the most played: its time goes along, and comes back with it.
    for i = 1 to 10
        for twice = 1 to 2
            RecordChannelPlay(s, { id: "c" + i.ToStr(), name: "C", url: "c", isRadio: false })
        end for
    end for
    check(s.top.Count() = 10 and s.more.Count() = 1 and s.more[0].key = "tv:A.us" and s.more[0].mins = 4, "out of the ten: the time stays")
    AddWatchMinutes(s, "tvMins", 1, 100)
    AddChannelMinutes(s, "tv:A.us", 1)
    SaveStats(s)
    s = LoadStats()
    check(StatEntry(s, "tv:A.us").mins = 5, "it goes on counting there, and is saved")
    for i = 1 to 3
        RecordChannelPlay(s, a)
    end for
    check(s.top[0].key = "tv:A.us" and s.top[0].plays = 4 and s.top[0].mins = 5, "back among the ten with its time")
    SaveStats(s)
    s = LoadStats()
    check(s.top[0].key = "tv:A.us" and s.top[0].mins = 5, "saved there too")
    check(Instr(1, m.registry.data["stats_v1"], "mins" + Chr(34) + ":0") = 0 and StatEntry(s, "tv:c1").mins = invalid, "a channel without a minute keeps no number")
    ' Saved per stream long ago: one channel, both times.
    both = MergeStatKeys([{ key: "tv:B.us@East", plays: 1, mins: 3 }, { key: "tv:B.us@West", plays: 1, mins: 4 }])
    check(both.Count() = 1 and both[0].mins = 7, "a channel's streams add up")
    m.registry.data.Delete("stats_v1")
end sub

' Stats as a Roku saves them, every name in lower case, and as they read back there (tests/roku_json.brs): a
' minute counts, and a stream's own headers go when it is played without.
sub checkMinutesOnSavedStats()
    q = Chr(34)
    m.registry.data["stats_v1"] = "{'tvmins':60,'radiomins':5,'countries':['US'],'more':[],'top':[{'key':'tv:A.us','id':'A.us','name':'A','url':'a','useragent':'Agent/1','referrer':'https://r.example/','plays':3}]}".Replace("'", q)
    s = LoadStats()
    AddWatchMinutes(s, "tvMins", 2, 100)
    AddChannelMinutes(s, "tv:A.us", 2)
    AddWatchMinutes(s, "radioMins", 1, 100)
    check(s.tvMins = 62 and s.radioMins = 6 and s.top[0].mins = 2, "minutes are added to saved stats")
    SaveStats(s)
    s = LoadStats()
    check(s.tvMins = 62 and s.radioMins = 6 and s.top[0].userAgent = "Agent/1", "and saved with them")
    RecordChannelPlay(s, { id: "A.us", name: "A", url: "a2", isRadio: false })
    check(s.top[0].url = "a2" and s.top[0].userAgent = invalid and s.top[0].referrer = invalid, "another stream's headers aren't kept")
    m.registry.data.Delete("stats_v1")
end sub

' A minute counted while playing, end to end: for the channel that played, even when the next one is tuned already.
sub checkCountedMinute()
    resetTestOverlays()
    m.browseGroup = { visible: true }
    m.watchTimer = {}
    m.watchClock = invalid
    resetWatchTime()
    m.watchDirtyMins = 0
    m.stats = NewStats()
    a = { id: "A.us", name: "A", url: "a", isRadio: false }
    b = { id: "B.us", name: "B", url: "b", isRadio: false }
    RecordChannelPlay(m.stats, a)
    RecordChannelPlay(m.stats, b)
    before = m.registry.flushes
    m.current = a
    trackWatch(true)
    m.watchClock = { ms: 60000, TotalMilliseconds: testElapsed, Mark: testMark }
    onWatchTick()
    check(m.nowWatchedRow.visible and m.nowWatched.text = "Watched 1 min  ·  once", "the line says so: " + m.nowWatched.text)
    m.watchClock.ms = 60000
    m.current = b
    trackWatch(false)
    check(StatEntry(m.stats, "tv:A.us").mins = 2 and StatEntry(m.stats, "tv:B.us").mins = invalid, "the channel left gets its last minute, not the next one")
    check(RecentDays(m.stats, LocalDay())[13] = 2 and CurrentStreak(m.stats, LocalDay()) = 1, "counted for today")
    check(m.registry.flushes = before, "a minute writes nothing by itself")
    m.nowWatchedRow.visible = false
end sub

' A Label's or bar's place among a day's children (buildDayBars): the letter, TV, radio.
function dayNode(day as Integer, which as Integer) as Object
    return m.statBars.getChild(day).getChild(which)
end function

sub checkDayChart()
    ' Two marks, each a round time, that the longest day fits under.
    check(chartStep(0) = 1 and chartStep(2) = 1 and chartStep(3) = 2 and chartStep(45) = 30 and chartStep(61) = 60 and chartStep(1440) = 720, "the scale's middle mark")
    check(FormatJson(barHeights(60, 30, 120)) = "[76,38]", "an hour of TV is half the chart, half an hour of radio a quarter")
    check(FormatJson(barHeights(120, 0, 120)) = "[152,0]" and FormatJson(barHeights(0, 0, 120)) = "[0,0]", "the whole chart, and nothing")
    check(FormatJson(barHeights(1, 0, 1440)) = "[3,0]" and FormatJson(barHeights(0, 1, 1440)) = "[0,3]", "one minute beside a long day still shows, in its colour")

    ' On a Roku a new node is at [0, 0]; brs's own start without a place, fakeLabel's as on the Roku.
    m.statBars = fakeLabel()
    for each id in ["statTime", "statStreak", "statLongest", "statMarkTop", "statMarkMid"]
        m[id] = {}
    end for
    ' A first day of two hours fills the chart, from its top line, and stands in the middle of its 34.
    s = NewStats()
    AddWatchMinutes(s, "tvMins", 120, 20809)
    showDayBars(RecentDays(s, 20809), 20809)
    bar = dayNode(13, 1)
    check(bar.height = 152 and bar.translation[0] = 6 and bar.translation[1] = 0, "a bar as high as the chart: " + FormatJson(bar.translation))
    m.statBars = fakeLabel()
    ' December 22, 2026 (day 20809) is a Tuesday: the first of the 14 days is a Wednesday.
    s = NewStats()
    AddWatchMinutes(s, "tvMins", 60, 20808)
    AddWatchMinutes(s, "radioMins", 30, 20808)
    AddWatchMinutes(s, "tvMins", 30, 20809)
    showDayBars(RecentDays(s, 20809), 20809)
    check(m.statBars.getChildCount() = 14 and m.statMarkMid.text = "1h" and m.statMarkTop.text = "2h", "14 days, up to two hours")
    letters = ""
    for i = 0 to 13
        letters = letters + dayNode(i, 0).text
    end for
    check(letters = "WTFSSMTWTFSSMT", "each under its weekday, today last: " + letters)
    tv = dayNode(12, 1)
    radio = dayNode(12, 2)
    check(tv.height = 76 and tv.translation[1] = 76 and radio.height = 38 and radio.translation[1] = 38, "yesterday's radio stands on its TV")
    check(tv.visible and radio.visible and dayNode(13, 1).height = 38 and dayNode(13, 1).translation[1] = 114 and not dayNode(13, 2).visible, "today has TV only")
    check(not dayNode(0, 1).visible and not dayNode(0, 2).visible, "a day without anything has no bar")

    ' Open while something plays: the same nodes, and the cards follow.
    dayNode(12, 1).id = "kept"
    resetTestOverlays()
    m.browseGroup = { visible: false }
    m.statsOverlay.visible = true
    m.stats = NewStats()
    m.stats.tvMins = 119
    m.current = { id: "A.us", name: "A", url: "a", isRadio: false }
    m.watchClock = invalid
    m.watchTimer = {}
    resetWatchTime()
    m.watchDirtyMins = 0
    trackWatch(true)
    m.watchClock = { ms: 60000, TotalMilliseconds: testElapsed, Mark: testMark }
    onWatchTick()
    check(m.statTime.value = "2h 0m" and m.statTime.sub = "TV 2h · Radio 0m", "the time card: " + m.statTime.value + ", " + m.statTime.sub)
    check(m.statStreak.value = "1 day" and m.statLongest.value = "1 day", "the streaks")
    check(m.statBars.getChildCount() = 14 and dayNode(12, 1).id = "kept" and dayNode(13, 1).height = 76 and m.statMarkTop.text = "2m", "a minute of today is half of two, in the same chart")
    m.statsOverlay.visible = false
    m.watchClock.ms = 60000
    onWatchTick()
    check(m.stats.tvMins = 121 and m.statTime.value = "2h 0m" and dayNode(13, 1).height = 76, "nothing is drawn while Stats is closed")
    trackWatch(false)
    ' The last day saved is tomorrow's (another time zone): it is the chart's last day.
    m.stats = NewStats()
    AddWatchMinutes(m.stats, "tvMins", 2, LocalDay() + 1)
    showStatTimes()
    check(dayNode(13, 1).height = 152 and m.statStreak.value = "1 day", "a day ahead shows")
    check(daysText(0) = "0 days" and daysText(12) = "12 days" and longTime(45) = "45 min" and longTime(1565) = "26h 5m", "days and times as text")
end sub

sub checkWatchedLine()
    resetTestOverlays()
    m.browseGroup = { visible: true }
    m.stats = NewStats()
    tv = { id: "A.us", name: "A", url: "a", isRadio: false }
    fm = { id: "f", name: "F", url: "f", isRadio: true }
    m.current = tv
    showWatched()
    check(watchedLine(invalid) = "" and not m.nowWatchedRow.visible and m.nowDivider.translation[1] = 106 and m.listKeys.translation[1] = 128, "never watched: no line, and no room taken")
    RecordChannelPlay(m.stats, tv)
    check(watchedLine(tv) = "Once", "before a whole minute, only the times")
    RecordChannelPlay(m.stats, tv)
    AddWatchMinutes(m.stats, "tvMins", 2, 100)
    AddChannelMinutes(m.stats, ChannelKey(tv), 2)
    check(watchedLine(tv) = "Watched 2 min  ·  2 times", "the time first: " + watchedLine(tv))
    RecordChannelPlay(m.stats, fm)
    AddWatchMinutes(m.stats, "radioMins", 200, 100)
    AddChannelMinutes(m.stats, ChannelKey(fm), 200)
    check(watchedLine(fm) = "Listened 3h 20m  ·  once", "a station is listened to: " + watchedLine(fm))

    showWatched()
    check(m.nowWatchedRow.visible and m.nowWatched.text = "Watched 2 min  ·  2 times", "it shows")
    check(m.nowDivider.translation[1] = 146 and m.listKeys.translation[1] = 168, "the keys move down for it")
    ' A station's song goes above it, and the keys below both.
    m.current = fm
    m.nowSong = { id: "nowSong" }
    m.radioStageSong = {}
    m.radioStageMetaRow = { id: "radioStageMetaRow", translation: [960, 608] }
    m.radioStageClock = { id: "radioStageClock", translation: [260, 650] }
    m.fullscreen = false
    showWatched()
    m.song = { url: "f", title: "Naima" }
    showSong()
    check(m.nowWatchedRow.translation[1] = 136 and m.nowDivider.translation[1] = 186 and m.listKeys.translation[1] = 208, "song, time, keys: a line each")
    ' Same numbers: nothing is set again (a list set again would lose its mark).
    m.listKeys.translation.Push("same")
    showWatched()
    showSong()
    check(m.listKeys.translation.Count() = 3, "nothing moves when nothing changed")
    m.song = { url: "", title: "" }
    showSong()
    check(m.nowWatchedRow.translation[1] = 96 and m.listKeys.translation[1] = 168, "the song ends: up one line")

    ' Full screen hides it: it waits, and is right on the way back.
    m.rootBg = { visible: true }
    m.fullscreen = true
    syncCovered()
    AddWatchMinutes(m.stats, "radioMins", 1, 100)
    AddChannelMinutes(m.stats, ChannelKey(fm), 1)
    showWatched()
    check(m.nowWatched.text = "Listened 3h 20m  ·  once", "not set while hidden")
    m.fullscreen = false
    syncCovered()
    check(m.nowWatched.text = "Listened 3h 21m  ·  once", "set again as the preview comes back")

    ' Clear stats, chosen in Settings: the line, the days and the streaks go.
    m.settingsOverlay.visible = true
    syncCovered()
    m.watchClock = invalid
    m.playRecorded = false
    clearData("clearStats")
    m.settingsOverlay.visible = false
    syncCovered()
    check(not m.nowWatchedRow.visible and m.listKeys.translation[1] = 128, "cleared: the line and its room are gone")
    check(m.stats.days = invalid and LoadStats().days = invalid and LongestStreak(m.stats) = 0, "so are the days and the streaks")
    m.current = invalid
end sub

' Clear stats while something plays: what is on counts as one play and goes on from there.
sub checkClearedWhilePlaying()
    resetTestOverlays()
    m.browseGroup = { visible: true }
    m.watchTimer = {}
    m.fullscreen = false
    m.sleepEnded = false
    m.streamFailed = false
    a = { id: "A.us", name: "A", url: "a", country: "US", isRadio: false }
    m.current = a
    m.stats = NewStats()
    for i = 1 to 3
        RecordChannelPlay(m.stats, a)
    end for
    AddWatchMinutes(m.stats, "tvMins", 50, LocalDay())
    AddChannelMinutes(m.stats, ChannelKey(a), 50)
    m.playRecorded = true
    m.playCounted = true
    m.watchClock = invalid
    trackWatch(true)
    clearData("clearStats")
    check(m.stats.top.Count() = 1 and m.stats.top[0].plays = 1 and m.stats.top[0].mins = invalid and m.stats.tvMins = 0, "cleared: one play of what is on, no time")
    check(LoadStats().top.Count() = 1 and LoadStats().top[0].key = "tv:A.us", "saved like that")
    m.watchClock = { ms: 60000, TotalMilliseconds: testElapsed, Mark: testMark }
    onWatchTick()
    check(StatEntry(m.stats, "tv:A.us").mins = 1 and m.nowWatched.text = "Watched 1 min  ·  once", "its next minute counts: " + m.nowWatched.text)
    trackWatch(false)

    ' Stopped by the sleep timer, or another stream still loading: a play once it plays again, not before.
    m.sleepEnded = true
    clearData("clearStats")
    check(m.stats.top.Count() = 0, "what stopped isn't on")
    m.sleepEnded = false
    m.playRecorded = false
    m.playCounted = true
    clearData("clearStats")
    check(m.stats.top.Count() = 0 and not m.playCounted, "nor what is still loading, which counts once it plays")
    m.stats = NewStats()
    m.current = invalid
    m.registry.data.Delete("stats_v1")
end sub
