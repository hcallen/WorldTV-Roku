' Tuning, end to end: the scene's own playChannel, enterFullscreen and key handler, with stand-ins only for what
' needs a Roku. A script of its own, as tests/check.brs stands in for those.
sub Main()
    m.registry = { data: {}, full: false, fail: false, flushes: 0, exists: regExists, read: regRead, write: regWrite, delete: regDelete, flush: regFlush }
    m.radioArt = { uri: "", visible: false }
    checkDrawerFollowsChannel()
    checkSleepRestart()
    checkPreviousPlayed()
    checkMessagePlace()
    checkSavedOnExit()
    checkFreshHealth()
    checkRandomRunsOut()
    checkWatchedAsTuned()
    checkNameOutlivesOptions()
    checkPlayWhileLinkIsRead()
    checkSurfingKeepsGroup()
    print "Checks passed"
end sub

' The Play key while a channel's playlist link is still read: the player holds the stream before, which mustn't
' start again under this channel's name.
sub checkPlayWhileLinkIsRead()
    freshPlayer()
    playChannel(m.abc, 0, true)
    m.videoPlayer.state = "stopped"
    m.videoPlayer.control = ""
    m.loaded = invalid
    check(onKeyEvent("play", true) and m.videoPlayer.control = "", "Play while the link is read doesn't start what the player still holds")
    m.loaded = { link: "a", kind: "hls", sure: true }
    onKeyEvent("play", true)
    check(m.videoPlayer.control = "play", "once its stream is handed over, Play starts it")
    m.videoPlayer.state = "playing"
    onKeyEvent("play", true)
    check(m.videoPlayer.control = "stop" and m.playerStatus.text = "Paused", "and pauses it while it plays")
end sub

' A channel taken out of its group while it played is remembered as long as its list is surfed in, no longer.
sub checkSurfingKeepsGroup()
    freshPlayer()
    playChannel(m.abc, 0, true)
    m.surfGone = m.abc[0]
    zapChannel(1)
    check(m.current.name = "B" and m.surfGone <> invalid and m.surfGone.name = "A", "surfed on: the list is still that group's")
    m.channelPlayed = true
    playChannel([m.abc[2]], 0, true)
    check(m.surfGone = invalid, "another list: forgotten")
    switchToPrevious()
    check(m.current.name = "B" and m.surfGone <> invalid and m.surfGone.name = "A", "the Replay key goes back to B in that group's list")
end sub

' Loading in the player: only what the scene does around it.
sub startCurrentStream(info = invalid as Dynamic)
    m.loaded = { link: m.current.url, kind: "hls", sure: true }
    m.started.Push(m.current.url)
    showPlayerStatus("Loading...")
    waitForStream(true)
end sub

sub showToast(text as String)
    m.message = text
end sub

sub updateHints(where as String)
end sub

sub updateRadioStage()
end sub

sub openOptions()
    m.optionsSub = ""
    m.optionActions = ["change", "stream", "groups", "sleep"]
    showOptionsPage(invalid)
end sub

sub openOptionsPage(sub_ as String, title as String, note as String, rows as Object, focusIdx as Integer)
    m.optionsSub = sub_
    m.optionActions = []
    for i = 0 to rows.Count() - 1
        m.optionActions.Push(i.ToStr())
    end for
    showOptionsPage(invalid)
end sub

' A node: it takes the highlight and says whether it has it.
function nodeStub() as Object
    return { visible: false, state: "none", translation: [0, 0], itemFocused: 0, setFocus: sub(on as Boolean)
            m.focused = on
        end sub, hasFocus: function() as Boolean
            return m.focused = true
        end function }
end function

