# WorldTV for Roku

Free live TV and radio from around the world, for Roku TVs and Roku streaming players.

> Have a Google TV, Android TV or Fire TV? There's a separate app for those at [hcallen/WorldTV](https://github.com/hcallen/WorldTV).

WorldTV for Roku is a small native Roku app that plays public TV channels and internet radio stations from every country. It has the WorldTV features that a Roku can support. You can search and filter by country and category, or add your own stream links.

> [!IMPORTANT]
> WorldTV hosts no video or audio. It only plays publicly listed streams.

![Search & browse showing Travel channels in the United States, with the left menu, the filters, a live preview and the on-screen key hints](docs/screenshots/guide.jpg)

<table>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/countries.jpg" alt="The list of countries with their flags, how many channels each has, a prime-time mark and the letter U while jumping by letter" width="100%"><br>The list of countries, with the letter shown while you jump from one letter to the next</td>
<td width="50%" valign="top"><img src="docs/screenshots/categories.jpg" alt="The category filter with the number of channels in each category" width="100%"><br>The category filter, with how many channels each choice would list</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/search.jpg" alt="Search results for nature with the United States chosen: three channels, one playing in the preview" width="100%"><br>A search for "nature", kept to the United States by the country filter</td>
<td width="50%" valign="top"><img src="docs/screenshots/groups.jpg" alt="A group named Nature with five channels and its Sort, Edit and Random buttons" width="100%"><br>A group, with its Sort, Edit and Random buttons. <code>*</code> on a channel adds it to a group</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/radio.jpg" alt="Jazz stations in the United States with their logos" width="100%"><br>Radio, with the United States and Jazz chosen in the filters</td>
<td width="50%" valign="top"><img src="docs/screenshots/radio-playing.jpg" alt="A radio station in full screen with its artwork, the song playing and the station info" width="100%"><br>A radio station in full screen, with its artwork, the current song and a clock</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/options.jpg" alt="The options drawer over a station in full screen" width="100%"><br>The options drawer, which Hold OK opens in full screen</td>
<td width="50%" valign="top"><img src="docs/screenshots/my-channels.jpg" alt="My channels with three added channels and the Add a channel row" width="100%"><br>My channels, with three stream links added and the menu open beside it</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/stats.jpg" alt="Stats with the time tuned in, a 14-day chart, streaks and most-played channels" width="100%"><br>Stats, with a 14-day chart, streaks and your most-played channels</td>
<td width="50%" valign="top"><img src="docs/screenshots/settings.jpg" alt="The Playback section of Settings" width="100%"><br>Settings, with the Playback section open</td>
</tr>
</table>

## Features

