# DropDeck

Accessible soundboard and DJ app for Windows: keyboard-first, spoken feedback, per-deck volume, effects, stems, YouTube loading, and a microphone you can talk over the mix with.

Every part of DropDeck works from the keyboard with a screen reader, including NVDA. The interface is in English.

## Download

Get it from the [Releases page](https://github.com/JC-Fries-Studio/DropDeck/releases/latest). Each version is a separate download:

- **Installer version:** `DropDeck-1.2.62-Setup.zip` (installer and docs), or the bare `DropDeck-1.2.62-Setup.exe`.
- **Portable version:** `DropDeck-1.2.62-portable.zip`. Unzip anywhere, for example a USB stick.
- The Setup exe and the portable zip each have a `.sha256` file beside them with their checksum.

Since 1.1.5 DropDeck brings its own .NET: no .NET install is needed any more.

## Features

- 36 sound effect keys (A to Z, 1 to 0) and 10 music keys (Shift+1 to Shift+0), each with its own file and volume.
- Effects play on top of each other by default, and the same effect restarts instead of stacking on itself; Settings can make them play one at a time.
- DJ mode (F12): Deck A and Deck B with BPM detection and sync, tempo, key lock, pitch bend, keyboard scratch, auto-scratch patterns, effects, loops, hot cues, beat jump and a crossfader. Each deck has its own volume (Ctrl+Up and Ctrl+Down) and stop (Ctrl+[ and Ctrl+]). Every track is level-matched as it loads, from the first twenty seconds of it, so a quiet song and a loud one sit at the same level. AI stems (Spleeter, downloaded only when you ask) are ready about a second after a track loads and fill in while it plays. Fade in/out per deck (Alt+V), automix with beatmatched crossfades (Ctrl+Shift+A), mix recording to WAV or MP3 (Ctrl+Shift+R), with the folder it is saved in chosen in Settings and the active deck's time on Alt+T.
- Optional AI stems (the model is downloaded only when you ask) and a live stem filter.
- YouTube player: audio only, searches YouTube Music, with play and pause, previous and next, repeat, autoplay, Up next, history and crossfade.
- Music Player (F9) for songs on your computer, also offline.
- Library (Ctrl+Shift+L from the DJ window): every song in one list with a filter, a folder list, loading straight onto Deck A or Deck B, and the folders added or removed from the page itself.
- Smart crates: a crate that fills itself from a rule (BPM, key, folder, part of the name, length, any of them or all of them), made with Ctrl+Shift+S, marked "smart" in the crate list with the rule in words and a live count. DropDeck measures your songs in the background for it: thirty seconds of each for the BPM and the key, and the length from the file itself. It rests twice as long as a song took, so for a song that measures in a second or two it uses about a third of one processor, and Settings, YouTube and players, can turn it off; the songs already measured keep their numbers.
- Crates: a set of songs you make, kept by name, which cuts across folders. A folder is where a song is, a crate is where you put it. Put a song in a crate with Ctrl+Shift+D, make one from a song with Ctrl+Shift+C, order one with Ctrl+Up and Ctrl+Down, and delete one with two presses. Nothing in a crate touches the files. Every one of those is also a button under the crate list, the delete included, and every crate message is written on the page's status line as well as spoken, so the two-press delete asks its question where it can be read.
- Everything on the DJ page can be done with the mouse: a deck is chosen by clicking its panel (Tab does not change it), the loop row has 1/2 and x2 beside the four pads and writes the loop's own length, the filter is a pad with its value drawn, mute and solo are separate buttons on every stem, and a Deck tools row carries the eighteen features that used to be keyboard only: brake, spinback, effects off, stems reset, beat jump, pitch bend, key shift, mix now, pre-listen for each deck, pre-listen reset and instant double.
- The controller's learn flow has a panel: the step, the control it heard, the list of what a control can do, and buttons for the arrows, Enter and Escape. A button and its key take the same path.
- Settings (F4), DJ page, has a control for the seven DJ settings that had only a key: tempo fader range, crossfader curve, scratch speed, tap tempo, BPM double and halve, grid nudge, and remembering cues per track. Settings that do nothing in the mode you are in are greyed out with a line saying why.
- The DJ page follows Windows' own text size, and the Dark theme's greys meet the contrast a small label and a control's edge need.
- Equalizer (F11) for background music, YouTube and the Music Player.
- Help (F1): how to use DropDeck in eighteen short topics, every keyboard shortcut grouped by category, About and credits, and the full terms and licenses readable in the window. A search box filters the topics as you type, and Send feedback and Contact developer are one Tab away.
- Choice of output device, for example a mixer or USB sound card.
- Banks: whole sets of pad sounds, switched in Settings or with Ctrl+Alt+1 to Ctrl+Alt+0, with export and import of a bank as one zip (own sound files, or settings only), and a delete that permanently removes the bank's files after a confirmation.
- Automix and the queue: the next song comes from the other deck or from a queue you fill with Ctrl+Q on the Library page, the YouTube page or the DJ page's YouTube results, and automix mixes to it on a beat, with the tempos matched and an equal-power fade. Ctrl+Alt+Q on the DJ page shows the queue as a list, Delete removes a song from it, and Ctrl+Shift+Q mixes now.
- A MIDI controller: knobs, faders and pads drive the decks and the mixer, learned one control at a time without a mapping grid. Ctrl+Alt+Shift+L on the DJ page, move the control, Enter on what it should do; Ctrl+Alt+Shift+M reads the mapping back; Ctrl+Alt+Shift+K removes one. The controller is chosen in Settings (F4), DJ page.
- Mix monitor: a second device that hears the whole mix, the sound pad's effects included, for streaming. Its level is Alt+Shift+Page Up and Alt+Shift+Page Down, from any DropDeck page.
- Pre-listen (experimental): a second output device, usually headphones. In the DJ window, Alt+[ or Alt+] puts that deck on the headphones, heard before the crossfader, so a track can be checked privately before it goes live.
- Optional fade-out for the music keys (0.5 to 8 seconds).
- Spoken feedback for every action, through the screen reader or the computer voice (SAPI) with its own voice, speed and volume, and a Quiet/Normal/Full choice. Ctrl+Shift+I says the last sentence again. F1 opens Help, which lists every key; the same list ships as Shortcut keys.txt.
- A starter set of 46 CC0 sounds (36 effects, 10 music loops).

## Install

**Installer version**
1. Run `DropDeck-1.2.62-Setup.exe`. If Windows says "Windows protected your PC", choose More info, then Run anyway. It appears because DropDeck is not code-signed.
2. DropDeck is added to the Start menu. Installing over an older version keeps your settings.

**Portable version**
1. Unzip `DropDeck-1.2.62-portable.zip` anywhere.
2. Keep the `Starter` folder next to `DropDeck.exe`, then run `DropDeck.exe`.

The first time you open the YouTube player, DropDeck downloads yt-dlp and Deno into your own folder. This takes a minute, once.

First steps: press F4 for Settings and choose the output device, then press A to hear the air horn. Ctrl+T plays a sound check if you hear nothing.

Settings are kept in `%APPDATA%\DropDeck`. Your crates and the BPM, key and length measured for the smart crates are kept in `%LOCALAPPDATA%\DropDeck`. Your own sounds go in `Documents\DropDeck\Sound Effects` and `Documents\DropDeck\Background Music`. If DropDeck stops with an error it can catch, it writes `DropDeck crash.txt` in the settings folder: the error and the last forty lines of the log, one file to send. It holds the names of your songs and the folders on this computer, so read it before you send it.

## Rename guide: your own sounds

Put your own files in the two folders (Ctrl+O opens Sound Effects, Ctrl+Shift+O opens Background Music). Name each file with its key first, then a dash, then any name. Upper or lower case does not matter. Allowed types: mp3, wav, ogg, flac, m4a, aac, wma, webm, opus.

Sound Effects folder (keys A to Z and 1 to 0):

```
A - My Horn.mp3      plays on A
7 - Crowd.wav        plays on 7
```

Background Music folder (Shift+1 to Shift+0):

```
1 - My Song.mp3      plays on Shift+1
0 - Last Dance.mp3   plays on Shift+0
```

In the Background Music folder, `Shift+1 - My Song.mp3` and `BGM 1 - My Song.mp3` also work. Your file plays instead of the starter sound on that key. You can also press F2 and choose a file for a key, or drop a file on a pad button: DropDeck copies it into the right folder with the key in its name, and moves the earlier file to a "Not used" folder. Nothing is deleted.

### Starter sound effects

| Key | Starter sound |
|---|---|
| A | DJ Air Horn |
| B | Dubstep Bass Drop |
| C | Crowd Cheer |
| D | Dub Siren |
| E | Explosion Drop |
| F | Air Raid Siren |
| G | Gong |
| H | Crowd Hey |
| I | Dramatic Hit |
| J | Laser Zap |
| K | Sub Kick Drop |
| L | Scream Let's Go |
| M | Noise Riser |
| N | Record Scratch |
| O | Orchestra Stab |
| P | Police Siren |
| Q | Baby Scratch |
| R | Record Rewind |
| S | Turntable Scratch |
| T | Tape Spinback |
| U | Uplifter |
| V | Oh Yeah |
| W | Transition Whoosh |
| X | Reverse Crash |
| Y | Applause |
| Z | Electric Zap |
| 1 | Crowd Laughter |
| 2 | Audience Laughter |
| 3 | Snare Roll |
| 4 | Rimshot |
| 5 | Slide Whistle |
| 6 | Evil Laugh |
| 7 | Sad Trombone |
| 8 | Ta-da Fanfare |
| 9 | Crowd Woo |
| 0 | Vuvuzela |

### Starter music keys

| Key | Starter sound |
|---|---|
| Shift+1 | EDM Dance Beat 124 |
| Shift+2 | Tech House Loop |
| Shift+3 | Trance Loop |
| Shift+4 | Techno Kick Bass Loop |
| Shift+5 | Hip-Hop 90 Loop |
| Shift+6 | Old School Rap Loop |
| Shift+7 | Euro Disco Loop |
| Shift+8 | Deep House Loop |
| Shift+9 | Breakbeat 133 Loop |
| Shift+0 | Afro Drum Loop |

## Updates

DropDeck checks the GitHub releases of this repository for updates (Settings, Updates page). It checks when it opens, if the last check was over an hour ago, and about once a day while it stays open. Check for updates now asks straight away.

## License

DropDeck is free to download and use, but it is not open source. It is licensed under the DropDeck License ([LICENSE](LICENSE)), Copyright (c) 2026 JC Fries Studio: you may use it for anything, including paid events and your own DJ work, but you may not sell it, redistribute it, change it or reverse engineer it. Setup shows the license before installing.

Third-party parts keep their own licences: NAudio, NLayer, NVorbis, ONNX Runtime, the demucs-onnx FFT and resampler code (MIT) and the Spleeter model (MIT, see LICENSES.txt), Concentus and Opus (BSD 3-Clause). yt-dlp (The Unlicense) and Deno (MIT) are downloaded, not included. The starter sounds are from Freesound, each published under Creative Commons 0 (CC0 1.0); the credits are in Sound credits.txt, installed next to DropDeck.exe. The full texts are in `LICENSES.txt`, installed next to DropDeck.exe.

The AI stem model is Spleeter 4stems (Deezer Research). The Spleeter paper states that the source code and the pre-trained models are MIT, and LICENSES.txt carries that statement. The file is not included: it downloads once, 75 MB, from DropDeck's own release, is checked against its pinned SHA-256, and is an unofficial conversion by JC Fries Studio from Deezer's official v1.4.0 release, not endorsed by Deezer.

YouTube and YouTube Music are trademarks of Google LLC. DropDeck is not made by or connected with Google. Music played from YouTube belongs to its owners; playing it at a public or paid event may need a licence where you are.
