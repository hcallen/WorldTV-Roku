' Small features of 2026-12-22: how long failed streams stay skipped, stream health's corner, and a song's cover.
sub checkSmallFeatures()
    checkFailedForAWhile()
    checkSkipSetting()
    checkSongParts()
    checkSongArt()
    checkHealthCorners()
    checkHealthOnRadio()
    checkCornerChoice()
end sub

' The hour it is, worked out apart from the app's own.
function hoursAgo(n as Integer) as Integer
    return Int(CreateObject("roDateTime").AsSeconds() / 3600) - n
end function

sub checkFailedForAWhile()
    m.registry = { data: {}, full: false, fail: false, flushes: 0, exists: regExists, read: regRead, write: regWrite, delete: regDelete, flush: regFlush }
    m.historyStep = invalid
    m.settingCache = invalid

    ' Saved by 0.6.2, without a time: failed now, and saved once with it.
    m.registry.data["failed_urls"] = FormatJson(["http://a.example/1", "http://b.example/a b"])
    f = LoadFailed()
    check(f.list.Count() = 2 and f.list[1] = "http://b.example/a b", "addresses saved without a time are read, spaces and all")
    check(f.urls["http://a.example/1"] >= hoursAgo(1) and f.urls["http://a.example/1"] <= hoursAgo(0), "they count as failed now")
    check(not DropExpired(f, 7) and f.list.Count() = 2, "and stay skipped")
    check(m.registry.flushes = 1 and ParseJson(m.registry.data["failed_urls"])[0] = f.urls["http://a.example/1"].ToStr() + " http://a.example/1", "saved with their time at once")
    LoadFailed()
    check(m.registry.flushes = 1, "only the first time")

    ' 7 days are 168 hours; the order stays, oldest first.
    m.registry.data["failed_urls"] = FormatJson([hoursAgo(169).ToStr() + " old", hoursAgo(166).ToStr() + " young", hoursAgo(-48).ToStr() + " ahead", hoursAgo(5).ToStr() + " new"])
    f = LoadFailed()
    check(f.list.Count() = 4 and f.urls["young"] = hoursAgo(166), "a time is read back")
    check(not DropExpired(f, 0) and f.list.Count() = 4, "Forever drops none")
    check(DropExpired(f, 7) and f.list.Count() = 2 and f.list[0] = "young" and f.list[1] = "new", "a week later a stream gets another chance, and so does one dated in the future")
    check(not f.urls.DoesExist("old") and not f.urls.DoesExist("ahead"), "no longer known as failed")
    check(not DropExpired(f, 7), "nothing more to drop")

    ' Failing again starts the time over, at most once a day, so a stream tried often isn't saved each time.
    f.urls["young"] = hoursAgo(20)
    check(not MarkFailed(f, "young", true) and f.urls["young"] = hoursAgo(20), "failing again the same day changes nothing")
    f.urls["young"] = hoursAgo(30)
    check(MarkFailed(f, "young", true) and f.urls["young"] >= hoursAgo(1), "a day later its time starts over")
    check(f.list.Count() = 2 and f.list[1] = "young", "as the newest, once")
end sub

