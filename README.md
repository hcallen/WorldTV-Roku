# WorldTV for Roku

**Free live TV and internet radio from around the world, built natively for Roku TV and Roku streaming devices (BrightScript + SceneGraph).**

> Looking for Google TV, Android TV, or Amazon Fire TV? See the companion Android version at **[hcallen/WorldTV](https://github.com/hcallen/WorldTV)**.

WorldTV for Roku (`v0.4.1`) is a lightweight native Roku channel built to mirror [WorldTV for Android TV](https://github.com/hcallen/WorldTV). It streams public live TV channels from [iptv-org](https://github.com/iptv-org/iptv) and internet radio stations from [radio-browser.info](https://www.radio-browser.info), with TV-remote navigation, country search, fast A–Z country jumping, custom stream links, stats, and full-screen quick options.

WorldTV hosts no video or audio; it only plays publicly listed streams. Some channels may be offline or geo-blocked in your region.

![WorldTV for Roku menu with Search and Countries shortcuts, category filter chips, channel logos, and live TV preview](docs/screenshots/menu.jpg)

| | |
|---|---|
| ![Search results showing Japan as a country above matching channels](docs/screenshots/search.jpg) | ![Fast A–Z Country Picker with jump by letter](docs/screenshots/countries.jpg) |
| **Search:** finds countries (with aliases & codes) and channels together | **Countries (A–Z):** jump instantly by letter with `←` / `→` |
| ![Folded channel guide with logos and large preview area](docs/screenshots/guide.jpg) | ![Radio guide with genre chips and station artwork preview](docs/screenshots/radio.jpg) |
| **Folded guide:** left menu folds away automatically for a larger live preview | **Radio:** browse by country, genre, or worldwide popularity with genre chips |
| ![Full-screen Radio Now Playing stage with artwork, metadata and clock](docs/screenshots/radio-playing.jpg) | ![Full-screen floating Options drawer with sleep timer toast](docs/screenshots/options.jpg) |
| **Radio Now Playing:** artwork card, bitrate/genre info, local clock & InfoBar | **Full-screen Options (`Hold OK`):** captions, sleep timer, favorites, previous & random |
| ![My channels screen with Add a channel row](docs/screenshots/my-channels.jpg) | ![Stats screen with time tuned in, countries explored, and most played](docs/screenshots/stats.jpg) |
| **My channels / My stations:** add your own HLS, MP3, or AAC stream links | **Stats:** time tuned in, TV/Radio split, countries explored & clickable most played |
| ![Settings with the current section shown above the list](docs/screenshots/settings.jpg) | ![Random picks from country picker with A–Z letter jump](docs/screenshots/random-country.jpg) |
| **Settings:** Language, Start-up, Browsing, Random, Playback & Data; the section name shows above the list | **Random country picker:** pick any country with `←` / `→` jump by letter |

## Features

### Finding countries & channels fast
- **Combined Search (`🔍`):** Searches **countries AND channels/stations together**, putting matching countries at the top (`Country · OK to open`) so you can jump straight to any country. Supports 2-letter codes (`us`, `gb`, `jp`), common aliases (`uk`, `usa`, `holland`, `turkey`, `czech republic`, `korea`, `uae`, `brasil`, `deutschland`…), and accent-insensitive matching.
- **Countries (A–Z) picker (`🌍`):** Accessible right beside the title or in the menu — press **`←` / `→`** to jump instantaneously by letter (`A → B → C … Z`) with a large letter indicator badge, keeping the left menu compact and fast.
- **Category & genre filter chips:** When browsing a country, press **UP** from row 1 to filter by TV category or radio genre without leaving the country.
- **Sort lists:** Order by Default, Most played, or A–Z.

### Languages
- **Menu language:** English, Español, Français, Deutsch, Português, Italiano or Bahasa Indonesia, or the Roku's own language. Menus, settings, messages, on-screen help and channel categories are translated, and switching applies straight away.
- **Broadcast language:** Show only channels and stations in one of 34 languages (Spanish, Arabic, Hindi, Japanese, …). Country lists, category chips and Random channel / station all follow it, and the list title shows the language (`United States · Spanish`).

### Watching & listening
- **Live TV & Internet Radio:** Public TV channels via lightweight per-country/category `.m3u` lists (tailored for Roku memory limits), plus thousands of radio stations (MP3, AAC, FLAC, HLS) from `radio-browser.info`.
- **Collapsible sidebar & large preview:** The left menu folds away automatically while browsing channels so the live preview expands (toggleable in Settings, along with **Sound in the preview**).
- **Start-up & Resume:** Choose **Start in** (`Last used`, `TV`, `Radio`), **Resume the last channel**, and **Start in full screen**.
- **Full-screen channel surfing:** Press **OK** to preview, **OK** again (or **RIGHT**) for full screen. Use **UP / DOWN** to surf channels with optional automatic skipping of broken streams, **REPLAY** for the previous channel, and **Hold OK** for the floating **Options** drawer.
- **Radio Now Playing stage:** Full-screen radio displays a frosted artwork card, station details, local clock, and sleep timer countdown.
- **Random channel / station:** Retries until a working stream plays — from **All countries**, **Current country**, or **any specific country** chosen in the A–Z picker, optionally narrowed by TV category or radio genre.
- **My channels / My stations:** Add your own stream links (`https://...` HLS, MP3, AAC) right from the TV keyboard; press `*` to remove an entry.
- **Stats:** Tracks watching & listening minutes (TV vs Radio), countries tuned in, and your most-played channels/stations (press `OK` on any row to play it).
- **Closed captions, Sleep timer & Failed-stream filter:** Toggle captions, customize InfoBar duration (`3s`/`5s`/`8s`/`12s`), set a `15 / 30 / 45 / 60 / 90`-minute sleep timer, and optionally hide previously failed streams.

> **Platform differences vs Android TV:** Because Roku OS decodes a single hardware video stream at a time and runs in a sandboxed BrightScript/SceneGraph environment without 3D Canvas drawing or local HTTP server sockets, features like 2–4 stream Multi-View, the 3D globe, and Wi-Fi backup/sync live in [hcallen/WorldTV](https://github.com/hcallen/WorldTV). On Roku, the instant **🌍 Countries (A–Z)** picker replaces the 3D globe for fast country browsing.

## Remote controls

Navigation mirrors [WorldTV for Android TV](https://github.com/hcallen/WorldTV):

| Where | Button | Action |
|---|---|---|
| **Channel list** | `OK` on a country result | Open that country's channel list |
| | `OK` on a channel | Play it in the preview |
| | `OK` on the playing channel (or `→`) | Enter full screen |
| | `*` | Add or remove favorite (or remove custom entry in My channels) |
| | `↑` at the top of a country list | Jump to category / genre filter chips (`←` / `→` to pick, `OK` to apply, `↓` back to list) |
| | `<<` (Rewind) | Jump to the top of the list |
| | `←` or `BACK` | Show the left menu |
| **Left menu** | `↑` / `↓` | Move highlight |
| | `OK` | Open the highlighted entry and move into its list |
| | `→` | Move into the list already showing |
| | `<<` (Rewind) | Jump to top and `TV / Radio` switch |
| | `↑` at the top (`Favorites`) | Jump to `TV / Radio` switch (`↑` again jumps to top `🔍` Search & `🌍` Countries buttons) |
| | `BACK` (twice) | Exit WorldTV |
| **Countries (A–Z) picker** | `←` / `→` (or `<<` / `>>`) | Jump by letter (`A → B → C … Z`) |
| | `OK` / `BACK` | Select country / close |
| **Full screen** | `↑` / `↓` | Previous / next channel (auto-skips offline streams when enabled) |
| | `OK` (short press) or `→` | Show / hide channel info (or retry if a stream failed) |
| | **`Hold OK`** (~0.5s) | Open the **Options** drawer (previous channel, captions, sleep timer, favorite, random) |
| | `*` | Roku system Audio/Captions menu during TV video; WorldTV Options during Radio |
| | `REPLAY` | Switch to previous channel |
| | `PLAY / PAUSE` | Pause / resume stream |
| | `←` | Return to guide **with the left menu open** |
| | `BACK` | Return to guide **in the channel list** |
| **Options drawer** | `OK` / `←` or `BACK` | Choose option / close drawer |
| **Stats** | `OK` on a row / `BACK` | Play that channel or station / close Stats |
| **Settings** | `OK` or `←` / `→` | Change highlighted setting (`OK` on **Menu language** or **Broadcast language** opens a list to pick from; `OK` on **Random picks from** opens the A–Z Country Picker) |
| | `BACK` | Close Settings |

## Installing (Sideloading to Roku)

1. **Enable Developer Mode on your Roku:**
   - Press **`Home ×3`, `Up ×2`, `Right`, `Left`, `Right`, `Left`, `Right`** on your Roku remote.
   - Note your Roku's IP address, enable the installer, set a developer password, and let the Roku reboot.
2. **Deploy from source:**
   ```sh
   cp .env.example .env
   # Edit .env and set ROKU_IP and ROKU_PASS
   ./deploy.sh
   ```
   Or download the pre-packaged `.zip` from [Releases](https://github.com/hcallen/WorldTV-Roku/releases) and upload it at `http://<ROKU_IP>/` (username `rokudev`).
3. **Optional live debug logs:**
   ```sh
   nc <ROKU_IP> 8085
   ```

## Project layout

```
manifest                    Roku channel manifest (FHD 1080p, v0.4.1)
source/
  main.brs                  SceneGraph entry point
  storage.brs               roRegistrySection persistence (settings, favorites, recents, custom links, stats, resume)
  countries.brs             Country search, common aliases, accent folding & A–Z letter jump
  i18n.brs                  Menu language (Loc / LocF lookups) and the broadcast-language list
  i18n_data.brs             Translations for Spanish, French, German, Portuguese, Italian & Indonesian
components/
  MainScene.xml / .brs      Guide UI, collapsible sidebar, category chips, search, A–Z picker, stats, settings & playback
  FetchTask.xml / .brs      Background Task fetching iptv-org M3Us & radio-browser.info JSON
  ChannelItem.xml / .brs    Channel / station / country-search / add-custom row with logo tile
  CountryItem.xml / .brs    A–Z country picker row with country code pill
  MenuItem.xml / .brs       Left sidebar row with icons & section headers
  OptionItem.xml / .brs     Full-screen Options drawer row
  SettingItem.xml / .brs    Settings row & section headers
images/
  channel-poster_*.png      Roku Home screen posters (HD / FHD)
  splash_*.png              Launch splash screens (HD / FHD)
  ui/                       9-patch rounded surfaces, ambient gradients & vector icons
docs/screenshots/           Screenshots captured live from a Roku Streaming Stick Plus
deploy.sh                   Zips and sideloads directly to your Roku over HTTP
```

## Credits

- TV channels: [iptv-org/iptv](https://github.com/iptv-org/iptv) and the [iptv-org API](https://github.com/iptv-org/api)
- Radio stations: [radio-browser.info](https://www.radio-browser.info)
- Companion Android TV / Google TV / Fire TV app: [hcallen/WorldTV](https://github.com/hcallen/WorldTV)

## License

WorldTV for Roku is released under the [PolyForm Noncommercial License 1.0.0](LICENSE.md).
