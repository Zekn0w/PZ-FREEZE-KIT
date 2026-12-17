# PZ Freeze Kit
# https://github.com/Zekn0w/PZ-FREEZE-KIT
# Start this with Run_PZ_Freeze_Kit.cmd (it runs this file with PowerShell).

# =====================================================================
#  PZ Freeze Kit  -  keep a Project Zomboid build and its mods exactly as they are
#
#  Safety:
#   - Never connects to the internet itself. The optional download helper
#     only opens the SteamDB page in your browser and Steam's console, and
#     you paste the download command into Steam yourself.
#   - Doesn't need administrator rights.
#   - Never deletes or moves your files. It only copies.
#   - Your normal Zomboid folder and your Steam install are never changed.
#   - It copies the old build into a game folder you choose and only edits
#     files in that copy. ProjectZomboid64.json is backed up there first.
#   - Shows the full plan and asks before it changes anything.
#   - Writes everything it did to FreezeKit_log.txt in the frozen folder,
#     and a 'How to launch' text file to your desktop.
#  Start it with Run_PZ_Freeze_Kit.cmd. Read README.md first.
# =====================================================================

$ErrorActionPreference = 'Stop'

$script:LogLines = New-Object System.Collections.Generic.List[string]
function Log($m)  { $script:LogLines.Add("$(Get-Date -Format 'HH:mm:ss')  $m") }
function Done($m) { Write-Host "  [OK] $m" -ForegroundColor Green; Log "OK   $m" }
function Warn($m) { Write-Host "  [..] $m" -ForegroundColor Yellow; Log "NOTE $m" }
function Fail($m) { Write-Host "  [!!] $m" -ForegroundColor Red; Log "FAIL $m" }
function Ask($q, $default) {
    $a = Read-Host "$q [$default]"
    if ([string]::IsNullOrWhiteSpace($a)) { return $default } else { return $a.Trim().Trim('"') }
}
function YesNo($q, $default) {
    $a = Ask "$q (y/n)" $default
    return ($a -match '^(y|yes)$')
}
function Get-FolderSize($p) {
    if (-not (Test-Path -LiteralPath $p)) { return 0 }
    $s = (Get-ChildItem -LiteralPath $p -Recurse -File -Force -ErrorAction SilentlyContinue | Measure-Object -Property Length -Sum).Sum
    if ($s) { return [int64]$s } else { return 0 }
}
function Copy-Tree($from, $to, $extra) {
    $rc = @($from, $to, '/E', '/XO', '/R:1', '/W:1', '/MT:16', '/NFL', '/NDL', '/NJH', '/NJS', '/NP') + $extra
    & robocopy @rc | Out-Null
    if ($LASTEXITCODE -ge 8) { throw "Copy failed from $from (robocopy code $LASTEXITCODE)" }
}

# Mod IDs declared in a mod folder's mod.info files (B41 and B42 layouts).
function Get-ModIds($folder) {
    $ids = @()
    foreach ($info in Get-ChildItem -LiteralPath $folder -Recurse -Filter 'mod.info' -File -ErrorAction SilentlyContinue) {
        foreach ($line in [IO.File]::ReadAllLines($info.FullName)) {
            if ($line -match '^\s*id\s*=\s*\\?(.+?)\s*$') { $ids += $Matches[1] }
        }
    }
    return @($ids | Select-Object -Unique)
}

