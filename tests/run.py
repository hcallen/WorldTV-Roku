"""Run the scene's logic off-device with brs, substituting registry and player I/O."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
scene = (root / "components/MainScene.brs").read_text()
scene_xml = (root / "components/MainScene.xml").read_text()
fetch = (root / "components/FetchTask.brs").read_text()
i18n = (root / "source/i18n.brs").read_text()
countries = (root / "source/countries.brs").read_text()
catalog = (root / "components/Catalog.brs").read_text()


def code_of(line):
    """A BrightScript line without its comment and with its strings emptied."""
    return re.sub(r'"[^"]*"', '""', line.split("'")[0])


def check_reserved_names():
    """Pos and Tab belong to PRINT on the Roku: as a variable or parameter they don't compile there (brs allows them)."""
    for path in list((root / "components").glob("*.brs")) + list((root / "source").glob("*.brs")):
        for n, line in enumerate(path.read_text().split("\n"), 1):
            code = code_of(line)
            for m in re.finditer(r"(?<![.\w])(pos|tab)\b(?!\s*[(:])", code, re.I):
                raise AssertionError(f"{path.name}:{n}: '{m.group(1)}' is reserved on the Roku")


def body_of(source, name, kind="sub|function"):
    """A sub's or function's whole text, from its first line to its end; kind narrows it to "sub" or "function"."""
    found = re.search(rf"(?ms)^({kind}) {re.escape(name)}\(.*?^end \1$", source)
    if not found:
        raise AssertionError(f"no {kind.replace('|', ' or ')} {name}() found")
    return found.group()


def check_mixed_case_keys():
    """x["tvMins"] finds nothing in what ParseJson gave on the Roku, which has "tvmins" (x.tvMins does): no name with
    a capital is looked up as a text. The two suites catch the names held in a variable (tests/roku_json.brs)."""
    # Request headers and sets of country codes, which are never read from JSON.
    allowed = {"Icy-MetaData", "Range", "User-Agent", "Referer", "UK", "GB"}
    for path in sorted((root / "source").glob("*.brs")) + sorted((root / "components").glob("*.brs")):
        for n, line in enumerate(path.read_text().split("\n"), 1):
            if line.strip().startswith("'"):
                continue
            for key in re.findall(r'(?i:[\w)\]]\[|\.(?:Delete|DoesExist|Lookup|AddReplace)\()"([^"]*[A-Z][^"]*)"', line):
                if key not in allowed:
                    raise AssertionError(f'{path.name}:{n}: "{key}" is not found in what ParseJson gives on the Roku: use a dot, or lower case')


check_reserved_names()
check_mixed_case_keys()

# The shell scripts (deploy.sh, screenshot.sh, the release workflow) have their own checks.
import check_scripts  # noqa: E402,F401


def check_scene_refs():
    """The scene only uses nodes it looked up: every m.x it reads a field of is set somewhere (a missing lookup
    stops the app at start on the Roku, which brs never sees), and every id it looks up is in its XML."""
    brs = scene
    xml = scene_xml
    code = "\n".join(code_of(l) for l in brs.split("\n"))
    used = set(re.findall(r"\bm\.([A-Za-z_]\w*)\.[A-Za-z_]", code)) - {"top", "global"}
    set_ = set(re.findall(r"\bm\.([A-Za-z_]\w*)\s*=(?!=)", code)) | set(re.findall(r"\bm\.([A-Za-z_]\w*)\[", code))
    missing = sorted(used - set_)
    if missing:
        raise AssertionError(f"MainScene.brs reads fields of m.{', m.'.join(missing)}, which nothing sets")
    ids = set(re.findall(r'\bid="([^"]+)"', xml))
    gone = sorted(set(re.findall(r'findNode\("([^"]+)"\)', brs)) - ids)
    if gone:
        raise AssertionError(f"MainScene.brs looks up {', '.join(gone)}, which MainScene.xml doesn't have")


check_scene_refs()