sub checkSkipSetting()
    SaveSetting("skipFailedDays", "7")
    check(SettingDefault("skipFailedDays") = "7", "a week by default, as on Android")
    choices = settingChoices("skipFailedDays")
    check(choices.Count() = 4 and choices[0][1] = "7 days" and choices[2][0] = "90" and choices[3][1] = "Forever", "7, 30 or 90 days, or forever")
    check(settingLabel("skipFailedDays") = "7 days  >", "its value in Settings")
    browsing = settingsSections()[2].rows
    check(browsing[1] = "hideFailed" and browsing[2] = "skipFailedDays", "after Hide streams that failed")

    ' A list shows a stream again once its time is over, without a restart.
    SaveSetting("hideFailed", "on")
    SaveSetting("hideGeo", "off")
    SaveSetting("broadcastLang", "any")
    m.failed = NewFailed()
    MarkFailed(m.failed, "a", true)
    MarkFailed(m.failed, "b", true)
    m.failed.urls["a"] = hoursAgo(24 * 8)
    list = [{ url: "a", name: "A" }, { url: "b", name: "B" }, { url: "c", name: "C" }]
    out = filterChannels(list)
    check(out.Count() = 2 and out[0].url = "a" and out[1].url = "c", "eight days: listed again; today's stays hidden")

    ' Changing the time counts at once: 40 days ago is over with 30, not with 90.
    SaveSetting("skipFailedDays", "90")
    m.failed.urls["b"] = hoursAgo(24 * 40)
    check(filterChannels(list).Count() = 2, "40 days with 90 chosen: hidden")
    SaveSetting("hideFailed", "off")
    applySetting("skipFailedDays", "30")
    check(m.failed.list.Count() = 0, "with 30 chosen: another chance")

    ' A channel with several streams starts on one whose time is over; Random picks it too.
    MarkFailed(m.failed, "s1", true)
    m.failed.urls["s1"] = hoursAgo(24 * 31)
    m.recents = []
    m.favorites = []
    c = chosenStream({ name: "S", id: "s", url: "s1", streams: [{ url: "s1" }, { url: "s2" }] }, -1)
    check(c.url = "s1", "the first stream again after its time")
    ' Random leaves out a stream that failed until its time is over.
    m.shownChannels = [{ name: "S", id: "s", url: "s1" }]
    MarkFailed(m.failed, "s1", true)
    m.picked = []
    triggerRandom()
    check(m.picked.Count() = 0, "Random passes over a stream that failed today")
    m.failed.urls["s1"] = hoursAgo(24 * 31)
    triggerRandom()
    check(m.picked.Count() = 1, "and picks it again a month later")
    cancelRandom()
    m.shownChannels = []
    SaveSetting("skipFailedDays", "7")
    m.failed = NewFailed()
end sub

