# PZ Freeze Kit

**Keep Project Zomboid on the build you want, with your mods frozen exactly as they are.**

Steam updates Project Zomboid and every Workshop mod automatically, and there's no setting to turn that off. One update can break a large modpack overnight. PZ Freeze Kit sets up a second, locked copy of the game on an older build, with its own settings folder and its own local copies of your mods. Steam can't touch it. Your normal Steam copy keeps updating as usual, so you can move to the new build once your mods catch up.

![Platform](https://img.shields.io/badge/platform-Windows-0078D6)
![Game](https://img.shields.io/badge/Project%20Zomboid-Build%2042-8B0000)
![Status](https://img.shields.io/badge/status-early%20release-orange)
![License](https://img.shields.io/badge/license-MIT-blue)

### In plain English

- **What it does:** makes a second copy of Project Zomboid that stays on the version you choose, with your mods and settings locked in place.
- **How long it takes:** about 10 minutes to download the old version from Steam, then up to an hour or so for the kit. Copying the game files is the slow part, because Windows Defender scans each file as it's copied.
- **What you end up with:** a desktop shortcut that opens the frozen copy. Your normal game, saves and settings keep working exactly as before.

No modding experience needed. The kit asks simple questions and shows you everything it will do before it does it.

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
- [FAQ](#faq)
- [Glossary](#glossary)
- [Troubleshooting](#troubleshooting)
- [Uninstall](#uninstall)
- [Disclaimer and license](#disclaimer-and-license)

---

## Features

- **One script, one run.** Answer a few questions, review the plan, and it does the rest.
- **Its own game folder.** The old build is copied into a folder you choose (the kit creates it), outside Steam and Program Files, so the kit never needs administrator rights.
- **Separate user folder.** Your settings, keybinds, mod options, mod lists and saves are copied into their own folder (for example `Zomboid_42.22.2`), so the two copies never mix.
- **Mods frozen as local copies.** Every Workshop mod is copied into the frozen folder, so Workshop updates can't change it.
- **ZombieBuddy support.** Optionally sets up [ZombieBuddy](https://steamcommunity.com/sharedfiles/filedetails/?id=3619862853) in the old build, for Java mods such as Project Viewpoint.
- **Memory setting.** Sets the game's memory limit, sized to your PC. Big modpacks crash at the default 3 GB.
- **Desktop shortcuts.** Creates a normal shortcut and a debug shortcut, both pointed at the frozen setup.
- **Handles clashes and duplicates.** It reads each mod's ID to tell two *different* mods that share a folder name (both are kept, one under a new folder name) from two copies of the *same* mod (only one is kept). Each mod ends up in your frozen folder exactly once.

## Safety

The kit is built to be safe to run and easy to audit.

| | |
|---|---|
| 🛡️ **No admin rights** | The kit runs as your normal Windows user. It never asks for administrator permission. |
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
   | `PZ_Freeze_Kit.ps1` | `50535A5D140814B9F87C125ADA4E3F32DF8902950226583FC594B310639F4BE0` |

If either one doesn't match, don't run it. Download the kit again from this page.

## Antivirus and SmartScreen warnings

The kit isn't digitally signed, so you may see warnings. This is expected.

- **SmartScreen:** Windows may show *Windows protected your PC* for files downloaded from the internet. Click **More info**, then **Run anyway**.
- **Antivirus:** some antivirus programs are wary of any script that runs PowerShell, because malware does that too. A warning here is a false positive, but don't just trust that. [Verify your download](#verify-your-download) and read the script first.
- **No administrator prompt:** the kit never asks for admin rights. If you ever see one while running it, stop and check you downloaded it from this page.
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
- A few GB of free space for the game folder, plus space for your mods. The kit checks before it starts.

> [!IMPORTANT]
> **Freeze before your mods update.** The kit freezes your mods exactly as they are in your Workshop folder when you run it. If Steam has already updated a mod for a newer build, that newer version is what gets frozen. The best time to run the kit is as soon as a game update lands and before mod authors push their updates. If a mod has already updated, check its Workshop page or Discord for an older version.

## Quick start

1. Pick the build you want and download it from Steam (see [Step 1](#step-1-download-the-old-build)). The kit can walk you through this.
2. Download the kit: get **PZ_Freeze_Kit_vX.Y.Z.zip** from the [latest release](https://github.com/Zekn0w/PZ-FREEZE-KIT/releases/latest) and unzip it into a folder. The release notes list the fingerprints to [verify your download](#verify-your-download).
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
> - **Keeping more than one old build?** The kit copies each build into its own game folder. Run the kit once per version, with a different name each time, and delete the `depot_108604` folder before downloading the next version.
> - **Always check the build number** on the main menu after the first launch, to confirm you got the version you meant to.

### Step 2: Run the kit

> [!NOTE]
> The kit only copies your files and never deletes them. Still, back up your saves before trying anything new with your game. Copy the `Saves` folder inside `C:\Users\<you>\Zomboid` somewhere safe.

1. Close Project Zomboid.
2. Double-click **Run_PZ_Freeze_Kit.cmd**. No administrator prompt is needed.
   If Windows shows *Windows protected your PC*, click **More info**, then **Run anyway** (see [Antivirus and SmartScreen warnings](#antivirus-and-smartscreen-warnings)).
3. Answer the questions. Press <kbd>Enter</kbd> to accept the suggested answer shown in [brackets].

   | Question | What to choose |
   |---|---|
   | **Name** | A label for this copy, such as `42.22.2`. Your frozen folder becomes `Zomboid_42.22.2`. |
   | **Game folder** | Where the old build gets copied. The kit suggests `C:\Users\<you>\Games\PZ_<name>` and creates it for you. Press <kbd>Enter</kbd> to accept, or type another folder. It won't use OneDrive, Program Files, Steam's folder or a folder that already has files in it. |
   | **Memory** | How much RAM the game may use. The suggestion is half your RAM, up to 16 GB. |
   | **ZombieBuddy** | Yes, if you use Java mods such as Project Viewpoint. |
   | **Copy mods** | Yes. This is what protects your mods from Workshop updates. |
   | **Start without Steam** | **Yes.** This is what makes the game use your frozen mods. See [Good to know](#good-to-know). |

4. Review the plan and type `y` to continue. Copying the game files can take up to an hour while Windows Defender scans them. The window may look stuck during this step. Leave it running.
5. At the end, the kit tells you the original download in Steam's folder isn't needed anymore. You can delete it yourself to free up space. The kit never deletes it for you.

### Step 3: First launch

When the kit finishes, it also puts a text file on your desktop called **How to launch Project Zomboid &lt;name&gt;.txt**. It lists your shortcuts, folders and launch options, so you don't have to remember any of this.

1. Launch with the **Project Zomboid &lt;name&gt;** desktop shortcut.
   Don't double-click the exe directly. The shortcut is what points the game at the frozen folder.
2. Check the build number on the main menu.
3. Open the **Mods** menu once. If the game switched off any mod, switch it back on, in your save's mod list too.
4. If you use ZombieBuddy, check the top-left corner of the main menu for *ZombieBuddy vX.Y.Z loaded*. It may ask you to approve your Java mods again, because they now load from a new folder. Approve only mods you trust. Holding <kbd>Shift</kbd> while launching also opens its approval menu.

### Step 4 (optional): Add it to your Steam library

1. In Steam, open **Games** → **Add a Non-Steam Game to My Library** → **Browse**.
2. Select `ProjectZomboid64.exe` in your game folder (for example `C:\Users\<you>\Games\PZ_42.22.2`).
3. Right-click the new entry and open **Properties**.
   - **Launch Options:** paste the line the kit printed at the end, for example:
     ```
     -cachedir="C:\Users\YOU\Zomboid_42.22.2" -nosteam
     ```
   - **Start In:** your game folder.

---

## Good to know

- **Saves are copied once.** After that, each copy keeps its own saves.
- **About `-nosteam` (keep it on).** It's what makes the frozen copy use your frozen mods. When the game starts with Steam connected, it loads your subscribed mods from the Steam Workshop folder **instead of** your frozen copies, even when the frozen copies are there. We tested this: with Steam connected, all 689 mods loaded from the Workshop and none from the frozen folder. With `-nosteam`, all 689 loaded from the frozen folder. The trade-off: no Steam servers, invites or achievements in that copy.
- **Logs move too.** The frozen copy writes `console.txt` to the frozen folder, not your normal `Zomboid` folder.
- **Clashes and duplicates.** The kit reads each mod's ID from its `mod.info`. If two *different* mods use the same folder name, both are kept, and the second is copied as `FolderName_WorkshopID`. The game finds mods by ID, not folder name, so this is fine. If two Workshop items contain the *same* mod (same ID), only one copy is kept, from the oldest Workshop item, which is usually the original upload. Every rename and skip is listed in `FreezeKit_log.txt`.
- **Safe to run again.** Rerunning never overwrites newer files in the frozen folder. To reuse your existing game folder, enter the same folder and choose to use it as it is.
- **Don't move the game folder by hand.** The shortcuts point to it. If you want it somewhere else, run the kit again and pick the new folder.
- **Mods belong to their authors.** The frozen mods are copies of other people's work, for your own use only. Never zip up or share your frozen mods folder or your `Zomboid_<name>` folder. To play with friends, they should use the Workshop or run the kit themselves.
- **Old builds aren't supported.** The Indie Stone and mod authors only support current versions. Don't report bugs to them from a frozen build. Check first whether the problem also happens on the current build.

## FAQ

<details>
<summary><b>Will this delete or change my saves?</b></summary>

<br>

No. The kit copies your saves into the frozen folder and never touches the originals. After that, each copy keeps its own saves, so progress in one doesn't show up in the other.

</details>

<details>
<summary><b>Can I go back to normal?</b></summary>

<br>

Yes. Your normal game was never changed. Launch Project Zomboid from Steam like always. To remove the frozen copy completely, see [Uninstall](#uninstall).

</details>

<details>
<summary><b>Can I play multiplayer with friends?</b></summary>

<br>

Not with `-nosteam` turned on, because the frozen copy can't connect to Steam servers. Everyone would need the same frozen build and the same mod versions anyway. For multiplayer, use your normal Steam copy.

</details>

<details>
<summary><b>A mod I care about updated. Do I run the kit again?</b></summary>

<br>

No. The frozen copy doesn't need updates, that's the point. Running the kit again copies whatever is in your Workshop folder now, which would bring in the updated version. Only rerun it if you want that.

</details>

<details>
<summary><b>Do I need to keep Steam running?</b></summary>

<br>

No. With `-nosteam`, the frozen copy doesn't use Steam at all, and that's the setting you want. Without `-nosteam` it connects to Steam, but then it loads your Workshop mods instead of your frozen ones.

</details>

<details>
<summary><b>Does this break any rules?</b></summary>

<br>

Not as far as we know. The old build is downloaded through Steam's own console, from your own copy of the game, the same kind of rollback players have used for years. What you must not do is share game files or other people's mods.

</details>

## Glossary

| Word | What it means |
|---|---|
| **Build** | A version of the game, like `42.22.2`. It's shown in a corner of the main menu. |
| **Workshop** | Steam's mod library. Subscribing to a mod there downloads it and keeps it updated automatically. |
| **Depot** | The package of game files Steam downloads. Project Zomboid's Windows depot is number `108604`. |
| **Manifest ID** | A long number that points to one exact version of a depot. You copy it from SteamDB. |
| **Steam console** | A hidden Steam tab for typing commands. It opens with `steam://open/console`. |
| **User folder** | `C:\Users\<you>\Zomboid`, where the game keeps your saves, settings, mod lists and logs. The frozen copy gets its own, such as `Zomboid_42.22.2`. |
| **ZombieBuddy** | A helper mod that lets Java mods, such as Project Viewpoint, run. |
| **Java mod** | A mod that changes the game's core code. More powerful than normal mods, so only use ones you trust. |
| **Launch options** | Extra settings added when starting the game, like `-nosteam`. |

## Troubleshooting

<details>
<summary><b>The game crashes silently with nothing in console.txt</b></summary>

<br>

Look for a file named `hs_err_pid*.log` in your game folder. If it mentions running out of memory, run the kit again and choose more memory, or edit the `-Xmx` value in `ProjectZomboid64.json`.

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

1. Delete the two desktop shortcuts and the *How to launch* text file on your desktop.
2. Delete the `Zomboid_<name>` folder in your user folder. Back up any saves you want to keep first.
3. Delete your game folder (for example `C:\Users\<you>\Games\PZ_42.22.2`), and the original download in `Steam\steamapps\content\app_108600\depot_108604` if it's still there.

Your normal `Zomboid` folder and Steam install were never changed, so there's nothing else to undo.

---

## Disclaimer and license

PZ Freeze Kit is provided as is, with no warranty. Use it at your own risk. It's designed to only copy files and never delete them, but back up anything you care about first.

The kit is released under the [MIT License](LICENSE). Project Zomboid, its game files and every mod belong to their owners. The kit doesn't include or distribute any of them.

<sub>Not affiliated with The Indie Stone, Valve or any mod author. Project Zomboid is a trademark of The Indie Stone.</sub>
