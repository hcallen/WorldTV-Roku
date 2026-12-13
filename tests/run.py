"""Run the scene's logic off-device with brs, substituting registry and player I/O."""
from pathlib import Path
import re
import subprocess
import sys
import tempfile

root = Path(__file__).resolve().parents[1]
scene = (root / "components/MainScene.brs").read_text()
storage = (root / "source/storage.brs").read_text()
storage = storage.replace('CreateObject("roRegistrySection", "WorldTV")', 'm.registry')
functions = [
    "cancelRandom", "cancelListFetch", "stopTask", "acceptResult", "cacheable",
    "matchesRandomGroup", "startRandomPlayback", "playRandomFromList", "handlePlayerState",
    "savedOk", "iifStr", "markerFlags", "refreshMarker", "refreshPlayingMarker", "onSleepTick"
]
for name in functions:
    storage += "\n" + re.search(rf"(?ms)^(sub|function) {name}\(.*?^end \1$", scene).group() + "\n"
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