sub checkSongParts()
    q = Chr(34)
    ' Three titles as real stations sent them (2026-12-22), the first two with the "'" quotes already off.
    s = ParseSong("Tate Mcrae - text=" + q + "Housewife" + q + " song_spot=" + q + "M" + q + " MediaBaseId=" + q + "3269359" + q + " TPID=" + q + "440475016" + q + " amgArtworkURL=" + q + "https://i.iheart.com/v3/catalog/track/440475016?ops=fit(200,200),format(%22jpeg%22)" + q + " length=" + q + "00:03:28" + q)
    check(s.title = "Tate Mcrae - Housewife", "artist and song out of a packed title: " + s.title)
    check(s.art = "https://i.iheart.com/v3/catalog/track/440475016?ops=fit(200,200),format(%22jpeg%22)", "and the cover's address")
    tail = " TPID=" + q + "103383542" + q + " cartcutId=" + q + "0" + q + " amgArtworkURL="
    s = ParseSong("title=" + q + "Only Girl {In The World}" + q + ",artist=" + q + "RIHANNA" + q + ",url=" + q + "song_spot=" + q + "F" + q + " MediaBaseId=" + q + "0" + q + tail + q + "http://image.iheart.com/x/cvrart.jpg" + q + q)
    check(s.title = "RIHANNA - Only Girl {In The World}" and s.art = "https://image.iheart.com/x/cvrart.jpg", "the other form; its cover over HTTPS: " + s.title + " " + s.art)
    s = ParseSong(" - text=" + q + "iHeart Podcast Promo" + q + " song_spot=" + q + "T" + q + " MediaBaseId=" + q + q + " TPID=" + q + "0" + q + " amgArtworkURL=" + q + q)
    check(s.title = "" and s.art = "", "a station's own spot is no song")
    s = ParseSong("title=" + q + "Please Come Home" + q + ",artist=" + q + "BON JOVI" + q + ",url=" + q + "song_spot=" + q + "F" + q + tail + q + "null" + q + q)
    check(s.title = "BON JOVI - Please Come Home" and s.art = "", "a song without a cover")
    s = ParseSong("Bruno Mars - text=" + q + "Risk It All" + q + " song_spot=" + q + "M" + q + " amgArtworkURL=" + q + "https://assets.iheart.com/default/heart.png" + q)
    check(s.title = "Bruno Mars - Risk It All" and s.art = "", "a stand-in picture isn't a cover")
    ' The title is anyone's to write: only a cover on a named public server is loaded. Each with whether it is.
    for each a in [["https://i.example.com/a.jpg", true], ["https://I.Example.COM:8443/a.jpg", true], ["https://10.example.com/a.jpg", true], ["https://local.example.com?x=a@b", true], ["https://192.168.1.1/reboot", false], ["https://192.168.1.1:443/a", false], ["https://localhost/a", false], ["https://intranet/a", false], ["https://user:pw@10.0.0.2/a", false], ["https://user:pw@i.example.com/a", false], ["https://i.example.com@10.0.0.2/a", false], ["https://i.example.com\@10.0.0.2/a", false], ["https://[fe80::1]/a", false], ["https://[::ffff:10.0.0.2]/a", false], ["https://2130706433/a", false], ["https://127.0.0.0x1/a", false], ["https://nas.local/a", false], ["https://NAS.Local:5001/a", false], ["https://nas.local./a", false], ["https://router.lan", false], ["https://tv.home/a", false], ["https://x.internal?a", false], ["http://192.168.1.50:8080/x", false], ["http://i.example.com:8080/x", false], ["http://192.168.1.50/x", false], ["http://user:pw@i.example.com/x", false], ["ftp://i.example.com/a", false], ["https://i.example.com/a b", false]]
        s = ParseSong("X - text=" + q + "Y" + q + " song_spot=" + q + "M" + q + " amgArtworkURL=" + q + a[0] + q)
        check(s.title = "X - Y" and s.art = iifStr(a[1], a[0], ""), "a cover from " + a[0] + ": " + s.art)
    end for
    check(ParseSong("adContext=" + q + "aHR0" + q).title = "" and ParseSong(" - text=" + q + "Spot Block End" + q + " length=" + q + "0" + q).title = "", "ad breaks are no songs")
    check(ParseSong("Miles Davis - So What").title = "Miles Davis - So What" and ParseSong("").title = "", "a plain title stays as it is")
    check(ParseSong("Live, title=" + q + "Seven" + q).title = "Live, title=" + q + "Seven" + q, "also one that only looks packed")

    ' Through the request: what the scene gets.
    r = {}
    fill(r, "X - text=" + q + "Y" + q + " song_spot=" + q + "M" + q + " amgArtworkURL=" + q + "https://i.example/y.jpg" + q, "song", "", "")
    check(r.items[0] = "X - Y" and r.art = "https://i.example/y.jpg" and r.sends = true, "the title and cover come with the answer")
    r = {}
    fill(r, "adContext=" + q + "aHR0" + q, "song", "", "")
    check(r.items[0] = "" and r.sends = true, "an ad: no title, from a station that sends them")
    r = {}
    fill(r, "", "song", "", "")
    check(r.items[0] = "" and r.sends = false, "a station that sends none")
end sub

