"""Run the scene's logic off-device with brs, substituting registry and player I/O."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
scene = (root / "components/MainScene.brs").read_text()
fetch = (root / "components/FetchTask.brs").read_text()
i18n = (root / "source/i18n.brs").read_text()


def check_translations():
    """Every language translates the same texts, and every text passed to Loc or shown in Settings is one of them."""
    data = (root / "source/i18n_data.brs").read_text()
    tables = {lang: dict(re.findall(r'^\s*"([^"]*)": "([^"]*)"', body, re.M)) for lang, body in
              re.findall(r'lang = "(\w\w)"\n\s+return \{\n(.*?)\n\s+\}', data, re.S)}
    assert len(tables) == 6, "six translated languages"
    first = set(tables["es"])
    for lang, table in tables.items():
        assert set(table) == first, f"{lang}: {set(table) ^ first}"
        for text, translated in table.items():
            assert re.findall(r"\{\d\}", text) == re.findall(r"\{\d\}", translated), f"{lang}: {text}"
    shown = set()
    for call in re.findall(r'LocF?\(((?:"[^"]*"|iifStr\([^()]*(?:\([^()]*\))?[^()]*\)))', scene):
        shown |= {t for t in re.findall(r'"([^"]*)"', call) if re.search(r"[A-Z*]", t)}
    for name in ("settingsSections", "settingTitle", "settingAbout"):
        body = re.search(rf"(?ms)^function {name}\(.*?^end function$", scene).group()
        shown |= {t for t in re.findall(r'(?:title|\w+): "([^"]*)"', body) if not t.startswith("ic_")}
    missing = shown - first - {"TV", "Radio", "A-Z", "Anime"}
    assert not missing, f"no translation: {sorted(missing)}"


check_translations()
storage = (root / "source/storage.brs").read_text()
storage = storage.replace('CreateObject("roRegistrySection", "WorldTV")', 'm.registry')
functions = [
    "cancelRandom", "cancelListFetch", "stopTask", "acceptResult", "cacheable",
    "triggerRandom", "playRandomFromList", "handlePlayerState",
    "savedOk", "iifStr", "markerFlags", "refreshMarker", "refreshPlayingMarker", "onSleepTick",
    "addListRows", "onChannelFocused", "iifInt", "waitForStream", "onLoadTimeout", "takeReload", "streamHeaders",
    "browseRequest", "browseCategory", "inCategory", "reapplyCurrentCountryFilter", "sortChannels",
    "addCategoryItems", "addPickerItem", "bump", "settingsSections", "settingTitle", "settingAbout",
    "settingValue", "settingChoices", "settingLabel", "clearCount", "sleepLabel", "updateLabel",
    "updateAvailable", "isNewerVersion", "showPlayingRow", "shortTime", "countryName", "joinList"
]
fetch_functions = ["ParseM3u", "ExtractAttr"]
i18n_functions = ["BroadcastLanguages", "BroadcastLangInfo", "MenuLangCodes", "MenuLangLabel"]
for source, names in ((scene, functions), (fetch, fetch_functions), (i18n, i18n_functions)):
    for name in names:
        storage += "\n" + re.search(rf"(?ms)^(sub|function) {name}\(.*?^end \1$", source).group() + "\n"
with tempfile.TemporaryDirectory() as folder:
    path = Path(folder)
    (path / "components").mkdir()
    script = path / "suite.brs"
    script.write_text(storage + (root / "tests/check.brs").read_text())
    result = subprocess.run([sys.argv[1] if len(sys.argv) > 1 else "brs", "-r", folder, str(script)],
                            capture_output=True, text=True)
    print(result.stdout + result.stderr)
    if result.returncode or "Checks passed" not in result.stdout or "FAILED" in result.stdout:
        raise SystemExit(1)