# Decide what to copy from the Workshop folder, without copying anything yet.
#  copy   - normal mod folder
#  rename - a DIFFERENT mod uses the same folder name, so it gets FolderName_WorkshopID
#  skip   - the SAME mod (same mod IDs) was already taken from another Workshop item
# Workshop items are read oldest first (lowest Workshop ID), so the original upload wins.
function Get-ModCopyPlan($wsSrc) {
    $order = { $n = 0L; if ([int64]::TryParse($_.Name, [ref]$n)) { $n } else { [int64]::MaxValue } }
    $items = Get-ChildItem -LiteralPath $wsSrc -Directory | Sort-Object -Property @{ Expression = $order }, Name
    $usedFolders = @{}
    $haveIds = @{}
    $plan = New-Object System.Collections.Generic.List[object]
    foreach ($item in $items) {
        $inner = Join-Path $item.FullName 'mods'
        if (-not (Test-Path -LiteralPath $inner)) { continue }
        foreach ($mod in (Get-ChildItem -LiteralPath $inner -Directory | Sort-Object Name)) {
            $ids = @(Get-ModIds $mod.FullName)
            $newIds = @($ids | Where-Object { -not $haveIds.ContainsKey($_.ToLower()) })
            if ($ids.Count -gt 0 -and $newIds.Count -eq 0) {
                $keptAs = @($ids | ForEach-Object { $haveIds[$_.ToLower()] } | Select-Object -Unique) -join ', '
                $plan.Add([pscustomobject]@{ Action = 'skip'; Src = $mod.FullName; Name = $mod.Name; Item = $item.Name; Folder = $null; Ids = $ids; Note = "same mod ID as $keptAs" })
                continue
            }
            $folder = $mod.Name; $action = 'copy'
            if ($usedFolders.ContainsKey($folder.ToLower())) { $folder = "$($mod.Name)_$($item.Name)"; $action = 'rename' }
            $usedFolders[$folder.ToLower()] = $true
            $dupIds = @($ids | Where-Object { $haveIds.ContainsKey($_.ToLower()) })
            foreach ($id in $ids) { if (-not $haveIds.ContainsKey($id.ToLower())) { $haveIds[$id.ToLower()] = "$folder (Workshop $($item.Name))" } }
            $note = ''
            if ($dupIds.Count) { $note = "also contains mod IDs already copied: $($dupIds -join ', ')" }
            $plan.Add([pscustomobject]@{ Action = $action; Src = $mod.FullName; Name = $mod.Name; Item = $item.Name; Folder = $folder; Ids = $ids; Note = $note })
        }
    }
    return $plan
}