sub checkSongArt()
    m.songBase = invalid
    m.nowSong = {}
    m.radioStageSong = {}
    m.nowDivider = { id: "nowDivider", translation: [0, 0] }
    m.listKeys = { id: "listKeys", translation: [0, 0] }
    m.radioStageMetaRow = { id: "radioStageMetaRow", translation: [0, 0] }
    m.radioStageClock = { id: "radioStageClock", translation: [0, 0], visible: false }
    m.radioLogo = { uri: "https://x.example/logo.png", loadStatus: "ready", visible: true }
    m.radioFallbackIcon = { visible: false }
    m.radioLogoCard = { visible: true }
    m.radioArt = { uri: "", loadStatus: "none", visible: false }
    m.playerStatus = { visible: false }
    m.songTask = invalid
    m.songTimer = { control: "start" }
    m.fullscreen = true
    m.song = { url: "u", title: "" }

    ' An ad comes first: the station is still asked for its songs.
    onSong({ param: "u", ok: true, items: [""], art: "", sends: true })
    check(m.songTimer.control = "start", "an ad first doesn't end the questions")

    onSong({ param: "u", ok: true, items: ["A - One"], art: "https://i.example/1.jpg", sends: true })
    check(m.radioArt.uri = "https://i.example/1.jpg", "a song's cover is loaded")
    check(m.radioLogo.visible and not m.radioArt.visible, "the logo stays while it loads")
    m.radioArt.loadStatus = "ready"
    onRadioLogoStatus()
    check(m.radioArt.visible and not m.radioLogo.visible and not m.radioFallbackIcon.visible and m.radioLogoCard.visible, "then the cover is in its place")
    m.radioLogo.loadStatus = "failed"
    onRadioLogoStatus()
    check(m.radioArt.visible and not m.radioFallbackIcon.visible, "also at a station without a logo")
    m.radioLogo.loadStatus = "ready"

    ' The same title again: nothing is loaded or drawn again.
    m.radioArt.uri = "kept"
    onSong({ param: "u", ok: true, items: ["A - One"], art: "https://i.example/1b.jpg", sends: true })
    check(m.radioArt.uri = "kept", "the same song isn't looked at again")
    m.radioArt.uri = "https://i.example/1.jpg"

    ' Back in the lists it isn't shown, and new songs there load nothing.
    m.fullscreen = false
    showSongArt()
    showRadioLogo()
    check(not m.radioArt.visible and m.radioLogo.visible and m.radioArt.uri = "https://i.example/1.jpg", "only in full screen; the same song's cover is kept for it")
    onSong({ param: "u", ok: true, items: ["B - Two"], art: "https://i.example/2.jpg", sends: true })
    check(m.radioArt.uri = "", "no cover is loaded outside full screen")
    m.fullscreen = true
    showSongArt()
    check(m.radioArt.uri = "https://i.example/2.jpg", "it is once full screen opens")

    m.radioArt.loadStatus = "failed"
    onRadioLogoStatus()
    check(m.radioLogo.visible and not m.radioArt.visible, "a cover that doesn't load leaves the logo")
    m.radioArt.loadStatus = "ready"
    onRadioLogoStatus()
    onSong({ param: "u", ok: true, items: ["C - Three"], art: "", sends: true })
    check(m.radioArt.uri = "" and m.radioLogo.visible and not m.radioArt.visible, "a song without one: the logo again")
    onSong({ param: "u", ok: true, items: ["D - Four"], art: "https://i.example/4.jpg", sends: true })
    onRadioLogoStatus()
    check(m.radioArt.visible, "the next one's shows")
    forgetSong()
    check(m.radioArt.uri = "" and m.radioLogo.visible and not m.radioArt.visible, "a new station: its own logo")
    m.fullscreen = false
    m.radioArt = { uri: "", visible: false }
end sub

