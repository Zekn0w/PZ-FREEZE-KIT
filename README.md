# PZ Freeze Kit

**Keep Project Zomboid on the build you want, with your mods frozen exactly as they are.**

Steam updates Project Zomboid and every Workshop mod automatically, and there's no setting to turn that off. One update can break a large modpack overnight. PZ Freeze Kit sets up a second, locked copy of the game on an older build, with its own settings folder and its own local copies of your mods. Steam can't touch it. Your normal Steam copy keeps updating as usual, so you can move to the new build once your mods catch up.

![Platform](https://img.shields.io/badge/platform-Windows-0078D6)
![Game](https://img.shields.io/badge/Project%20Zomboid-Build%2042-8B0000)
![Status](https://img.shields.io/badge/status-early%20release-orange)

---

## Contents

- [Features](#features)
- [Safety](#safety)
- [What's in the kit](#whats-in-the-kit)
- [Verify your download](#verify-your-download)
- [Antivirus and SmartScreen warnings](#antivirus-and-smartscreen-warnings)
- [Requirements](#requirements)
- [Quick start](#quick-start)
- [Step-by-step guide](#step-by-step-guide)
- [Good to know](#good-to-know)
- [Troubleshooting](#troubleshooting)
- [Uninstall](#uninstall)

---

## Features

- **One script, one run.** Answer a few questions, review the plan, and it does the rest.
- **Separate user folder.** Your settings, keybinds, mod options, mod lists and saves are copied into their own folder (for example `Zomboid_42.22.2`), so the two copies never mix.
- **Mods frozen as local copies.** Every Workshop mod is copied into the frozen folder, so Workshop updates can't change it.
- **ZombieBuddy support.** Optionally sets up [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853) in the old build, for Java mods such as Project Viewpoint.
- **Memory setting.** Sets the game's memory limit, sized to your PC. Big modpacks crash at the default 3 GB.
- **Desktop shortcuts.** Creates a normal shortcut and a debug shortcut, both pointed at the frozen setup.
- **Handles folder-name clashes.** If two Workshop items use the same mod folder name, the second is copied under a unique name instead of being skipped.

## Safety

The kit is built to be safe to run and easy to audit.

| | |
|---|---|
| 🌐 **No internet** | The script never connects to the internet itself. The optional download helper only opens the SteamDB page in your browser and Steam's console. You paste the download command into Steam yourself, so the game files come straight from Steam. |
| 🗑️ **No deleting** | It never deletes or moves files. It only copies. |
| 🔒 **Your normal setup is untouched** | Your normal `Zomboid` folder and your Steam install are never changed. |
| 💾 **Backups** | The one game file it edits, `ProjectZomboid64.json`, is backed up first as `ProjectZomboid64.json.freezekit-backup`. |
| ✅ **Asks first** | It shows the full plan and changes nothing until you confirm. |
| 📝 **Logged** | Everything it does is written to `FreezeKit_log.txt` in the frozen folder. |
| 👀 **Readable** | It's a plain-text script. Open `PZ_Freeze_Kit.ps1` in Notepad to read every line before you run it. |

> [!CAUTION]
> Only download this kit from this repository, and only get the game build from Steam itself. Avoid any site that offers Project Zomboid game files or manifest downloads.

## What's in the kit

| File | What it is |
|---|---|
| `Run_PZ_Freeze_Kit.cmd` | A tiny launcher. Double-click this to start. It only runs `PZ_Freeze_Kit.ps1` with PowerShell. |
| `PZ_Freeze_Kit.ps1` | The kit itself: a readable PowerShell script that does all the work. |

Keep both files in the same folder.

## Verify your download

You can confirm your copy is exactly the one published here and hasn't been changed by anyone.

1. Open PowerShell in the folder where you unzipped the kit (<kbd>Shift</kbd> + right-click in the folder, then **Open PowerShell window here**).
2. Run:
   ```powershell
   Get-FileHash .\Run_PZ_Freeze_Kit.cmd, .\PZ_Freeze_Kit.ps1 -Algorithm SHA256
   ```
3. Compare the results with these fingerprints:

   | File | SHA-256 |
   |---|---|
   | `Run_PZ_Freeze_Kit.cmd` | `73E26BC2098BA5E8DC299FD1E7AC01ABB4C7D55030A3F3F3D3BBD34D472B2F70` |
   | `PZ_Freeze_Kit.ps1` | `AD21C2DBD4A669C7C81BBD73DCCD32F3370DFC20F52E2AD1C169CFC037494D8B` |

If either one doesn't match, don't run it. Download the kit again from this page.

## Antivirus and SmartScreen warnings

The kit isn't digitally signed, so you may see warnings. This is expected.

- **SmartScreen:** Windows may show *Windows protected your PC* for files downloaded from the internet. Click **More info**, then **Run anyway**.
- **Antivirus:** some antivirus programs are wary of any script that asks for administrator permission and runs PowerShell, because malware does that too. A warning here is a false positive, but don't just trust that. [Verify your download](#verify-your-download) and read the script first.
- **Why administrator?** The old build is downloaded into Steam's folder under Program Files, and Windows only lets administrators change files there.
- **Why `-ExecutionPolicy Bypass`?** Windows blocks unsigned PowerShell scripts by default. The launcher allows this one script to run, for that one time only. It doesn't change any setting on your PC.

## Requirements

- Windows 10 or 11
- Project Zomboid on Steam
- **Every mod you want to keep, subscribed on the Steam Workshop and fully downloaded.** The kit copies mods from your Workshop folder, so anything you haven't subscribed to won't be frozen.
- **ZombieBuddy installed the official way first**, if you use Java mods such as Project Viewpoint. That means both:
  1. **Subscribed** to [ZombieBuddy on the Workshop](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853), and
  2. **Installed** in your normal game by following [ZombieBuddy's own installation guide](https://github.com/zed-0xff/ZombieBuddy/blob/master/doc/Installation.md) on GitHub, using the installer from its GitHub releases page.

  Check it works in your normal game first: the main menu should show *ZombieBuddy vX.Y.Z loaded* in the top-left corner. The kit then copies ZombieBuddy's two files (`zbNative.dll` and `ZombieBuddy.jar`) from the Workshop into the old build and adds its launch setting, the same steps as the guide's manual Windows install. The kit doesn't replace ZombieBuddy's own installer.
- Enough free disk space for a copy of your `Zomboid` folder and your Workshop mods. The kit checks this before it starts.
- Administrator permission (it edits files in the old build's folder under Program Files)

> [!IMPORTANT]
> **Freeze before your mods update.** The kit freezes your mods exactly as they are in your Workshop folder when you run it. If Steam has already updated a mod for a newer build, that newer version is what gets frozen. The best time to run the kit is as soon as a game update lands and before mod authors push their updates. If a mod has already updated, check its Workshop page or Discord for an older version.

## Quick start

1. Pick the build you want and download it from Steam (see [Step 1](#step-1-download-the-old-build)). The kit can walk you through this.
2. Download the kit: click the green **Code** button at the top of this page, then **Download ZIP**, and unzip it into a folder.
3. Optional but recommended: [verify your download](#verify-your-download).
4. Close Project Zomboid, double-click **Run_PZ_Freeze_Kit.cmd** and answer the questions.
5. Launch with the new **Project Zomboid &lt;name&gt;** desktop shortcut.

---

## Step-by-step guide

### Step 1: Download the old build

This uses Steam's own download command, so the files come straight from Steam. It takes about 10 minutes.

> [!TIP]
> **Let the kit help.** If the kit doesn't find a downloaded old build, it offers to help. It opens the SteamDB build list in your browser and Steam's console, asks you to paste the manifest ID, then copies the full download command to your clipboard. You paste it into Steam's console and press <kbd>Enter</kbd>. You still choose the build yourself, using the guide below.

#### Pick your version

Every Project Zomboid update has its own **manifest ID** on SteamDB. To freeze a specific build, find its manifest:

1. **Find when your build came out.** Check the game's patch notes on its [Steam news page](https://store.steampowered.com/news/app/108600) or SteamDB's [patches list](https://steamdb.info/app/108600/patchnotes/). Note the date the build you want was released, and the date of the update **after** it.
2. **Open the manifest list** for the Windows depot: [steamdb.info/depot/108604/manifests](https://steamdb.info/depot/108604/manifests/)
3. **Pick the right row.** Choose the newest row dated **after** your build came out and **before** the next update. Skip rows marked *pre-release* or tied to beta branches. Those are test builds.
4. **Copy that row's long number.** That's the manifest ID.

Not sure? The build number shows in a corner of the main menu once the game is running, so you can always check after downloading.

#### Download it

1. Have your manifest ID ready (see [Pick your version](#pick-your-version)).
2. Press <kbd>Win</kbd> + <kbd>R</kbd>, type `steam://open/console` and press <kbd>Enter</kbd>. Steam opens a Console tab.
3. Enter this, with your manifest ID at the end:
   ```
   download_depot 108600 108604 YOUR_MANIFEST_ID
   ```
4. Wait for **Depot download complete**. The files are saved to:
   ```
   Steam\steamapps\content\app_108600\depot_108604
   ```

> [!WARNING]
> **Every download goes into that same folder, whatever version you pick.** The kit looks for the old build there, but it can't tell which version is inside. It doesn't check the manifest ID, because the game files don't record a version number the kit can read.
>
> - **Switching versions?** Delete or rename the `depot_108604` folder **before** downloading a different manifest. Otherwise the old and new files mix, and the game may crash or behave strangely.
> - **Keeping more than one old build?** Rename the folder after each download (for example `depot_108604_42.22.2`), then when you run the kit, say no to the download helper and paste that folder when it asks.
> - **Always check the build number** on the main menu after the first launch, to confirm you got the version you meant to.

### Step 2: Run the kit

1. Close Project Zomboid.
2. Double-click **Run_PZ_Freeze_Kit.cmd** and approve the administrator prompt.
   If Windows shows *Windows protected your PC*, click **More info**, then **Run anyway** (see [Antivirus and SmartScreen warnings](#antivirus-and-smartscreen-warnings)).
3. Answer the questions. Press <kbd>Enter</kbd> to accept the suggested answer shown in [brackets].

   | Question | What to choose |
   |---|---|
   | **Name** | A label for this copy, such as `42.22.2`. Your frozen folder becomes `Zomboid_42.22.2`. |
   | **Memory** | How much RAM the game may use. The suggestion is half your RAM, up to 16 GB. |
   | **ZombieBuddy** | Yes, if you use Java mods such as Project Viewpoint. |
   | **Copy mods** | Yes. This is what protects your mods from Workshop updates. |
   | **Start without Steam** | Yes, to be safe. See [Good to know](#good-to-know). |

4. Review the plan and type `y` to continue. Copying mods can take a while.

### Step 3: First launch

1. Launch with the **Project Zomboid &lt;name&gt;** desktop shortcut.
   Don't double-click the exe directly. The shortcut is what points the game at the frozen folder.
2. Check the build number on the main menu.
3. Open the **Mods** menu once. If the game switched off any mod, switch it back on, in your save's mod list too.
4. If you use ZombieBuddy, check the top-left corner of the main menu for *ZombieBuddy vX.Y.Z loaded*. It may ask you to approve your Java mods again, because they now load from a new folder. Approve only mods you trust. Holding <kbd>Shift</kbd> while launching also opens its approval menu.

### Step 4 (optional): Add it to your Steam library

1. In Steam, open **Games** → **Add a Non-Steam Game to My Library** → **Browse**.
2. Select `ProjectZomboid64.exe` in the old build's folder.
3. Right-click the new entry and open **Properties**.
   - **Launch Options:** paste the line the kit printed at the end, for example:
     ```
     -cachedir="C:\Users\YOU\Zomboid_42.22.2" -nosteam
     ```
   - **Start In:** the old build's folder.

---

## Good to know

- **Saves are copied once.** After that, each copy keeps its own saves.
- **About `-nosteam`.** The frozen copy runs without connecting to Steam, so newer Workshop mods can't slip in. It also means no Steam servers, invites or achievements in that copy. Without `-nosteam`, local copies should still take priority over Workshop ones, but test that on your setup before relying on it.
- **Logs move too.** The frozen copy writes `console.txt` to the frozen folder, not your normal `Zomboid` folder.
- **Renamed folders.** If two Workshop items use the same mod folder name, the second is copied as `FolderName_WorkshopID`. The game finds mods by their ID, not their folder name, so this is fine. Details are in `FreezeKit_log.txt`.
- **Safe to run again.** Rerunning never overwrites newer files in the frozen folder.

## Troubleshooting

<details>
<summary><b>The game crashes silently with nothing in console.txt</b></summary>

<br>

Look for a file named `hs_err_pid*.log` in the old build's folder. If it mentions running out of memory, run the kit again and choose more memory, or edit the `-Xmx` value in `ProjectZomboid64.json`.

</details>

<details>
<summary><b>Some mods are missing after the first launch</b></summary>

<br>

If the game can't find a mod on its first launch, it quietly switches that mod off. Open the **Mods** menu and switch it back on, in your save's mod list too. Mods that depend on another mod also stay off until that mod is back.

</details>

<details>
<summary><b>"Could not find JavaModZBS on Steam profile"</b> (Project Viewpoint)</summary>

<br>

**Which mod:** so far this has only happened with Project Viewpoint (Workshop 3809306528). If a different mod shows this error, don't assume it's the same issue. Check that mod's page or ask its author first.

**Symptom:** the game crashes at the main menu, or Viewpoint doesn't load. In `console.txt`, ZombieBuddy reports `ZBS verification invalid` and `Could not find JavaModZBS ... on Steam profile`, then `Excluded` for that mod.

**Cause:** Java mod authors sign their mods, and ZombieBuddy checks that signature against a key on the author's Steam profile. If the author removes or changes that key, ZombieBuddy can't confirm the mod is really theirs, so it blocks it, and mods that depend on it can crash the game. This is on the author's side.

If the message says `HTTP 429` instead, Steam is only rate-limiting the check. Wait 10 to 15 minutes and launch again.

**Safe fix:** wait for the author to restore the key, and watch the mod's Workshop page or Discord. To play in the meantime, switch off the mods that depend on Viewpoint.

**Workaround (use with care, Viewpoint only):** some players delete Viewpoint's ZBS signature file from the mod's folder (your frozen mods folder, or the Workshop folder). With no signature to check, ZombieBuddy loads the mod again.

> [!WARNING]
> This switches off the one check that catches tampered or fake Java mods, and Java mods have full access to your PC. Only do this with Viewpoint from its original Workshop page that you fully trust. Never do it with a reupload, a zip someone sent you, or an unknown source. The kit only copies the Viewpoint you already have from the Workshop, so if yours came from a reupload, the frozen copy is that reupload too. Steam may restore the file when the mod updates.

</details>

---

## Uninstall

1. Delete the two desktop shortcuts.
2. Delete the `Zomboid_<name>` folder in your user folder. Back up any saves you want to keep first.
3. Delete the old build's folder: `Steam\steamapps\content\app_108600\depot_108604`.

Your normal `Zomboid` folder and Steam install were never changed, so there's nothing else to undo.

---

<sub>Not affiliated with The Indie Stone, Valve or any mod author. Project Zomboid is a trademark of The Indie Stone.</sub>
