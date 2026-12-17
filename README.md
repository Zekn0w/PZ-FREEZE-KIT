# PZ Freeze Kit
Keep Project Zomboid on an older build, with your mods frozen exactly as they are.

## What It Does
Steam updates the game and your Workshop mods on its own. This kit sets up a second copy of the game on an older build. That copy gets its own settings folder and its own local copies of your mods, so Steam updates can't change it. Your normal Steam copy keeps updating like usual.

## Is It Safe?
- The script never downloads anything and never connects to the internet.
- It never deletes or moves your files. It only copies them.
- Your normal Zomboid folder and your Steam install are never changed.
- It edits two files in the old-build folder (ProjectZomboid64.json and steam_appid.txt). It backs up ProjectZomboid64.json first, as ProjectZomboid64.json.freezekit-backup.
- It shows you the full plan and asks before it changes anything.
- It's plain text. Right-click PZ_Freeze_Kit.cmd and open it in Notepad to read every line before you run it.
- Only use a copy you got from someone you trust, and read it first. Never run a version someone changed without checking it.
- Get the old build only from Steam itself (step 1). Skip any website that offers game files or manifest downloads.


## Step 1. Download The Old Build (from Steam, about 10 minutes)
1. Go to steamdb.info/depot/108604/manifests/ (the Windows depot for Project Zomboid).
2. Find the build you want. Use the newest row dated before the update you want to avoid. Skip rows marked pre-release.
3. Copy that row's long number. That's the manifest ID.
4. Press Windows key + R, type steam://open/console and press Enter. Steam opens a Console tab.
5. Type this, with your manifest ID at the end, and press Enter:
    download_depot 108600 108604 YOUR_MANIFEST_ID
6. Wait for "Depot download complete". It saves to:
    Steam\steamapps\content\app_108600\depot_108604


## Step 2. Run The Kit
1. Close Project Zomboid.
2. Double-click PZ_Freeze_Kit.cmd and say yes to the administrator prompt.
   If Windows says "Windows protected your PC", click More info, then Run anyway.
3. Answer the questions. Pressing Enter takes the suggested answer in [brackets].
   - Name: a label for this copy, like 42.22.2. Your frozen folder becomes Zomboid_42.22.2.
   - Memory: how much RAM the game may use. The suggestion is half your RAM, up to 16 GB.
     Big modpacks crash at the default 3 GB.
   - ZombieBuddy: say yes if you use Java mods like Viewpoint.
   - Copy mods: say yes. This is what protects them from Workshop updates.
   - Start without Steam: say yes to be safe. See NOTES.
4. Check the plan it shows and type y to go ahead. The mod copy can take a while.


## Step 3. First Launch
1. Use the new desktop shortcut "Project Zomboid <your name>".
   Don't double-click the exe directly. The shortcut is what points it at the frozen folder.
2. Check the build number on the main menu.
3. Open the Mods menu once. If the game turned off any mod, turn it back on, and in your save's mod list too.
4. If ZombieBuddy asks you to approve Java mods, hold Shift while launching and approve them.


## Step 4 (Optional). Add It To Your Steam Library
1. In Steam: Games menu > Add a Non-Steam Game to My Library > Browse.
2. Pick ProjectZomboid64.exe in the old-build folder.
3. Right-click the new entry > Properties.
   - Launch Options: paste the line the kit printed at the end, for example
    -cachedir="C:\Users\YOU\Zomboid_42.22.2" -nosteam
   - Start In: the old-build folder.


## Notes
- Saves: your saves are copied once. After that, each copy has its own saves.
- -nosteam: the frozen copy runs without Steam, so the Workshop can't slip in newer mods. It also means no Steam servers, invites or achievements in that copy. Without -nosteam it connects to Steam, and local copies should still be preferred over Workshop ones. Test that on your setup before relying on it.
- Logs: the frozen copy writes its logs (console.txt) into the frozen folder, not your normal Zomboid folder.
- Renamed folders: if two Workshop items used the same mod folder name, the second is copied as FolderName_WorkshopID. The game finds mods by their ID, so this is fine. Details are in FreezeKit_log.txt.
- Run it again: it's safe to rerun. It never overwrites newer files in the frozen folder.


## Troubleshooting: "Could not find JavaModZBS on Steam profile"
Which mod: so far this has only happened with Project Viewpoint (Workshop 3809306528). If a different mod shows this error, don't assume it's the same issue. Check that mod's page or ask its author first.
Symptom: the game crashes at the main menu, or Viewpoint doesn't load. In console.txt, ZombieBuddy says "ZBS verification invalid" and "Could not find JavaModZBS ... on Steam profile", then "Excluded" for that mod.
Cause: Java mod authors sign their mods, and ZombieBuddy checks that signature against a key on the author's Steam profile. If the author removes or changes that key, ZombieBuddy can't confirm the mod is really theirs, so it blocks it. Other mods that need it can then crash the game. This is on the author's side, not yours.
If the message says "HTTP 429" instead, Steam is just rate-limiting the check. Wait 10 to 15 minutes and launch again.

Safe fix: wait for the author to put the key back, and check the mod's Workshop page or Discord. To play in the meantime, turn off the mods that depend on the blocked one.

Workaround (use with care, Viewpoint only): some players delete Viewpoint's ZBS signature file from the mod's folder (your frozen mods folder, or the Workshop folder). With no signature to check, ZombieBuddy loads the mod again.
**WARNING:** this switches off the one check that catches tampered or fake Java mods. Java mods have full access to your PC. Only do this for a mod you got from its original Workshop page and fully trust. Never do it for a mod from a reupload, a zip someone sent you, or an unknown source. The kit only copies the Viewpoint you already have from the Workshop, so if yours came from a reupload, the frozen copy is that reupload too. Steam may put the file back when the mod updates.


## To Undo
- Delete the two desktop shortcuts.
- Delete the Zomboid_<name> folder in your user folder. Back up any saves you want first.
- Delete the old-build folder (Steam\steamapps\content\app_108600\depot_108604).
Your normal Zomboid folder and Steam copy were never changed, so there's nothing else to undo.
