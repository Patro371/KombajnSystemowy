Add-Type -AssemblyName System.Windows.Forms
Add-Type -AssemblyName System.Drawing
Add-Type -AssemblyName Microsoft.VisualBasic

# --- TWORZENIE GŁÓWNEGO OKNA ---
$window = New-Object System.Windows.Forms.Form
$window.Text = "Kombajn Systemowy v3.5 - Pełna Wersja Kafelkowa"
$window.Size = New-Object System.Drawing.Size(660, 890)
$window.StartPosition = "CenterScreen"
$window.BackColor = [System.Drawing.Color]::FromArgb(30, 30, 30)
$window.AutoScroll = $true

# --- FUNKCJA TWORZENIA PRZYCISKÓW ---
function Add-TileButton ($text, $x, $y, $w, $h, $color, $scriptBlock) {
    $btn = New-Object System.Windows.Forms.Button
    $btn.Text = $text
    $btn.Location = New-Object System.Drawing.Point($x, $y)
    $btn.Size = New-Object System.Drawing.Size($w, $h)
    $btn.BackColor = $color
    $btn.ForeColor = [System.Drawing.Color]::White
    $btn.FlatStyle = "Flat"
    $btn.Font = New-Object System.Drawing.Font("Segoe UI", 8.5, [System.Drawing.FontStyle]::Bold)
    if ($scriptBlock) {
        $btn.Add_Click($scriptBlock)
    }
    [void]$window.Controls.Add($btn)
}

# --- FUNKCJA NAGŁÓWKÓW ---
function Add-Header ($text, $x, $y) {
    $lbl = New-Object System.Windows.Forms.Label
    $lbl.Text = $text
    $lbl.Location = New-Object System.Drawing.Point($x, $y)
    $lbl.AutoSize = $true
    $lbl.ForeColor = [System.Drawing.Color]::Gold
    $lbl.Font = New-Object System.Drawing.Font("Segoe UI", 10, [System.Drawing.FontStyle]::Bold)
    [void]$window.Controls.Add($lbl)
}

# Tytuł Główny
$mainTitle = New-Object System.Windows.Forms.Label
$mainTitle.Text = "PANELE STEROWANIA SYSTEMEM"
$mainTitle.Location = New-Object System.Drawing.Point(180, 15)
$mainTitle.AutoSize = $true
$mainTitle.ForeColor = [System.Drawing.Color]::White
$mainTitle.Font = New-Object System.Drawing.Font("Segoe UI", 14, [System.Drawing.FontStyle]::Bold)
[void]$window.Controls.Add($mainTitle)


# === SEKCJA 1: AUTOMATYCZNE WYŁĄCZANIE ===
Add-Header "AUTOMATYCZNE WYLACZANIE SYSTEMU" 30 55
Add-TileButton "[1] Wylacz za 1 Std" 30 80 135 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) { shutdown /s /t 3600 }
Add-TileButton "[2] Wylacz za 2 Std" 175 80 135 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) { shutdown /s /t 7200 }
Add-TileButton "[3] Wylacz za 3 Std" 320 80 135 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) { shutdown /s /t 10800 }
Add-TileButton "[4] Wlasny Czas" 465 80 135 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) { 
    $min = [Microsoft.VisualBasic.Interaction]::InputBox("Wpisz czas w minutach:", "Wylaczanie", "60")
    if ($min) { shutdown /s /t ([int]$min * 60) }
}
Add-TileButton "ANULUJ WYLACZANIE" 30 122 570 30 ([System.Drawing.Color]::FromArgb(0, 150, 100)) { shutdown /a }


# === SEKCJA 2: KONSERWACJA, DIAGNOSTYKA I NAPRAWA ===
Add-Header "KONSERWACJA, DIAGNOSTYKA I NAPRAWA SYSTEMU" 30 165
Add-TileButton "[05] Czyszczenie TEMP" 30 190 183 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) { 
    Start-Process cmd -ArgumentList "/k del /q /f /s %TEMP%\* & pause"
}
Add-TileButton "[11] Naprawa SFC /Scannow" 223 190 183 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) { 
    Start-Process cmd -ArgumentList "/k sfc /scannow & pause" -Verb RunAs
}
Add-TileButton "[12] Reset Sieci / DNS" 417 190 183 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) { 
    Start-Process cmd -ArgumentList "/k ipconfig /flushdns & netsh winsock reset & pause" -Verb RunAs
}

