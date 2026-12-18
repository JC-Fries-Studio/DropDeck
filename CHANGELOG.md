# Changelog

## 1.2.41
### Fixed
- A key that repeats said a sentence for every step. The crossfader, the tempo, the deck volumes, the master and the filter all auto-repeat while they are held, and each step spoke: holding a key could ask the screen reader for dozens of sentences a second. A screen reader that is slow to take a notification blocks the thread that raised it, which is the window's thread, and that is the freeze he reported, and the reason it went away when he switched to the computer voice. The rule now: the first value of a burst is said at once, so a single press is heard immediately and only once; the values inside the burst are held, one per control, and each control's last value is said once when that control has gone quiet for 300 milliseconds. What he hears at the end is the value the key finished on, and two controls held in turn each keep their own last value, so one cannot swallow the other's. A held value is dropped when the page is left, so a sentence with no key behind it is never said later. The crossfader's log line is written only when a sentence was really said, so it cannot report a measurement of nothing.
### Not verified
- Built and tested on Linux only (1156 automatic checks, ten new: one press said exactly once and nothing after it, the first sentence of a burst said at once, the steps held, nothing said while the key repeats, the last value said once when the key has been quiet, nothing said again afterwards, twenty steps of a held key coming to two sentences, a held value surviving another control speaking inside its quiet window, a held value dropped when the page is left, and a different key starting its own burst). None of this has run on Windows: no screen reader has been used with it, so the freeze itself has not been shown to be gone on his machine, and no key has been held down to hear the burst end.
- The crossfader level law was measured and left alone: with two different tracks it is flat across the whole travel, and with one deck playing alone the middle is 3 dB down, which is what a constant-power crossfader does. Changing it is a separate decision.

## 1.2.40
### Changed
- The DJ page draws its waveforms as a filled band instead of a column of vertical lines. The picture is the same band: three layers, the part before the playhead still dimmer than the part after it, and the whole-track strip under each deck drawn the same way. What changes is the cost. One full paint of the page with two loaded tracks asks the drawing layer for 512 things instead of 5,948, and for 120 lines instead of 5,572, and the page repaints 25 times a second, so it is 12,800 drawing calls a second instead of 148,700. Measured by drawing the page into a counter, at 1920x1080, 1280x720 and 1200x664; the page's own work is under a millisecond either way, so the cost was all in the drawing.
### Added
- The log now times the things that could make the window look hung, so a report of a freeze can be settled from the log alone: a page paint that takes 50 ms or more says how long it took and at what size, and after the first one only every twentieth, so the line cannot become the load it is measuring; a speech call that takes 200 ms or more says which route it took (the screen reader or the computer voice) and how long; every crossfader key writes the time from the key to the end of its sentence; and the DJ timer, which runs every 150 ms, writes a line when it fires 400 ms or more late, with the size of the gap. That last one is the heartbeat: a freeze between two keys leaves a late fire behind it whatever caused it. It only runs while the DJ page is open, because it is that page's timer: a freeze on the sound pad leaves nothing in the log, and this line does not claim otherwise. None of these changes anything he sees or hears; they only write lines.
### Not verified
- Built and tested on Linux only (1146 automatic checks, one new: a full page with two loaded tracks is drawn in fewer than 1,500 calls, with fewer than 400 lines, at least 12 polygons, more than 2,000 points and a tallest polygon of more than 40 pixels, which fails on the old line-per-column drawing, on polygons with no points, and on a band flattened to nothing (checked by flattening one: 128 pixels becomes 31 and the check fails)). The page was drawn to an image at five sizes and themes and looked at: the bands sit where the lines did, the dim and bright parts still split at the playhead, and nothing overlaps at 900x500. None of this has run on Windows: GDI+ has not drawn the filled bands, so how they look on his screen is unconfirmed, no paint has been timed on his machine, and the three new log lines have not been written by a real hang.

## 1.2.39
### Fixed
- A deck load that never produced sound could stay silent for as long as it lasted. A YouTube download that arrives slower than it plays keeps the loader's own sound clock reset with every byte it receives, so the two stall sentences never fired, and the deck sat in "loading" with nothing said. Two wall clocks now watch it, and each says one sentence, once per load, naming the deck and the song and giving something that exists to do: the deck names how long it has waited (30 seconds, then 90) and points at Ctrl+Y for another song or Ctrl+F for a file, and a deck that says it is playing while its position has not moved for five seconds says where the sound stopped and gives the same two things to do. Both are spoken as essential, so they are heard with quiet speech on, because a key press that appears to do nothing is exactly what these sentences exist to answer. The stuck clock only runs while the deck is playing, moving normally, not held and still loading; a pause, a grab or a scratch clears it, so a stale timestamp cannot fire the sentence the moment a deck plays again. The stuck sentence says where the sound stopped and the same two keys, and claims no cause, because the app cannot tell a download that is behind from a decoder that is failing. Every one of these sentences, and the two that were already there, now writes a log line with the deck, the song, the seconds since the load started, the seconds loaded and the bytes the stream has delivered, so a load can be settled from the log instead of from a description of it.
- A lookup that failed is now tried once more, after one forced update of yt-dlp and Deno. The usual reason a lookup starts failing is that YouTube changed and the copy of yt-dlp on the PC is older than the change, and until now the only forced update was the button in Settings, so a broken extractor stayed broken until the daily check happened to fetch a different version. One retry, never a loop: the second failure is the answer, with the sentence it already had. The sentence that says the tools are being updated is spoken as essential, so the whole update is not silent with quiet speech on. The class comment that claimed yt-dlp is updated "at once when YouTube stops working" now describes what the code does.
### Not verified
- Built and tested on Linux only (1145 automatic checks, 8 of them new: the three load sentences naming the deck, the song, the key and the time, the two thresholds, the one-retry rule that refuses a second retry, the state the stuck clock watches, the stuck sentence claiming no cause, and the log line carrying the five numbers). None of this has run on Windows: no deck has been left loading to hear the sentence, no download has been made to trickle on purpose, no lookup has been made to fail so the forced update and the retry have not run against a real yt-dlp, and none of these sentences has been heard through a screen reader.

