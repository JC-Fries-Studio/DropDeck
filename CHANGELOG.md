# Changelog

## 1.2.1
### Changed
- Pre-listen moved from the pad to the DJ decks, as the user wants it: the pad cue key (Ctrl+Shift+P) is gone. In the DJ window, Alt+[ puts Deck A on the headphones and Alt+] puts Deck B there: the deck plays on the pre-listen device before the crossfader, deck volume and master, so a track can be heard and beatmatched privately while the other deck plays live. The pre-listen device stays in Settings (F4), Output page, and the headphones output can never stall the live sound (a slow device just drops sound).
### Not verified
- Built and tested on Linux only. Two outputs at once, the headphones tap under load, and the new keys never ran on Windows or on real hardware.

## 1.2.0
### Added
- Pre-listen (experimental, the user asked): a second output device, chosen in Settings (F4), Output page. Press Ctrl+Shift+P on the pad, then a pad key: that one sound plays on the pre-listen device only, never on the live output, and says so; pre-listen then disarms until armed again. The key is deliberately one-shot (a DJ cue check, then live) and clashes with no pad or DJ key. With no device chosen, or the device unplugged, Ctrl+Shift+P says so and arms nothing. The pre-listen output always uses the classic Windows path, next to any main output.
### Not verified
- Built and tested on Linux only. Never run on Windows: the second device opening, the classic-path device match by name, two outputs playing at once, and the new keys were all compiled and covered by automatic checks where possible, but never heard on real hardware.

## 1.1.11
### Fixed
- DropDeck no longer makes the mic and audio of the whole PC cut out while it opens (the user reported this): sounds now load on at most 2 CPU threads instead of up to 6, the app is compiled ahead of time (ReadyToRun) so a launch no longer spends a burst on JIT, and the sound device opens off the UI thread so the window paints first.
- The automatic update check when DropDeck opens now respects the same 23-hour throttle as the hourly checks. Before, every open spent a GitHub call, which used up GitHub's hourly allowance on shared internet connections (the user's rate-limit report). Manual checks stay immediate.
### Not verified
- Built and tested on Linux only. The startup changes were never run on Windows: the stutter itself only shows on a real PC, so the user should say whether the open is smooth now.

