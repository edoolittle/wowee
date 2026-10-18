;; ---------------
;; Local Functions
;; ---------------

help := ""

; Counts words in a given string
count_words(str) {
    str := Trim(str, " `t`n`r")  ; Remove leading/trailing whitespace
    if (str = "")
        return 0

    ; Replace all whitespace sequences with a single space
    str := RegExReplace(str, "\s+", " ")

    ; Split by space and count
    words := StrSplit(str, " ")
    return words.Length
}

count_words_in_selection() {
    ; Save existing clipboard
    oldClip := A_Clipboard

    ; Try to copy selected text
    A_Clipboard := ""
    Send "^c"
    ClipWait 0.25

    text := Trim(A_Clipboard)

    ; Restore clipboard immediately
    A_Clipboard := oldClip

    if !text {
        ; No new content — prompt user
        ib := InputBox("Enter text to count words:", "Word Counter")
        if (ib.Result = "Cancel" || ib.Value = "")
            return
        text := ib.Value
    }

    ; Count words
    wordCount := count_words(text)

    ; Show result with info icon (64)
    MsgBox("The text contains " wordCount " word(s).", "Word Count", 64)
}

;; Create a shortcut to the directory dir, placed in dir ... this may seem useless
;; but is actually very handy for opening a local File Explorer window when viewing
;; a OneDrive folder on the web.  As the local path may be computer dependent,
;; the shortcut name contains the local ComputerName.
create_self_lnk_in_dir(dir) {
    ; Define the shortcut file path (on Desktop in this example)
    shortcutPath := dir "\0" A_ComputerName "-ThisFolder.lnk"

    ; Create the shortcut
    FileCreateShortcut(
        dir,           ; Target path
        shortcutPath,  ; Shortcut file path
        dir            ; "Start in" directory
    )

    MsgBox "Shortcut created at:`n" shortcutPath
}

;; Find the file path of an active File Explorer window.  That directory will be
;; used as "dir" in the create_self_lnk_in_dir() function, and may be used by
;; other functions too.
;; See https://www.autohotkey.com/boards/viewtopic.php?p=387113#p387113
explorerGetPath(hwnd := 0) { 
    Static winTitle := 'ahk_class CabinetWClass'
    hWnd ? explorerHwnd := WinExist(winTitle ' ahk_id ' hwnd)
    : ((!explorerHwnd := WinActive(winTitle)) && explorerHwnd := WinExist(winTitle))
    If explorerHwnd
        For window in ComObject('Shell.Application').Windows
    Try If window && window.hwnd && window.hwnd = explorerHwnd
        Return window.Document.Folder.Self.Path
    Return False
}

open_browser() {
    Run('cmd /c "start msedge --restore-last-session"', , "Hide")
}

open_copilot() {
    ;; it seems only one Copilot window is open at a time so no need to check
    ;; if !WinExist
    Run('cmd /c "start Copilot.lnk"', , "Hide")
}

open_copilot_work() {
    ;; it seems only one Microsoft 365 Copilot window is open at a time so no
    ;;  need to check if !WinExist
    Run('cmd /c "start Copilot-M365.lnk"', , "Hide")
}

open_emacs() {
    ;; e script will start emacs in daemon mode if not already started
    Run('bash -c "~/bin/e"', , "Hide")
}

open_gnome_terminal() {
    Run('bash -c "gnome-terminal --working-directory=$HOME"', , "Hide")
}

open_help() {
    myGui := Gui()
    myGui.SetFont("s12")
    myGui.Add("Text", "w500", help)
    myGui.Show()
}

open_most_recent(pattern) {
    latestFile := ""
    latestTime := 0

    Loop Files, pattern, "R" {
        t := A_LoopFileTimeModified
        if (t > latestTime) {
            latestTime := t
            latestFile := A_LoopFilePath
        }
    }

    if latestFile != "" {
        Run latestFile
    } else {
        MsgBox "No files found in: " dir
    }
}

open_outlook_calendar() {
    If !WinExist("Calendar - edoolittle") {
        Run('cmd /c "start Outlook-calendar.lnk"', , "Hide")
    }
    WinWait("Calendar - edoolittle")
    WinActivate("Calendar - edoolittle")
}

open_outlook_contacts() {
    If !WinExist("Contacts - edoolittle") {
        Run('cmd /c "start Outlook-contacts.lnk"', , "Hide")
    }
    WinWait("Contacts - edoolittle")
    WinActivate("Contacts - edoolittle")
}

open_outlook_drafts() {
    If !WinExist("Drafts - edoolittle") {
        Run('cmd /c "start Outlook-drafts.lnk"', , "Hide")
    }
    WinWait("Drafts - edoolittle")
    WinActivate("Drafts - edoolittle")
}