## 1.2.38
### Fixed
- With MP3 chosen, the recording could stop being written while it still said it was recording. The encoder reads the audio through a queue, and the read compared its position against the size of the buffer rather than the length of the packet in it. The buffer is reused and only ever grows, so the first packet shorter than the longest one before it left the read with nothing to copy and nothing to fetch: the encoder thread sat at full speed on that spot, the MP3 stopped growing, the queue filled, the audio thread dropped one buffer after another and then the recording stopped saying it could not be written fast enough, while the disk was fine, and Stop waited its full twenty seconds. The read now compares against the packet it holds, and a packet of no audio is skipped instead of counted. It was not a rare case: the tap hands over half of whatever the source returned, so one short read is enough, and a device change makes it certain. There is a check that runs packets of different lengths, a packet of nothing among them, through the same read and fails if any read does not return.
- The DJ page could fail to draw itself and take half the page with it. A slider sitting exactly on its neutral point, the tempo fader at 1, an EQ band at 0 dB, the crossfader in the middle, asked GDI+ for a rounded rectangle of zero length, and GDI+ refuses that by throwing "Parameter is not valid". The exception unwound out of the whole picture, so every control after the tempo fader was never drawn and never registered, and for a keyboard user the page below the jog wheel stopped existing: the tempo fader, the transport buttons, the hot cues, the loops, the effects, key lock, load and remove, all four stem levels and their mutes, the whole mixer with its EQ, kills, volumes, crossfader and master, and deck B entirely. It happened on the default state of the page, which is the state it opens in. The drawing layer now skips a rectangle that is zero, negative or not a finite number, a corner radius is cut to half the shorter side, and a slider does not build a fill from a position that is not a number. A control's pixels are guarded and its place on the page is kept, so a control that fails to draw is still reachable: a button, a slider and the jog wheel each draw inside a guard and register themselves outside it. Each part of the page is drawn on its own, so a fault in one part cannot remove the rest, and the page's list of controls is taken even when the drawing throws. What a guard catches goes to the log and is not spoken, so a control that fails to draw is silent until the next start draws it again; the guard is there so that the failure costs one control instead of the page, not so that he is told about it.
- Closing could take twenty seconds with the window already gone. The recording was finished on the window's thread, and finishing waits for the writer, which waits up to twenty seconds for a slow disk. The recording is flushed to disk about once a second while it is being written, so the file plays up to the last second written whenever the process ends, and finishing now runs on its own thread with the close waiting three seconds at most. A writer still going after three seconds is logged with the file's path and the fact that the recording may be incomplete.
- A portable update closed DropDeck and started the new copy while the old one was still running. The new copy found the single-instance name taken, told the old window to come forward and exited, so the update "relaunched" into the old process, which then closed: nothing ran. The new copy is started with --relaunch and waits up to twenty seconds for the old one to let go of the name. If the old copy has still not let go after twenty seconds, the new one takes the ordinary path, hands over to it and exits, so that update would not restart DropDeck either; that is the remaining case and it is unlikely, since the old copy is closing while it waits.
- An update that was cut off left the folder half old and half new, and the next start deleted the .old files that were the only copy of the old version, so an interrupted update became a broken install. A record of the update is written before the first file is replaced and removed after the last, and it names every file written so far. A start that finds it puts the old version back whole: what the update wrote is taken away first, while the old copies are still in place, and the old files are put back afterwards; a file that is new in the new version has no old copy and is simply removed, and a .old file with no new copy beside it is restored rather than deleted. Each file is put back on its own, with File.Replace where Windows allows it, so a crash in the middle cannot leave the folder with no DropDeck.exe at all; a file that is the running program, which Windows will not replace, is renamed aside and the old copy moved in, back to back, the way the update renamed the old one. Only the paths the update recorded are touched, and that is true of both endings: a copy set aside is cleared only when the file it belongs to came back, so a restore that failed cannot leave the folder with no program under a working name, and a .old the record does not name is his file and is left where it is. That last part is a fix: the clearing used to put back every .old in the folder, so a notes.old of his own was moved over notes during a rollback, which is when he can least check it. A copy set aside is put back under its own name if the old one could not be restored. The sentence says what is true, that the files of the earlier version were put back and the next start runs it, because the session that found the marker is already running from memory. The rollback is written to the log, which is now open before the recovery runs, and he is told in a sentence that the earlier version was put back and that the update can be run again.
### Known limits
- One window in the rollback is accepted and not closed. A file that is the running program cannot be replaced on Windows, so it is moved aside and the old copy moved in, back to back; a stop between those two steps leaves no DropDeck.exe at all, and nothing can repair it, because the program that would do the repair is the file that is missing. Closing it needs a small launcher outside the program, which is not built. Every other file is put back in one step, with File.Replace, so the window is one file wide and one instruction long, and it needs a stop in that instant.
- The record of the rollback is a file, and writing it can fail: a full disk or a folder that cannot be written at that instant leaves the update running with no record of what it has done. The order of the two steps is chosen so that a stop between them cannot lose a file: the record naming a file is written before the file is moved aside, so a stop before the move leaves a record for a file that is still in place, which the recovery does nothing about, and a stop after it leaves a state the recovery puts back. What is left is the record itself: if it cannot be written, the log says so, and a .old the update made after that is not named by anything and is left where it is, never deleted. When a record does exist, the next start names every file sitting under an old name with nothing of that name beside it, and says the folder may be a mix of two versions with the installer as the thing to do. When no record exists at all, there is nothing for the next start to read: nothing is said, and the folder may be a mix of two versions without a word about it.
### Added
- Recordings can be MP3 instead of WAV, and with MP3 chosen the MP3 is written as he records. There is no WAV and no conversion afterwards: the audio goes through the Windows MP3 encoder, Media Foundation, at 128 kbps, while it records. If this Windows has no MP3 encoder the recording does not start and he is told so at the start, naming the setting that changes the choice; nothing is recorded in its place, because a recording he did not ask for is not a substitute. The WAV path is unchanged and still what WAV was. The format is his choice, one setting on the DJ page in Settings (F4).
- The trade is his to make, so it is said plainly. An MP3 has no length in its header until it is finished: a process killed in the middle of a set can leave an MP3 that will not play, or one that plays and reports the wrong length. A WAV does not have that problem, because it is written from the start with its length and flushed about once a second. A slow encoder has its own cost, and it is said rather than hidden: the queue holds about ten seconds of audio, and what does not fit is dropped, so a machine that cannot encode as fast as it records loses pieces of the mix and, after enough of them, the recording stops with a sentence that says it could not be written fast enough. The sentence names what happened and not the disk, because the disk may be fine and the encoder may be the slow part, and DropDeck cannot tell which.
- DropDeck writes a small marker file beside a recording while it records and removes it when the recording stops cleanly, so a recording that never finished is found at the next start from that marker and never deleted: what it is worth is his to judge, so it stays where it is. The sentence says that it did not finish, that it may be incomplete, that it may not play or report the wrong length, and its full path, so the folder is in the sentence. It does not say why: the marker stays when the encoder failed, when the disk filled and when the process was killed, and the file cannot tell those apart. The folder is a setting he can change, so the last recording started is kept by its own path as well, and a recording that never finished in a folder he has since changed away from is still named at the next start.
- The recording folder is a setting too, beside the format: the folder recordings go in is shown, a button chooses another with the Windows folder picker, and the chosen folder is said back. Music\DropDeck Mixes is still what it is until he chooses. The folder is checked before a recording starts, so a folder that cannot be written is a sentence at the start rather than a recording that ran and lost its file, and a folder he chose that has gone is named rather than quietly replaced.
### Changed
- The bank list is ten banks, Main plus nine named ones, down from twenty named. Ten is what the bank keys Ctrl+Alt+1 to Ctrl+Alt+0 reach, so every bank in the list has its own key; a tenth named bank would sit at a place no key reaches, which is the same defect one place over. A settings file that already has more named banks was cut to the limit on the next start, and the extra banks and their key mappings were lost without a word. The extra banks now keep their folders and their place until he says otherwise: the start names them, says how many files each one has and where they are, and the list only gets shorter when he chooses that. Nothing is deleted either way.
### Not verified
- Built and tested on Linux only (1138 automatic checks, 9 of them new in this round: packets of different lengths, a packet of nothing among them, through the encoder's read with every read returning, which fails on the old comparison and is how it was checked; the stop sentence; the last recording checked by its own path; a .old and a .new of his own left alone during a rollback with their target unchanged; a .new kept when the file it belongs to did not come back; and both sides of the record that goes down before a file is moved aside, a record naming a file that is still in place doing nothing a file moved aside and recorded being put back; and a file left under an old name with nothing of that name beside it, which is named at the start, said to be a possible mix of two versions, and left where it is). None of this has run on Windows: the DJ page has not been drawn there, no rounded rectangle has been refused by GDI+, the close has not been timed with a recording running on a slow disk, no portable update has been relaunched, no update has been interrupted on a real install, no MP3 has been written by Media Foundation, so neither the encoder probe nor a recording started as MP3 has run, no encoder has been slow enough to drop audio, and no recording has been left unfinished by a killed process to be found at the next start.

## 1.2.37
### Changed
- A replaced sound file is deleted outright. It used to be moved into a "Not used" folder, which meant the folder filled up with copies he had already replaced and had to be cleaned out by hand. Nothing goes to the Recycle Bin and no folder is made for it. Files already sitting in a "Not used" folder from an earlier version are left exactly where they are: DropDeck does not read that folder, and it does not delete anything in it. Every path that puts a file on a key, the Sounds window and a file dropped on a pad button, goes through one rule, so a key ends up with one file and the copy carries the key in its name. The new file is copied in first, under a temporary name, and the key's older files are deleted only after that copy has succeeded, so a full disk or a locked file leaves the key exactly as it was. A file dropped on the key it already plays is left where it is instead of being deleted and copied back.
- Two files set to the same key is now a question, asked on the key press. Nothing plays on that key, and the dialog names the key, the files and what each button does: Keep deletes the other file, Cancel plays nothing and changes nothing. A number key serves two keys, the effect key and the music key, so both are named; a letter key serves one, and the sentence says "press it" rather than naming a key that is not there. If more than one key has two files, it says how many and that this is the first one. After Keep it says what the key plays now, and a file that could not be deleted is named, with the sentence saying that key will ask again next time. The key is latched while the dialog is open, so holding it down cannot reopen the dialog, and the latch is let go on the key-up or, if the key was released while the dialog had the focus, when the dialog closes.
- The status line and the read of the folders said "A has 2 files: using A - New.mp3 (the newest), not A - Old.mp3", which is what the app no longer does. It names both files and says that pressing the key plays nothing until he picks.
- "Starter sound" and "No sound" in the Sounds window delete the key's own files, and neither label says so. They ask first, name the files they will delete, and the default button is Cancel.
### Fixed
- The voice monitor's tap was fed from the output callback, so a slow or stalled output starved it: his own voice could drop out of what he hears himself at while the mix was still fine. The voice chain and the monitor copy now run on the microphone's own thread, before the ring, and the output callback is left with the master volume and the meters. The chain is fixed per-sample arithmetic with no allocation, no lock and no I/O, so it costs the same per packet and cannot spike. Measured on the Linux build machine: about 134 microseconds per 20 ms packet on average, and under 200 microseconds for the worst packet, against 20,000 microseconds of packet. The figure moves with the machine (a reviewer's run printed 316.5 microseconds on average and 2,759.5 for the worst packet, still seven times inside the packet); the margin is the claim, not the number. The monitor's latency does not go up: the 3 ms chain is still there and the copy no longer waits for the output callback.
- Nine sentences bypassed the speech route and went straight to the screen reader, so the verbosity setting, the computer voice and the last-sentence repeat did not apply to them: four in the audio test window and four in the YouTube window, and one in the Sounds window. They go through the app's route now, with their words unchanged.
- Stopping the recording through the stop-key path pasted the writer's raw .NET message into the sentence, double full stop and all. It goes through the same helper the load sentences use.
### Not verified
- Built and tested on Linux only (1105 automatic checks, 26 of them new: the import rule itself, called the way the app calls it, so a replacement leaves exactly one file named for the key, a file dropped on the key it already plays is left intact and deletes nothing, a copy that fails leaves the old file where it was and no temporary file behind, and the keeper named to the delete is never deleted; a file in an old "Not used" folder is untouched; the conflict sentences for two files and for three, for a letter key and for a number key and for a music key, the count line for several keys, the buttons line, both after-Keep lines including the failed delete, and the status line that says the key asks; the monitor tap fed with no output read at all; a 33 ms producer against a 20 ms reader counted as short and a 20 ms against a 20 ms reader never short; and the chain's cost per packet with the worst packet). None of this has run on Windows: no key conflict has been shown to a screen reader, no held key has been held through the dialog, GetAsyncKeyState has not been called against a real keyboard, no file has been refused by Windows on delete, the Starter sound confirmation has not been heard, and the microphone has not been opened, so the chain on the capture thread has not been heard.

## 1.2.36
### Fixed
- A settings save that failed said nothing. Every change is written at once and again every five seconds while a player runs, so a locked file or a full disk lost every setting in silence and the app "forgot" them by the next start. It goes to the log and is said once per episode, naming the folder and two things to try, and the periodic save stops retrying until one works.
- A damaged settings file was replaced by the defaults while the start-up sentence promised the old file was kept. The copy is made and verified by length, and the sentence is built from what actually happened: kept, or "the defaults will replace it".
- A bank import could pass the limit, and the next start then dropped the extra banks and their key mappings without a word. The limit is checked on every path that adds a bank, and the sentence names it.
- Two bank names that differ only in the characters Windows forbids in a folder, such as Set/1 and Set:1, shared one folder and one set of sound files. A name whose folder is already another bank's is refused, and the sentence says which bank has it.
- Speech could fail with nothing said: the screen reader notification sat in an empty catch, so a reader that threw took the sentence with it. It is logged, and the computer voice is the fallback even when it was not the chosen route.
- An exception in the window went only to the log, which he cannot read. The first one in a session is spoken, and only the first, so a fault that repeats cannot become a stream of speech.
- A sound folder watcher that died, or could not start, was silent: a file dropped into the folder never appeared on its key. It says so once, and says that Ctrl+L reads the folders again.
- The start-up sentence about a missing output device took the name from the settings and the playing device from the engine, so it could name a device he never chose, or nothing at all. It is built from what is known.
- Closing could crash: the shutdown ran every step unguarded, so one Dispose that threw ended the app in a crash dialog. Each step is its own try, and the failure is logged.
- A recording that stopped because the file could not be written was reported as "the disk could not keep up", a guess from the drop count that could win the race against the real reason. The writer's own failure is the reason now, and it is spoken as a sentence rather than pasted in as a raw message.
- The player's stall pair could repeat for ever, at Essential where quiet cannot silence it, when a stream trickled a sliver every twenty seconds. The state is reset when a song starts and nowhere else, so the pair is said once per song.
### Not verified
- Built and tested on Linux only (1079 automatic checks, 22 of them new: a save that cannot be written and one that clears the flag, a damaged file whose copy works and one whose copy fails, the bank limit, the shared-folder name, the player's stall state driven over 85 trickles and still saying the pair once, a recorder whose writer really cannot create its file and reports its own reason rather than the drop-count guess, and the wiring of the UI-error sentence, the watcher sentence and the guarded closing). None of these sentences has been heard, no settings file has been made unwritable on Windows, no watcher has been made to die here, and the crash on shutdown cannot be reproduced on Linux at all.

## 1.2.35
### Fixed
- A YouTube load could end without a word. Four ways, all of them silent: a lookup that never answered, a download that kept trickling bytes but never enough to decode, a player stream that never began, and a failure after the deck had already said "ready".
- The lookup has a deadline of 90 seconds, counted from the moment the YouTube tools are ready, and it says once, at 20 seconds, that it is still looking. When the deadline passes it says YouTube did not answer in 90 seconds, that the track was not loaded, and to load it again; a second failure in a row says YouTube did not answer a second time and names the control, F4, Updates page, Update yt-dlp now. Installing or updating those tools is 63 MB on a first run or an update day, so it has its own five-minute limit and its own sentence, which names the tool that did not install and the button that installs it, instead of eating the lookup's time and producing a sentence about a lookup that never happened. The install also says once, at a minute, that it is still going.
- One watchdog for a load that stops producing sound, where there were two that disagreed: at 20 seconds it says the track has not produced any sound yet and is still trying, and at a minute it says it has not loaded anything and to load it again. It replaces 1.2.14's byte watchdog, which a trickling download kept quiet, and its clock starts when the stream opens, so a YouTube stream still waiting for its available-at time is not accused of being slow.
- A failed load names the deck, the track and what state the deck is in: "Deck A: Song did not load and the deck is empty. The download stopped at 2.5 seconds of 3:20. Load it again." Reasons are whole sentences now, with no instruction buried inside them, and the one thing to do comes once, at the end. The catch that reported a failed lookup said "Could not load Song" with no deck; it names the deck now.
- The YouTube player had no watchdog at all: a stream that never began waited for ever with nothing said, and a stream that hung mid-song left the player silent while its buffer drained. It now waits at most 60 seconds for the first sound and says so if it does not come, and it watches the song's position while it plays: at 20 seconds it says the song has stopped playing and that it is still trying, and at a minute it says the song has been stuck for a minute and to press F7 for the next song. Those two are spoken at Essential through a route of their own, so a speech setting of quiet cannot hide them, and the player's other messages keep their own setting: only a failure earns the exception. They do not tell him to load a song that is already on the player.
### Not verified
- Built and tested on Linux only (1057 automatic checks, 31 of them new: the four timings, the wording of every sentence including that the first lookup failure sends him nowhere he cannot act on and that a partial load neither claims the deck is empty nor asks again, that an outside reason becomes a whole sentence, that a word with a hyphen or a digit keeps its spelling, that an empty reason leaves no double space, that an install that runs out of time names the tool, that a download reason carries no instruction, and that the player's two failure sentences are wired to a route that speaks them at Essential rather than through the track-announcement route, which quiet silences). None of these sentences has been heard: no YouTube load has been run here, no lookup deadline has expired on a real network, and whether a trickling download or a hung player stream now speaks has not been seen.

## 1.2.34
### Changed
- The pre-listen opens at 100 ms in three buffers, the same as the output, instead of 40 ms in two. It is filled from the output's tap, so its device buffer cannot be shorter than the output's without leaving holes: at 40 ms in two the device asked for 20 ms at a time from a tap that is filled 33 ms at a time, and the tap zero-fills what is missing, so what he heard for as long as a deck was cued was a hole in the middle of a buffer played as silence. Both figures are the buffer sizes the app asks the devices for, not a measurement of the delay he hears: the device and the queue sit on top of them.
- The crackle predates 1.2.33 and 1.2.33 did not cause it: the pre-listen has opened at 40 ms in two buffers since 1.2.22, against an output that has run at 100 ms in three for far longer. Nothing in 1.2.33 changed the pre-listen's read path; the Mix monitor is new and was built the same way, which is why it crackled identically the first time it was opened.
- The Mix monitor opens at the same 100 ms in three buffers, for the same reason: it is filled from the same tap and had the same holes, and it carries no voice of its own, so a tighter buffer buys nothing.
- The monitor output, where the voice is heard on its own device, keeps the tighter buffers it asks for, because the point of that device is that he hears himself quickly. That leaves it the one stream whose device buffer is shorter than the pieces its tap is filled with. It is a known residual, and the fix is to feed that tap from the microphone's own thread instead of the output's; it is not in this build. A voice monitored through the pre-listen device instead is heard later than before, by the difference between the two buffer sizes the app asks for, and how much later that is depends on the device.
### Added
- The audio info line counts short reads as well as dropped buffers for the three tap-fed streams: "pre-listen open, 0 dropped, 0 short". A short read is a stream that asked for more than the tap had, which is silence in the middle of a buffer and the only visible sign of an underrun; dropped is the opposite, the tap outrunning the device. It counts only while the tap is open and something has written to it in the last 100 ms, so an open pre-listen with no deck cued does not climb, and the count stops when the output that fills the tap stops.
### Not verified
- Built and tested on Linux only (1026 automatic checks, thirteen of them new: the buffer size of each of the four streams read inside the method that opens it, all three taps being told when the output stops, the info line showing the count for all three streams, and seven checks that drive the tap itself: an idle tap, a served read, a short read, the window running out, writing starting again, a cleared tap, and a tap told the feeding stopped). The crackle itself has not been heard here and cannot be: no pre-listen device has been opened on Windows, no second stream has been heard, and whether the holes are gone is what his ears say.

## 1.2.33
### Added
- The Mix monitor: a second destination for the whole mix, so the output device can go to a virtual cable for streaming while he still hears what he is playing. `AudioEngine.StartMixMonitor`/`StopMixMonitor`, its own stream on its own device, a list on the Output page under the output device with Off first, and `Settings.MixMonitorDeviceId`.
- `MixTap`: the master's second tap. It sits inside the recorder's tap, so the Mix monitor hears exactly what goes out and is itself never recorded, and it can never be a mixer input. Its dropped count is in the audio info line, so a crackle on the monitor can be told apart from a problem in the mix.
- `MixMonitorRules`: the two rules the Mix monitor obeys, in one place the tests compile. `SameAsOutput` refuses the output device itself, because the same mix twice about 40 ms apart is a flanged duplicate with no legitimate version. `VoiceDoubled` finds the one new doubling this feature creates: the voice on air, with the microphone monitor on the Mix monitor's device.
- `MixMonitorLost`: a Mix monitor device that stops says so once, clears its own state and takes nothing else with it; the output, the recording and the microphone keep running.
- A help topic, Streaming: the cable, the output device, the Mix monitor, the Ctrl+T check, and the two things a DJ would otherwise read as a bug, that a cued deck is not in the Mix monitor, and that the monitor is a few tens of milliseconds behind and drifts against a second sound card.
### Changed
- The microphone page's warning now names both ways the voice can be heard twice: on the output device, and on the Mix monitor's device when the voice is on air. It is worked out when the page opens as well as when a device is chosen, and choosing a device says only what happened to it, so the same sentence is never read twice.
- About and credits and Terms and licenses are the last two topics in the help list, after the shortcut categories.
### Fixed
- Nothing else in 1.2.32's behaviour changed; the four destinations (output, Mix monitor, pre-listen, microphone monitor) each have their own stream, their own stop handler and their own state, and a change to one does not rebuild another. The Mix monitor opens idempotently, so an output device change or a revisit to Settings does not reopen it.
- The pre-listen now lets go of its device when that device stops, the way the output, the monitor and the Mix monitor already did: its stream, its id and its name are cleared, the voice tap is recomputed, the error is kept, and it says once that the headphones are not playing and where to fix it. In 1.2.32 it kept saying the headphones were open after the device had gone.
- The Mix monitor's same-device rule compared the chosen output device id with the Mix monitor's, so with the output left on the Windows default (no id at all) the rule could never fire; it now compares against the device that is really playing. The other two same-device rules use the same value, and the ids are compared without case.
### Not verified
- Built and tested on Linux only (1013 automatic checks, 24 of them new: the tap in both states, a read at a non-zero offset, every branch of the two rules including the case of the ids and a Mix monitor that is not open, and the source checks that the pre-listen lets go of its device and that all three same-device rules compare against the device that is really playing). The Mix monitor has not been opened on a Windows sound card, no second stream has been heard, and what NVDA says while a device is chosen has not been heard.

## 1.2.32
### Added
- `HelpForm`: F1 opens one help window, and it is the only place help lives. A search box filters the list by title as he types; the list holds the topics; the right-hand side is a read-only text he reads with the arrow keys. Enter or Tab moves into the text, Back returns to the previous topic, Escape in the search box clears it and Escape anywhere else closes the window. Nothing is spoken when he lands on a topic: the reader announces the list item itself, so the same words are never said twice.
- `HelpCatalog`: the how-to topics in his words and his order (Getting started, The sound pad, Your own sounds, Music keys, Banks, YouTube, Music Player, DJ decks, Microphone, Equalizer, Settings, Speech, Updates and files, Problems), then About and credits, Terms and licenses, then one topic per keyboard-shortcut category, generated from `KeyCatalog` and `DjKeys.Help` so the window, F1's text file and the read me cannot disagree.
- Terms and licenses: the license in plain words, the full terms and the third-party notices read from the two files that ship (`LICENSE.txt`, `LICENSES.txt`), wrapped so no paragraph is read in one breath, with the YouTube trademark line and the Spleeter paragraph that used to be in About. Everything is read in the window; nothing in the app opens or names a file.
- The help window carries the two routes a person uses to report a problem, on every topic: Send feedback, and Contact developer, which opens the issues page.
### Changed
- About is no longer a window and F10 is gone. Its content became two topics: About and credits (five lines: the name and version, made by JC Fries Studio, the license in one sentence, the credits, and the two tools DropDeck downloads) and Terms and licenses. The main window's About button opens Help at About and credits, the Settings button that opened the key list opens Help, and the DJ window's Help button and F1 open Help at the DJ topics.
- The Problems topic ends with the issues page address, so the link that lived in About is still there for someone who would rather write it there.
- "The active player" is defined again in the fixed prose of the key list: it was defined in 1.2.30 and the generator had nowhere to put the sentence, so it fell out.
- The pad's heading now says Escape comes back to it twice from Help, which is what happens when Help was opened from the DJ window.
### Fixed
- `AudioEngine.Dispose` did not stop the monitor output stream: the one stream 1.2.31 added was the one Dispose forgot.
- `VoiceHeard` said the voice is heard whenever a monitor stream was open, but in "on air only" the bus writes nothing to that stream, so an open stream was not a voice in it.
- `UpdateVoiceTapOpen` repeated `VoiceHeard`'s expression instead of asking it.
- `ApplyVoiceRoute` discarded the result of rebuilding the pre-listen stream, so a stream that failed to reopen took the decks off the headphones without a word. It returns the sentence now, and `MainForm.ApplyMicSettings` says it once for every caller.
- The About window's own text, which listed the credits and the terms in one paragraph block, is gone with it; the same notices are in `LICENSES.txt`, which ships, and are now read in the window.
### Not verified
- Built and tested on Linux only (989 automatic checks, 58 of them new since 1.2.31's 931: the help catalog's titles and order, the shortcut topics, the search in both directions, the numbering, the terms read from files that exist and from files that do not, the About page's five lines, the window's Enter and Tab rules with no default button, and the windows that reach the shortcut table). The window has not been opened on Windows: what NVDA and Narrator announce as he moves through the list and the search box, whether the "No topic matches." sentence is picked up at all (it is raised on the list while the search box has the focus; the fallback is to raise it on the search box), whether the layout holds at his text size, and whether anything in it needs a mouse are all unverified here.

## 1.2.31
### Added
- `GlobalKeys`: the global shortcuts are one table now (key, action, the sentence the key list shows, and its category), and `MainForm` dispatches from it through `DoGlobal`. Before this the dispatcher was a `switch` in `MainForm.HandleShortcutCore` and the list was a literal in `KeyListText`, so the two could disagree, and they did: the numeric keypad keys and Ctrl+Enter in the feedback window were missing from the list, and Ctrl on its own was listed as a global key when it only stops the effects on the pad. `GlobalKeys.Find` answers for the ten bank keys (Ctrl+Alt+1 to Ctrl+Alt+0, one row in the list, ten keys in the app) and for nothing else: Ctrl+Alt+Shift+1 is not a bank key.
- `KeyCatalog`: F1 is built from `GlobalKeys`, from the pad's own table and from `DjKeys.Help`, so the list and the code cannot drift. Settings (F4) has a "Key list (F1)" button that opens the same list.
- `MonitorRoute`: where the voice is heard, in one small place the tests can compile, and the words of the "Microphone on" sentence (`MicOnWhere`), so every branch is tested. Settings has a `MonitorDeviceId` ("Same as the pre-listen device" by default), and the Microphone page gains a "Monitor output" list.
- `AudioEngine.StartMonitor`/`StopMonitor`/`ApplyVoiceRoute`, `VoiceHeard`, and the `MonitorLost` event: the voice goes to its own monitor output stream when the monitor device is not the pre-listen device, and to the pre-listen stream when it is. `MicBus`'s cue members are renamed to the monitor (`MonitorOut`, `MonitorVolume`, `HoldLiveInMonitor`); the settings enum member and `MicCueVolume` keep their old names on disk, so a settings file from 1.2.30 loads unchanged.
- `RecordTap`: the recorder is a tap on the master output, so a recording is the signal that went out.
### Changed
- The recorder moved out of the DJ mixer: `DjMixer`'s two recorder writes are gone and `AudioEngine` wraps both output paths (`StartWasapi` and `Adapt`) with `Recorded(_master)`. Recordings made before 1.2.31 were a dry mix of the decks (no equalizer, no master volume, no limiter, no sound effects, no microphone); from 1.2.31 they carry everything that goes out, including the microphone when it is on air, and never the monitor-only voice.
- The microphone is no longer a third source on the pre-listen device: it has a monitor output and a monitor level of its own.
- The shipped read me's key section is generated from the same catalog as F1 and "Shortcut keys.txt", so there is one key list in the tree instead of a second one typed by hand.
- `SoundsForm` and `FeedbackForm` reach the shortcut table instead of dispatching keys of their own: the Sounds window duplicated five table keys and opened its own copy of the key list, and the feedback window now passes the two keys the list says work from any window, while keeping every other key for typing.
### Fixed
- The "Microphone on" sentence followed the setting instead of the route, said "headphones" where the page says monitor, and could promise a monitor that was not open, which sends him to the wrong page and looks like a broken microphone.
- A monitor output device that stopped on its own left the engine pointing at it: `MonitorActive` stayed true, the device name was still reported, the voice tap stayed held open and Test my voice played into a dead tap. The stream, the device id and the name are cleared, the tap is released, and the failure is spoken.
- A change to the voice level or the monitor mode closed and rebuilt the monitor stream. Only a change of destination does now, and when the voice moves, the stream that lets go of it is rebuilt before the one that takes it.
- `StopCue` recomputed the voice tap before clearing the stream, so a throw from stopping the device could leave the next caller with a wrong answer.
- `VoiceRouteText` and the audio info line could state the opposite of the truth: the pre-listen device was named even with its stream closed, and a dropped count was printed beside a closed monitor stream.
- The pad's own text and F1 told him to press Alt+D to reach the pad. No such key ever existed. The sentences now say what is true (Escape comes back to the pad from every other window).
- The shipped "Shortcut keys.txt" carried a doubled carriage return on every line, because the generator added a CR to a text that already ended its lines with one.
### Not verified
- Built and tested on Linux only (931 automatic checks, 38 of them new since 1.2.30's 893: the shortcut table in both directions, the ten bank keys, every table row having a handler, the pad list against `PadKeys.Map` in both directions, the pad lines and their count, every window that handles keys reaching the table, every branch of the "Microphone on" sentence, the monitor route, and the recorder's tap). The monitor output has not been opened on a Windows sound card, no recording has been listened to, and what NVDA and Narrator announce has not been heard, so how the monitor output, the new recordings and the spoken sentences behave on a real machine is not verified.

## 1.2.30
### Fixed
- The 1.2.29 crash, found from the log: `System.ArgumentException: Unsupported source encoding` at `SampleProviderConverters.ConvertWaveProviderIntoSampleProvider`, called from `MicCapture.Pump`, on the capture thread three seconds after launch. The raw path built its buffer from the device's mix format, which is `WAVEFORMATEXTENSIBLE` with the 32-bit float sub-format, and NAudio's `ToSampleProvider` decides what it can convert from the format tag alone, so it refused a buffer whose samples were float all along. `MicFormats.ForBuffer` now converts an extensible format to the plain equivalent (float to `IeeeFloat`, PCM to plain PCM) at all three places a capture buffer is built (shared, exclusive, raw); the device stream still opens on its own format, so `Initialize` and the bytes on the wire are unchanged. The shared path never hit this because the format it gets carries a tag NAudio recognises.
### Added
- Containment for the class of failure that took the app down: `MicCapture.Pump`, `MicCapture.Deliver` and `MicBus.Read` can no longer throw out of the thread they run on. A failure logs once with the exception and its stack (`Fault`, and the read guard in `MicBus`), stops the voice, and reports the microphone as stopped. `MicBus.Read` runs on NAudio's output callback thread, which nothing wraps, and the pump and the packet path run on the capture thread, where an unhandled exception ends the process with no dialog.
- `TaskScheduler.UnobservedTaskException` is logged, so a task nobody awaited says so instead of disappearing.
### Changed
- The probe is no longer a step in opening the raw stream: `MicOpen.Probe` runs once per open, after the stream has started, inside a `try`, and its answer plus the route go into the log as "Microphone raw: ...". "Copy audio info" asks for it on demand through `MicCapture.RawProbeNow`. A diagnostic call can no longer cost the microphone.
- A microphone that was on when the app closed opens 1200 ms after the window is shown, off the UI thread, instead of inside the startup task before the window is usable.
- `MicOpen.IAudioClient2Flat.Initialize` and `IsFormatSupported` take the format as an `IntPtr` built with `Marshal.StructureToPtr` rather than `[In] WaveFormat`. Flattening the interface had dropped the `[MarshalAs(UnmanagedType.LPStruct)]` NAudio carries on those two parameters. The log shows the marshalling did work as it was in 1.2.29 (raw opened and `Initialize` succeeded), so this is not the crash; it removes the chance of it going wrong on another machine.
- `MicBus` clears its lookahead tail when the microphone closes, alongside the ring, so the first open after a session cannot be primed with the end of the last one.
- A throw out of "Test my voice" is spoken in the status line instead of only reaching the UI thread's log handler.
### Not verified
- Built and tested on Linux only (893 automatic checks, seven of them new: the format the buffer gets for an extensible float format, that NAudio's converter accepts it and refuses the device's own, that a plain format is left alone, that extensible PCM becomes plain PCM, and that a failed voice read returns silence and leaves the bus working). The crash itself can only be reproduced on Windows, so what is verified here is the conversion, not the launch.

## 1.2.29
### Fixed
- Off was not the plain signal: it was the plain signal 3 ms earlier. The chain's lookahead lives in the limiter's delay line, so it only exists while `Process` runs; switching to Off took the voice out of the chain entirely and threw away the 3 ms still in the line in a single sample, which is a step of up to the signal's own amplitude, loudest where 3 ms is half a period (about 167 Hz, the middle of a male speaking voice). `MicBus` now crossfades between the processed and the plain signal over 480 frames (10 ms) on the way into Off and on the way out, and while the fade out runs `VoiceDsp.Process` is told to keep the chain applied (`keepRunning`) instead of switching it off underneath the blend. Once the fade reaches zero the chain is not run at all, so Off is still bit-identical and adds no latency.
- Starting the chain again was a step of its own, 2.5 to 2.8 times the signal's own step, at frame 144: the lookahead was primed with the raw frames that had just arrived, so the first 3 ms of processed output were unprocessed and the handover to real processed samples jumped. The chain is now run over the frames that arrived just before the switch and the result thrown away, which leaves the lookahead full of processed samples and the filters and envelopes settled on real audio. Measured on a 0.1 amplitude tone, largest sample-to-sample step at the switch, both directions: 167 Hz 0.00276, 250 Hz 0.00454, 300 Hz 0.00563, 400 Hz 0.00779, against the tone's own steps of 0.0131, 0.0196, 0.0236 and 0.0314. Before the crossfade the same measurement was 17.7x, 29.5x, 22.9x and 15.5x the tone's own step.
- "Test my voice" could be started twice: a second click started a second test, overwrote the capture tap and then nulled it in its own `finally`, so the second test recorded nothing. `MainForm.TestVoice` is `async Task` with a running guard, and the button on the Microphone page is disabled for the whole test.
### Changed
- The raw request always takes the route it records: the branch that reports "activated IAudioClient, then QueryInterface for IAudioClient2" is the one that ran, the `activated` interface is released once the query has succeeded instead of leaking, and the probe is kept, on its own line, with what its answers mean in the same phrase as the code (a buffer size of 0x88890001 before Initialize is expected, not a fault).
### Not verified
- Built and tested on Linux only (886 automatic checks, four of them new: the switch into and out of Off at 167, 250, 300 and 400 Hz, both directions, and Off staying bit-identical). No real voice has been through the chain and nothing in the Windows plumbing has run.

## 1.2.28
### Fixed
- Changing the voice strength while the microphone was live clicked and jumped in level. `VoiceDsp.Strength` called `Configure` from the UI thread while `Process` was running on the audio thread, and `Configure` rewrote every coefficient and called `Reset`, emptying the delay line and the envelopes. Three changes: the setter only records what is wanted and `Process` applies it at the top of the next buffer; `Configure` no longer resets state; and the filter settings glide to the new preset over about 27 ms while the makeup gain moves over about 30 ms. Measured on a steady 300 Hz tone with the strength flipped every 5 ms: the largest sample-to-sample jump is 0.0140 against a plain sine step of 0.0079, where the old code produced 0.1416.
- "Test my voice" was mixed with the live voice whenever Monitor was not On air only: `PlayVoiceBuffer` writes into the same pre-listen tap the live voice enters, so he heard the raw pass, then seconds of delayed live voice, then the processed pass, against a timer that no longer matched. `MicBus.CueHoldLive` keeps the live voice out of that tap for the duration, `PlayVoiceBuffer` clears the tap before each pass, and `MainForm.TestVoice` puts the hold back in a `finally`. Only the headphones are affected: the voice on air is never muted, and the hold dies with the process.
- The expander's hysteresis was dead state: `_expanderOpen` was set and never read, so the 3 dB band did nothing. The threshold the expander works against now depends on whether it is open, and a test measures the difference (a level inside the band is turned down from cold and left alone once open).
### Changed
- The raw request now asks the way every working implementation does: `MicOpen` activates IID_IAudioClient and queries for IAudioClient2, falling back to activating the derived IID directly and recording which route worked. The interface is declared flat, all fifteen methods in the order the SDK's IDL declares them, so a wrong slot cannot call a method we did not mean. A probe runs before anything is set: `IsOffloadCapable` (only answers if the slots are right), `GetMixFormat` (documented to work before Initialize, the control) and `GetBufferSize` (documented to fail until Initialize). The route and the probe answers go into `Copy audio info` as "Raw probe".
- The filter and latency checks now measure the chain's output instead of re-evaluating the formulas that produce them: gain is measured at 50, 200, 1000 and 3200 Hz through the chain, and the latency is measured with an impulse.
### Not verified
- Built and tested on Linux only (881 automatic checks). No real voice has been through the chain, and nothing in the Windows plumbing (capture tap, pre-listen playback, the raw request) has run.

## 1.2.27
### Added
- The voice chain (`src/VoiceDsp.cs`), in the order it was locked with the user: high pass at about 100 Hz (two cascaded one-pole sections, 12 dB an octave), a soft expander with 3 dB of hysteresis and a soft knee, three bands of EQ reusing the `Biquad` the music equalizer already ships (low shelf 150 Hz, presence at 3.2 kHz, high shelf 7 kHz), a compressor with a 10 ms attack, 120 ms release and a soft knee, and a lookahead limiter last at -1 dBFS with 144 frames (3 ms) of lookahead. Total latency is the lookahead alone. `VoiceStrength` is Off, Light, Standard or Strong, and Off is the default, so nothing changes until it is chosen.
- The chain runs in `MicBus` on the frames as they come out of the ring, before the cue and master split, so the headphones and the room hear the same voice. Changing the strength applies while the microphone runs, without reopening the device.
- Settings, Microphone page: a Voice processing choice with the three strengths, help text describing what the chain does and what it costs, and a Test my voice button.
- `VoiceTest` and `AudioEngine.RecordVoiceTest`: about five seconds recorded from the capture side, before the chain, then played back raw and processed through the pre-listen output, with `MicBus.CaptureTap` as the one hook that takes the frames and is removed again when the recording ends.
### Not verified
- Built and tested on Linux only (877 automatic checks, 23 of them new: the filter response, the expander's hysteresis and release, the compressor's law and ordering, the limiter's ceiling, the lookahead's latency, the presets' ordering, and the recording and playback helpers). The chain's numbers are measured with generated signals; no real voice has been through it, and none of the Windows plumbing (capture tap, pre-listen playback) has run.

## 1.2.26
### Fixed
- The pre-listen tap's allocation budget was reset whenever the write size changed, and `MicBus` alternates between two sizes exactly when the microphone underruns, so the cap never engaged and the audio thread allocated one buffer per callback for as long as the stutter lasted. The count is per size now, in four fixed slots allocated with the tap, and a test alternates two sizes 200 times and requires drops rather than allocations.
- `PacketPump` released a packet only after delivering it, so a delivery that threw left the packet checked out and the device stopped handing packets over. The release is in a `finally`.
- `MicCapture.Stop` said nothing when the join succeeded on a thread other than the one that opened the stream, where the interfaces are left to the runtime. It logs that case now, so the notes and the code agree.
- `MicPackets.Fill` truncated silently when the destination was too small. It throws instead: nothing sizes a buffer wrong today, and the next caller would have found out by hearing half a packet.
### Not verified
- Built and tested on Linux only (854 automatic checks). Nothing here has run on Windows.

## 1.2.25
### Fixed
- A race that could leave the microphone open with nothing reading it. `MicCapture.Start` set `_running` after `StartSharedRaw` and `StartExclusive` had already started their reader thread, and the reader loop begins `while (_running)`: a reader scheduled in that window read false, returned, and nothing ever started it again. Device open, `_bus.Open` true, pump idling on an empty buffer, no frames, no exception, no log. The flag now goes up before anything is opened, and the flag and the reader threads live in `CaptureLifecycle`, which refuses to start a reader before the flag is set and joins them on close.
- A silent packet replayed the previous packet. `ReadClient` only copied when the packet was not silent, so a silent packet left the last audio in `_packet` and wrote it again. Silent packets now write zeros.
- A failed capture read ended the loop quietly. The read loop moved to `PacketPump` over `IPacketSource`, and a failure now reaches `Lost` with its HRESULT, so a microphone that stops delivering says so instead of going silent. The code is printed: the first cut promised it and could never reach the branch that printed it, because every code it saw was negative and the message was built for the positive case. `CaptureStop.Describe` owns the sentence, and the tests assert the words.
- Up to two seconds of unread voice played into the next session: `MicBus.Read` returns without draining when closed and nothing cleared the ring. `FrameRing.Clear` exists now, and `MicBus.Open` clears on both edges, the way the DJ tap already did. The consumer's store is a compare-and-swap, because the clear runs on another thread and a blind store would put the backlog back; the test lands a clear exactly between the read and the store, using the gain callback.
- The reader thread was never joined, and `_client`, `_event` and the capture interfaces were disposed while it could still be inside `GetBuffer` or `WaitOne`. `Stop` now drops the flag, wakes the device, joins the readers and the pump, and only then lets `Dispose` free anything. The raw stream's interfaces are released on the thread that opened them, which is where Windows asks for it, and only when every reader finished: a join that times out leaves the release to the runtime and says so in the log, instead of calling through a pointer a wedged reader may still hold.
- A raw attempt that failed after `Initialize` left an initialized client running while the fallback opened a second one on the same endpoint: the catch only cleaned up what had been assigned after a successful `Start`. The client, the capture interface and the device event are now assigned as they are created, and the catch stops and releases each one before returning, so exactly one client is live when the fallback opens.
- The raw stream no longer depends on a private field inside NAudio. `MicOpen` activates the device's `IAudioClient2` with its own `IMMDeviceEnumerator` and `IMMDevice` declarations (IIDs and vtable order checked against NAudio's own), so a renamed private field can no longer turn into a blind user being told Windows does not offer something. Every step of the open is named, and the reason carries the step: "SetEventHandle: ...".
### Changed
- `MicRaw` owns the wording. A working request says "raw accepted (the stream was opened with the request)"; a request that did not take says "raw not applied" with the step and code, and blames the device only when the code is `AUDCLNT_E_RAW_MODE_UNSUPPORTED` (0x88890027). Every other code is our own call failing and the sentence says so.
- `MicLevelText` no longer claims every sample is zero when the level is under 1 percent, and no longer sends him to the output device and the volume when Monitor is Headphones only, where silence in the mix is the design.
- The pre-listen tap allocates a buffer once per size and then reuses it, capped at a burst's worth (32), so the audio thread does not allocate while the reader is behind. A buffer of the other size is kept aside rather than thrown away, because `MicBus` writes a varying size whenever it underruns. Its dropped chunks are counted and shown in `Copy audio info` as "pre-listen drops". `MicBus` sizes its two buffers once, with a floor of 100 ms.
- `MicOpen` releases the enumerator if the cast fails and the activated client if it is not an `IAudioClient2`, so neither leaks on its failure paths.
### Not verified
- Built and tested on Linux only (849 automatic checks, 26 of them new for the capture order, the read loop, the ring clear, the silent packet and the wording). `MicCapture` itself still needs Windows: the open, the raw request and the device event have never run here.

## 1.2.24
### Changed
- Raw microphone mode was attempted: a shared-mode capture stream opened with `AUDCLNT_STREAMOPTIONS_RAW`, so Windows would hand over what the device gives instead of its processed copy. It does not work on the machine it was tried on: the open came back with `AUDCLNT_E_NOT_INITIALIZED` (0x88890001). The mode line names the reason, the app falls back to the normal shared stream, and nothing here should be read as the bypass working.
- `Copy audio info` also reports what Windows says about the input: its level, whether it is muted, and its own meter, next to our capture level. From inside a capture stream a muted input and a dead device look identical, and this is the only place the difference shows. Read only; DropDeck never writes the user's Windows settings.
### Not verified
- Built and tested on Linux only (823 automatic checks). The raw stream has never been opened successfully anywhere.

## 1.2.23
### Added
- The microphone can ask Windows to bypass its signal processing. `MicCapture.StartSharedRaw` opens a shared-mode capture client through `AudioClient.ActivateAsync` with `AudioClientProperties.Options = AUDCLNT_STREAMOPTIONS_RAW`, so the audio engine hands over what the device gives instead of its own processed copy (noise suppression, automatic gain). NAudio's `WasapiCapture` cannot ask for that, so this is DropDeck's own client, read by the same loop as the exclusive path (`ReadClient`). A device or system that refuses the request falls back to the normal shared stream and the reason is kept in `RawFallbackReason`, shown in the status line and in `Copy audio info`; nothing falls back silently. Settings, Microphone page: "Bypass Windows sound effects on the microphone", off by default (`Settings.MicBypassEffects`).
- `MicCapture.EndpointText` reads the endpoint's own mute, level and peak meter (`AudioEndpointVolume`, `AudioMeterInformation`) for `Copy audio info`. Read only: DropDeck never writes the user's Windows settings. From inside a capture stream a muted input and a dead device look identical, and this is the only place the difference shows.
### Changed
- `AudioEngine.StartMic` takes `bypassEffects`, and `AudioEngine.MicWarning` carries a one-sentence warning (raw refused) for the status line. `MicCapture.ReadExclusive` is now `ReadClient`, shared by the exclusive and raw paths.
### Not verified
- Built and tested on Linux only (820 automatic checks). The raw stream has never been opened on Windows: whether his device accepts the request, and whether the voice sounds different through it, is unknown.

## 1.2.22
### Added
- The voice can be monitored in the pre-listen output. `MicBus` now reads the ring once and splits it: a copy to the master at the microphone volume, and a copy to a cue tap at its own level, taken before the microphone volume so the two are independent. `MonitorMode` has three values: OnAirOnly (the master only, the 1.2.21 behaviour and the default), Both, and HeadphonesOnly (the cue only, so the voice can be checked without going out). The pre-listen output plays the DJ tap and the voice tap summed.
- Settings, Microphone page: a Monitor choice, a separate "Voice in the headphones" level (0 to 200 percent), and a warning line when the pre-listen device is the same as the output device (the voice would be heard twice, about a tenth of a second apart). The same warning is spoken once when Monitor is set to Both or Headphones only in that situation, and the page says when Headphones only has no pre-listen device to play on.
- `AudioEngine.ApplyMicSettings` applies the volume, the cue level and the monitor mode while the microphone runs, so changing them does not reopen the device.
### Changed
- The pre-listen output opens with 40 ms in two buffers instead of 100 ms in three. Monitoring your own voice through the old buffer was delayed auditory feedback: people slow down and stumble at that delay.
### Not verified
- Built and tested on Linux only (817 automatic checks). Nothing here has run on Windows: the cue path, the tighter buffer and the monitor modes have never been heard.

## 1.2.21
### Fixed
- The microphone was silent on a device that worked everywhere else. `MicCapture.Pump` converted through a `BufferedWaveProvider`, whose `ReadFully` defaults to true: a read with nothing buffered still returned the full count, padded with zeros. So the loop never took its idle branch, free-ran at CPU speed, wrote 960 frames of silence per pass into the two second ring, and every real frame was then dropped as overflow (the counters showed 1,185,243,360 frames dropped after a few seconds, buffers short 0, level 0). Two changes: `ReadFully = false`, and the loop waits until the device has delivered a whole frame (`BufferedBytes >= BlockAlign`) before converting anything, so it can never free-run again.
### Added
- A capture-side meter and frame count in `MicBus` (`InputPeak`, `FramesIn`, reset with the other meters), so "the device sent nothing", "the device sent zeros" and "nothing pulled the bus" are three different answers. `MicLevelText` reports which one it is; "Copy audio info" carries the capture level, the frames in and the mixed level side by side.
- The microphone check samples `AudioEngine.BuffersServed` across its window and says when the sound output is not running; it leaves the microphone open when it heard nothing, so the counters can be read and copied.
- A second Copy audio info button on the Microphone page, and every string that mentions it names the Output page.
### Changed
- The mono upmix is DropDeck's own (`MicCapture.DownmixToStereo` handles one channel as well as more than two), so no NAudio default can decide whether the voice is heard. The exclusive path reuses one packet buffer instead of allocating per packet.
### Not verified
- Built and tested on Linux only (810 automatic checks). The capture path itself still needs Windows: no device was opened here, and the fix is reasoned from the counters he sent plus the library's documented behaviour.

## 1.2.20
### Added
- The microphone (src/MicBus.cs, src/MicCapture.cs, src/AudioEngine.cs). A capture device of its own, chosen on the new Microphone page in Settings (F4), separate from the output and the pre-listen device. Ctrl+Shift+M on the sound pad opens and closes it. The capture is converted to the app's 48 kHz stereo float (mono upmixed, other rates resampled) and summed with the master after the equalizer, so the music's equalizer never colours the voice and the master's soft limiter still covers it. Shared mode uses NAudio's WasapiCapture; exclusive mode opens its own event-driven WASAPI client and falls back to a clear error sentence instead of silently downgrading. The bus plays silence while the microphone is closed, so the mixer's timing and the recording's clock never change.
- Microphone settings: device, buffer (10, 20, 40, 60, 100 or 200 ms, default 60), shared or exclusive, and volume (0 to 200 percent). "Check the microphone" opens it if needed, speaks the level after 1.5 seconds, mentions short buffers, and closes it again when it opened it for the check. "Copy audio info" now names the microphone, its mode, its device format, the volume, and the short-buffer and dropped-frame counters.
- A microphone that stops by itself (unplugged, disabled) closes itself and says so, instead of leaving a dead input mixed in.
### Not verified
- Built and tested on Linux only. The new automatic checks cover the microphone bus (silence while closed, gain, mute ramp, level meter, overrun and underrun counting) and the new settings; nothing Windows-side has run: no capture device has been opened, no voice has been heard, and the exclusive path has never executed. The WinForms pages have not been exercised.
- Not in this version, by design: the voice is not in the mix recording yet, and the DSP chain (high pass, expander, EQ, compressor, limiter) and the talk-over duck are not started.

## 1.2.19
### Fixed
- The EQ carried into the next song. DjDeck.Load puts the deck back to normal on every load: tempo, key lock, the trim, the filter, the seven effect toggles, the stem levels, the loop, the cue and the hot cues. The three EQ bands were not in that list, so a killed or boosted low, mid or high survived a load and was applied to the new track (src/DjDeck.cs, DjEq.Reset). Every load puts all three bands back to flat now, and a check kills the low band, loads another track and asserts that every band reads flat.
### Not verified
- Built and tested on Linux only (804 automatic checks). Not exercised here at all: the WinForms pages, the real audio devices, and the YouTube path.

## 1.2.18
### Changed
- The level match is applied about a second into a load instead of at the end of it. The level is measured from the track's first 20 seconds as soon as those have decoded (Loudness.Measure takes a window, Loudness.LevelWindowSeconds), and the deck is trimmed the moment that number exists: LoadRules.ApplyTrimNow no longer waits for the whole load. The measurement itself costs 30 ms here. The same measurement rules, limits and spoken line apply. What it costs in accuracy: a track whose level changes after its first 20 seconds is matched on that intro. On a track with a 20 second intro 15 dB quieter than the rest, the first 20 seconds read -26.0 dBFS where the whole track reads -10.8, so the deck takes the +6 dB boost limit where the old whole-track figure would have cut 5 dB: about 11 dB louder than it should be. A quiet intro shorter than 20 seconds barely moves the figure, because the window then includes the body. If the first 20 seconds measure nothing at all, the whole track is measured at the end of the load and applied then, so a track that starts with silence is still matched (LoadRules.LevelFor).
- Every AI stem piece was padded up to a whole 512-frame split, 11.9 seconds, before it went to the graph, however short it really was: a 3 second piece ran exactly the same tensor as a 12 second one, and the last piece of every track paid for a full split too. The graph only needs a piece whose length is a multiple of 64 frames, which is what a piece is padded to now (SpleeterStream.Analyze, SpleeterFront.PieceGranule). The first piece's graph cost fell from 2.53 s to 0.29 s here, and the whole job on a 30 second clip from 8.1 s to 6.3 s, about a fifth faster.
- The first AI stem piece is about 3 seconds instead of 12 (SpleeterFront.FirstSplitFrames), so the first stems reach the deck about 0.8 s after the first 3 seconds of a track is decoded here (0.21 s to open the model session, 0.6 s to separate and resample that piece); they used to wait for a full 12 second piece. The rest fills in behind it as before, the cross-fade rule at a piece seam is unchanged, and both seams (the 3 second one and the 15 second one) are checked for an artifact in the automatic checks.
### Known and accepted
- The first 3 seconds of a track's stems are separated with a quarter of the context the rest gets, because the first piece is 3 seconds where the rest are 12, and that whole first piece sits inside the boundary's reach. The very start of the stems may therefore carry more bleed than the rest of the track. The automatic check measures that the seam is continuous, not how well that first piece is separated, so this one needs an ear: play the start of a track with one stem soloed.
- A stem cache written by 1.2.17 keeps the seams it was written with. The cache is keyed by the model, not by the piece size, so a track separated before this version still has its old 12 second boundaries in the cached copy. The stems are right; separating the track again is what gives it the new seams.
### Not verified
- Built and tested on Linux only (801 automatic checks). Not exercised here at all: the WinForms pages, the real audio devices, the YouTube path, and how fast the first 20 seconds of a track actually decodes on his laptop, which is what now sets when the level is applied.

## 1.2.17
### Fixed
- Level matching never ran: the trim was applied on the first tick where the deck could play, while the track's level was still unknown (NaN), which GainFor turns into a gain of 1, and the latch meant it never ran again. Every track went out unmatched and every ready sentence said "level as it is". It now waits for the level, once per load, and the sentence only speaks the gain when it is applied (LoadRules.ApplyTrimNow).
- A music key skipped half a second at the six second mark from the second press on for any file not at 48 kHz: the cached prefix was skipped by seeking the reader with a 48 kHz frame count divided by the file's own rate (LoadRules.SkipSeconds).
- A YouTube download that ended after a few kilobytes was taken as a good, very short load, and a refused one left a playable stub on the deck. A refused load now empties the deck whatever its length, with a sentence that says so; every other error keeps the sound that arrived and says where it stopped (LoadRules.ShortDownload, DjLoader.Refused, src/DjForm.cs).
- The pre-listen tap could hand the same buffer out twice, and its full-queue return never ran because a DropWrite channel reports a dropped write as accepted; the recorder had the same dead check. Both now read the queue's own count, and the tap drops a wrong-size pooled buffer instead of recycling it (src/DjMixer.cs, src/DjRecorder.cs).
- A loop that crosses the filled edge dropped out for 16 ms and ramped back over 20 ms on every pass, and a jump out of the filled part faded its outgoing half to silence. Such a loop now plays entirely on the live split, and the outgoing half of a jump is read with the stem level the old place had (src/DjDeck.cs).
- The deck could read the stems for the tail of a block past the filled edge, and with key lock on it under-covered the WSOLA grains by 61 frames at 1x: the window is now speed * block + Tol + W (LoadRules.StemEdgeSpan).
- The stem cache was keyed by the model's file name, so a renamed or replaced model could be read against an old cache; it is keyed by the model's hash now (SpleeterModel.Id).
- The 79 MB model hash ran in the window's key handler and a wrong file was re-hashed on every load. It runs in the stem job now, and the answer is remembered either way (SpleeterModel.Verify).
- A failed model download deleted its .part, so "it carries on from there" was not true; only a complete file that fails the checksum is deleted. A cancel during the hash no longer deletes a complete file.
- The DJ window kept its 150 ms timer running for the rest of the session after any track that separated stems, and a load in progress did not keep it running at all, so a hidden window held back the ready sentence, the BPM and any failure (src/DjForm.cs; PageTimer.ShouldRun has a sixth input).
- A failed re-prime left a music key saying "is still loading" for ever, and a re-prime that finished after a bank switch stored its error in the new bank (src/SoundBank.cs).
- The deck line said "AI stems off" for a track that was too long, too big or too short, the picture kept drawing STEMS for ever after such a job, and a removed deck kept "AI stems ready" (LoadRules.StemStatus, DjForm.StemJobRunning).
- A truncated model was announced as "not downloaded", which is wrong for someone who did download it; it has its own sentence now.
- The prefix cache was never trimmed (2.3 MB per key, every bank switch adding up to ten); it is capped at 24 entries and cleared when the sound folders change.
- The EQ made new filters every time it switched on, and the echo allocated a two-float array on every audio callback.
- The start-up summary counted a key as in place merely because it was mapped, so it could say "36 of 36 are in place ... every file was checked" and then list two that could not load. The counts now come from a check that opens each file without decoding it, leaves OneDrive and network placeholders alone, and records what failed (src/SoundBank.cs, LoadRules.FileProblem). The sentence says what was checked: "every file on this PC was checked to be there; a file that lives only in the cloud is checked when it is first used. A sound is read when you first press its key, so a file that is damaged will say so then."
### Changed
- Every help text, README, published README and developer note describes Spleeter 4stems, not HTDemucs, and the dead "fast"/"full" model setting is gone.
### Known and accepted
- The pre-listen tap and the recorder still take the audio channel's internal lock on the audio thread. Removing it means replacing the channel with a lock-free ring, a design change rather than a fix; the cost today is one lock per device buffer, and no allocation.
- With AI stems in use, a read window can mix up to five buffers instead of one, and up to three times per WSOLA grain. That is more work in the callback than 1.2.11, but no allocation. Noted, not optimised.
- The stem edge check uses the block's speed from the previous block, so the first block of a hard scratch can read about 1.5 ms past the checked window.
- Older than this batch, and the same shape as the loop case: a deck paused past the stem edge with a stem turned down keeps the live split running until a stem goes back to full. It costs CPU on a stopped deck, not sound.
### Not verified
- Built and tested on Linux only (793 automatic checks). Not exercised here at all: the WinForms pages, the real audio devices, the YouTube path, the start-up file check's disk IO, and a real session's jump cross-fade.

## 1.2.16
### Fixed
- The pre-listen tap handed its finished buffer back to the pool on every dry read, because the buffer was left in `_cur` with `_pos >= _len`. One array could be queued dozens of times, dequeued twice and overwritten while the pre-listen thread read it, so the headphones repeated a chunk and stayed garbled. A buffer now goes back once, a `TryWrite` that finds the queue full returns its buffer instead of dropping it, and `Clear` pools the queued buffers instead of throwing them away (src/DjMixer.cs).
- The short-download rule applied to local files and always blamed a download, so a file whose header overstates its length was refused. It is now YouTube only, and a second rule that does not trust the header at all refuses a stream that ends inside its first second, which covers the .opus case that reports no length (src/DjLoader.cs, DjLoader.ShortDownload).
- The stall line watched the clip, which only moves in two-second steps of audio, so a slow but working download was called stopped. It now follows the bytes arriving in the stream (src/DjLoader.cs, src/ProgressiveStream.cs, src/DjForm.cs).
- A finished stem job kept only "ready" or nothing, so a failure, "longer than 10 minutes" and "not enough memory" all lost their reason on the same tick they were spoken, and switching AI stems off left the deck saying "AI stems ready". The job's own status text is kept, and cleared when the setting goes off (src/DjForm.cs).
- The deck's stem edge check covered the block's output frames, not the window it actually reads, which is about thirty frames further at 150 percent tempo and up to half a beat while scratching. It now covers the read window and falls back to the live split instead (src/DjDeck.cs).
- A cancel during the model hash deleted a complete, valid .part, and the model was only sized before use, so a file damaged on disk afterwards failed inside ONNX. The part is deleted only when the hash was computed and wrong, and Find() now checks the hash, remembered per file size and time so a load does not re-hash 79 MB every time (src/SpleeterModel.cs).
### Added
- Checks for the pre-listen tap's pool: three rounds of eight blocks must arrive once each and in order, with 400 dry reads between rounds, and again after a clear (760 automatic checks in total).
- Not covered by a check: the music key prefix skip and the short-download rule. Their files (src/AudioEngine.cs, src/DjLoader.cs) are not in the test project's compile list, and adding them drags the Windows audio and UI code in with them. Both were fixed and read carefully; neither has a test.
### Not verified
- Built and tested on Linux only. The YouTube path cannot be exercised here.

## 1.2.15
### Fixed
- Music keys skipped half a second from the second press on, for any file not at 48 kHz: the cached prefix was skipped by seeking the reader to `frames / reader.WaveFormat.SampleRate`, where the frame count is in 48 kHz clip frames, so a 44.1 kHz file was moved 6.53 s instead of 6.00 s (src/AudioEngine.cs, SkipPrefix).
- The resampler carry between stem pieces was computed as `count - (Guard - carryIn.Length)`, so from the second piece on it was the whole piece instead of the last 32 samples: every piece resampled twice the audio, rewrote the piece before it, and a loop inside the finished part did not sound the same on every pass while the job was still running (src/AiStems.cs). The job check now runs four pieces, because the bug only appears from the third.
- A YouTube download that ended after 1 to 31 KB was treated as a good, very short load: the reader ended, the clip was marked complete and the deck said ready for a track with under a second of sound, which is what "does not play" sounded like (src/DjLoader.cs). A stream that ends under 80 percent of its known length is now a failure with a spoken reason.
- A failed or timed-out model download deleted its .part file, so "it carries on from there" was not true; only a complete file that fails the checksum is deleted now (src/SpleeterModel.cs).
- The DJ window kept its 150 ms timer running for the rest of the session after any track that separated stems, because the finished job was never let go; it is released once its closing sentence is said (src/DjForm.cs).
- The deck could read the stems for the tail of a block past the filled edge, because the check used the last snapshot position instead of the block's own end; up to one device buffer of silence at the crossing (src/DjDeck.cs).
- With the computer voice chosen, a SAPI failure was total silence; SapiSpeech.Say now reports whether it spoke and Speaker falls back to the screen reader (src/Speaker.cs).
### Changed
- The last piece no longer claims the whole track: FilledFrames stops where the last write actually stopped (a few samples short).
- The separation keeps one RunOptions for the engine instead of making one per piece and never disposing it, which the 1.2.13 notes claimed had stopped. The headphone tap reuses its buffers instead of allocating on the audio thread. Space plus the arrows still scratch while the hand is on the record, even when a slider has the focus.
### Not verified
- Built and tested on Linux only (756 automatic checks, the job check now four pieces long). The YouTube path cannot be exercised here: the short-download failure is covered by reading the code, not by a test against a real stream.

## 1.2.14
### Fixed
- The deck was told a piece of the separated stems was ready as soon as the first stem (vocals) had been written, because the filled edge moved inside the per-stem loop. The deck cross-faded to the real stems there while drums, bass and other were still zero, so one stem played alone for a second or two, unasked. The edge now moves once, after all four stems have the piece, and only as far as the shortest of them reached (src/AiStems.cs, StemJob.Separate).
- A YouTube song loaded in the DJ window could sit silent with nothing said: the wait for the first audio had no limit. It now gives up after 30 seconds with a spoken reason (src/DjLoader.cs, src/ProgressiveStream.cs), and a download that has not moved for 15 seconds is said out loud once instead of nothing (src/DjForm.cs).
### Added
- A check that reproduces the one-stem bug: it watches the filled edge while the real model fills it and asserts that no stem is still empty below the edge when that stem does hold sound in the same stretch of the finished track. It fails without the fix (2 of 2 edges, one stem at 0 percent of its final level) and passes with it.
- The log now names every child process with how long it ran, every page shown, which deck loaded which track and from where, and why no stem job started, so a report like "something happened on a load" can be settled from the log alone.
### Not verified
- Built and tested on Linux only (756 automatic checks). The YouTube path could not be exercised here at all: the fix makes the failure loud and names it, but whether his YouTube loads then play depends on what the log shows.

## 1.2.13
### Changed
- The C# half of the separation is faster. The render pass does one forward transform per frame and reuses it for all four stems and both channels (it used to transform per stem per channel); the mask pass runs once per frequency bin with no per-piece power array; the resampler clamps its input range once per output sample instead of per tap and interpolates in single precision.
- Measured on one core of the Linux sandbox, 30 s stereo clip at 48 kHz: analyze 0.10 s, the ONNX graph 2.15 s, mask and inverse 0.65 s (was 1.56 s), resample up 1.49 s (was 1.96 s), resample down 0.40 s, whole job 6.1 s = 4.9x realtime (the 8.0 s figure quoted for 1.2.12 came from a 2 second polling loop in the test harness, so it overstated the work; the same harness now reports 6.1 s).
### Not verified
- Built and tested on Linux only (754 automatic checks, including the separation path against the real model). The graph is 2.15 s of the 6.1 s and is inside the ONNX runtime, not this code, so most of what is left is the model itself on one core. No listen was done on Windows.

## 1.2.12
### Changed
- AI stems use Spleeter 4stems (Deezer Research) instead of HTDemucs, which is gone from the app entirely. The Spleeter paper states that the source code and the pre-trained models are MIT; the Demucs author states that his weights are for scientific use only, which was the reason to drop them from a closed-source installer.
- The model file is an unofficial ONNX conversion made here from Deezer's official v1.4.0 release (4stems.tar.gz, SHA-256 3adb4a50dfaa8... see LICENSES.txt for the full value), 78,813,355 bytes fp16, SHA-256 4b95e517521deb (full value in LICENSES.txt). It is not endorsed by Deezer and it is not included: it is downloaded once, only when the user asks, with the size spoken first, resumed where the connection drops, and checked against the pinned SHA-256 before it is used.
- Stems are now ready a second or two after a track loads instead of after the whole track has been separated: the separation fills them a split (about 12 s) at a time, the deck plays the real stems where they are ready and the live split where they are not, and the two cross-fade over 10 ms at the edge. The filled edge only moves forward, so a loop inside the filled part sounds the same on every pass.
- Much less memory: the 44.1 kHz copy of the track, the four 16-bit stems and one split of working buffers, about a third of what the old path needed for the same track.
### Fixed
- The resampler between the model's 44.1 kHz and the deck's 48 kHz keeps its filter carry across the split boundary, per channel, so there is no artifact every 12 seconds.
- The download reports progress a whole percent at a time and at most once a second, so the spoken line cannot chatter; a cancel or a failure keeps the part file so the next try carries on from there.
### Removed
- The Demucs engine, its model entry and its model download.
### Not verified
- Built and tested on Linux only (754 automatic checks, including the whole C# separation path against the real model: the four stems add back up to the track and the split boundary leaves no artifact). The realtime factor was measured here, on one core of a Linux sandbox, and says nothing about his laptop; the Windows-only parts and a real listen were not done.

## 1.2.11
### Added
- Every track is level-matched as it loads. The deck measures the track (400 ms blocks, gated and silence-trimmed, 750 blocks at most) and applies one gain to bring it to -16 dBFS, never more than 9 dB quieter or 6 dB louder, and the ready sentence says it in words ("level matched down 3 dB", or "level as it is"). The starter loops measure -14.5 to -16.6 dBFS, so they are turned by -1.5 to +0.6 dB. The master limiter is unchanged.
### Changed
- AI stems: how much memory the separation needs is worked out before it starts (about 870 MB for a 5 minute track, 1.6 GB for 10 minutes). When the machine cannot spare it, the live split stays and DropDeck says so, instead of the machine going into the page file for two minutes.
- AI stems: one thread while a deck is playing, and the ONNX session no longer spins its threads while they wait, so the sound does not stutter while a track is being separated.
- AI stems: the buffers on the way back to 48 kHz are reused instead of a new set for every stem, and the resampler writes into the stem itself instead of a temporary it then copies, which takes about 200 MB of garbage and two full-length arrays per track off the separation.
### Fixed
- Switching AI stems off in Settings left the decks on the old stems until the next song, and the separation that was already running kept running. Now the job is stopped and the decks go back to the live split at once.
- The live split was cut, not faded, when the AI stems arrived: the split path is 16 ms behind the track, so the cut stepped the sound by a whole delayed block (a click). It now fades out over 20 ms.
- A song that failed to load left its separation job running to the end for a track nobody would hear.
- Two YouTube uploads with the same title and length shared one saved stem set, so the second one played the first one's stems. The video id is part of the saved name now.
- A separation that was cut off left its half-written file in the stem cache for good; it is deleted when the write fails and swept up later if the app died mid-write.
- The deck is told about the stems as soon as they are separated, instead of after the whole copy was written to the disk, so the real stems come in seconds earlier on a slow disk.
- The separation used to say "longer than 10 minutes" by looking for those words in its own status line; the job now reports why it did not run (too short, too long, not enough memory) as a fact.
- The invalid-number check ran on the first 7.8 second piece only; every piece is checked now.
- Recording a mix made a new buffer for every block of sound on the audio thread; the buffers are reused now.
- The AI library's run options were made and thrown away for every piece.
### Not verified
- Built and tested on Linux only (733 automatic checks). The loudness numbers come from the starter loops measured here; the AI stems path needs the model and a real listen, and the Windows-only parts (the device, the voices, the window's first paint) were not measured.

## 1.2.10
### Changed
- DropDeck no longer decodes all 46 starter sounds when it opens. Each effect key decodes its own file the first time it is pressed (a few tens of milliseconds) and keeps it; the music keys are primed at start as before. Decoding everything at every start cost about 3 seconds of two cores, which is what made the whole PC feel slow while DropDeck opened.
- The first update check moved from 20 seconds after start to 90, so it no longer lands on top of the startup work.
### Fixed
- No child process at start: DropDeck used to run `yt-dlp --version` on every open (a 17 MB program whose answer was thrown away). The real yt-dlp start still happens on the first song.
- The computer voices are no longer listed at every start (that creates a SAPI object and loads the speech stack). They are read when the Speech page of Settings is shown.
- Media Foundation is started on the background thread that opens the sound device, not in the window's constructor, so it no longer delays the first paint.
- The DJ window's 150 ms timer stops when the DJ page is hidden and starts again when it is shown. It keeps running, at 400 ms, only while automix or a recording needs it. Before, it ticked all session after the first F12.
- A music key that has stopped is primed again from a cache of its decoded first seconds, keyed by file and modification time, instead of being decoded again.
- Loading a YouTube result onto a deck left the keys in the search box, so the deck keys (and the bracket keys for the decks) went into the box instead of playing. Now the keys go back to the deck that got the song, DropDeck says so and names the deck, the search text stays for the next pick, and Ctrl+Y goes back to the search. The only other text box on that page is the read-only status line, so it is the only place this could happen.
- DJ window, from the review: automix no longer throws on a short fade (a 2 or 4 beat fade above about 80 BPM left two tracks playing with no crossfade, and the throw skipped the rest of the DJ tick); Alt+V turns a fade around; a cued deck is never left stranded when the headphones device closes; switching decks lets go of a scratch; Space no longer presses a focused button (only Enter does); the Transformer scratch taps sixteenth notes, not 32nds; the mixer shows the crossfader's final place after automix; the recording keeps its time while both decks are empty; a lone Ctrl no longer runs the pad's panic from the DJ window.
- The crossfader is constant power with no lift in the middle, as he chose: both decks sit at -3 dB at the centre, the ends still cut exactly, and the +6 dB bump that clipped and pumped is gone.
- Every load starts from normal, as he chose: tempo, key lock, the effect toggles, the filter and the stem levels go back to their defaults when a track is loaded onto a deck.
### Not verified
- Built and tested on Linux only (the automatic checks). The startup timing above was measured on Linux; the Windows-only parts (Media Foundation, the device and voice enumeration, the window's first paint) and the music-key priming could not be measured here, and the priming change needs a real listen on Windows.

## 1.2.9
### Fixed
- A settings file that could not be read is now said out loud once at start, in plain words: "Your settings could not be read, so DropDeck started with the default settings. Your old file is kept as settings.json.bad in <folder>." Before, DropDeck started with the defaults and said nothing, so a damaged file, or one written by a different version, looked like DropDeck forgetting every bank, sound and device choice on its own.
- A recording that stops on its own now says so, and the window stops offering "Stop the recording": a file that could not be written (disk full, folder removed, permission) and the largest-WAV-size limit (about 6 hours) are reported. Before, only a queue that overflowed was reported, so a writer that failed stayed silent for up to a minute of queued sound and the size limit was never mentioned at all.
- The feedback window's message box turns read-only the moment the message is sent, so nothing typed in the last moment before it closes is thrown away.
### Added
- LICENSES.txt now names the .NET runtime DropDeck carries inside DropDeck.exe (MIT, Copyright (c) .NET Foundation and Contributors), and the runtime's own third-party notices ship next to it as "Third-party notices (.NET).txt": in the portable folder, in the Setup zip and in the installed folder, and the uninstaller removes it. LICENSE section 3 names .NET as well.
### Not verified
- Built and tested on Linux only. The start-up sentence, the recording messages and the read-only box never ran on Windows.

## 1.2.8
### Added
- About page (F10, and the About button beside Settings): the app name and version, "Made by JC Fries Studio", the licence in one line, the credits for every part written by other people, and two buttons. Contact developer opens https://github.com/JC-Fries-Studio/DropDeck/issues; Send feedback or make a request opens https://github.com/JC-Fries-Studio/DropDeck/issues/new. The wording and links live in `src/AboutInfo.cs`, the page in `src/AboutForm.cs`. No mail address and no person's name appear anywhere in it. The text is in a read-only box, so a screen reader reads it line by line; Escape goes back to the pad.
- Feedback window, opened by "Send feedback or make a request" on the About page: one message box (focused when the window opens) and Send, which posts the app, the version and the text to JC Fries Studio and nothing else (`src/Feedback.cs` holds the post and its single endpoint constant, `src/FeedbackForm.cs` the window). Send turns itself off while the message is on its way; the outcome is shown in a status line and spoken. "Contact developer" still opens https://github.com/JC-Fries-Studio/DropDeck/issues.
- The key list (F1, and Shortcut keys.txt) names F10.
### Not verified
- Built and tested on Linux only. The About page never ran on Windows.

## 1.2.7
### Changed
- New license: DropDeck is now free to download and use but not open source (the DropDeck License, in LICENSE.txt, installed next to DropDeck.exe). Using it is allowed, including at paid events; selling it, redistributing it, changing it and reverse engineering it are not. The MIT License of 1.2.6 and earlier stays in force for those versions, which cannot be taken back.
- Setup shows the license and asks you to accept it before installing (silent installs, such as the auto-update, skip the page as before).
- LICENSES.txt keeps every third-party notice and its title line no longer says 1.1.3.
- A source zip is no longer published with a release.
### Fixed
- Autoplay follows the last search only while the song playing came from it. A song played from the results list, or a song autoplay took from the search, keeps the search going; anything else (a pasted link, Up next, History, a related song) goes back to YouTube's related songs. With the option off, the search is never used, and a lined-up search pick is dropped the moment the option is turned off.
- A search pick that cannot be played is removed from the search list, so autoplay moves on instead of trying the same song for ever; after three failures in a row the search is left alone and related songs are used.
- Typing a new search no longer drops the next song autoplay has already lined up, unless the search can really change what comes next (the option is on and the playing song came from the search).
- Search picks skip other versions of the same song: the bracket part of a title (official video, lyrics, remix, sped up, 8D) is ignored when comparing, so one song is not played five times.
- DropDeck log.txt records, for every song, whether the search or the related songs picked it.
### Not verified
- Built and tested on Linux only (684 checks, including new ones that prove the search is never consulted when the option is off). The autoplay changes and the new Setup license page never ran on Windows with real YouTube songs.

## 1.2.6
### Fixed
- YouTube autoplay crossfade (the user's report: when a song ends by itself, the next autoplay song started after the end with no overlap, while Next and Enter on a result crossfaded). The next song is now lined up 45 seconds before the crossfade point instead of 25. A lined-up autoplay song is kept when the user seeks or changes the crossfade length; it is dropped only when autoplay or repeat is turned over. When the next song is still not ready, DropDeck says "Crossfade skipped: the next song was not ready in time."
### Added
- Autoplay follows the last text search (Settings, YouTube and players page, "Autoplay follows my last search", On by default; Off = the 1.2.5 related-songs behavior). A background search with the typed text picks songs not yet played, skipping duplicates and the playing song, with no length limit; related songs are the fallback. The seed lives only while the app runs.
- DropDeck log.txt notes YouTube tracks over one hour with a memory estimate.
- DropDeck log.txt records every YouTube song change: autoplay list time, when the next song was lined up and ready, seconds left on the old song, crossfade length and whether they overlapped, so a remaining miss can be traced.
### Not verified
- Built and tested on Linux only. With fake sources an autoplay change crossfades on time (new checks); the real cause on the user's PC is not proven, it may be the late next song this release moves earlier. The log will show.

## 1.2.5
### Changed
- Escape in Settings, YouTube, the Music Player and the Equalizer goes back to the page they were opened from (the DJ window, for example), or to the sound pad when opened from the pad. Escape in the DJ window still goes to the pad.
- Settings is tidied into seven pages: Output, Speech, Sound pad, Banks, YouTube and players, DJ, Updates. WASAPI options are grouped under one heading at the bottom of Output (the "(experimental)" word is on the heading, not on each label). The pre-listen device label says "(headphones)" and its explanation moved to the DJ page. "Keep sounds playing when switching banks" moved from Banks to Sound pad. Crossfade between songs, seek step and "Say Now playing" moved to YouTube and players. Speech starts with "Say how much". The saved settings keep their names and values.
- Output device and Pre-listen device lists: each item starts with the bare device name (a leading status word such as "Playing" is taken off), so the first letter jumps to it.
- Settings opens faster: the device list, the computer voice list and the saved-stems size are read in the background. DropDeck log.txt records page build and show times.
### Fixed
- DJ deck, YouTube load: a later load on the same deck is no longer overwritten by an earlier, slower one. A song that was loading is not swapped in when the deck started playing and can be heard meanwhile. The "do it again within 4 seconds" warning and load errors are spoken with Quiet speech too.
### Not verified
- Built and tested on Linux only. The device name cleanup is covered by automatic checks. The Escape return, the layout, the background loading and the DJ load changes never ran on Windows with a screen reader.

## 1.2.4
### Added
- "Keep sounds playing when switching banks" (Settings, F4, Banks page), ON as it comes, also on existing installs that never had the choice: the pad sound effects and music keys keep playing over a bank switch (the user's request). The overlap options still decide what the next key press stops: with overlap off, a new effect or music key stops the one still playing from the other bank; with overlap on they stack. YouTube, the Music Player and the DJ decks always kept playing over a bank switch and still do. Turn the option off for the old behavior (a bank switch stops the pad sounds).
### Not verified
- Built and tested on Linux only. The setting (default, save/load, old files) is covered by automatic checks; the bank switch with sounds playing never ran on Windows or on real hardware.

## 1.2.3
### Changed
- Pre-listen is now private, as the user wants: while a deck is on the headphones (Alt+[, Alt+] or Ctrl+H) it leaves the live mix and the mix recording, and is heard only on the pre-listen device. The same key brings it back to the normal crossfader path. DropDeck says "Deck X is on the headphones only" and "Deck X is back on the live mix". With no pre-listen device open, the key says so and does not mute the deck.
### Not verified
- Built and tested on Linux only. The off-the-live-mix behavior and the headphones tap are covered by automatic checks, but two sound outputs at once never ran on Windows or on real hardware.

## 1.2.2
### Fixed
- The pre-listen keys did nothing but the Windows ding (the user's report). The keys are now heard however Alt arrives: AltGr (which Windows reports as Ctrl+Alt) and Alt+Shift used to fall through to silence; any Alt+[ or Alt+] now puts that deck on the headphones. Ctrl+H is a new pre-listen key for the active deck that needs no Alt at all.
- Pressing Alt+[ or Alt+] on the main pad window now answers that the pre-listen keys work in the DJ window (F12), instead of the Windows ding.
- Every pre-listen message (the headphone answers, the guidance when no device is chosen, and "Pre-listen plays on ..." when the device is picked in Settings) is now Essential speech, so it is spoken even with speech verbosity on Quiet.
- Every key the DJ window receives is written to the log ("DropDeck log.txt") with what it did, so a "this key does nothing" report can be checked from the file.
- Settings (F4): if listing the sound devices fails, the device lists no longer stay silently near-empty; the failure is logged and spoken.
### Not verified
- Built and tested on Linux only. The new keys and messages were never run on Windows or on real hardware.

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
