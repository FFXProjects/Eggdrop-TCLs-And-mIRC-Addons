# FFX YouTube — v0.1.0-alpha

**FFX Projects | IRCHistory.eu** — by FireFoX.

A lightweight Eggdrop Tcl script that displays the title, uploader and duration of YouTube videos posted in enabled IRC channels.

> Alpha release: opt-in and intended for controlled testing. No video or audio files are downloaded.

## Features

- Automatic detection of YouTube links in channel messages and CTCP ACTIONs.
- Supports watch, youtu.be, Shorts and live video URLs; timestamps and other query parameters are ignored.
- Title, uploader and duration with English reply labels. Original metadata language is preserved.
- Red-and-white YouTube branding in the reply prefix, followed by normal IRC text.
- No API key, PHP, external application server or database.
- Nonblocking metadata lookup using yt-dlp and GNU timeout.
- One active request per bot and a per-channel cooldown to reduce resource usage.
- Opt-in activation per channel; failed requests are logged without sending error messages to the channel.

## Requirements

- Eggdrop with Tcl 8.6 or newer and the IRC, server and channels modules.
- Linux with GNU timeout (usually provided by coreutils).
- A working, up-to-date yt-dlp executable available to the Eggdrop account.
- Outbound HTTPS access to YouTube.
- A configured Eggdrop channel file if channel settings should persist.

A JavaScript runtime may be required by newer yt-dlp versions or particular videos. Use the [official yt-dlp installation documentation](https://github.com/yt-dlp/yt-dlp#installation) for the applicable requirements. Metadata availability depends on YouTube and the backend; restricted videos and requests may fail.

## Installation

1. Install yt-dlp using your distribution or the official release instructions. Verify that both commands work under the account running Eggdrop:

   ```sh
   yt-dlp --version
   timeout --version
   ```

2. Copy `FFX-YouTube-v0.1.0-alpha.tcl` into the Eggdrop `scripts/` directory.
3. Edit the SETTINGS block if required. If yt-dlp is not on Eggdrop's PATH, use its absolute path or a wrapper path.
4. Remove any source lines for previous YouTube scripts. Add the following to the Eggdrop configuration:

   ```tcl
   source scripts/FFX-YouTube-v0.1.0-alpha.tcl
   ```

5. Restart the bot when migrating from another YouTube implementation to clear old binds. For changes to this same implementation, .rehash is normally sufficient.
6. On the partyline, enable the script on your chosen channel:

   ```text
   .chanset #YourChannel +ytitle
   ```

   Use .chansave if needed to persist channel settings.

## Usage

Post a YouTube video link in an enabled channel, for example:

    https://youtu.be/rY0WxgSXdEE

The bot will reply in the channel in this format:

    [YouTube] Queen - Another One Bites the Dust (Official Video Remastered) | Uploaded by: Queen Official | Duration: 3:39

The [YouTube] prefix appears bold white on red where the IRC client supports formatting. Text colors may vary with client themes or IRCd color filtering.

Only the first supported link in a message is processed. Posts received while another lookup is running, or during that channel's cooldown, are ignored rather than queued. The script does not maintain a history or a metadata cache.

To disable lookup on a channel:

    .chanset #YourChannel -ytitle

The script also checks that the channel is enabled and the bot is present before sending a pending reply.

## Configuration

| Setting | Default | Description |
| --- | --- | --- |
| executable | yt-dlp | Command name or absolute path to the executable or wrapper |
| cooldown | 5 | Minimum interval in seconds between lookup starts in the same channel |
| timeout | 20 | Overall lookup timeout in seconds (with GNU timeout's additional 2-second kill grace period) |
| +ytitle | OFF on new channels | Per-channel activation |

The lookup uses a validated canonical YouTube video ID, disables downloads with --simulate, ignores yt-dlp configuration files and playlists, and bounds metadata output. Errors and timeouts are logged locally.

## Shared hosting

No root access is required if the hosting provider permits the dependencies and outbound requests. Install a supported yt-dlp executable in your home directory according to the official release instructions. If using a Linux standalone binary, it does not depend on the host's Python version.

For environments where a standalone binary cannot extract executable libraries into the default temporary directory, a private, permitted runtime directory can be used. For example, with yt-dlp already installed at $HOME/.local/bin/yt-dlp:

```sh
mkdir -p -m 700 "$HOME/.cache/yt-dlp-runtime"
cat > "$HOME/.local/bin/ffx-yt-dlp" <<'WRAPPER'
#!/bin/sh
export TMPDIR="$HOME/.cache/yt-dlp-runtime"
exec "$HOME/.local/bin/yt-dlp" "$@"
WRAPPER
chmod 700 "$HOME/.local/bin/ffx-yt-dlp"
"$HOME/.local/bin/ffx-yt-dlp" --version
```

Set the Tcl executable setting to the absolute path of that wrapper, for example:

```tcl
variable executable "/home/youruser/.local/bin/ffx-yt-dlp"
```

Replace youruser with the actual account name. Do not modify the host's mount settings or security restrictions. Another supported option is the official unpackaged binary release.

## Test status

Live-tested on a KIRE-hosted Eggdrop using yt-dlp 2026.12.12: standard watch URL with timestamp, Greek title, uploader, duration, short youtu.be URL and colored prefix. Both live metadata replies arrived in about 3–5 seconds in the recorded tests.

Local mocked Tcl regression checks passed: canonical URL handling, invalid/spoofed host rejection, Unicode truncation, duration formatting, branding and reset, disabled channels, concurrent-request suppression, cooldown, disable during lookup, failed lookup and timeout cleanup. Shorts and other IRCds have not been independently live-verified for this release. This remains an Alpha release.

## Credits and license

Historical reference: **YouTube Title 2.0.5 by BLaCkShaDoW (tclscripts.net).**

FFX YouTube is an independent implementation of that concept, developed and maintained by **George (aka FireFoX)** under FFX Projects. The MIT license applies to the new FFX implementation and documentation, not the historical script or its external dependencies.

[FFX Projects](https://ffxprojects.site) | [IRCHistory.eu](https://irchistory.eu) | [GitHub](https://github.com/FFXProjects)
