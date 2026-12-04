# Changelog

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
