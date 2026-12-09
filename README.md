# WorldTV for Roku

**Free live TV and internet radio from around the world, built natively for Roku TV and Roku streaming devices (BrightScript + SceneGraph).**

> Looking for Google TV, Android TV, or Amazon Fire TV? See the Android version at **[hcallen/WorldTV](https://github.com/hcallen/WorldTV)**.

WorldTV for Roku (`v0.1`) is a lightweight native Roku channel inspired by [WorldTV for Android TV](https://github.com/hcallen/WorldTV) and Famelack. It streams public live TV channels from [iptv-org](https://github.com/iptv-org/iptv) and internet radio stations from [radio-browser.info](https://www.radio-browser.info), with TV-remote navigation aligned to the Android TV version.

WorldTV hosts no video or audio; it only plays publicly listed streams. Some channels may be offline or geo-blocked in your region.

![WorldTV for Roku menu, channel guide with category filters and logos, and live TV preview](docs/screenshots/menu.jpg)

| | |
|---|---|
| ![Folded channel guide with logos and large preview slot](docs/screenshots/guide.jpg) | ![Radio guide with genre chips and station artwork preview](docs/screenshots/radio.jpg) |
| **Folded guide:** left menu folds away automatically for a larger live preview | **Radio:** browse by country, genre, or worldwide popularity with genre chips |
| ![Full-screen Radio Now Playing stage with artwork, metadata and clock](docs/screenshots/radio-playing.jpg) | ![Full-screen floating Options drawer with sleep timer toast](docs/screenshots/options.jpg) |
| **Radio Now Playing:** artwork card, bitrate/genre info, local clock & InfoBar | **Full-screen Options (`Hold OK`):** captions, sleep timer, favorites, previous & random |
| ![Centered Settings screen with grouped sections](docs/screenshots/settings.jpg) | |
| **Settings:** folding menu, geo-block filter, random filters, captions & sleep timer | |

## Features

- **Live TV & Internet Radio:** Browse TV channels by country or category via lightweight per-country/category `.m3u` lists (tailored for Roku memory limits), and stream thousands of radio stations (MP3, AAC, FLAC, HLS) from `radio-browser.info`.
- **Category & genre filter chips:** When browsing a country, press **UP** from the top of the list to filter by category or radio genre without leaving the country.
- **Collapsible sidebar & large preview:** The left menu folds away automatically while browsing channels so the live preview expands (toggleable in **Settings → Fold menu while browsing**).
- **Full-screen playback & channel surfing:** Press **OK** to preview, **OK** again (or **RIGHT**) for full screen. Use **UP / DOWN** to surf channels with automatic skipping of broken streams, **REPLAY** for the previous channel, and **Hold OK** for the floating **Options** drawer.
- **Radio Now Playing stage:** Full-screen radio displays a frosted artwork card, station details, local clock, and sleep timer countdown.
- **Random channel / station:** Automatically retries until a working stream plays, configurable by scope (**All countries** / **Current country**), TV category, or radio genre.
- **Favorites, Recent & Search:** Saved locally in Roku's registry (`roRegistrySection`), with Roku's native on-screen keyboard for Search.
- **Closed captions & Sleep timer:** Toggle captions or set a 15 / 30 / 60-minute sleep timer with a 1-minute warning.

> **Platform note:** Because Roku OS only decodes a single hardware video stream at a time and uses a different UI toolkit (BrightScript + SceneGraph), some features from [WorldTV for Android TV](https://github.com/hcallen/WorldTV) — such as 2–4 stream Multi-View, the 3D globe, and Wi-Fi backup — are specific to the Android/Fire TV build.

## Remote controls

Navigation mirrors [WorldTV for Android TV](https://github.com/hcallen/WorldTV) as closely as Roku OS allows:

| Where | Button | Action |
|---|---|---|
| **Channel list** | `OK` on a channel | Play it in the preview |
| | `OK` on the playing channel (or `→`) | Enter full screen |
| | `*` | Add or remove favorite |
| | `↑` at the top of a country list | Jump to category / genre filter chips (`←` / `→` to pick, `OK` to apply, `↓` back to list) |
| | `<<` (Rewind) | Jump to the top of the list |
| | `←` or `BACK` | Show the left menu |
| **Left menu** | `↑` / `↓` | Move highlight |
| | `OK` | Open the highlighted entry and move into its list |
| | `→` | Move into the list already showing |
| | `↑` at the top (`Favorites`) | Jump to the `TV / Radio` switch (`↑` again jumps to the top `🔍` Search button) |
| | `<<` (Rewind) | Jump straight to the top and `TV / Radio` switch |
| | `BACK` (twice) | Exit WorldTV |
| **Full screen** | `↑` / `↓` | Previous / next channel (auto-skips offline streams) |
| | `OK` (short press) or `→` | Show / hide channel info (or retry if a stream failed) |
| | **`Hold OK`** (~0.5s) | Open the **Options** drawer (previous channel, captions, sleep timer, favorite, random) |
| | `*` | Roku system Audio/Captions menu during TV video; WorldTV Options during Radio |
| | `REPLAY` | Switch to previous channel |
| | `PLAY / PAUSE` | Pause / resume stream |
| | `←` | Return to guide **with the left menu open** |
| | `BACK` | Return to guide **in the channel list** |
| **Options drawer** | `OK` / `←` or `BACK` | Choose option / close drawer |
| **Settings** | `OK` or `←` / `→` | Change highlighted setting (`Clear favorites` / `Clear recent` require `OK`) |
| | `BACK` | Close Settings |

## Installing (Sideloading to Roku)

1. **Enable Developer Mode on your Roku:**
   - Press **`Home ×3`, `Up ×2`, `Right`, `Left`, `Right`, `Left`, `Right`** on your Roku remote.
   - Note your Roku's IP address, enable the installer, set a developer password, and let the Roku reboot.
2. **Configure your device credentials locally:**
   ```sh
   cp .env.example .env
   # Edit .env and set ROKU_IP and ROKU_PASS
   ```
3. **Package and deploy:**
   ```sh
   ./deploy.sh
   ```
   Or manually zip `manifest`, `source/`, `components/`, and `images/` and upload the `.zip` via `http://<ROKU_IP>/` (username `rokudev`).
4. **Optional live debug logs:**
   ```sh
   nc <ROKU_IP> 8085
   ```

## Project layout

```
manifest                    Roku channel manifest (FHD 1080p, v0.1)
source/
  main.brs                  SceneGraph entry point
  storage.brs               roRegistrySection persistence (settings, favorites, recents)
components/
  MainScene.xml / .brs      Guide UI, collapsible sidebar, category chips, playback, remote navigation
  FetchTask.xml / .brs      Background Task fetching iptv-org M3Us & radio-browser.info JSON
  ChannelItem.xml / .brs    Channel / station row with rounded logo tile
  MenuItem.xml / .brs       Left sidebar row with icons & section headers
  OptionItem.xml / .brs     Full-screen Options drawer row
  SettingItem.xml / .brs    Settings row & section headers
images/
  channel-poster_*.png      Roku Home screen posters (HD / FHD)
  splash_*.png              Launch splash screens (HD / FHD)
  ui/                       9-patch rounded surfaces, ambient gradients & vector icons
deploy.sh                   Zips and sideloads directly to your Roku over HTTP
```

## Credits

- TV channels: [iptv-org/iptv](https://github.com/iptv-org/iptv) and the [iptv-org API](https://github.com/iptv-org/api)
- Radio stations: [radio-browser.info](https://www.radio-browser.info)
- Companion Android TV / Google TV / Fire TV app: [hcallen/WorldTV](https://github.com/hcallen/WorldTV)

## License

WorldTV for Roku is released under the [PolyForm Noncommercial License 1.0.0](LICENSE.md).