def check_row_lists():
    """Every list of channel rows is as wide and tall as the row it draws, and shows whole rows only
    (the Stats list once cut its rows off on the right and at the bottom)."""
    # playChannel is a stand-in in the brs checks: what it must do for every channel played is checked here.
    # openGroup builds SceneGraph lists, which brs can't: Popular worldwide must ask for the ranked stations.
    group = body_of(scene, "openGroup", "sub")
    assert re.search(r'gType = "popular"\s*\n\s*startFetch\("radio_popular", ""\)', group), "Popular worldwide loads radio-browser's ranking"
    play = body_of(scene, "playChannel", "sub")
    assert "forgetSong()" in play, "a new channel takes the last station's song away"
    # Every list gives its rows the size they draw themselves at (Settings' sections were cut off on the right).
    every = re.findall(r'<MarkupList id="(\w+)"[^>]*?itemComponentName="(\w+)"[^>]*?itemSize="\[(\d+), (\d+)\]"[^>]*?'
                       r'clippingRect="\[0, 0, (\d+), \d+\]"', scene_xml, re.S)
    assert len(every) == scene_xml.count("<MarkupList "), "every list is checked"
    for name, component, w, h, clip in every:
        drawn = re.search(r'<Poster id="bg" width="(\d+)" height="(\d+)"', (root / f"components/{component}.xml").read_text()).groups()
        if (w, h) != drawn or clip != w:
            raise AssertionError(f"{name}: {component} rows are {drawn[0]}x{drawn[1]}, the list gives them {w}x{h} in {clip} wide")
    item = (root / "components/ChannelItem.xml").read_text()
    # The row that plays is shown by its card's colours, without a ">" before its name (owner, 2026-12-16).
    assert 'text="&gt;"' not in item and 'text=">"' not in item, "the playing row has no > mark"
    w, h = map(int, re.search(r'<Poster id="bg" width="(\d+)" height="(\d+)"', item).groups())
    xml = scene_xml
    lists = re.findall(r'<MarkupList id="(\w+)"[^>]*?itemComponentName="ChannelItem"[^>]*>', xml, re.S)
    assert len(lists) >= 2, "the channel list and the Stats list draw ChannelItem rows"
    for block in re.findall(r'<MarkupList id="\w+"[^>]*?itemComponentName="ChannelItem"[^>]*>', xml, re.S):
        name = re.search(r'id="(\w+)"', block).group(1)
        size = [int(v) for v in re.search(r'itemSize="\[(\d+), (\d+)\]"', block).groups()]
        gap = int(re.search(r'itemSpacing="\[0, (\d+)\]"', block).group(1))
        rows = int(re.search(r'numRows="(\d+)"', block).group(1))
        clip = [int(v) for v in re.search(r'clippingRect="\[0, 0, (\d+), (\d+)\]"', block).groups()]
        if size != [w, h] or clip[0] != w:
            raise AssertionError(f"{name}: rows are {w}x{h}, the list draws {size[0]}x{size[1]} in {clip[0]} wide")
        if clip[1] != rows * (h + gap) - gap:
            raise AssertionError(f"{name}: shows part of a row ({clip[1]} high for {rows} rows)")


check_row_lists()