' Full screen, nothing tuned yet; three channels, B with two streams.
sub freshPlayer()
    resetTestOverlays()
    for each id in ["optionsList", "fsFocus", "channelList", "menuList", "videoPlayer", "audioPlayer", "playerStatus", "infoBar", "browseGroup", "rootBg", "playerBox", "playerBg", "radioStage", "healthTile", "nowName", "infoName", "infoKeys", "chipBar", "toastBox"]
        m[id] = nodeStub()
    end for
    for each id in ["infoTimer", "freezeTimer", "watchTimer", "sleepTimer", "saveTimer", "loadTimer", "songTimer", "healthTimer", "holdOkTimer", "clockTimer"]
        m[id] = {}
    end for
    stubMetaLines()
    m.radioStageClock = nodeStub()
    m.fsSpan = CreateObject("roTimespan")
    m.exitSpan = CreateObject("roTimespan")
    m.healthClock = CreateObject("roTimespan")
    m.exitArmed = false
    m.modeBtnFocus = 0
    m.chipBarFocused = false
    m.letterRun = invalid
    m.fullscreen = true
    m.current = invalid
    m.playlist = []
    m.playIndex = -1
    m.prevChannel = invalid
    m.prevPlaylist = invalid
    m.prevPlayIndex = -1
    m.playRecorded = false
    m.playCounted = false
    m.channelPlayed = false
    m.failed = NewFailed()
    m.groups = NewKeySet()
    m.recents = []
    useGroups([])
    m.openedGroup = -1
    m.stats = NewStats()
    m.watchClock = invalid
    m.watchDirtyMins = 0
    m.watchRemainder = { tvMins: 0, radioMins: 0 }
    m.watchShares = NewKeySet()
    m.pendingSaves = {}
    m.reloads = []
    m.randomAttempts = 0
    cancelRandom()
    m.songTask = invalid
    m.song = { url: "", title: "" }
    m.health = newHealth()
    m.sleepEnded = false
    m.sleepEndEpoch = 0
    m.streamFailed = false
    m.waiting = false
    m.optionsFromList = invalid
    m.optionsSub = ""
    m.optionActions = []
    m.markedKey = ""
    m.markedUrl = ""
    m.rowIndex = {}
    m.started = []
    resetZap()
    m.abc = [{ name: "A", url: "a", id: "a" }, { name: "B", url: "b1", id: "b", streams: [{ url: "b1" }, { url: "b2" }] }, { name: "C", url: "c", id: "c" }]
end sub

sub checkDrawerFollowsChannel()
    freshPlayer()
    SaveSetting("skipBrokenZap", "on")
    playChannel(m.abc, 0, true)
    handlePlayerState("playing")
    zapChannel(1)
    openOptions()
    openStreamChoices()
    check(m.optionsSub = "stream" and m.optionActions.Count() = 2, "B's streams are listed")
    handlePlayerState("error")
    check(m.current.url = "b2" and m.optionsOverlay.visible, "another stream of the same channel leaves the options open")
    handlePlayerState("error")
    check(m.current.name = "C" and not m.optionsOverlay.visible and m.fsFocus.focused = true, "skipping to another channel closes the last one's options")
    openOptions()
    openStreamChoices()
    check(m.optionsSub = "", "a channel with one stream has no page of streams")
    SaveSetting("skipBrokenZap", "off")
end sub

sub checkSleepRestart()
    freshPlayer()
    playChannel(m.abc, 0, true)
    handlePlayerState("playing")
    setSleepTimer(30)
    check(m.started.Count() = 1, "a timer chosen while something plays leaves it alone")
    m.sleepEndEpoch = nowEpoch() - 1
    onSleepTick()
    check(m.sleepEnded and m.playerStatus.text = "Sleep timer ended", "the timer ended")
    ' Off (the row the list opens on) leaves it stopped: nothing starts by itself, and OK still plays again.
    openOptions()
    m.optionsSub = "sleep"
    m.optionActions = ["0", "15", "30"]
    m.optionsList.itemSelected = 0
    onOptionSelected()
    check(m.started.Count() = 1 and m.sleepEnded and m.playerStatus.text = "Sleep timer ended", "Off after the end leaves it stopped")
    openOptions()
    m.optionsSub = "sleep"
    m.optionActions = ["0", "15", "30"]
    m.optionsList.itemSelected = 2
    onOptionSelected()
    check(m.started.Count() = 2 and m.playerStatus.text = "Loading..." and not m.sleepEnded, "a new timer after the end starts playing again")
    check(sleepMinutesLeft() = 30 and m.sleepTimer.control = "start", "with the new timer running")
    check(m.optionsOverlay.visible, "the options stay open")
    m.sleepEndEpoch = nowEpoch() - 1
    onSleepTick()
    m.fullscreen = false
    setSleepTimer(0)
    check(m.started.Count() = 2 and m.sleepEnded and sleepMinutesLeft() = 0, "Off chosen in Settings leaves it stopped as well")
    setSleepTimer(15)
    check(m.started.Count() = 3 and not m.sleepEnded and sleepMinutesLeft() = 15, "a timer chosen in Settings starts playing again")
    check(not m.fullscreen, "in the preview, where it was")
    handlePlayerState("error")
    setSleepTimer(15)
    check(m.started.Count() = 3 and m.streamFailed, "a stream that failed isn't tried again by the timer")