Add-TileButton "[13] Win Update + Wylacz PC" 30 232 183 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process cmd -ArgumentList "/k USOClient StartInteractiveScan & shutdown /s /t 300" -Verb RunAs
}
Add-TileButton "[14] Oczyszczanie Dysku" 223 232 183 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process cmd -ArgumentList "/k cleanmgr /sagerun:1 & pause"
}
Add-TileButton "[16] Usuniecie Windows.old" 417 232 183 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process cmd -ArgumentList "/k RD /S /Q %SystemDrive%\Windows.old & pause" -Verb RunAs
}

Add-TileButton "[17] Skaner Antywirus MRT" 30 274 278 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process "mrt.exe"
}
Add-TileButton "[18] Reset Powiadomien RAM" 320 274 280 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process cmd -ArgumentList "/c taskkill /f /im explorer.exe & start explorer.exe"
}


# === SEKCJA 3: ZARZĄDZANIE OPROGRAMOWANIEM I MULTIMEDIA ===
Add-Header "ZARZADZANIE OPROGRAMOWANIEM I MULTIMEDIA" 30 322

Add-TileButton "Pobierz 1 Film (MP4)" 30 347 278 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    $rawUrl = [Microsoft.VisualBasic.Interaction]::InputBox("Wklej link do JEDNEGO filmu:", "Pobieranie Wideo", "")
    if (-not [string]::IsNullOrWhiteSpace($rawUrl)) {
        $folder = [Microsoft.VisualBasic.Interaction]::InputBox("Wpisz sciezke zapisu (lub zostaw D:\ aby zapisac w D):", "Folder zapisu", "D:\")
        if (-not [string]::IsNullOrWhiteSpace($folder)) {
            $cleanUrl = $rawUrl.Trim().Trim('"')
            $cmdArgs = "/k yt-dlp --no-playlist -f `"bv*+ba/b`" -P `"$folder`" --cookies cookies.txt `"$cleanUrl`" & pause"
            Start-Process cmd -ArgumentList $cmdArgs
        }
    }
}

Add-TileButton "Pobierz PLAYLISTE (MP4)" 320 347 280 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    $rawUrl = [Microsoft.VisualBasic.Interaction]::InputBox("Wklej link do PLAYLISTY wideo:", "Pobieranie Playlisty Wideo", "")
    if (-not [string]::IsNullOrWhiteSpace($rawUrl)) {
        $folder = [Microsoft.VisualBasic.Interaction]::InputBox("Wpisz sciezke zapisu (lub zostaw D:\ aby zapisac w D):", "Folder zapisu", "D:\")
        if (-not [string]::IsNullOrWhiteSpace($folder)) {
            $cleanUrl = $rawUrl.Trim().Trim('"')
            $cmdArgs = "/k yt-dlp --yes-playlist -f `"bv*+ba/b`" -P `"$folder`" -o `"%(playlist_title)s/%(title)s.%(ext)s`" --cookies cookies.txt `"$cleanUrl`" & pause"
            Start-Process cmd -ArgumentList $cmdArgs
        }
    }
}

Add-TileButton "Pobierz Serial / Sezony (MP4)" 30 389 570 35 ([System.Drawing.Color]::FromArgb(0, 140, 200)) {
    $rawUrl = [Microsoft.VisualBasic.Interaction]::InputBox("Wklej link do serialu / playlisty z sezonami:", "Pobieranie Serialu", "")
    if (-not [string]::IsNullOrWhiteSpace($rawUrl)) {
        $folder = [Microsoft.VisualBasic.Interaction]::InputBox("Wpisz sciezke zapisu (lub zostaw D:\ aby zapisac w D):", "Folder zapisu", "D:\")
        if (-not [string]::IsNullOrWhiteSpace($folder)) {
            $cleanUrl = $rawUrl.Trim().Trim('"')
            $cmdArgs = "/k yt-dlp --yes-playlist --embed-metadata --embed-thumbnail -f `"bv*[ext=mp4]+ba[ext=m4a]/b[ext=mp4] / bv*+ba/b`" -P `"$folder`" -o `"%(title)s/Sezon %(season_number)s/%(title)s - S%(season_number)02dE%(episode_number)02d - %(episode)s.%(ext)s`" --cookies cookies.txt `"$cleanUrl`" & pause"
            Start-Process cmd -ArgumentList $cmdArgs
        }
    }
}