def check_stats_places():
    """Stats from top to bottom: the cards, the 14-day chart beside the streaks, the heading, the list, all on screen
    and none over another. Under the preview: the song, the time watched and the keys, each on a line of its own."""
    def spot(tag):
        return [int(v) for v in re.search(r'translation="\[(\d+), (\d+)\]"', tag).groups()]

    def size(tag, side):
        return int(re.search(rf'\b{side}="(\d+)"', tag).group(1))

    def node(name):
        return re.search(rf'<\w+ id="{name}"[^>]*>', scene_xml, re.S).group(0)
    card = re.search(r"<Poster [^>]*>", (root / "components/StatCard.xml").read_text()).group(0)
    card_w, card_h = size(card, "width"), size(card, "height")
    cards = re.search(r'<Group ([^>]*)>\s*<StatCard id="statTime"', scene_xml).group(1)
    group, panel = re.search(r'<Group ([^>]*)>\s*(<Poster [^>]*>)\s*<Label id="statDaysHdr"', scene_xml).groups()
    left, top = spot(group)
    bottom = top + size(panel, "height")
    assert spot(cards)[1] + card_h < top, "the chart is below the cards"
    streak, longest = spot(node("statStreak")), spot(node("statLongest"))
    assert streak[0] > size(panel, "width") and streak[1] + card_h < longest[1], "the streaks are beside the chart, one below the other"
    assert top + longest[1] + card_h == bottom, "and end where the chart does"
    head, rows = node("statMostPlayedHdr"), node("statsList")
    width = int(re.search(r'itemSize="\[(\d+),', rows).group(1))
    assert left == spot(rows)[0] and streak[0] + card_w == width, "both as wide as the list"
    assert bottom < spot(head)[1] and spot(head)[1] + size(head, "height") < spot(rows)[1], "the list and its heading are below"
    assert spot(rows)[1] + int(re.search(r'clippingRect="\[0, 0, \d+, (\d+)\]"', rows).group(1)) <= 1040, "the list ends on screen"
    assert spot(node("statsEmpty"))[1] > spot(head)[1], "so is what an empty list says"
    # The bars stand on the chart's bottom line and end at its top one.
    bars = spot(node("statBars"))
    lines = [spot(t)[1] for t in re.findall(r'<Rectangle translation="\[82, \d+\]"[^>]*>', scene_xml)]
    high = int(re.search(r"return (\d+)", body_of(scene, "chartHeight", "function")).group(1))
    assert lines == [bars[1], bars[1] + high // 2, bars[1] + high], "the chart's lines are where the bars are drawn"
    # Each line under the preview takes the 40 that what's below moves down for it.
    below = body_of(scene, "placeNowKeys", "sub")
    assert "lines * 40" in below
    meta, song, watched = node("nowMeta"), node("nowSong"), node("nowWatchedRow")
    assert spot(meta)[1] + size(meta, "height") <= spot(song)[1] == spot(watched)[1], "both start below the details"
    assert size(song, "height") <= 40 and size(node("nowWatched"), "height") <= 40, "each fits in its room"
    assert spot(watched)[1] < spot(node("nowDivider"))[1] < spot(node("listKeys"))[1], "the keys are below"


check_stats_places()


def check_radio_message():
    """In full screen a message (Paused, Loading) fits between a station's clock, also moved down for a song title,
    and the info at the bottom (it once covered the station's name)."""
    def spot(node):
        tag = re.search(rf'<\w+ id="{node}"[^>]*>', scene_xml, re.S).group(0)
        y = int(re.search(r'translation="\[\d+, (\d+)\]"', tag).group(1))
        h = re.search(r'height="(\d+)"', tag)
        return y, int(h.group(1)) if h else 0
    top = int(re.search(r"isRadio = true, (\d+), \d+\)", body_of(scene, "fullStatusTop", "function")).group(1))
    room = int(re.search(r"placeSongLine\(m\.radioStageSong.*?, (\d+), \[", body_of(scene, "placeStageSong", "sub")).group(1))
    clock = sum(spot("radioStageClock")) + room
    info = spot("infoBar")[0] + spot("infoName")[0]
    assert clock <= top and top + spot("playerStatus")[1] <= info, f"a message at {top} covers the clock (ends at {clock}) or the info (starts at {info})"
    assert "placeFullStatus()" in body_of(scene, "enterFullscreen", "sub"), "full screen places the message there"
    return clock


stage_text_ends = check_radio_message()


def check_task_slots():
    """startFetch is a stand-in in the brs checks: each kind of request keeps its task in a field the rest of the
    scene reads (one written wrong would leave a task nobody stops or reads)."""
    slots = re.search(r'(?ms)^function taskSlots\(\).*?return \{(.*?)\}', scene).group(1)
    pairs = re.findall(r'(\w+): "(\w+)"', slots)
    assert len(pairs) >= 7, "every kind of request with its own task"
    rest = scene.replace(body_of(scene, "taskSlots", "function"), "")
    for req, field in pairs:
        if not re.search(r'm\.' + field + r'\b', rest):
            raise AssertionError(f"{req}: its task goes in m.{field}, which nothing else reads")
        if f'"{req}"' not in rest:
            raise AssertionError(f"{req}: no request of that kind is ever made")
    start = body_of(scene, "startFetch", "sub")
    assert "taskSlots()[reqType]" in start and 'slot = "listTask"' in start, "startFetch keeps each task in its slot"


check_task_slots()


def check_drawing_cost():
    """What only the Roku would show: posters no bigger in memory than on screen, key hints laid out once per
    change, and nothing drawn under a panel that covers it."""
    posters = 0
    for path in (root / "components").glob("*.xml"):
        for tag in re.findall(r"<Poster\b[^>]*>", path.read_text(), re.S):
            size = dict(re.findall(r'\b(width|height|loadWidth|loadHeight)="(\d+)"', tag))
            for side, load in (("width", "loadWidth"), ("height", "loadHeight")):
                if load in size:
                    posters += 1
                    assert side in size and int(size[load]) <= int(size[side]), f"{path.name}: loads {load} {size[load]}, draws {size.get(side)}: {tag}"
    assert posters >= 4, "the channel and station logos say the size they load at"
    # KeyHints lays its hints out when shown changes, and only then: showKeys sets it once, after the rest.
    hints_xml = (root / "components/KeyHints.xml").read_text()
    assert re.findall(r'<field id="(\w+)"[^>]*onChange="onHints"', hints_xml) == ["shown"], "one field lays the key hints out"
    show = body_of(scene, "showKeys", "sub")
    assert max(show.index(f"node.{f} =") for f in ("words", "hints")) < show.index("node.shown = shown\n", show.index("node.hints =")), "the key hints are laid out once all is set"
    # The highlight leaves the lists before they're hidden, and they show before it comes back.
    for name in ("enterFullscreen", "openCountryPicker", "openStats", "openSettings"):
        body = body_of(scene, name, "sub")
        assert "syncCovered()" in body and body.rindex("setFocus(true)") < body.index("syncCovered()"), f"{name} hides what it covers, after taking the highlight"
    body = body_of(scene, "focusArea", "sub")
    assert body.index("syncCovered()") < body.index("setFocus(true)"), "the lists show before they take the highlight"
    assert not re.search(r"\bm\.(browseGroup|rootBg)\.visible = (?!false then)", scene), "syncCovered alone shows and hides them"
    for overlay in ("countryOverlay", "statsOverlay", "settingsOverlay"):
        first = re.search(rf'<Group id="{overlay}"[^>]*>\s*<Poster ([^>]*)/>', scene_xml).group(1)
        assert 'width="1920" height="1080"' in first and "bg_main.png" in first, f"{overlay} covers the whole screen"
    colour_type = (root / "images/ui/bg_main.png").read_bytes()[25]
    assert colour_type == 2, "bg_main.png is opaque"
    assert re.search(r'id="playerBg"[^>]*color="0x\w{6}FF"', scene_xml), "the full-screen player's background is opaque"


check_drawing_cost()


def check_letter_run_keys():
    """While a held UP or DOWN steps a list by letter, the scene's key handler hands every key to the run first:
    otherwise letting go of the key never ends it and the list keeps its outline and no highlight."""
    brs = scene
    body = brs[brs.index("function onKeyEvent(key as String, press as Boolean) as Boolean"):].split("\n")[1:]
    first = next(l.strip() for l in body if l.strip() and not l.strip().startswith("'"))
    if first != "if letterRunKey(key, press) then return true":
        raise AssertionError(f"onKeyEvent starts with '{first}', not with handing the key to a letter run")


check_letter_run_keys()


def check_preview_message_lines():
    """The preview's message wraps in the small preview (menu open), so its label must be tall enough for two
    lines of SmallSystemFont (about 36 px each): one line's height cuts "Pick a channel to start watching" short."""
    tag = re.search(r'<Label id="playerStatus"[^>]*>', scene_xml).group(0)
    height = int(re.search(r'height="(\d+)"', tag).group(1))
    if 'wrap="true"' not in tag or height < 72:
        raise AssertionError(f"the preview's message label is {height} px tall or doesn't wrap: two lines don't fit")


check_preview_message_lines()


def check_flags():
    """Every flag the code offers is in the package and every flag in the package is offered; all are the same
    small size, so rows line up and stay light."""
    from struct import unpack
    files = sorted(p.stem for p in (root / "images/flags").glob("*.png"))
    listed = re.search(r'm\.flagCodes = " ([a-z ]+) "', countries).group(1).split()
    if listed != files:
        raise AssertionError(f"flags offered but missing: {sorted(set(listed) - set(files))}, "
                             f"in the package but not offered: {sorted(set(files) - set(listed))}")
    for code in files:
        head = (root / f"images/flags/{code}.png").read_bytes()[:24]
        if head[:8] != b"\x89PNG\r\n\x1a\n" or unpack(">II", head[16:24]) != (64, 48):
            raise AssertionError(f"images/flags/{code}.png isn't a 64x48 PNG")


check_flags()


def check_translations():
    """Every language translates the same texts; every text the app shows is one of them, including texts that
    reach Loc through a variable (categories, genres, download errors, language names, channel details); and no
    translation is left that nothing shows any more."""
    data = (root / "source/i18n_data.brs").read_text()
    tables = {lang: dict(re.findall(r'^\s*"([^"]*)": "([^"]*)"', body, re.M)) for lang, body in
              re.findall(r'lang = "(\w\w)"\n\s+return \{\n(.*?)\n\s+\}', data, re.S)}
    assert len(tables) == 6, "six translated languages"
    first = set(tables["es"])
    for lang, table in tables.items():
        assert set(table) == first, f"{lang}: {set(table) ^ first}"
        for text, translated in table.items():
            assert re.findall(r"\{\d\}", text) == re.findall(r"\{\d\}", translated), f"{lang}: {text}"
    lowered = [t.lower() for t in first]
    assert len(lowered) == len(set(lowered)), "texts differing only in case clash: lookups ignore case"
    shown = set()
    for call in re.findall(r'LocF?\(((?:"[^"]*"|iifStr\([^()]*(?:\([^()]*\))?[^()]*\)))', scene):
        shown |= {t for t in re.findall(r'"([^"]*)"', call) if re.search(r"[A-Z*{]", t) or " " in t}
    shown |= set(re.findall(r'showPlayerStatus\("([^"]*)"\)', scene))
    for call in re.findall(r"countText\((.*)\)", scene):
        shown |= set(re.findall(r'"([^"]*)"', call))
    shown |= set(re.findall(r'keyHint\("[^"]*", "([^"]*)"\)', scene)) | {"or", "Hold"}
    for name in ("settingsSections", "settingTitle", "settingAbout"):
        body = body_of(scene, name, "function")
        shown |= {t for t in re.findall(r'(?:title|\w+): "([^"]*)"', body) if not t.startswith("ic_")}
    # Through variables: Loc(c.name), Loc(res.error), Loc(l.label), LocMeta(...).
    shown |= set(re.findall(r'\{ id: "[^"]*", name: "([^"]*)"', scene))
    shown |= set(re.findall(r'errMsg = "([^"]+)"', fetch))
    shown |= {t for t in re.findall(r'label: "([^"]+)"', i18n)}
    shown |= {"Region-locked", "My station", "My channel"}
    missing = shown - first - {"TV", "Radio", "A-Z", "Anime"}
    assert not missing, f"no translation: {sorted(missing)}"
    sources = scene + fetch + i18n + countries
    unused = {t for t in first if '"' + t + '"' not in sources}
    assert not unused, f"translations nothing shows: {sorted(unused)}"


check_translations()


def check_recycled_rows():
    """A channel's row used again for a country or Add forgets the logo it waited for (onHeldRow would draw it)."""
    body = body_of((root / "components/ChannelItem.brs").read_text(), "onContent", "sub")
    country = body[body.index("if m.isCountry or m.isAdd"):body.index("    else\n        m.specialIcon.visible = false")]
    assert "m.logoWaiting = invalid" in country, "a country's row doesn't wait for a channel's logo"


assert "path = SongFile()" in body_of(fetch, "RangeGet"), "each song question has its own file"
check_recycled_rows()
# The off-device player is stubbed. Check its layout call sites in the real scene.
assert "updateRadioStage()" not in body_of(scene, "startCurrentStream"), "a retry must not lay out the same radio stage"
assert "updateRadioStage()" in body_of(scene, "playChannel"), "a new tune must refresh the radio stage"
storage = (root / "source/storage.brs").read_text() + "\n" + (root / "source/util.brs").read_text() + "\n" + catalog
storage = storage.replace('CreateObject("roRegistrySection", "WorldTV")', 'm.registry')
all_storage = storage
functions = [
    "recordElapsedTime", "scheduleWatchMinute", "updateRadioClock", "resetWatchTime", "trackWatch", "onWatchTick", "clearData", "resetPlaylistLinks", "rememberPlaylist",
    "restartVideo", "renderDirectoryResults", "onCountryPickerSelected",
    "cancelRandom", "cancelListFetch", "stopTask", "acceptResult", "cacheable",
    "triggerRandom", "playRandomFromList", "handlePlayerState",
    "savedOk", "markerFlags", "refreshMarker", "refreshPlayingMarker", "onSleepTick",
    "resetRows", "ensureRows", "fillRows", "setChannelRow", "countryRow", "showCountryNames", "onChannelFocused", "onChannelItemFocused", "refreshRowHints", "applyBrowseLayout", "streamCount", "sameChannel", "groupFor", "loadedPools", "withStream", "chosenStream", "streamIndex", "lastStreamUrl", "channelFailed", "anyStreamIn", "tryNextStream", "switchStream", "playingMeta", "streamText", "groupParts", "openOptionsPage", "startOptionsPage", "showOptionsPage", "chooseKeys", "keyHint", "showKeys", "fullscreenKeys", "refreshInfoKeys", "updateHints", "listJumps", "openStreamChoices", "audioTracks", "currentAudioIndex", "chooseAudioTrack", "backInOptions", "channelListKey", "updateCountryLetterBadge", "showJumpLetter", "newHold", "holdJump", "isCountryCode", "metaCountry", "metaFlag", "channelCountry", "searchFiltered", "inCategoryOnly", "filtersNarrow", "rowKind", "previousOfKind", "switchToPrevious", "showNothingPlaying", "searchTitle", "showsStream", "showMetaLine", "letterStep", "startLetterRun", "onHoldTick", "showRunLetter", "endLetterRun", "letterRunKey", "onPickerRowPassed", "onChannelRowPassed", "rowPassed", "pillUri", "passedRow", "onLetterTimer", "languageCounts", "openCountryPicker", "hidePicker", "filterChannels", "radioMatchesLang", "stationLangCodes", "qualityChoices", "qualityIndex", "chooseQuality", "guessVideoFormat", "onFreezeTick", "frozenFor", "reloadOrFail", "isPlaylistLink", "linkPath", "LocMeta", "onOptionSelected", "closeOptions", "addOptionRow", "placePreview", "showPlayerStatus", "fullStatusTop", "starWorks", "onAudioState", "placeChannelList", "listWidth", "updateRadioStage", "showRadioLogo", "waitForStream", "menuDefs", "customsTitle", "guessAudioFormat", "startSong", "askSong", "onSong", "forgetSong", "songUrl", "showSong", "placeSongLine", "placeStageSong", "openOptionsOn", "playsOnStart", "showBrowse", "focusShownList", "syncHealth", "newHealth", "nodeField", "sampleHealth", "healthState", "trackHealth", "healthRows", "formatName", "healthLook", "showHealth", "healthLabel", "labelRows", "focusedRowKind", "runSearch", "filterChips", "stopPlayer", "stopPlayers", "onLoadTimeout", "takeReload", "streamHeaders",
    "browseRequest", "browseCategory", "inCategory", "reapplyCurrentCountryFilter", "countryPool",
    "addCategoryItems", "addPickerItem", "bump", "countOf", "tvCounts", "tvCountQuery", "onTvCounts", "refreshPickerCounts", "settingsSections", "settingTitle", "settingAbout",
    "settingValue", "settingChoices", "otherValue", "onSettingSelected", "applySetting", "settingLabel", "clearCount", "sleepLabel", "updateLabel",
    "updateAvailable", "isNewerVersion", "showPlayingRow", "shortTime", "countryName", "useShortRadioNames", "joinList",
    "categoryKey", "modeCategories", "modeCountries", "browseCountry", "setBrowseCountry", "forMode", "isBrowseGroup",
    "allCategoriesLabel", "showFavorites", "rowsAbove", "listHasRows", "resetZap", "hideInfoBar", "activePlayer", "favMark", "isFavorited", "favoriteEntry", "toggleFavorite", "streamOf", "markPlaying", "retryStopped",
    "overlayOpen", "focusLoadedItems", "mergeByUrl", "keepHighlight", "ensureTvLangIndex", "customLink", "reapplyCurrentListSettings", "queueSave", "flushSaves", "autoSaved", "saveWatchTime", "clockText", "genreWords", "todaysCopy", "applyTimerSetting", "resetTvLangIndex", "clearFilters",
    "onChannelSelected", "exitFullscreen"
]
functions += [f for f in ["syncCovered", "showNode", "focusArea", "isListOf", "categoryCounts", "countsKey", "stationLangs", "syncChips", "addChip",
                          "setChipText", "chipFont", "updateChipStyles", "hideFilters", "openGroup"] if f not in functions]
functions += ["saveAllPending", "endSongQuestions", "playedToEnd", "isFileLink"]
functions += ["askCountries", "fillCountryPicker", "refillPicker", "searchMessage", "channelRow", "showNoRows", "showRecent", "showCustoms", "waitOnFilters", "refreshLocalizedUi", "refreshEmptyList", "switchMode", "backFromFullscreen", "onStatsSelected", "channelListKey", "onKeyEvent", "taskSlots"]
functions += ["setField", "moveNode", "countText", "longTime", "minsText", "genreText", "secsText", "secsChoices", "daysText", "showStatTimes", "showDayBars", "chartHeight", "buildDayBars", "placeBar", "chartStep", "barHeights", "placeNowKeys", "showWatched", "watchedLine", "moveDown", "showSong", "placeSongLine", "placeStageSong"]
functions += ["primeNow", "inPrime", "primeOnly", "primeCountries", "primeShows", "primeKeyFor", "listPrimeKey", "syncPrime", "onPrimeTick", "movePrime", "relistPrime", "listRowId", "onChipSelected"]
functions += ["dropExpiredFailed", "showSongArt", "cornerIcon", "choiceName", "pairName", "openChoicesPage", "placeHealth", "openSettingOptions", "placeFullStatus", "onRadioLogoStatus", "copySettingsContent"]
functions += ["useGroups", "saveNewGroups", "groupShown", "modeGroups", "groupNamesOf", "openSavedGroup", "showGroupList", "closeSavedGroup", "groupChips", "groupSorts", "openGroupSort", "sortGroup",
              "openGroupEdit", "deleteGroup", "confirmOption", "onOptionFocused", "openGroupsPage", "groupTitle", "onGroupsPage", "deleteCustom", "groupChanged", "askGroupName", "newGroupRadio", "nameGroup",
              "renameGroup", "resortGroup", "groupRow", "onAddDialogButton", "onAddDialogClosed", "leaveAddDialog", "onChipSelected", "focusUnder", "relinkPlaylist", "refilterList", "refilterFailed"]
functions += ["noneFoundText", "onInfoTimer", "setInfoBar", "veilHealth"]
functions += ["metaOf", "statDetails"]
functions += ["anotherKind", "streamKind", "linkEnding", "toldTwice", "notItsOwn", "reportedState", "onVideoState"]
functions += ["groupInPlaylist", "placeInGroup", "InsertedAt", "playInPlaylist", "pickerPrimeKey", "withoutFailed", "tellOldCopy", "relistSearch", "rowAt", "keepBrowseCountry", "countryKey", "healthNow"]
# The channel info is shown and put away in one place only, where a station's stream health makes way for it.
assert not re.search(r"(?m)^\s*(if .* then )?m\.infoBar\.visible = ", scene) and scene.count("showNode(m.infoBar") == 1 and "showNode(m.infoBar, shown)" in body_of(scene, "setInfoBar", "sub"), "only setInfoBar shows or hides the channel info"
functions = list(dict.fromkeys(functions))
fetch_functions = ["StreamSongTitle", "DirectoryJson", "ValidDirectory", "positiveCount", "executeFetch", "RequestHeaders", "fill", "PlaylistCodes", "StreamLevels", "levelAttr", "PlaylistStream", "JoinStreams", "taskStopped", "RadioGet", "ExtractAttr", "ParseM3uUrls", "GroupList", "IsStreamLine", "MarkedGeoBlocked", "BlankM3uEntry", "ParseM3u",
                   "ParseCountries", "ParseRelease", "ParseRadioStations", "RadioStation", "fieldText", "FoldNames",
                   "IptvUrl", "CountryListAge", "ChannelListAge", "CachedGet", "ChannelList", "QueryHeaders", "UrlParts", "SocketRequest", "SocketAnswer", "SongFile", "ReplyHead", "IcyTitle", "Utf8Text", "SongText", "M3uName", "CacheRoot", "CacheDir", "CacheMaxFiles", "CacheName", "CacheFileTime", "CacheRead", "CacheWrite"]
fetch_functions += ["KeptRows", "OldCopy", "ResolveLink", "HostWithPort"]
fetch_functions += ["ParseSong", "IsPublicHttps"]
item_base = (root / "components/ItemBase.brs").read_text()
item_functions = ["paintCard", "cardStyle", "scrollLong", "rowNumberFont", "heldHere", "nextStyleState"]
channel_item = (root / "components/ChannelItem.brs").read_text()
channel_item_functions = ["showLogo", "onHeldRow", "placeText", "makeMonogram"]
key_hints = (root / "components/KeyHints.brs").read_text()
key_hints_functions = ["onHints"]
country_functions = ["CountryAliases", "SearchCountries", "countryMatch", "sameCountry", 
                     "AlphaStart", "RunLetter", "JumpByLetterIndex", "flagUri"]
country_functions += ["PrimeZones", "SummerRules", "clockChange", "PrimeTimeAt"]
i18n_functions = ["Loc", "LocF", "BroadcastLangLabel", "BroadcastLanguages", "BroadcastLangInfo", "BroadcastLangByCode", "MenuLangCodes", "MenuLangLabel"]
for source, names in ((scene, functions), (fetch, fetch_functions), (i18n, i18n_functions), (countries, country_functions), (item_base, item_functions), (channel_item, channel_item_functions), (key_hints, key_hints_functions)):
    for name in names:
        storage += "\n" + body_of(source, name) + "\n"
# check_fetch.brs has a stand-in RangeGet; check_fix_data.brs also checks the real one, under another name
# (brs has no roByteArray).
storage += "\n" + body_of(fetch, "RangeGet").replace("function RangeGet(", "function RealRangeGet(").replace('CreateObject("roByteArray")', "[]") + "\n"
for corner in re.findall(r'\["((?:top|bottom)-\w+)", Loc', body_of(scene, "settingChoices")):
    assert (root / f"images/ui/ic_corner_{corner}.png").exists(), f"stream health's {corner} has a picture"
# openOptions is a stand-in in check.brs: check_feat_small.brs reads the drawer's own rows, under another name.
storage += "\n" + body_of(scene, "openOptions", "sub").replace("sub openOptions(", "sub realOpenOptions(") + "\n"
# Where the last line of a station's text (its clock, below a song) ends in full screen, by the layout.
storage += f"\nfunction stageTextEnds() as Integer\n    return {stage_text_ends}\nend function\n"
# Where the channel's name starts in TV's info bar in full screen, by the layout.
info_bar_y = int(re.search(r'<Group id="infoBar" translation="\[0, (\d+)\]"', scene_xml).group(1))
info_name_y = int(re.search(r'<Label id="infoName" translation="\[\d+, (\d+)\]"', scene_xml).group(1))
storage += f"\nfunction infoNameStarts() as Integer\n    return {info_bar_y + info_name_y}\nend function\n"
# setListRows is a stand-in in the brs checks: new rows under the highlight (an Add row or countries coming
# or going) must refresh the keys shown for that row.
assert "refreshRowHints()" in body_of(scene, "setListRows"), "setListRows refreshes the row's keys"

assert "syncPrime()" in body_of(scene, "setListRows"), "new rows start or stop following prime time"
# Stand-ins in the brs checks too: check_feat_groups.brs, check_feat_small.brs and check_fix_streams.brs run the real
# ones under other names.
for name in ("setListRows", "openOptions", "showSettingsSection", "startCurrentStream"):
    storage += "\n" + body_of(scene, name).replace(f"sub {name}(", f"sub real_{name}(") + "\n"

def on_roku(text):
    """The script with the Roku's ParseJson (tests/roku_json.brs)."""
    return re.sub(r"(?i)\bParseJson\(", "RokuParseJson(", text) + "\n" + (root / "tests/roku_json.brs").read_text()


with tempfile.TemporaryDirectory() as folder:
    path = Path(folder)
    (path / "components").mkdir()
    script = path / "suite.brs"
    checks = ["check", "check_fetch", "check_player", "check_browse", "check_fix_data", "check_fix_perf", "check_fix_player", "check_fix_browse", "check_feat_stats", "check_feat_prime", "check_feat_small", "check_feat_groups", "check_fix_streams", "check_fix_review"]
    script.write_text(on_roku(storage + "\n".join((root / f"tests/{name}.brs").read_text() for name in checks)))
    # The second suite runs the scene's own playChannel, enterFullscreen and onKeyEvent, which the first stands in for:
    # everything the scene has, but for what the suite's file defines itself.
    playing = path / "playing.brs"
    text = (root / "tests/suite_playing.brs").read_text()
    shared = ["check", "regExists", "regRead", "regWrite", "regDelete", "regFlush", "resetTestOverlays", "stubMetaLines"]
    text += "".join("\n" + body_of((root / "tests/check.brs").read_text(), name) + "\n" for name in shared)
    text += "".join("\n" + body_of((root / "tests/check_feat_groups.brs").read_text(), name) + "\n" for name in ["openKeyboard", "typeName", "groupTv", "tvGroup"])
    own = set(re.findall(r"(?m)^(?:sub|function) (\w+)\(", text))
    for source in (all_storage, i18n, countries, scene):
        for name in re.findall(r"(?m)^(?:sub|function) (\w+)\(", source):
            if name not in own:
                text += "\n" + body_of(source, name) + "\n"
    playing.write_text(on_roku(text))
    for suite in (script, playing):
        result = subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "brs", "-r", folder, str(suite)],
                                capture_output=True, text=True)
        print(result.stdout + result.stderr)
        if result.returncode or result.stderr.strip() or "Checks passed" not in result.stdout or "FAILED" in result.stdout:
            raise SystemExit(1)