' The tile in each corner, clear of the message in the middle and of the channel info below.
sub checkHealthCorners()
    SaveSetting("healthCorner", "top-right")
    m.current = { name: "T", url: "t", isRadio: false }
    check(SettingDefault("healthCorner") = "top-right", "top right by default, as before")
    bg = { width: 400, height: 294 }
    ' The tile is up: full screen, with stream health shown.
    m.fullscreen = true
    m.sleepEnded = false
    SaveSetting("health", "on")
    m.healthTile = { visible: true, translation: [0, 0], bg: bg, findNode: function(id as String) as Object
        return m.bg
    end function }
    ' A bottom tile ends 14 px above the channel's name in TV's info bar.
    low = infoNameStarts() - 14 - bg.height
    at = { "top-left": [72, 54], "top-right": [1448, 54], "bottom-left": [72, low], "bottom-right": [1448, low] }
    for each corner in ["top-left", "bottom-left", "bottom-right", "top-right"]
        applySetting("healthCorner", corner)
        p = m.healthTile.translation
        check(p[0] = at[corner][0] and p[1] = at[corner][1], corner + ": at once, to " + FormatJson(p))
        check(Setting("healthCorner") = corner, "and remembered: " + corner)
    end for
    m.healthTile.translation.Push("same")
    placeHealth()
    check(m.healthTile.translation.Count() = 3, "a tile in its place isn't moved")

    ' The tallest tile (five rows) at the bottom starts no higher than where TV's message, 100 high, ends.
    m.playerStatus = { visible: true, translation: [0, 0], width: 0 }
    m.current = { name: "T", url: "t", isRadio: false }
    placeFullStatus()
    applySetting("healthCorner", "bottom-left")
    tileTop = m.healthTile.translation[1]
    applySetting("healthCorner", "top-right")
    check(m.playerStatus.translation[0] = 460 and m.playerStatus.width = 1000 and m.playerStatus.translation[1] + 100 <= tileTop, "TV's message ends above it: " + tileTop.ToStr())
    ' Radio's message is level with it: beside it, even for a tile 600 wide.
    m.current = { name: "R", url: "r", isRadio: true }
    placeFullStatus()
    check(m.playerStatus.translation[0] = 680 and m.playerStatus.width = 560, "radio's message is centred and leaves room at both sides")
    m.healthTile = { visible: false }
    m.current = invalid
    m.fullscreen = false
    SaveSetting("health", "off")
end sub