end sub

sub checkPreviousPlayed()
    freshPlayer()
    playChannel(m.abc, 0, true)
    check(previousOfKind() = invalid, "nothing before the first channel")
    handlePlayerState("playing")
    zapChannel(2)
    check(m.prevChannel.name = "A", "the channel left while it played")
    handlePlayerState("error")
    zapChannel(-1)
    check(m.current.name = "B" and m.prevChannel.name = "A" and m.prevPlayIndex = 0, "one that never played isn't the previous one")
    handlePlayerState("playing")
    switchStream(1)
    zapChannel(1)
    check(m.prevChannel.name = "B", "one that played is, also when its next stream didn't")
    switchToPrevious()
    check(m.current.name = "B" and previousOfKind() = invalid, "back on it from one that never played: it isn't its own previous channel")
    ' It stops, trying again doesn't help: it was still the one watched.
    handlePlayerState("playing")
    m.reloads = [nowEpoch(), nowEpoch(), nowEpoch()]
    m.triedStreams["b1"] = true
    m.triedStreams["b2"] = true
    handlePlayerState("error")
    check(m.streamFailed and retryStopped(), "tried again")
    zapChannel(-1)
    check(m.current.name = "A" and m.prevChannel.name = "B", "a failed retry doesn't make it unwatched")
end sub

sub checkMessagePlace()
    freshPlayer()
    m.fullscreen = false
    mixed = [{ name: "TV", url: "t", id: "t" }, { name: "Radio", url: "http://example.org/r.mp3", id: "r", isRadio: true }, { name: "Radio 2", url: "http://example.org/s.mp3", id: "s", isRadio: true }]
    playChannel(mixed, 0, true)
    check(m.fullscreen and m.playerStatus.translation[0] = 460 and m.playerStatus.translation[1] = 490, "TV: the message in the middle")
    zapChannel(1)
    check(m.playerStatus.translation[1] = 760, "surfing to a station: below its clock")
    m.playerStatus.translation.Push("same")
    zapChannel(1)
    check(m.playerStatus.translation.Count() = 3, "station to station: not placed again")
    zapChannel(1)
    check(m.current.name = "TV" and m.playerStatus.translation[1] = 490, "back to TV: in the middle again")
end sub

sub checkSavedOnExit()
    freshPlayer()
    playChannel(m.abc, 0, true)
    handlePlayerState("playing")
    m.fullscreen = false
    m.menuList.focused = true
    m.registry.data.Delete("last_ch")
    check(onKeyEvent("back", true) and not m.registry.data.DoesExist("last_ch"), "the first BACK only asks")
    check(not onKeyEvent("back", true), "the second leaves")
    check(m.registry.data.DoesExist("last_ch") and Instr(1, m.registry.data["last_ch"], "A") > 0, "what played a moment ago is saved")
    m.stats.tvMins = 3
    m.watchDirtyMins = 3
    onKeyEvent("back", true)
    check(m.watchDirtyMins = 0 and LoadStats().tvMins = 3, "and so are minutes watched")
    before = m.registry.flushes
    onKeyEvent("back", true)
    check(m.registry.flushes = before, "nothing new: nothing written")
end sub

' The tile's rows as text, instead of drawn.
sub showHealth(st as String, rows as Object)
    m.tile = st + " " + FormatJson(rows)
end sub