Add-TileButton "Pobierz 1 Utwor (MP3)" 30 431 278 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    $rawUrl = [Microsoft.VisualBasic.Interaction]::InputBox("Wklej link do JEDNEGO utworu:", "Pobieranie MP3", "")
    if (-not [string]::IsNullOrWhiteSpace($rawUrl)) {
        $folder = [Microsoft.VisualBasic.Interaction]::InputBox("Wpisz sciezke zapisu (lub zostaw D:\ aby zapisac w D):", "Folder zapisu", "D:\")
        if (-not [string]::IsNullOrWhiteSpace($folder)) {
            $cleanUrl = $rawUrl.Trim().Trim('"')
            $cmdArgs = "/k yt-dlp --no-playlist -x --audio-format mp3 --write-thumbnail --embed-thumbnail -P `"$folder`" -o `"%(title)s/%(title)s.%(ext)s`" --cookies cookies.txt `"$cleanUrl`" & pause"
            Start-Process cmd -ArgumentList $cmdArgs
        }
    }
}

Add-TileButton "Pobierz PLAYLISTE (MP3)" 320 431 280 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    $rawUrl = [Microsoft.VisualBasic.Interaction]::InputBox("Wklej link do PLAYLISTY MP3:", "Pobieranie Playlisty MP3", "")
    if (-not [string]::IsNullOrWhiteSpace($rawUrl)) {
        $folder = [Microsoft.VisualBasic.Interaction]::InputBox("Wpisz sciezke zapisu (lub zostaw D:\ aby zapisac w D):", "Folder zapisu", "D:\")
        if (-not [string]::IsNullOrWhiteSpace($folder)) {
            $cleanUrl = $rawUrl.Trim().Trim('"')
            $cmdArgs = "/k yt-dlp --yes-playlist -x --audio-format mp3 --write-thumbnail --embed-thumbnail -P `"$folder`" -o `"%(playlist_title)s/%(title)s.%(ext)s`" --cookies cookies.txt `"$cleanUrl`" & pause"
            Start-Process cmd -ArgumentList $cmdArgs
        }
    }
}

Add-TileButton "Automatyczna Synchronizacja (A+V)" 30 473 278 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    $ofdVideo = New-Object System.Windows.Forms.OpenFileDialog
    $ofdVideo.Title = "Wybierz plik WIDEO"
    $ofdVideo.Filter = "Pliki wideo (*.mp4;*.mkv;*.webm)|*.mp4;*.mkv;*.webm|Wszystkie pliki (*.*)|*.*"
    if ($ofdVideo.ShowDialog() -eq "OK") {
        $videoFile = $ofdVideo.FileName
        
        $ofdAudio = New-Object System.Windows.Forms.OpenFileDialog
        $ofdAudio.Title = "Wybierz plik AUDIO do zsynchronizowania"
        $ofdAudio.Filter = "Pliki audio (*.m4a;*.mp3;*.aac;*.wav)|*.m4a;*.mp3;*.aac;*.wav|Wszystkie pliki (*.*)|*.*"
        if ($ofdAudio.ShowDialog() -eq "OK") {
            $audioFile = $ofdAudio.FileName
            
            $folder = [Microsoft.VisualBasic.Interaction]::InputBox("Gdzie zapisac zsynchronizowany plik?", "Folder zapisu", "D:\")
            if (-not [string]::IsNullOrWhiteSpace($folder)) {
                $outputFile = [System.IO.Path]::Combine($folder, "Zsynchronizowany_Film.mp4")
                $ffmpegCmd = "/k ffmpeg -i `"$videoFile`" -i `"$audioFile`" -c:v copy -c:a aac -async 1 -shortest `"$outputFile`" & pause"
                Start-Process "cmd" -ArgumentList $ffmpegCmd
            }
        }
    }
}