open_outlook_inbox() {
    If !WinExist("Inbox - edoolittle") {
        Run('cmd /c "start Outlook-inbox.lnk"', , "Hide")
    }
    WinWait("Inbox - edoolittle")
    WinActivate("Inbox - edoolittle")
}

open_outlook_sent() {
    If !WinExist("Sent Items - edoolittle") {
        Run('cmd /c "start Outlook-sent.lnk"', , "Hide")
    }
    WinWait("Sent Items - edoolittle")
    WinActivate("Sent Items - edoolittle")
}

open_search() {
    ; Save existing clipboard
    oldClip := A_Clipboard

    ; Try to copy selected text
    A_Clipboard := ""
    Send "^c"
    ClipWait 0.25

    text := Trim(A_Clipboard)

    ; Restore clipboard immediately
    A_Clipboard := oldClip

    ; If nothing was selected, prompt the user
    if !text {
        ib := InputBox("Enter search text:", "Search")
        if ib.Result = "Cancel"
            return
        text := ib.Value
        if !text
            return
    }

    ; Simple URL encoding
    ;query := StrReplace(text, " ", "+")

    ; URI encoding
    query := uri_encode(text)

    ;Run "https://www.bing.com/search?q=" query
    Run "https://www.google.com/search?q=" query
}

open_todoist() {
    If !WinExist("ahk_exe Todoist.exe") {
        Run('cmd /c "start Todoist.lnk"', , "Hide")
    }
    WinWait("ahk_exe Todoist.exe")
    WinActivate("ahk_exe Todoist.exe")
}

open_todoist_quickadd() {
    If !WinExist("ahk_exe Todoist.exe") {
        Run('cmd /c "start Todoist.lnk"', , "Hide")
        WinWait("ahk_exe Todoist.exe")
        WinActivate("ahk_exe Todoist.exe")
        WinWaitActive("ahk_exe Todoist.exe")
        Sleep(2000) ;; todoist sometimes has to think for a while before quick task ready
    }
    send("^!#q") ;; this should be the same as Todoist setting for quick task
}

open_url(url) {
    try {
        Run url  ; Opens in default browser

        ; List of common browser executables in order of likelihood
        browsers := ["msedge.exe", "firefox.exe", "chrome.exe", "brave.exe", "opera.exe"]

        found := false
        for exe in browsers {
            if WinWait("ahk_exe " exe, , 5) { ; Wait up to 5 seconds for each
                WinActivate  ; Bring browser to front
                WinSetAlwaysOnTop true
                Sleep 500
                WinSetAlwaysOnTop false
                found := true
                break
            }
        }

        if !found {
            MsgBox "No browser window detected.", "Error", 48
        }
    } catch Error as e {
        MsgBox "Failed to open URL:`n" url, "Error", 16
    }
}

open_zotero() {
    If !WinExist(" - Zotero") {
        Run('cmd /c "start Zotero.lnk"', , "Hide")
    }
    WinWait(" - Zotero")
    WinActivate(" - Zotero")
}

send_clipboard_to_mac() {
    ;;Clip := A_Clipboard
    RunWait('bash --rcfile=~/.bashrc -i -c "copy-to-mac"')
}

send_clipboard_to_monolith() {
    ;;Clip := A_Clipboard
    RunWait('bash --rcfile=~/.bashrc -i -c "copy-to-mono"')
}

select_or_create_folder(root, title := "Select or Create Folder") {
    ; Ensure root exists
    if !DirExist(root)
        DirCreate(root)
    ; Let user pick a folder
    selected := FileSelect("D8", root, title)
    if selected {
        ; User picked an existing folder
        return { Path: selected, New: false }
    }
    ; User cancelled → ask for new folder name
    name := InputBox("Enter name for new folder:", "Create Folder")
    if name.Result != "OK"
        return ""  ; user cancelled again
    ; Sanitize folder name
    safe := RegExReplace(name.Value, '[\/:*?"<>|]', "_") ; " emacs ahk colorizer broken
    newPath := root "\" safe
    ; Check if folder existed before creation
    existedBefore := DirExist(newPath)
    ; Create if needed
    if !existedBefore
        DirCreate(newPath)
    return { Path: newPath, New: !existedBefore }
}

;; see https://www.autohotkey.com/boards/viewtopic.php?style=1&t=116056
uri_encode(str, sExcepts := "-_.", enc := "UTF-8") { 
    hex := "00", func := "msvcrt\swprintf"
    buff := Buffer(StrPut(str, enc)), StrPut(str, buff, enc)   ;转码
    encoded := ""
    Loop {
        if (!b := NumGet(buff, A_Index - 1, "UChar"))
            break
        ch := Chr(b)
        ; "is alnum" is not used because it is locale dependent.
        if (b >= 0x41 && b <= 0x5A ; A-Z
            || b >= 0x61 && b <= 0x7A ; a-z
            || b >= 0x30 && b <= 0x39 ; 0-9
            || InStr(sExcepts, Chr(b), true))
            encoded .= Chr(b)
        else {
            DllCall(func, "Str", hex, "Str", "%%%02X", "UChar", b, "Cdecl")
            encoded .= hex
        }
    }
    return encoded
}