' At the bottom of the screen a station's tile is below its name, song, details and clock; TV's is above the channel
' info. It follows what plays.
sub checkHealthOnRadio()
    tile = fakeLabel()
    tile.visible = false
    tile.parts = { healthTitle: fakeLabel(), healthState: fakeLabel(), healthNames: fakeLabel(), healthValues: fakeLabel(), healthBg: fakeLabel() }
    tile.findNode = function(id as String) as Object
        return m.parts[id]
    end function
    m.healthTile = tile
    m.healthTimer = {}
    m.healthClock = CreateObject("roTimespan")
    m.fullscreen = true
    m.sleepEnded = false
    m.streamFailed = false
    m.waiting = false
    tv = { name: "T", url: "t", isRadio: false }
    fm = { name: "R", url: "r", isRadio: true }
    video = m.videoPlayer
    audio = m.audioPlayer
    m.videoPlayer = { state: "playing", videoFormat: "hevc", audioFormat: "aac" }
    ' All a station can report.
    m.audioPlayer = { state: "playing", audioFormat: "aac", streamInfo: { measuredBitrate: 900000 } }
    SaveSetting("health", "on")
    m.infoBar = { visible: false }
    m.infoTimer = {}
    for each corner in ["bottom-left", "bottom-right"]
        SaveSetting("healthCorner", corner)
        for each c in [tv, fm, tv]
            ' As playChannel does for another channel.
            m.current = c
            m.health = newHealth()
            syncHealth()
            bg = tile.parts.healthBg
            y = tile.translation[1]
            check(tile.translation[0] = iifInt(corner = "bottom-left", 72, 1848 - bg.width), corner + ": at its side")
            if c.isRadio
                check(y >= stageTextEnds(), corner + ": below a station's text, which ends at " + stageTextEnds().ToStr() + ": " + y.ToStr())
                check(1080 - (y + bg.height) = 54, "as far from the edge as at the top")
            else
                gap = infoNameStarts() - (y + bg.height)
                check(gap >= 12 and gap <= 24, corner + ": a little above the channel's name in TV's info bar, not touching it: " + gap.ToStr())
            end if
            tile.translation.Push("same")
            m.health.shown = ""
            syncHealth()
            check(tile.translation.Count() = 3, "drawn again in the same place: not moved")
            ' The channel info, up for a few seconds after tuning, is drawn where a station's tile is: the tile
            ' isn't drawn until it has gone, and goes on measuring. TV's tile ends above the info and stays.
            ' (showInfoBar shows it through setInfoBar, as run.py checks.)
            setInfoBar(true)
            check(m.infoBar.visible = true and tile.opacity = iifInt(c.isRadio, 0, 1), corner + ": a station's tile makes way for the channel info, TV's stays")
            check(tile.visible = true and m.healthTimer.control = "start", corner + ": still up and measuring meanwhile")
            onInfoTimer()
            check(m.infoBar.visible = false and tile.opacity = 1, corner + ": back when the info has gone")
            setInfoBar(true)
            hideInfoBar()
            check(tile.opacity = 1, corner + ": and when the info is put away with a key")
        end for
    end for
    SaveSetting("healthCorner", "top-right")
    m.current = fm
    placeHealth()
    check(tile.translation[1] = 54, "at the top radio's is where TV's is")
    syncHealth()
    setInfoBar(true)
    check(tile.opacity = 1, "at the top a station's tile stays while the channel info is up")
    ' Moved to the bottom while the info is up, it goes there and waits; moved back up, it is drawn there at once.
    applySetting("healthCorner", "bottom-left")
    check(tile.opacity = 0 and tile.translation[1] > 54, "moved to the bottom under the channel info: there, and not drawn")
    applySetting("healthCorner", "top-right")
    check(tile.opacity = 1 and tile.translation[1] = 54, "moved back to the top: drawn there")
    hideInfoBar()
    SaveSetting("health", "off")
    m.videoPlayer = video
    m.audioPlayer = audio
    m.healthTile = { visible: false }
    m.health = newHealth()
    m.fullscreen = false
    m.current = invalid
end sub

' Settings > Playback has the position only while stream health is shown; OK on Stream health brings it and takes it
' away, with the highlight still on Stream health.
sub checkCornerRow()
    SaveSetting("health", "off")
    m.healthTimer = {}
    m.settingsNav = { content: CreateObject("roSGNode", "ContentNode") }
    m.settingsSection = {}
    m.settingsNote = {}
    m.settingsList = { itemFocused: 0, content: invalid }
    m.settingsSectionIdx = 0
    m.settingKeys = []
    real_showSettingsSection(3)
    check(m.settingKeys.Join(",") = "previewSound,sleep,infoSecs,skipBrokenZap,stallSecs,health,captions", "hidden: no row for its position: " + m.settingKeys.Join(","))
    check(m.settingsList.jumpToItem = 0, "a section opens at its top")
    m.settingsList.itemFocused = 5
    onSettingSelected()
    real_showSettingsSection(m.settingsSectionIdx)
    rows = m.settingsList.content
    check(Setting("health") = "on" and m.settingKeys[6] = "healthCorner" and rows.getChildCount() = 8 and rows.getChild(6).title = "Stream health position", "shown: its position comes after it")
    check(m.settingsList.jumpToItem = 5, "the highlight stays on Stream health")
    ' On Closed captions, below it, when the position goes: one up, still on Closed captions.
    m.settingsList.itemFocused = 7
    SaveSetting("health", "off")
    real_showSettingsSection(3)
    check(m.settingKeys.Count() = 7 and m.settingsList.content.getChildCount() = 7 and m.settingsList.jumpToItem = 6, "hidden again: the row goes, the highlight stays on its setting")
    ' The same rows: nothing is made again.
    m.settingsList.content.title = "same"
    real_showSettingsSection(3)
    check(m.settingsList.content.title = "same", "nothing came or went: the same rows")
    real_showSettingsSection(2)
    check(m.settingsList.jumpToItem = 0, "another section starts at its top")
    real_showSettingsSection(5)
    note = m.settingsNote.text.Split(Chr(10))
    check(Right(note[0], 12) = "WorldTV-Roku" and note[1] = "A Roku app can't install its own updates." and note[2] = "", "About: the address, and below it that updates aren't installed by themselves")