## 1.1.10
### Changed
- Delete bank and its files is now PERMANENT (the user's choice): the bank's folder no longer goes to the Recycle Bin, it is deleted for good and cannot be restored. The confirmation stays (Yes/No, warning), says the exact file count and that the files are permanently deleted and cannot be restored. The Main bank still cannot be deleted, and the folder path check stays.
### Not verified
- Built and tested on Linux only. The permanent delete itself is covered by an automatic check (the folder and everything in it is gone afterwards). Not run on Windows: the new confirmation text was compiled but never used on a real PC.

## 1.1.9
### Changed
- Banks page fixes after the first try of 1.1.8: Rename, Remove from the list and Delete bank and its files no longer grey out; they are always clickable, and with the Main bank picked they say why it cannot be changed (before, the buttons looked gone whenever Main or nothing was picked).
- Remove and Delete now work on the bank in use: DropDeck moves to the Main bank by itself first, instead of saying "Switch to another bank first." and making you switch and find the bank again (after which the buttons were greyed, which looked like the bank had lost the delete choice).
- The bank list keeps the picked bank when it refreshes (by name, not by row), and refreshes when the Settings window is shown again, so a bank switch with Ctrl+Alt+1 to Ctrl+Alt+0 shows the right "(in use)" mark.
- The Banks page help text now explains Delete bank and its files (missing in 1.1.8).
### Not verified
- Built and tested on Linux only. Not run on Windows: the changed buttons and the move-to-Main flow were compiled but never used on a real PC.

## 1.1.8
### Added
- Delete bank and its files: Settings (F4), Banks page, "Delete bank and its files...". After a confirmation that says how many files the bank has, the bank's whole folder in Documents\DropDeck\Banks moves to the Recycle Bin (so it can be brought back until the bin is emptied) and the bank leaves the list. The Main bank and the bank in use cannot be deleted. The existing "Remove from the list" still only removes the bank and keeps its files.
### Not verified
- Built and tested on Linux only. Not run on Windows: the button, the confirmation and the Recycle Bin move were compiled but never used on a real PC.

## 1.1.7
### Added
- Music fade-out: Settings (F4), Pad and players page, off as it comes. When it is on, the music keys fade out over the chosen length (0.5, 1, 2, 3, 5 or 8 seconds) instead of stopping at once when they stop (Enter, Backspace). Sound effects are not faded.
- Banks: a bank is a whole set of pad sounds (the 36 effect keys, the 10 music keys, and the loop and overlap switches). The Main bank uses the two folders in Documents\DropDeck; up to 20 named banks each have their own two folders inside Documents\DropDeck\Banks for their own files, and a key without an own file plays the starter sound. Settings (F4), Banks page: switch, new (empty, or as a copy of the current bank), rename, remove from the list (files stay on disk), export (one zip with the bank's own sound files and its settings, or settings only) and import (adds the bank, files included). The starter sounds are never exported; an imported bank needs DropDeck 1.1.7 or newer. Ctrl+Alt+1 to Ctrl+Alt+0 switch to bank 1 to 10 of the list (in the DJ window Ctrl+Alt+7 to Ctrl+Alt+0 keep setting the stem levels).
- Speech settings: Settings (F4), Speech page. Speak with the screen reader (as always) or with the computer voice (SAPI) with its own voice, speed and volume. Say how much: Quiet (only answers and problems), Normal (also what each action did), Full (also hints). Ctrl+Shift+I says the last sentence again, from any DropDeck window.
- Deck time (DJ mode): Alt+T says the active deck's time: how far it is, and for a fully loaded track how long it is and what is left, and whether it is playing or paused. On an empty deck it says the deck is empty.
### Not verified
- Built and tested on Linux only. Not run on Windows: banks and their export and import, the speech page and the SAPI voice, the music fade-out, Alt+T, Ctrl+Shift+I and the two new Settings pages were compiled but never used on a real PC.

## 1.1.6
### Added
- Remove song on each deck (DJ mode): Ctrl+Shift+[ for Deck A, Ctrl+Shift+] for Deck B, the Remove song button in each deck's group, or the REMOVE button in the DJ picture. The deck stops and is empty: loading, the AI stem job, the loop, cue, hot cues and any scratch are cleared, and DropDeck says "Removed <song> from Deck A. Deck A is empty." On an empty deck it says the deck is already empty.
### Removed
- Alt+K (Bass kill), its BASS KILL button and the bass-cut effect. It did almost the same as killing the low band of the EQ (Alt+L). For a bass swap use Alt+L, which restores the same way.
### Not verified
- Built and tested on Linux only. Not run on Windows: the new key, the button and the picture's REMOVE button were compiled but never used on a real PC.

## 1.1.5
### Added
- Fade in and fade out per deck (DJ mode): Alt+V on the active deck, or the Fade button next to each deck. On a playing deck the sound fades out and the deck pauses; on a stopped or paused deck it fades back in. The length follows the automix fade length. The deck line shows "fading in" or "fading out" while it runs.
- Automix: Ctrl+Shift+A or the Automix switch in the Mixer group. When the playing deck has less than the fade length left, DropDeck beatmatches the other deck (when both songs have a BPM), starts it and slides the crossfader over the fade length. If the other deck is empty it says so once and the song plays to its end. Fade length: Settings (F4), DJ page, 2 to 32 beats (8 to start with). Automix and the fade length are saved.
- Mix recording: Ctrl+Shift+R or the Record button in the Mixer group. Records the whole mix (both decks, the sound pad, the music keys, YouTube) as a 48 kHz 16-bit stereo WAV into Music\DropDeck Mixes. The writing runs on its own thread so the sound never stutters; the recorded time shows while recording.
- "Shortcut keys.txt": the complete key list as a text file, the same list F1 shows, generated from one source. Shipped next to DropDeck.exe, in the Setup zip, and with a Start menu shortcut in the installer version.
### Changed
- DropDeck is now self-contained: the .NET it needs comes inside DropDeck.exe. No .NET Desktop Runtime install is needed and Setup no longer offers the runtime download. The download is bigger because .NET is included.
- Portable updates work in place: a portable DropDeck now downloads DropDeck-<version>-portable.zip and its .sha256 from the release, verifies the checksum, and swaps the files in its own folder (the old files stay as .old until the next start; a failed swap puts everything back). A folder DropDeck cannot write to (like Program Files) gets a clear message. An installed DropDeck keeps the Setup flow. Note: a 1.1.4 portable still updates to 1.1.5 through the Setup once, because the 1.1.4 updater only knows the installer.
### Fixed
- Key conflict audit: Settings, Updates page had Alt+U on two things ("Check for updates now" and "a&utomatically"): the switch is now "&automatically" (Alt+A). The YouTube player had Alt+U on "&Pause" and "Stat&us:": the label is now "Status:". The WASAPI matrix window had Alt+T on "Current &test:" and "Can't &tell": the label is now "Current t&est:" (Alt+E). No other duplicates were found in any window, and no letter-key or global shortcut changed.
### Not verified
- Built and tested on Linux only (578 checks pass, including new fade, automix, recording, portable-update and key-list tests). Not run on Windows: the fade, automix and record keys, the recording folder, the portable in-place update and the installer were compiled but never run there.

## 1.1.4
### Changed
- Classic Windows output is the default again. WASAPI is an experimental option (Settings, Output page, Output driver). The old "Automatic" choice is gone: an old setting of Automatic is read as Classic. If WASAPI will not start, DropDeck uses Classic.
- WASAPI output rewritten around one dedicated audio thread: the sound device objects are created, used and released on that thread only (before, they were created on the window thread and used from another). The thread asks for Windows MMCSS "Pro Audio" scheduling (falls back to "Audio").
- The mixer is written to the WASAPI buffer by DropDeck's own code (float copied as it is; 16-bit rounded; NaN silenced; clipped at full scale) instead of NAudio's conversion classes.
- Settings, Output page: "WASAPI sync" (Auto, Events, Timer). Auto uses events and, if the driver sends no event for about three buffers twice in a row, switches to timer mode and logs it. "WASAPI format" (Auto = 32-bit float, or 16-bit). Buffer choices are now device default (about 10 ms), 20, 60, 100 and 200 ms; the default is 100 ms (a saved choice is kept).
- Pause() now stops the device and Play() goes on from the same place. Exclusive timer mode uses the device's default period; exclusive event mode keeps period equal to the buffer.
- WASAPI settings are labelled experimental.
### Added
- "WASAPI matrix test" (Settings, Output page): a short clean tone through 17 configurations (float or 16-bit, events or timer, buffers from device default to 200 ms, Windows converting or the device's own format, MMCSS off, device objects on the window thread like 1.1.3, NAudio's own WasapiOut, exclusive). After each, answer Clean, Static or Can't tell. The answers go into Copy audio info.
- Copy audio info: live counters (wake-ups, times the buffer ran empty, event stalls, longest gap between wake-ups, longest fill, MMCSS result), what the output is running as, the current WASAPI settings and the matrix results.
- The raw tone and matrix tone fade in and out (20 ms), so they make no click of their own.
### Not verified
- Built and tested on Linux only. The new tests cover the frame writer, the tone, the matrix list and the settings (537 checks pass); the Windows audio calls, MMCSS and the matrix window were compiled but never run, and nothing was heard on a real WASAPI device. Why 1.1.0 to 1.1.3 had metallic static on one USB sound device while other programs did not is still not proven.

## 1.1.3
### Changed
- WASAPI now uses its own output code (src/DirectWasapi.cs) instead of NAudio's WasapiOut. Shared mode asks Windows for 48 kHz stereo 32-bit float (then a second float header, then 16-bit PCM) with AUTOCONVERTPCM and sample-rate conversion on, so Windows converts to the device. Event-driven, with a timer fallback if events fail. A fresh device object is used for each attempt. The old device-format path and Classic output remain as fallbacks.
- Settings (F4), Output page: WASAPI mode, Shared or Exclusive. Exclusive tries 16-bit, 32-bit float and 24-bit at 48 kHz, retries with the aligned buffer size when Windows asks, and falls back to Shared.
### Added
- "Raw tone test" in Settings: a plain tone straight to the device, skipping the mixer.
- "Copy audio info" in Settings: the device format, what was asked and what Windows answered.
### Not verified
- Built and tested on Linux only (tests cover the mixer and conversions, not the Windows audio calls). Not run on Windows, not heard on a real WASAPI device. The cause of the 1.1.2 static was not found by reading code; this release replaces the path and adds diagnostics.

## 1.1.2
### Fixed
- WASAPI static: a device set to 24 bit in Windows (24-bit in 32-bit containers) got sound labelled wrongly and played constant loud static. DropDeck now writes true 32-bit PCM for it. Other formats are checked more carefully, and an unknown format falls back to a safe one.
- "All YouTube videos" search is much quicker: it asks the YouTube website's search directly instead of starting yt-dlp (yt-dlp is still the fallback).
- The sound thread no longer builds a new list and text on every buffer, which could cause small crackles.
### Changed
- WASAPI uses event sync, and has a buffer setting in Settings (F4), Output page: small 60 ms (least delay), medium 100 ms, large 200 ms.
- The update message now comes up right when DropDeck opens, even while something plays. Later hourly checks still wait for a pause. After Update now, DropDeck installs and opens again by itself (as before).
### Not verified
- Built and tested on Linux only. Not run on Windows, not heard on a real WASAPI device.

## 1.1.1
### Changed
- YouTube autoplay now follows YouTube. A song or official music video continues with YouTube Music's radio for it, kept as one list that goes on from song to song (the YouTube Music app and website). Any other video continues with the YouTube website's own autoplay and "Up next" list, the one the website, phone app and TV app use.
- Before, every video used the YouTube Music song radio, so a video that is not a song was followed by unrelated songs, and every song started a new radio.
- Videos without a length (live streams) and movies are skipped in autoplay.
### Not the same as YouTube
- DropDeck does not sign in to YouTube, so autoplay is not personalised by the account's history, likes or subscriptions.

## 1.1.0
### Added
- DJ mode (F12): two decks, BPM detection and sync, tempo, key lock, pitch bend, keyboard scratch, six auto-scratch patterns, filter, echo, reverb, flanger, phaser, chorus, gate, crush, bass kill, brake, spinback, loops, hot cues, beat jump, crossfader, per-deck 3-band EQ, waveform view, jog wheels, mouse and touch controls.
- AI stems (optional, model downloaded on request) and a live stem filter.
- Per-deck volume and stop (Ctrl+[ and Ctrl+]).
- New Starter set of 46 CC0 sounds (36 effects, 10 music loops).
- "Check for updates now" button in Settings, Updates page.
### Changed
- Settings reorganized into five pages: Output, Pad and players, YouTube, DJ, Updates.
- Update check removed from the main window and its Tab order.
- Automatic update checkbox renamed "Check for DropDeck updates automatically" (its Alt key moved).
- Sound effects: different effects overlap, the same effect restarts instead of stacking.
- The quick direct YouTube route is now skipped only when a cookies.txt file is set.
### Removed
- YouTube "Sign-in from browser". The cookies.txt option stays. An old CookiesBrowser value in settings.json is ignored.

## 1.0.4
- Tidier main window with groups; Settings in pages.
- Music Player (F9): songs saved on the computer, works offline.
- Equalizer (F11, Ctrl+Shift+E): presets and ten bands, music only.
- Faster first YouTube song.
- Buttons, volume sliders and drag-and-drop for mouse and touch.

## Earlier
- 1.0.3: faster YouTube start; Backspace no longer stops YouTube.
- 1.0.2: two folders for your sounds (Sound Effects, Background Music).
- 1.0.0 and 1.0.1: soundboard on A to Z, 1 to 0 and Shift+1 to Shift+0, YouTube audio player.
Dates for versions before 1.1.0 were not available; these lines come from the README's "New in" sections.