$frozen = $null
try {
    Write-Host ""
    Write-Host "=== PZ Freeze Kit ===" -ForegroundColor Cyan
    Write-Host ""

    if (Get-Process -Name 'ProjectZomboid64' -ErrorAction SilentlyContinue) { throw "Project Zomboid is running. Close it, then run this again." }

    # ---- Find Steam and the downloaded old build ----
    $steam = $null
    try { $steam = (Get-ItemProperty 'HKCU:\Software\Valve\Steam' -ErrorAction Stop).SteamPath -replace '/', '\' } catch {}
    if (-not $steam -or -not (Test-Path -LiteralPath $steam)) { $steam = 'C:\Program Files (x86)\Steam' }

    $src = Join-Path $steam 'steamapps\content\app_108600\depot_108604'
    if (-not (Test-Path -LiteralPath (Join-Path $src 'ProjectZomboid64.exe'))) {
        Write-Host "The old build was not found in the usual place:"
        Write-Host "  $src"
        Write-Host ""
        if (YesNo "Do you want help downloading the old build from Steam now?" 'y') {
            Write-Host ""
            Write-Host "Opening the SteamDB build list in your browser and Steam's console..." -ForegroundColor Cyan
            Start-Process 'https://steamdb.info/depot/108604/manifests/'
            Start-Process 'steam://open/console'
            Write-Host "On the SteamDB page, find the newest row dated BEFORE the update you want to avoid."
            Write-Host "Skip rows marked pre-release. Copy that row's long number (the manifest ID)."
            Write-Host "README.md, Step 1 explains how to pick the right one."
            $manifest = ''
            while ($manifest -notmatch '^\d{15,20}$') {
                $manifest = (Ask "Paste the manifest ID" '').Trim()
                if ($manifest -notmatch '^\d{15,20}$') { Write-Host "  That doesn't look like a manifest ID. It should be a long number with only digits." -ForegroundColor Yellow }
            }
            $cmd = "download_depot 108600 108604 $manifest"
            Set-Clipboard -Value $cmd
            Write-Host ""
            Write-Host "This command is now copied to your clipboard:" -ForegroundColor Cyan
            Write-Host "  $cmd" -ForegroundColor White
            Write-Host "In Steam's Console tab, paste it (Ctrl+V) and press Enter."
            Write-Host "Wait until Steam says 'Depot download complete'. It can take 10 minutes or more."
            Read-Host "When it's complete, press Enter here to continue" | Out-Null
        }
        if (-not (Test-Path -LiteralPath (Join-Path $src 'ProjectZomboid64.exe'))) {
            Write-Host "Still not found in the usual place. If Steam saved it somewhere else, paste that folder."
            $src = Ask "Paste the folder that contains ProjectZomboid64.exe for the old build" ''
            if (-not $src -or -not (Test-Path -LiteralPath (Join-Path $src 'ProjectZomboid64.exe'))) { throw "ProjectZomboid64.exe not found in that folder." }
        }
        Done "Old build found: $src"
    }
    $normalInstall = Join-Path $steam 'steamapps\common\ProjectZomboid'
    if ((Resolve-Path -LiteralPath $src).Path.TrimEnd('\') -ieq $normalInstall.TrimEnd('\')) {
        throw "That is your normal Steam install, which Steam keeps updating. Point this at the downloaded old build instead."
    }

    $userSrc  = Join-Path $env:USERPROFILE 'Zomboid'
    $wsSrc    = Join-Path $steam 'steamapps\workshop\content\108600'
    $zbLibs   = Join-Path $wsSrc '3619862853\mods\ZombieBuddy\libs'
    if (-not (Test-Path -LiteralPath $userSrc)) { throw "Your Zomboid user folder was not found: $userSrc" }
    if (-not (Test-Path -LiteralPath (Join-Path $src 'ProjectZomboid64.json'))) { throw "ProjectZomboid64.json not found in $src" }

    # ---- Questions ----
    $label = Ask "Name for this frozen copy (letters, numbers, dots)" '42.22.2'
    $label = ($label -replace '[^A-Za-z0-9._-]', '')
    if (-not $label) { $label = 'frozen' }
    $frozen = Join-Path $env:USERPROFILE "Zomboid_$label"

    # ---- Where the frozen game files go ----
    Write-Host ""
    Write-Host "The old build gets copied into its own game folder, which the kit creates for you."
    Write-Host "Press Enter to use the suggested folder, or type a different one."
    $suggestDir = Join-Path $env:USERPROFILE "Games\PZ_$label"
    $srcFull = (Resolve-Path -LiteralPath $src).Path.TrimEnd('\')
    $blocked = @($env:ProgramFiles, ${env:ProgramFiles(x86)}, $steam) | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\') }
    $synced  = @($env:OneDrive, $env:OneDriveConsumer, $env:OneDriveCommercial) | Where-Object { $_ } | ForEach-Object { $_.TrimEnd('\') }
    $gameDir = $null; $copyBuild = $true
    while (-not $gameDir) {
        $cand = Ask "Game folder" $suggestDir
        try { $cand = [IO.Path]::GetFullPath($cand).TrimEnd('\') } catch { Write-Host "  That isn't a valid folder path." -ForegroundColor Yellow; continue }
        if ($cand -ieq $srcFull) { $gameDir = $cand; $copyBuild = $false; continue }
        if ($blocked | Where-Object { $cand -ieq $_ -or $cand.StartsWith($_ + '\', [StringComparison]::OrdinalIgnoreCase) }) {
            Write-Host "  Pick a folder outside Program Files and Steam's folder." -ForegroundColor Yellow; continue
        }
        if (($synced | Where-Object { $cand -ieq $_ -or $cand.StartsWith($_ + '\', [StringComparison]::OrdinalIgnoreCase) }) -or $cand -match '\\OneDrive( - [^\\]+)?(\\|$)') {
            Write-Host "  That folder is inside OneDrive, which would upload gigabytes of game files. Pick another." -ForegroundColor Yellow; continue
        }
        if (Test-Path -LiteralPath $cand) {
            if (Test-Path -LiteralPath (Join-Path $cand 'ProjectZomboid64.exe')) {
                if (YesNo "That folder already has a game build. Use it as it is, without copying?" 'y') { $gameDir = $cand; $copyBuild = $false }
                continue
            }
            if (Get-ChildItem -LiteralPath $cand -Force | Select-Object -First 1) {
                Write-Host "  That folder isn't empty. Pick a new or empty folder." -ForegroundColor Yellow; continue
            }
        }
        $gameDir = $cand
    }

    $ramGB = [math]::Floor((Get-CimInstance Win32_ComputerSystem).TotalPhysicalMemory / 1GB)
    $suggest = [math]::Max(4, [math]::Min(16, [math]::Floor($ramGB / 2)))
    $memGB = 0
    while ($memGB -lt 2 -or $memGB -gt [math]::Max(2, $ramGB - 4)) {
        $memGB = [int](Ask "Game memory in GB (your PC has $ramGB GB)" "$suggest")
    }

    $hasZB = Test-Path -LiteralPath (Join-Path $zbLibs 'ZombieBuddy.jar')
    $useZB = $false
    if ($hasZB) { $useZB = YesNo "ZombieBuddy found. Set it up in the old build (needed for Java mods like Viewpoint)?" 'y' }
    else {
        Write-Host "ZombieBuddy was not found in your Workshop folder, so it will be skipped." -ForegroundColor Yellow
        Write-Host "If you use Java mods like Viewpoint, subscribe to ZombieBuddy on the Workshop and install it" -ForegroundColor Yellow
        Write-Host "by following its own guide on GitHub first (see README.md, Requirements), then run this kit again." -ForegroundColor Yellow
        if (-not (YesNo "Continue without ZombieBuddy?" 'n')) { Write-Host "Stopped. Nothing was changed."; return }
    }

    Write-Host ""
    Write-Host "Note: mods are frozen exactly as they are in your Workshop folder right now." -ForegroundColor Yellow
    Write-Host "If Steam already updated some of them for a newer build, those newer versions are what get frozen." -ForegroundColor Yellow
    $copyMods  = YesNo "Copy all your Workshop mods in as local mods, so Steam updates can't change them?" 'y'
    Write-Host ""
    Write-Host "Starting without Steam (-nosteam) is what makes the game use your frozen mods." -ForegroundColor Yellow
    Write-Host "With Steam connected, it loads your Workshop mods instead, even if frozen copies exist." -ForegroundColor Yellow
    $noSteam   = YesNo "Start without Steam (-nosteam)? Recommended. No Steam servers in this copy." 'y'

    # ---- Space check ----
    Write-Host ""
    Write-Host "Measuring size (this can take a minute)..."
    $need = Get-FolderSize $userSrc
    if ($copyMods) { $need += Get-FolderSize $wsSrc }
    $buildSize = 0
    if ($copyBuild) { $buildSize = Get-FolderSize $src }
    $drv = (Get-Item -LiteralPath $env:USERPROFILE).PSDrive.Name
    $gameDrv = ([IO.Path]::GetPathRoot($gameDir)).Substring(0,1)
    $needByDrive = @{}
    $needByDrive[$drv] = $need
    if ($needByDrive.ContainsKey($gameDrv)) { $needByDrive[$gameDrv] += $buildSize } else { $needByDrive[$gameDrv] = $buildSize }
    foreach ($d in @($needByDrive.Keys)) {
        $pd = Get-PSDrive -Name $d -ErrorAction SilentlyContinue
        if (-not $pd) { throw "Drive ${d}: was not found." }
        if ($needByDrive[$d] -gt ($pd.Free - 2GB)) { throw ("Not enough free space on {0}: needs about {1} GB, {2} GB free." -f $d, [math]::Round($needByDrive[$d]/1GB,1), [math]::Round($pd.Free/1GB,1)) }
    }
    $need += $buildSize
    $free = (Get-PSDrive $drv).Free

    # ---- Plan ----
    $launchArgs = "-cachedir=`"$frozen`""
    if ($noSteam) { $launchArgs += ' -nosteam' }
    Write-Host ""
    Write-Host "Here is the plan:" -ForegroundColor Cyan
    if ($copyBuild) { Write-Host "  Game folder:        $gameDir  (created, old build copied in from $src)" }
    else            { Write-Host "  Game folder:        $gameDir  (already has the old build, used as it is)" }
    Write-Host "  Frozen user folder: $frozen  (copy of your Zomboid folder: settings, mod lists, saves)"
    if ($copyMods) { Write-Host "  Workshop mods:      copied into $frozen\mods" }
    if ($useZB)    { Write-Host "  ZombieBuddy:        zbNative.dll + ZombieBuddy.jar copied, launch setting added" }
    Write-Host "  Memory:             $memGB GB (-Xmx$($memGB * 1024)m)"
    Write-Host "  Also:               steam_appid.txt, desktop shortcuts 'Project Zomboid $label' and '(debug)', and a 'How to launch' text file"
    Write-Host "  Launch options:     $launchArgs"
    Write-Host ("  Space needed:       about {0} GB in total" -f [math]::Round($need/1GB,1))
    Write-Host "  Nothing is deleted. Your normal Zomboid folder and Steam install are not touched."
    Write-Host ""
    if (-not (YesNo "Go ahead?" 'n')) { Write-Host "Cancelled. Nothing was changed."; return }
    Write-Host ""
    Log "Source build: $src"; Log "Game folder: $gameDir"; Log "Frozen: $frozen"; Log "Args: $launchArgs"

    # ---- 0. Game folder ----
    if ($copyBuild) {
        Write-Host "Copying the old build into $gameDir ..."
        New-Item -ItemType Directory -Force -Path $gameDir | Out-Null
        Copy-Tree $src $gameDir @()
        Done "Old build copied to $gameDir"
    }
    $depot = $gameDir
    $jsonPath = Join-Path $depot 'ProjectZomboid64.json'

    # ---- 1. Game settings file (backup first) ----
    $bak = "$jsonPath.freezekit-backup"
    if (-not (Test-Path -LiteralPath $bak)) { Copy-Item -LiteralPath $jsonPath -Destination $bak; Done "Backed up ProjectZomboid64.json" }
    $text = [IO.File]::ReadAllText($jsonPath)
    if ($text -match '-Xmx\d+[mMgG]') {
        $text = [regex]::Replace($text, '-Xmx\d+[mMgG]', "-Xmx$($memGB * 1024)m")
        Done "Memory set to $memGB GB"
    } else { Warn "No memory setting found in ProjectZomboid64.json, left as is" }
    if ($useZB -and $text -notmatch '-agentlib:zbNative') {
        $m = [regex]::Match($text, '"vmArgs"\s*:\s*\[')
        if (-not $m.Success) { throw "Could not find vmArgs in ProjectZomboid64.json" }
        $after = $text.Substring($m.Index + $m.Length)
        $entry = if ($after.TrimStart().StartsWith(']')) { "`r`n        `"-agentlib:zbNative`"" } else { "`r`n        `"-agentlib:zbNative`"," }
        $text = $text.Substring(0, $m.Index + $m.Length) + $entry + $after
        Done "ZombieBuddy launch setting added"
    }
    [IO.File]::WriteAllText($jsonPath, $text, (New-Object Text.UTF8Encoding $false))

    # ---- 2. ZombieBuddy files ----
    if ($useZB) {
        foreach ($f in 'zbNative.dll', 'ZombieBuddy.jar') {
            Copy-Item -LiteralPath (Join-Path $zbLibs $f) -Destination $depot -Force
            Done "Copied $f"
        }
    }

    # ---- 3. steam_appid.txt ----
    [IO.File]::WriteAllText((Join-Path $depot 'steam_appid.txt'), '108600', (New-Object Text.ASCIIEncoding))
    Done "steam_appid.txt created"

    # ---- 4. Frozen user folder ----
    Write-Host "Copying your Zomboid folder..."
    Copy-Tree $userSrc $frozen @('/XD', (Join-Path $userSrc 'Logs'))
    Done "Settings, mod lists and saves copied"

    # ---- 5. Workshop mods as local mods ----
    if ($copyMods) {
        Write-Host "Copying Workshop mods... (big copy, let it run)"
        $modsDst = Join-Path $frozen 'mods'
        New-Item -ItemType Directory -Force -Path $modsDst | Out-Null
        $plan = Get-ModCopyPlan $wsSrc
        $count = 0
        foreach ($p in $plan) {
            if ($p.Action -eq 'skip') { continue }
            Copy-Tree $p.Src (Join-Path $modsDst $p.Folder) @()
            $count++
        }
        Done "$count mod folders copied"
        $renamedList = @($plan | Where-Object { $_.Action -eq 'rename' })
        $skippedList = @($plan | Where-Object { $_.Action -eq 'skip' })
        $partialList = @($plan | Where-Object { $_.Action -ne 'skip' -and $_.Note })
        foreach ($r in $renamedList) { Log "RENAMED $($r.Name) (Workshop $($r.Item)) copied as $($r.Folder): a different mod uses the same folder name" }
        foreach ($k in $skippedList) { Log "SKIPPED $($k.Name) (Workshop $($k.Item)): $($k.Note)" }
        foreach ($q in $partialList) { Log "CHECK   $($q.Folder) (Workshop $($q.Item)): $($q.Note)" }
        if ($renamedList.Count) { Warn "$($renamedList.Count) different mods shared a folder name and were copied under a new name (see the log)" }
        if ($skippedList.Count) { Done "$($skippedList.Count) duplicate copies of the same mod were skipped, so each mod is in your frozen folder once (see the log)" }
        if ($partialList.Count) { Warn "$($partialList.Count) mod folders contain a mod ID that is also in another folder. Check the log if one of them misbehaves." }

        # Leftover duplicates from an earlier kit version (never deleted, only reported)
        foreach ($k in $skippedList) {
            $old = Join-Path $modsDst "$($k.Name)_$($k.Item)"
            if (Test-Path -LiteralPath $old) {
                Warn "Leftover duplicate from an earlier run: $old  (the same mod is already in your frozen folder, you can delete this folder)"
            }
        }
    }

    # ---- 6. Shortcuts ----
    $exe = Join-Path $depot 'ProjectZomboid64.exe'
    $desktop = [Environment]::GetFolderPath('Desktop')
    $shell = New-Object -ComObject WScript.Shell
    foreach ($s in @(@{Name="Project Zomboid $label"; Args=$launchArgs}, @{Name="Project Zomboid $label (debug)"; Args="$launchArgs -debug"})) {
        $lnk = $shell.CreateShortcut((Join-Path $desktop ($s.Name + '.lnk')))
        $lnk.TargetPath = $exe; $lnk.Arguments = $s.Args; $lnk.WorkingDirectory = $depot; $lnk.IconLocation = "$exe,0"
        $lnk.Save()
        Done "Desktop shortcut: $($s.Name)"
    }

    # ---- 7. "How to launch" guide on the desktop ----
    $guide = @(
        "PROJECT ZOMBOID $label - HOW TO LAUNCH",
        "Made by PZ Freeze Kit on $(Get-Date -Format 'yyyy-MM-dd HH:mm')",
        "",
        "TO PLAY",
        "  Double-click the 'Project Zomboid $label' shortcut on your desktop.",
        "  Use 'Project Zomboid $label (debug)' only if you want debug mode.",
        "  Don't start it from ProjectZomboid64.exe directly. Only the shortcuts use your frozen folder.",
        "  Your normal game still starts from Steam like always.",
        "",
        "FIRST LAUNCH",
        "  - Check the build number in a corner of the main menu.",
        "  - Open the Mods menu once and turn back on any mod that got switched off (in your save's mod list too).",
        "  - If you use ZombieBuddy, approve only Java mods you trust.",
        "",
        "YOUR FOLDERS",
        "  Frozen settings, saves and mods:  $frozen",
        "  Old game build:                   $depot",
        "  Logs (console.txt):               $frozen",
        "",
        "TO ADD IT TO YOUR STEAM LIBRARY",
        "  Steam > Games > Add a Non-Steam Game > Browse > $exe",
        "  Then Properties > Launch Options, paste:",
        "    $launchArgs",
        "  And set Start In to:",
        "    $depot",
        "",
        "TO UNDO",
        "  Delete the two desktop shortcuts, the folder $frozen (back up saves first),",
        "  and the folder $depot. Your normal game was never changed.",
        "",
        "Help and full guide: https://github.com/Zekn0w/PZ-FREEZE-KIT"
    )
    $guidePath = Join-Path $desktop "How to launch Project Zomboid $label.txt"
    [IO.File]::WriteAllLines($guidePath, [string[]]$guide)
    Done "Desktop guide: How to launch Project Zomboid $label.txt"

    Write-Host ""
    Write-Host "All done." -ForegroundColor Cyan
    Write-Host "Launch with the 'Project Zomboid $label' shortcut. The main menu should show the old build number."
    Write-Host "To add it to your Steam library, see README.md, Step 4. Launch options to paste:"
    Write-Host "  $launchArgs" -ForegroundColor White
    Write-Host "The first launch may turn off any mod it couldn't find. Re-check your mod list once."
    if ($copyBuild) {
        Write-Host ""
        Write-Host "The original download is no longer needed:" -ForegroundColor Cyan
        Write-Host "  $src"
        Write-Host ("You can delete that folder yourself to free about {0} GB. The kit won't delete it for you." -f [math]::Round($buildSize/1GB,1))
    }
}
catch {
    Write-Host ""
    Fail $_.Exception.Message
    Write-Host "Nothing after this step was changed." -ForegroundColor Yellow
}
finally {
    if ($frozen -and (Test-Path -LiteralPath $frozen) -and $script:LogLines.Count) {
        $lp = Join-Path $frozen 'FreezeKit_log.txt'
        [IO.File]::AppendAllLines($lp, [string[]]$script:LogLines)
        Write-Host "Log saved: $lp"
    }
    Write-Host ""
    Read-Host "Press Enter to close" | Out-Null
}