window_quit() {
    Send("!{F4}")
}

workspace_next() {
    Send("^#{Right}")
    Click
}

workspace_prev() {
    Send("^#{Left}")
    Click
}


;; Stub functions which will likely require personal information  ...
;; these can be filled out here, or copied to private.ahk and filled out there.
;; They cannot appear twice or an error will occur.
;open_budget() {
;}
;open_create_expense_claim() {
;}
;open_gnucash() {
;}
;open_list() {
;}
;open_research_project() {
;}
;; The file private.ahk contains private info like work directories,
;; personal URLs, etc.
#Include "*i private.ahk"


;; ----------------------------
;; Alt Keys Don't Activate Menu
;; ----------------------------

;; see https://www.autohotkey.com/docs/v2/lib/A_MenuMaskKey.htm

~LAlt::Send "{Blind}{vkE8}"
~RAlt::Send "{Blind}{vkE8}"
~LWin::Send "{Blind}{vkE8}"
~RWin::Send "{Blind}{vkE8}"


;; ------------------
;; Hyper Key Bindings
;; ------------------

;; CapsLock off
SetCapsLockState("AlwaysOff")
;; Shift+CapsLock performs CapsLock function
;+CapsLock::SetCapsLockState !GetKeyState("CapsLock", "T")

CapsLock::return
CapsLock & Down::send_clipboard_to_monolith()
help := help . "CapsL+Down — Clipboard to Monolith`n"
CapsLock & LShift::open_outlook_inbox()
help := help . "CapsL+LShift — Open Outlook inbox`n"
CapsLock & RShift::SetCapsLockState !GetKeyState("CapsLock", "T")
help := help . "CapsL+RShift — CapsLock`n"
CapsLock & Tab::open_todoist_quickadd()
help := help . "CapsL+Tab — Open Todoist quickadd`n"
CapsLock & Up::send_clipboard_to_mac()
help := help . "CapsL+Up — Clipboard to Mac`n"
CapsLock & #::count_words_in_selection()
help := help . "CapsL+# — Count words in selection`n"
CapsLock & $::open_gnucash()
help := help . "CapsL+$ — Open Gnucash`n"
CapsLock & ?::open_help()
help := help . "CapsL+? — Show this help`n"

Capslock & a::open_outlook_calendar()
help := help . "CapsL+a — Open Outlook calendar`n"
Capslock & b::open_budget()
help := help . "CapsL+b— Open budget`n"
CapsLock & c::open_outlook_contacts()
help := help . "CapsL+c — Open Outlook contacts`n"
Capslock & d::open_outlook_drafts()
help := help . "CapsL+d — Open Outlook drafts`n"
Capslock & e::open_create_expense_claim()
help := help . "CapsL+e — Create expense claim`n"
Capslock & g::open_search()
help := help . "CapsL+g — Open [google] search`n"
Capslock & i::open_gnome_terminal()
help := help . "CapsL+i — Open Gnome terminal`n"
CapsLock & j::workspace_prev()
help := help . "CapsL+j — Previous workspace`n"
CapsLock & k::workspace_next()
help := help . "CapsL+k — Next workspace`n"
;CapsLock & l::open_list()
;help := help . "CapsL+l — Open list`n"
CapsLock & m::open_emacs()
help := help . "CapsL+m — Open Emacs`n"
CapsLock & n::open_browser()
help := help . "CapsL+n — Open browser`n"
CapsLock & p::open_copilot()
help := help . "CapsL+p — Open copilot (personal)`n"
CapsLock & q::window_quit()
help := help . "CapsL+q — Quit window`n"
CapsLock & r::open_research_project()
help := help . "CapsL+r — Open research project`n"
CapsLock & s::open_outlook_sent()
help := help . "CapsL+s — Open sent mail`n"
CapsLock & t::open_todoist()
help := help . "CapsL+t — Open Todoist`n"
CapsLock & w::open_copilot_work()
help := help . "CapsL+w — Open Copilot (work)`n"
#HotIf WinActive('ahk_class CabinetWClass')
CapsLock & x::create_self_lnk_in_dir(explorerGetPath())
help := help . "CapsL+x — Create self link in directory`n"
#HotIf
CapsLock & z::open_zotero()
help := help . "CapsL+z — Open Zotero`n"

