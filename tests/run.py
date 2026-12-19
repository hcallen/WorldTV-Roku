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


check_reserved_names()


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
    assert "fullStatusTop()" in body_of(scene, "enterFullscreen", "sub"), "full screen places the message there"


check_radio_message()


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
# The off-device player is stubbed. Check its layout call sites in the real scene.
assert "updateRadioStage()" not in body_of(scene, "startCurrentStream"), "a retry must not lay out the same radio stage"
assert "updateRadioStage()" in body_of(scene, "playChannel"), "a new tune must refresh the radio stage"
storage = (root / "source/storage.brs").read_text() + "\n" + (root / "source/util.brs").read_text() + "\n" + catalog
storage = storage.replace('CreateObject("roRegistrySection", "WorldTV")', 'm.registry')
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
fetch_functions = ["StreamSongTitle", "DirectoryJson", "ValidDirectory", "positiveCount", "executeFetch", "RequestHeaders", "fill", "PlaylistCodes", "StreamLevels", "levelAttr", "PlaylistStream", "JoinStreams", "taskStopped", "RadioGet", "ExtractAttr", "ParseM3uUrls", "GroupList", "IsStreamLine", "MarkedGeoBlocked", "BlankM3uEntry", "ParseM3u",
                   "ParseCountries", "ParseRelease", "ParseRadioStations", "RadioStation", "fieldText", "FoldNames",
                   "IptvUrl", "CountryListAge", "ChannelListAge", "CachedGet", "ChannelList", "QueryHeaders", "UrlParts", "SocketRequest", "ReplyHead", "IcyTitle", "Utf8Text", "SongText", "M3uName", "CacheRoot", "CacheDir", "CacheMaxFiles", "CacheName", "CacheFileTime", "CacheRead", "CacheWrite"]
item_base = (root / "components/ItemBase.brs").read_text()
item_functions = ["paintCard", "cardStyle", "scrollLong", "rowNumberFont", "heldHere", "nextStyleState"]
channel_item = (root / "components/ChannelItem.brs").read_text()
channel_item_functions = ["showLogo", "onHeldRow", "placeText", "makeMonogram"]
key_hints = (root / "components/KeyHints.brs").read_text()
key_hints_functions = ["onHints"]
country_functions = ["CountryAliases", "SearchCountries", "countryMatch", "sameCountry", 
                     "AlphaStart", "RunLetter", "JumpByLetterIndex", "flagUri"]
i18n_functions = ["Loc", "LocF", "BroadcastLangLabel", "BroadcastLanguages", "BroadcastLangInfo", "BroadcastLangByCode", "MenuLangCodes", "MenuLangLabel"]
for source, names in ((scene, functions), (fetch, fetch_functions), (i18n, i18n_functions), (countries, country_functions), (item_base, item_functions), (channel_item, channel_item_functions), (key_hints, key_hints_functions)):
    for name in names:
        storage += "\n" + body_of(source, name) + "\n"
# setListRows is a stand-in in the brs checks: new rows under the highlight (an Add row or countries coming
# or going) must refresh the keys shown for that row.
assert "refreshRowHints()" in body_of(scene, "setListRows"), "setListRows refreshes the row's keys"

with tempfile.TemporaryDirectory() as folder:
    path = Path(folder)
    (path / "components").mkdir()
    script = path / "suite.brs"
    checks = ["check", "check_fetch", "check_player", "check_browse"]
    script.write_text(storage + "\n".join((root / f"tests/{name}.brs").read_text() for name in checks))
    result = subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "brs", "-r", folder, str(script)],
                            capture_output=True, text=True)
    print(result.stdout + result.stderr)
    if result.returncode or result.stderr.strip() or "Checks passed" not in result.stdout or "FAILED" in result.stdout:
        raise SystemExit(1)