end sub

' Chosen in Settings and in the options, each corner with its picture.
sub checkCornerChoice()
    names = []
    for each v in settingChoices("healthCorner")
        names.Push(v[1])
    end for
    check(names.Join(",") = "Top left,Top right,Bottom left,Bottom right", "the corners in Android's order")
    checkCornerRow()

    SaveSetting("healthCorner", "bottom-right")
    m.countryPickerList = { setFocus: sub(on as Boolean)
        end sub }
    m.countryOverlayTitle = {}
    m.countryLetterBadge = {}
    m.countryOverlay = { visible: false }
    m.top = { dialog: invalid, findNode: function(id as String) as Object
        return {}
    end function }
    openCountryPicker("healthCorner")
    rows = m.countryPickerList.content
    check(rows.getChildCount() = 4 and rows.getChild(0).SDPosterUrl = "pkg:/images/ui/ic_corner_top-left.png" and rows.getChild(3).shortDescriptionLine2 = "selected", "Settings' list has the pictures too, the corner in use marked")
    hidePicker()

    m.current = { name: "T", url: "t.mp4", isRadio: false }
    m.videoPlayer = { state: "playing" }
    m.prevChannel = invalid
    m.favorites = []
    m.favoriteKeys = NewKeySet()
    m.infoBar = { visible: false }
    m.infoTimer = {}
    resetTestOverlays()
    m.optionsList = { itemSelected: 0, setFocus: sub(on as Boolean)
        end sub }
    m.optionsTitle = {}
    m.optionsHint = {}
    m.optionsKeys = {}
    SaveSetting("health", "off")
    realOpenOptions()
    check(FormatJson(m.optionActions).Instr("healthCorner") < 0, "no position while the readings are hidden")
    SaveSetting("health", "on")
    SaveSetting("healthCorner", "bottom-left")
    realOpenOptions()
    last = m.optionActions.Count() - 1
    row = m.optionsList.content.getChild(last)
    check(m.optionActions[last - 1] = "health" and m.optionActions[last] = "healthCorner", "after Stream health once they show")
    check(row.shortDescriptionLine1 = "Bottom left" and row.HDPosterUrl = "pkg:/images/ui/ic_corner_bottom-left.png", "with the corner in use and its picture")

    ' The drawer is over full screen, where the tile is up.
    wasFull = m.fullscreen
    m.fullscreen = true
    m.sleepEnded = false
    m.healthTile = { visible: true, translation: [0, 0], findNode: function(id as String) as Object
        return { width: 400, height: 200 }
    end function }
    m.optionsList.itemSelected = last
    onOptionSelected()
    check(m.optionsSub = "healthCorner" and m.optionActions.Count() = 4 and m.optionsList.jumpToItem = 2, "OK lists the corners, on the one in use")
    check(m.optionsList.content.getChild(1).HDPosterUrl = "pkg:/images/ui/ic_corner_top-right.png", "each with its picture")
    m.optionsList.itemSelected = 1
    onOptionSelected()
    check(Setting("healthCorner") = "top-right" and m.healthTile.translation[0] = 1448 and m.healthTile.translation[1] = 54, "a choice moves the tile at once")
    m.optionsSub = ""
    openSettingOptions("sleep")
    check(m.optionActions.Count() = 6 and m.optionsList.content.getChild(1).HDPosterUrl = "", "the sleep timer's page has no pictures")
    SaveSetting("health", "off")
    m.healthTile = { visible: false }
    m.fullscreen = wasFull
end sub