### Watching and listening
- Thousands of public TV channels from [iptv-org](https://github.com/iptv-org/iptv), and the most popular radio stations in every country from [radio-browser.info](https://www.radio-browser.info), with a search across all of its stations.
- On stations that send them, you see the song that's playing, with its cover in full screen.
- Press OK to preview a channel or station beside the list, with or without sound. OK again, or ▶, opens full screen.
- In full screen, ▲ and ▼ change channels and skip the ones that don't work. The replay button goes back to the previous channel.
- A channel with several streams is one row. OK asks which stream to play, and if that one doesn't work, the next one plays.
- Quality and audio tracks are in the options drawer.
- Stream health shows picture size, bitrate, codecs, connection speed and time spent buffering, in full screen, in the corner you choose. You turn it on in the options drawer.
- Stalled or frozen streams are reloaded. You choose how long to wait for one that doesn't load.
- Streams that failed last time can be left out of the lists, and you choose how long before they're tried again.
- Region-locked channels are marked in the lists, and you can hide them.
- Closed captions can be switched on while watching or in Settings.
- A sleep timer stops playback after 15 to 90 minutes.
- WorldTV opens with the menu or with what was playing, in TV, in Radio or where you left off.

### Finding things
- Search & browse goes by name, country, category and broadcast language. A search keeps to the filters you've chosen, and **Clear** resets them all.
- Every TV country, category and language shows how many channels it would list with your other filters. A country's radio genres and languages do too.
- Countries (A-Z) lists every country with its flag, which is also shown beside each channel's country.
- Hold ▲ or ▼ to jump from letter to letter in any A to Z list, filter choices included. The replay button goes back to the filters.
- Groups are your own TV and radio lists, down to the exact stream of a channel. Each group can be in your own order, A to Z, or sorted by what you watch most often or longest.
- Prime time shows where it's prime time right now and can narrow browsing to those countries. You set the hours.
- Recent lists the last channels and stations you played.
- Popular worldwide lists the stations most listened to right now.
- Random plays something from the list you're looking at.
- My channels and My stations take your own stream links.

### With a remote
- Key hints on each screen say what the buttons do there.
- Moving only highlights. Nothing changes until you press OK.
- The menu folds away while you browse, which leaves more room for the list.
- Long names scroll on the highlighted row.

### Everything else
- Stats cover TV and radio time, a 14-day chart, streaks, most-played channels and countries explored. All of it stays on the Roku. The preview shows how long and how often you've watched what's playing.
- The menus come in 7 languages: English, Español, Français, Deutsch, Português, Italiano and Bahasa Indonesia.
- WorldTV tells you when a new version is out, and you install it the same way as the first one. The check can be turned off in **Settings → About & updates**.
- There are no accounts, ads or tracking.

## Install

WorldTV isn't in the Roku store. You install it from a computer on the same home network, after turning on the Roku's developer mode once. The latest version is always at the same link:

```
https://github.com/hcallen/WorldTV-Roku/releases/latest/download/WorldTV-Roku.zip
```

A Roku holds one app installed this way at a time: installing WorldTV replaces any other.

### First: turn on developer mode
1. On the Roku remote, press **Home** 3 times, **Up** 2 times, then **Right, Left, Right, Left, Right**.
2. Write down the address on the screen (for example, `http://192.168.1.60`).
3. Choose **Enable installer and restart**, accept the agreement and choose a password. The Roku restarts.

### A. With a web browser (easiest: Windows, Mac, Linux or Chromebook)
1. Download [WorldTV-Roku.zip](https://github.com/hcallen/WorldTV-Roku/releases/latest/download/WorldTV-Roku.zip). Don't unzip it. If Safari on a Mac unzips it for you, use another browser, or turn off **Open "safe" files after downloading** in Safari's settings.
2. Open the Roku's address from above in the browser. Sign in with the user name `rokudev` and your password.
3. Choose **Upload**, pick `WorldTV-Roku.zip`, then choose **Install** (or **Replace**). WorldTV opens on the TV.

### B. With commands
Replace `<roku-ip>` with the Roku's address, without `http://`. You'll be asked for the password you chose.

**Windows 10 or newer** (PowerShell or Command Prompt):
```bat
curl.exe -L -O https://github.com/hcallen/WorldTV-Roku/releases/latest/download/WorldTV-Roku.zip
curl.exe --digest -u rokudev -F "mysubmit=Install" -F "archive=@WorldTV-Roku.zip" http://<roku-ip>/plugin_install
```

**Mac or Linux** (Terminal):
```sh
curl -L -O https://github.com/hcallen/WorldTV-Roku/releases/latest/download/WorldTV-Roku.zip
curl --digest -u rokudev -F "mysubmit=Install" -F "archive=@WorldTV-Roku.zip" http://<roku-ip>/plugin_install
```

WorldTV appears at the end of the Roku's Home screen. New versions install over the old one and keep your settings, groups, Recent, stats and your own channels. Removing the app deletes them.

## Build it yourself

There is nothing to compile: the app is a ZIP of four items in this repository.

**Mac or Linux** (this also installs it on your Roku):
```sh
cp .env.example .env   # then fill in your Roku's address and password
./deploy.sh
```

**Windows 10 or newer** (then install the ZIP as above):
```bat
tar -a -c -f WorldTV-Roku.zip manifest source components images
```

To run the tests on a Mac or Linux, install Python 3 and the BrightScript interpreter (`npm install -g brs@0.45.0`), then run `python3 tests/run.py`.

If you fork this repository, GitHub Actions publishes a release from every push to `main`. Point the update check in `components/FetchTask.brs` at your repository.

## Privacy

- WorldTV has no accounts, ads or tracking, and collects no data about you.
- Your settings, groups, own channels, Recent and stats stay on the Roku. **Settings → Data** clears groups, Recent and stats.
- Channel lists come from iptv-org (on GitHub) and from radio-browser.info, which also receives your radio searches. Streams, logos and song artwork come from their own servers, and the update check goes to GitHub. Like any website, these services can see your internet address.

## Notes

- Country names in English follow the data sources (Turkiye, for example). Search also accepts other familiar names such as "turkey", "czechia" and "holland".
- The translations are in [`i18n_data.brs`](source/i18n_data.brs). Corrections are welcome.
- The lists are kept on the Roku for 12 hours (country lists for a week), so they open quickly. **Refresh channel list** or **Refresh stations** at the bottom of the menu fetches them again, and so does **Settings → Data → Refresh lists now**.

## Credits

- TV channels: [iptv-org/iptv](https://github.com/iptv-org/iptv) and the [iptv-org API](https://github.com/iptv-org/api)
- Radio stations: [radio-browser.info](https://www.radio-browser.info)
- Flags: [flagcdn.com](https://flagcdn.com)

## License

WorldTV for Roku is released under the [PolyForm Noncommercial License 1.0.0](LICENSE.md). You're free to use, study, change and share it for any noncommercial purpose; selling it or using it commercially isn't permitted. The channel and station lists, logos and streams belong to their respective owners and sources (see **Credits**).