Add-TileButton "Zestaw po Formacie (Chrome, VLC, RAR)" 320 473 280 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process cmd -ArgumentList "/k winget install --id Google.Chrome --silent --accept-source-agreements --accept-package-agreements & winget install --id VideoLAN.VLC --silent --accept-source-agreements --accept-package-agreements & winget install --id RARLab.WinRAR --silent --accept-source-agreements --accept-package-agreements & start https://ninite.com/ & pause" -Verb RunAs
}

Add-TileButton "Sprawdz Aktualizacje" 30 515 135 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process cmd -ArgumentList "/k winget upgrade & pause" -Verb RunAs
}

# ZAKTUALIZOWANY PRZYCISK Z FLAGĄ --force
Add-TileButton "Aktualizuj Wszystkie" 173 515 135 35 ([System.Drawing.Color]::FromArgb(0, 150, 100)) {
    Start-Process cmd -ArgumentList "/k winget upgrade --all --accept-package-agreements --accept-source-agreements --include-unknown --disable-interactivity --force & pause" -Verb RunAs
}

Add-TileButton "Codzienny Zestaw (Chrome + VLC)" 320 515 280 35 ([System.Drawing.Color]::FromArgb(0, 122, 204)) {
    Start-Process chrome
    Start-Process vlc
}

Add-TileButton "Trwałe Usunięcie Microsoft Edge" 30 557 570 35 ([System.Drawing.Color]::FromArgb(150, 0, 0)) {
    $scriptBlock = {
        $edgePaths = @(
            "C:\Program Files (x86)\Microsoft\Edge\Application\*\Installer\setup.exe",
            "C:\Program Files\Microsoft\Edge\Application\*\Installer\setup.exe"
        )
        
        $uninstalled = $false
        foreach ($path in $edgePaths) {
            $installer = Get-Item -Path $path -ErrorAction SilentlyContinue | Select-Object -First 1
            if ($installer) {
                Write-Host "Trwa usuwanie przeglądarki Microsoft Edge..." -ForegroundColor Yellow
                Start-Process -FilePath $installer.FullName -ArgumentList "--uninstall --system-level --force-uninstall" -Wait -NoNewWindow
                $uninstalled = $true
            }
        }

        Write-Host "Blokowanie ponownej instalacji Edge w Windows Update..." -ForegroundColor Yellow
        $regPath = "HKLM:\SOFTWARE\Microsoft\EdgeUpdate"
        if (-not (Test-Path $regPath)) {
            New-Item -Path $regPath -Force | Out-Null
        }
        New-ItemProperty -Path $regPath -Name "DoNotUpdateToEdgeWithChromium" -Value 1 -PropertyType DWord -Force | Out-Null

        if ($uninstalled) {
            Write-Host "Microsoft Edge został pomyślnie usunięty i zablokowany!" -ForegroundColor Green
        } else {
            Write-Host "Nie znaleziono standardowego instalatora Edge do usunięcia." -ForegroundColor Red
        }
        
        Write-Host "`nNaciśnij dowolny klawisz, aby zamknąć..."
        [void][System.Console]::ReadKey()
    }

    $encodedCommand = [Convert]::ToBase64String([System.Text.Encoding]::Unicode.GetBytes($scriptBlock.ToString()))
    Start-Process powershell -ArgumentList "-EncodedCommand $encodedCommand" -Verb RunAs
}


# === ZAMKNIĘCIE ===
Add-TileButton "ZAMKNIJ PANELE STEROWANIA" 30 615 570 40 ([System.Drawing.Color]::DarkRed) { $window.Close() }

# Wyświetlenie okna bez zbędnych wiadomości
[void]$window.ShowDialog()