sub checkFreshHealth()
    freshPlayer()
    SaveSetting("health", "on")
    playChannel(m.abc, 1, true)
    m.videoPlayer.state = "playing"
    m.videoPlayer.streamingSegment = { width: 1920, height: 1080 }
    handlePlayerState("playing")
    syncHealth()
    check(Instr(1, m.tile, "1920") > 0, "the stream playing has its readings: " + m.tile)
    ' The player goes on saying "playing", with the old readings, until the new stream loads.
    switchStream(1)
    check(Instr(1, m.tile, "loading") = 1 and Instr(1, m.tile, "1920") = 0, "another stream starts empty: " + m.tile)
    m.videoPlayer.state = "buffering"
    syncHealth()
    check(Instr(1, m.tile, "buffering") = 1 and Instr(1, m.tile, "1920") = 0, "and stays so while it loads: " + m.tile)
    m.videoPlayer.state = "playing"
    handlePlayerState("playing")
    syncHealth()
    check(Instr(1, m.tile, "1920") > 0, "its own once it plays")
    zapChannel(1)
    check(Instr(1, m.tile, "loading") = 1 and Instr(1, m.tile, "1920") = 0, "another channel starts empty: " + m.tile)
    m.videoPlayer.state = "buffering"
    syncHealth()
    check(Instr(1, m.tile, "1920") = 0, "and stays so while it loads: " + m.tile)
    SaveSetting("health", "off")
end sub

sub checkRandomRunsOut()
    freshPlayer()
    m.message = ""
    m.shownChannels = [m.abc[0], m.abc[2]]
    triggerRandom()
    handlePlayerState("error")
    check(m.started.Count() = 2 and m.playerStatus.text = "Loading...", "the other one is tried")
    handlePlayerState("error")
    check(m.playerStatus.text = "This stream isn't working right now." and m.streamFailed and not m.randomMode, "none left: the usual failed message")
    check(retryStopped() and m.started.Count() = 3 and m.started[2] = m.started[1], "OK tries it again")
end sub

' The time watched under the preview follows the channel tuned, and the play counted once it plays.
sub checkWatchedAsTuned()
    freshPlayer()
    m.fullscreen = false
    m.browseGroup.visible = true
    RecordChannelPlay(m.stats, m.abc[0])
    playChannel(m.abc, 0, false)
    check(m.nowWatchedRow.visible and m.nowWatched.text = "Once", "tuned: what the stats have so far")
    handlePlayerState("playing")
    check(m.nowWatched.text = "2 times", "playing: this time counts")
    zapChannel(1)
    check(not m.nowWatchedRow.visible, "a channel never watched has no line")
end sub

' New group, asked for in full screen's options: the stream fails while the name is typed and the next channel
' plays. The keyboard stays; the group is for the channel it was asked for, and full screen has the keys after.
sub checkNameOutlivesOptions()
    SaveSetting("skipBrokenZap", "on")
    for each button in [0, 1]
        freshPlayer()
        ' TV plays over Radio's lists.
        m.radioMode = true
        m.activeGroupType = "radio_country"
        m.listTitle = { text: "France" }
        m.shownCountries = []
        m.message = ""
        playChannel(m.abc, 0, true)
        handlePlayerState("playing")
        zapChannel(1)
        openOptions()
        openGroupsPage(favoriteEntry(m.current))
        onGroupsPage("new", 0)
        m.fsFocus.focused = false
        handlePlayerState("error")
        handlePlayerState("error")
        check(m.current.name = "C" and not m.optionsOverlay.visible, "B is skipped, its options close")
        check(m.top.dialog <> invalid and not m.fsFocus.focused, "the keyboard stays, with the highlight")
        typeName("News", button)
        check(m.top.dialog = invalid and m.fsFocus.focused and m.channelList.focused <> true and m.fullscreen, "after it, full screen has the keys")
        check(m.listTitle.text = "France" and m.shownCountries.Count() = 0, "the list under it stays as it was")
        if button = 0
            check(m.savedGroups.Count() = 1 and not m.savedGroups[0].radio and m.savedGroups[0].items.Count() = 1 and m.savedGroups[0].items[0].name = "B" and m.message = "Added to News", "Save: a TV group with B in it")
        else
            check(m.savedGroups.Count() = 0, "Cancel: no group")
        end if
    end for
    m.radioMode = false
    SaveSetting("skipBrokenZap", "off")
end sub
