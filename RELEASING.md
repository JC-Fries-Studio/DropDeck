# Publishing DropDeck on GitHub

This is the runbook for DropDeck 1.2.61. The build refuses to run when this line names a different version, so it cannot be left
behind at an old release.

Short steps, written for a screen reader. DropDeck checks this address for updates:
https://api.github.com/repos/JC-Fries-Studio/DropDeck/releases/latest

So the organization must be named exactly JC-Fries-Studio, the repository exactly DropDeck, and it must be public.

## 1. Create the free organization JC-Fries-Studio (one time)

1. Sign in to github.com as carlo1996.
2. Open your profile menu (the button with your picture, top right), then Settings.
3. In the left side menu, choose Organizations.
4. Press the New organization button.
5. Choose the Free plan (Create a free organization).
6. Organization name: JC-Fries-Studio
7. Contact email: your email. "This organization belongs to": My personal account.
8. Accept the terms and press Next. You can skip adding members (Skip this step or Complete setup).

You are the owner of the organization. The links show JC-Fries-Studio, not carlo1996.

## 2. Create the public repository DropDeck inside it (one time)

1. Go to https://github.com/organizations/JC-Fries-Studio/repositories/new
   (or open the organization page, then the Repositories tab, then New repository).
2. Owner: JC-Fries-Studio. Repository name: DropDeck
3. Description (optional): Accessible DJ soundboard with a YouTube audio player. By JC Fries Studio.
4. Choose Public.
5. Leave "Add a README file", .gitignore and license all unchecked. The repository must be empty.
6. Press Create repository.

## 3. Push the code (one time)

Unzip DropDeck-git.zip. It holds a folder named DropDeck-git with the full history (versions 1.0.0 to 1.1.0, with their tags). You need Git for Windows (https://git-scm.com/download/win). Open Command Prompt or PowerShell and type:

```
cd path\to\DropDeck-git
git remote add origin https://github.com/JC-Fries-Studio/DropDeck.git
git push -u origin main
git push origin --tags
```

When Git asks you to sign in, a browser window opens; sign in as carlo1996 and choose Authorize. If you are asked for a password in the console, use a personal access token instead (GitHub, Settings, Developer settings, Personal access tokens), not your account password.

If `git remote add` says the remote already exists, type `git remote set-url origin https://github.com/JC-Fries-Studio/DropDeck.git` instead.

## 4. Create the release

1. Go to https://github.com/JC-Fries-Studio/DropDeck/releases/new
2. "Choose a tag": pick the tag that was just pushed, v<version>.
3. Release title: DropDeck <version>
4. Description: the release notes. DropDeck shows them in its update message, so plain short lines read best. For example:
   Classic Windows output is the default again and WASAPI is an experimental option. New WASAPI sync and format choices, a WASAPI matrix test and a more detailed Copy audio info in Settings.
5. Attach the files. Press "Attach binaries by dropping them here or selecting them" and choose these five files. Do not rename them:
   - DropDeck-<version>-Setup.exe (from inside DropDeck-<version>-Setup.zip; unzip it first)
   - DropDeck-<version>-Setup.exe.sha256
   - DropDeck-<version>-Setup.zip (the installer with the read me, the licences and the key list beside it)
   - DropDeck-<version>-portable.zip
   - DropDeck-<version>-portable.zip.sha256
6. Leave "Set as a pre-release" unchecked. Keep "Set as the latest release" checked.
7. Wait until every file has finished uploading, then press Publish release.

The source zip is never one of them. It goes to the owner and the reviewer as its own file, because the repository holds the read me,
the changelog, the licence and this page, not the app's source.

## 5. What the build has to say about itself

`build-release.sh` refuses to build when any document names a different version from the one in `src/DropDeck.csproj`. That check
covers `publish/README.txt`, `publish/LICENSES.txt`, `README.md` and this file, so a runbook that is left behind at an old version
stops the build rather than shipping beside it.

The build is not reproducible across directories: .NET embeds the source path in the debug directory, so the same source built in two
places produces two different binaries. Release artifacts are therefore always built at one fixed path, and the hashes reported for a
release are the hashes of the files that path produced.

The Setup exe and its .sha256 file are the two files the auto-update needs for an installed DropDeck. The portable zip and its .sha256 are the two files a portable DropDeck needs (since 1.1.6 it updates in place). Without its .sha256 file, DropDeck refuses to install the update.

## Every future update

1. Change the version in src/DropDeck.csproj: `<Version>`, `<AssemblyVersion>` and `<FileVersion>`. build-release.sh reads the version from there and passes it to the installer, so nothing else needs changing.
2. Run `./build-release.sh`. It writes the files to the out folder.
3. Commit and tag, then push. For version 1.3.0:

```
git add -A
git commit -m "1.3.0: what changed"
git tag v1.3.0
git push
git push origin v1.3.0
```

4. Create a new release with the tag v1.3.0, and upload with the same naming:
   - DropDeck-1.3.0-Setup.exe
   - DropDeck-1.3.0-Setup.exe.sha256
   - DropDeck-1.3.0-Setup.zip
   - DropDeck-1.3.0-portable.zip
   - DropDeck-1.3.0-portable.zip.sha256

Rules DropDeck's updater relies on:

- The tag is v plus the version: v1.3.0. A higher number than the installed version is offered as an update.
- The installer is named DropDeck-<version>-Setup.exe.
- The checksum file is named exactly like the installer plus .sha256, and holds its SHA-256 (the build script makes it). If you make it by hand on Windows: `certutil -hashfile DropDeck-1.3.0-Setup.exe SHA256` and save the hash line in the .sha256 file. A file named SHA256SUMS.txt listing the Setup also works.
- The portable zip is DropDeck-<version>-portable.zip and its checksum file the same plus .sha256. Since 1.1.5 a portable DropDeck updates itself from these two files; without them it cannot update.
- Drafts and pre-releases are ignored. Only the release marked Latest counts.
- Since 1.2.7 DropDeck is not open source. Never upload a source zip, the code, the developer notes or the build script. The repository holds only the read me, the license, the changelog and this file, and a release carries only the five files above.

A DropDeck with automatic checks on offers the update the next time it opens, if its last check was over an hour ago; a copy left open all day checks about once a day. Settings (F4), Updates page, Check for updates now (Alt+U) finds it right away.
