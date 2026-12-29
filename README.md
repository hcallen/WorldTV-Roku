# WorldTV for Roku

**Free live TV and radio from around the world, built for the Roku remote, on Roku TVs and Roku streaming players.**

> **Google TV, Android TV or Fire TV user?** There is a separate app for those at **[hcallen/WorldTV](https://github.com/hcallen/WorldTV)**.

WorldTV for Roku is a lightweight native Roku app that plays public live TV channels and internet radio stations from every country. It has the WorldTV features that a Roku can support. Search and browse by country and category, or add your own stream links.

> [!IMPORTANT]
> **WorldTV hosts no video or audio; it only plays publicly listed streams.**
>
> TV channels are sourced from [iptv-org](https://github.com/iptv-org/iptv), and radio stations are sourced from [radio-browser.info](https://www.radio-browser.info).

![Search & browse showing Travel channels in the United States, with the left menu, the filters, a live preview and the on-screen key hints](docs/screenshots/guide.jpg)

<table>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/countries.jpg" alt="The list of countries with their flags, how many channels each has, a prime-time mark and the letter U while jumping by letter" width="100%"><br><b>Countries (A-Z):</b> Press ◀ ▶ or hold ▲ ▼ to jump from letter to letter</td>
<td width="50%" valign="top"><img src="docs/screenshots/categories.jpg" alt="The category filter with the number of channels in each category" width="100%"><br><b>Filters:</b> Each choice shows how many channels it would list</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/search.jpg" alt="Search results for nature with the United States chosen: Three channels, one playing in the preview" width="100%"><br><b>Search:</b> Search by name, within the filters you chose</td>
<td width="50%" valign="top"><img src="docs/screenshots/groups.jpg" alt="A group named Nature with five channels and its Sort, Edit and Random buttons" width="100%"><br><b>Groups:</b> Your own lists, each with Sort, Edit and Random; press <code>*</code> on a channel to add it to one</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/radio.jpg" alt="Jazz stations in the United States with their logos" width="100%"><br><b>Radio:</b> Stations by country, genre and language</td>
<td width="50%" valign="top"><img src="docs/screenshots/radio-playing.jpg" alt="A radio station in full screen with its artwork, the song playing and the station info" width="100%"><br><b>Full-screen radio:</b> Artwork, the song and a clock</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/options.jpg" alt="The options drawer over a station in full screen" width="100%"><br><b>Options:</b> Hold OK in full screen to change station, manage groups, set the sleep timer or show stream health</td>
<td width="50%" valign="top"><img src="docs/screenshots/my-channels.jpg" alt="My channels with three added channels and the Add a channel row" width="100%"><br><b>My channels:</b> Add your own stream links</td>
</tr>
<tr>
<td width="50%" valign="top"><img src="docs/screenshots/stats.jpg" alt="Stats with the time tuned in, a 14-day chart, streaks and most-played channels" width="100%"><br><b>Stats:</b> Time tuned in, a 14-day chart, streaks and most-played channels</td>
<td width="50%" valign="top"><img src="docs/screenshots/settings.jpg" alt="The Playback section of Settings" width="100%"><br><b>Settings:</b> Grouped into sections, with choices such as the sleep timer, stream health and closed captions</td>
</tr>
</table>

## Features

### Watching and listening
- **Live TV:** Thousands of public channels from [iptv-org](https://github.com/iptv-org/iptv).
- **Radio:** The most popular stations in every country from [radio-browser.info](https://www.radio-browser.info), plus a search across all of them.
- **Song titles and album art:** The song that's playing, with its cover in full screen, on stations that send them.
- **Live preview:** Press OK to preview a channel or station, with or without sound. Press OK again or ▶ for full screen.
- **Channel surfing:** Press ▲ or ▼ in full screen to change channels, skipping broken ones. The replay button goes back to the previous channel.
- **Channels with several streams:** One row each. OK asks which stream to play, and if one doesn't work, the next one plays.
- **Quality and audio tracks:** Pick them in the options drawer.
- **Stream health:** Picture size, bitrate, codecs, connection speed and time spent buffering, shown in full screen in the corner you choose. Turn it on in the options drawer.
- **Automatic recovery:** Stalled or frozen streams are reloaded. You choose how long to wait for one that doesn't load.
- **Hide streams that failed:** Leave out what didn't work last time. You choose how long before they're tried again.
- **Region-locked channels:** Marked in the lists, and hidden if you like.
- **Closed captions:** Switch them on while watching or in Settings.
- **Sleep timer:** Stops playback after 15 to 90 minutes.
- **Start-up:** Opens with the menu or with what was playing, in TV, Radio or where you left off.

### Finding things
- **Search & browse:** By name, country, category and broadcast language. A search keeps to the filters you've chosen. **Clear** resets them all.
- **Filter counts:** Every TV country, category and language shows how many channels it would list with your other filters. So do a country's radio genres and languages.
- **Countries (A-Z):** Every country with its flag, which is also shown beside each channel's country.
- **Long lists:** Hold ▲ or ▼ to jump from letter to letter in every A–Z list, filter choices included. The replay button goes back to the filters.
- **Groups:** Your own TV and radio lists, such as nature, kids or jazz, down to the exact stream you want. Sort each one your way: Custom, A–Z, or by what you watch most often or longest.
- **Prime time:** See where it's prime time right now, and browse only those countries. You choose the hours.
- **Recent:** The last channels and stations you played.
- **Popular worldwide:** The stations most listened to right now.
- **Random:** Plays something from the list you're looking at.
- **My channels / My stations:** Add your own stream links.

### Made for a remote
- **Key hints** on screen show what each button does where you are.
- **Nothing changes by accident:** Moving only highlights; OK chooses.
- **More room for the list:** The menu folds away while you browse.
- **Long names scroll** on the highlighted row.

### Stats, languages and more
- **Stats:** TV and radio time, a 14-day chart, streaks, most-played channels and countries explored, all kept on the Roku. The preview shows how long and how often you've watched what's playing.
- **7 menu languages:** English, Español, Français, Deutsch, Português, Italiano and Bahasa Indonesia.
- **Updates:** WorldTV tells you when a new version is out. You can turn the check off in **Settings → About & updates**. A Roku app can't install its own updates, so you install the new version the same way as the first one.
- **Private:** No accounts, ads or tracking.

## Install

WorldTV isn't in the Roku store. You install it from a computer on the same home network, after turning on the Roku's developer mode once. The latest version is always at the same link:

```
https://github.com/hcallen/WorldTV-Roku/releases/latest/download/WorldTV-Roku.zip
```

> [!IMPORTANT]
> Rokus can only contain one app installed this way at a time: Installing WorldTV replaces any other.

### First: Turn on developer mode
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

There is nothing to compile: The app is a ZIP of four items in this repository.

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

- **No accounts, ads or tracking:** WorldTV collects no data about you.
- **Kept on the Roku:** Settings, groups, your channels, Recent and stats stay there. **Settings → Data** clears groups, Recent and stats.
- **Over the internet:** Channel lists come from iptv-org (on GitHub) and radio-browser.info, which also receives radio searches. Streams, logos and song artwork come from their own servers, and the update check goes to GitHub. Like any website, these services can see your internet address.

## Notes

- **Country names** in English follow the data sources (for example, Turkiye). Search also accepts other familiar names ("turkey", "czechia", "holland").
- **Translations** live in [`i18n_data.brs`](source/i18n_data.brs); corrections are welcome.
- **Lists** are kept on the Roku for 12 hours (country lists for a week), so they open quickly. **Refresh channel list** or **Refresh stations** at the bottom of the menu fetches them again, and so does **Settings → Data → Refresh lists now**.

## Credits

- TV channels: [iptv-org/iptv](https://github.com/iptv-org/iptv) and the [iptv-org API](https://github.com/iptv-org/api)
- Radio stations: [radio-browser.info](https://www.radio-browser.info)
- Flags: [Flagcdn.com](https://flagcdn.com)

## License

WorldTV for Roku is released under the [PolyForm Noncommercial License 1.0.0](LICENSE.md). You're free to use, study, change and share it for any noncommercial purpose; selling it or using it commercially isn't permitted. The channel and station lists, logos and streams belong to their respective owners and sources (see **Credits**).
