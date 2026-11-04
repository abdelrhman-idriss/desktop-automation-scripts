#NoEnv
SendMode Input
SetWorkingDir %A_ScriptDir%
#UseHook On ; <-- Fixed: Added the missing hashtag here

; --- Configuration ---
Global SecretPass := "007"
Global CurrentInput := ""
Global IsLocked := false
Global ShieldHWND := 0
Global IniFile := A_ScriptDir . "\config.ini"
Global PreconfiguredPath := ""

; Read the saved path from the INI file on startup (falls back to Documents if not set)
IniRead, PreconfiguredPath, %IniFile%, Settings, PreconfiguredPath, %A_MyDocuments%
Return

; --- Toggle Hotkey ---
; Press Ctrl + 0 to turn the lock on or off manually
^0::
    if (!IsLocked) {
        IsLocked := true
        CurrentInput := ""

        ; 1. Minimize all open windows to show the desktop
        ComObjCreate("Shell.Application").MinimizeAll()
        Sleep, 200

        ; 2. Create an invisible shield that blocks all mouse clicks and focus
        Gui, Shield: New, +AlwaysOnTop -Caption +ToolWindow +E0x2000000 +HwndShieldHWND
        Gui, Shield: Color, EEAA99
        WinSet, TransColor, EEAA99, ahk_id %ShieldHWND%
        Gui, Shield: Show, x0 y0 w%A_ScreenWidth% h%A_ScreenHeight%, InputShield

        ; 3. Block system hotkeys like Alt+Tab and Task Manager shortcuts
        RegWrite, REG_DWORD, HKEY_CURRENT_USER, Software\Microsoft\Windows\CurrentVersion\Policies\System, DisableTaskMgr, 1

        SoundBeep, 440, 200 ; Low beep for Locked
    } else {
        UnlockPC()
    }
Return

; --- Quick Access Hotkeys ---

; Ctrl + 2: Open XAMPP htdocs folder directly
^2::
    Run, explorer.exe C:\xampp\htdocs
Return

; Ctrl + 3: Open the preconfigured folder/file
^3::
    if (PreconfiguredPath != "") {
        Run, %PreconfiguredPath%
    } else {
        MsgBox, 48, Shortcut Not Configured, Please press Ctrl + 4 first to select a folder.
    }
Return

; Ctrl + 4: Open a folder selection dialog, update target, and save to INI
^4::
    FileSelectFolder, SelectedPath, , 3, Select a folder for the Ctrl + 3 shortcut:
    if (!ErrorLevel) {
        PreconfiguredPath := SelectedPath
        IniWrite, %PreconfiguredPath%, %IniFile%, Settings, PreconfiguredPath
        MsgBox, 64, Shortcut Updated, Preconfigured path successfully saved to INI and updated to:`n%PreconfiguredPath%
    }
Return

; --- Conditional Hotkeys (Only active when IsLocked is true) ---
#If (IsLocked)

; Block dangerous keys entirely (Windows key, Alt+Tab, Alt+F4, AppsKey)
*LWin::Return
*RWin::Return
!Tab::Return
!F4::Return
LAlt::Return
RAlt::Return
AppsKey::Return

; Intercept keyboard characters and block them from typing into the PC
$1::TrackInput("1")
$2::TrackInput("2")
$3::TrackInput("3")
$4::TrackInput("4")
$5::TrackInput("5")
$6::TrackInput("6")
$7::TrackInput("7")
$8::TrackInput("8")
$9::TrackInput("9")
$0::TrackInput("0")

$Numpad1::TrackInput("1")
$Numpad2::TrackInput("2")
$Numpad3::TrackInput("3")
$Numpad4::TrackInput("4")
$Numpad5::TrackInput("5")
$Numpad6::TrackInput("6")
$Numpad7::TrackInput("7")
$Numpad8::TrackInput("8")
$Numpad9::TrackInput("9")
$Numpad0::TrackInput("0")

; Block every other key on the keyboard from functioning
*a::Return
*b::Return
*c::Return
*d::Return
*e::Return
*f::Return
*g::Return
*h::Return
*i::Return
*j::Return
*k::Return
*l::Return
*m::Return
*n::Return
*o::Return
*p::Return
*q::Return
*r::Return
*s::Return
*t::Return
*u::Return
*v::Return
*w::Return
*x::Return
*y::Return
*z::Return
*Space::Return
*Enter::Return
*Backspace::Return
*Delete::Return
*Escape::Return

; Block all mouse buttons
*LButton::Return
*RButton::Return
*MButton::Return
*WheelUp::Return
*WheelDown::Return

#If ; Reset conditional hotkeys directive

; --- Functions & Helpers ---

TrackInput(char) {
    CurrentInput .= char

    ; Keep the string length matching the secret password length
    if (StrLen(CurrentInput) > StrLen(SecretPass)) {
        CurrentInput := SubStr(CurrentInput, 2)
    }

    ; Check if the sequence matches 007
    if (CurrentInput = SecretPass) {
        UnlockPC()
    }
}

UnlockPC() {
    IsLocked := false
    CurrentInput := ""

    ; Destroy the mouse-blocking invisible shield
    Gui, Shield: Destroy

    ; Re-enable Task Manager
    RegDelete, HKEY_CURRENT_USER, Software\Microsoft\Windows\CurrentVersion\Policies\System, DisableTaskMgr

    ; Restore original windows
    ComObjCreate("Shell.Application").UndoMinimizeAll()

    SoundBeep, 880, 200 ; High beep for Unlocked
}