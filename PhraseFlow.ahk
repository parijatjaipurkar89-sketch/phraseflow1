#Requires AutoHotkey v2.0
#SingleInstance Force
Persistent
SetWorkingDir A_ScriptDir
store := A_AppData '\PhraseFlow'
DirCreate store
ini := store '\templates.ini'
phrases := Map()
active := Map()
if !FileExist(ini) {
    IniWrite 'I sincerely apologize for the delay. Our team is looking into this and will share an update as soon as possible.', ini, 'p;delay', 'text'
    IniWrite 'Thank you for your patience and understanding.', ini, 'p;thanks', 'text'
}
for key in StrSplit(IniRead(ini), '`n', '`r') {
    if key != ''
        phrases[SubStr(key, 2)] := ReadPhrase(key)
}
g := Gui(, 'PhraseFlow | Text Expander')
g.SetFont('s10', 'Segoe UI')
g.AddText('w650', 'PhraseFlow — your personal text library')
g.AddText(, 'Search shortcuts')
search := g.AddEdit('w650')
lv := g.AddListView('w650 r9 -Multi', ['Shortcut', 'Template preview'])
lv.ModifyCol(1, 120)
lv.ModifyCol(2, 510)
g.AddText(, 'Shortcut (example: ;delay)')
shortcut := g.AddEdit('w650')
g.AddText(, 'Template text')
body := g.AddEdit('w650 r7 WantTab')
g.AddButton('w100', 'Save').OnEvent('Click', SavePhrase)
g.AddButton('x+8 w100', 'New').OnEvent('Click', (*) => ClearEditor())
g.AddButton('x+8 w100', 'Delete').OnEvent('Click', DeletePhrase)
g.AddButton('x+8 w150', 'Import web snippets').OnEvent('Click', ImportWeb)
g.AddText('xm', 'Test here: type a saved shortcut followed by Space or Enter.')
g.AddEdit('w650 r4')
g.AddText('w650', 'Closing this window hides it. Open PhraseFlow from the system tray.')
search.OnEvent('Change', (*) => Refresh())
lv.OnEvent('ItemSelect', SelectPhrase)
g.OnEvent('Close', (*) => g.Hide())
A_TrayMenu.Add('Open PhraseFlow', (*) => g.Show())
A_TrayMenu.Default := 'Open PhraseFlow'
for key, value in phrases
    Register(key)
Refresh()
g.Show()
Register(key) {
    global active
    Hotstring(':O:' key, Expand.Bind(key), 'On')
    active[key] := true
}
Expand(key, *) {
    global phrases
    SendText phrases[key]
}
Refresh() {
    global lv, search, phrases
    lv.Delete()
    for key, value in phrases
        if InStr(key ' ' value, search.Value)
            lv.Add('', key, StrReplace(value, '`n', ' '))
}
SelectPhrase(ctrl, row, selected) {
    global shortcut, body, phrases
    if selected {
        shortcut.Value := ctrl.GetText(row, 1)
        body.Value := phrases[shortcut.Value]
    }
}
ClearEditor() {
    global shortcut, body
    shortcut.Value := ''
    body.Value := ''
    shortcut.Focus()
}
SavePhrase(*) {
    global shortcut, body, phrases, ini
    key := StrLower(Trim(shortcut.Value))
    if !RegExMatch(key, '^;[a-z0-9_-]+$') || body.Value = '' {
        MsgBox 'Enter a shortcut beginning with ; and containing letters, digits, underscores or hyphens, plus nonempty template text.'
        return
    }
    phrases[key] := body.Value
    IniWrite EncodeHex(body.Value), ini, 'p' key, 'hex'
    Register(key)
    Refresh()
}
DeletePhrase(*) {
    global shortcut, phrases, ini
    key := StrLower(Trim(shortcut.Value))
    if !phrases.Has(key)
        return
    if MsgBox('Delete ' key '?', 'PhraseFlow', 'YesNo') != 'Yes'
        return
    Hotstring(':O:' key, , 'Off')
    phrases.Delete(key)
    IniDelete ini, 'p' key
    ClearEditor()
    Refresh()
}

ReadPhrase(section) {
    global ini
    hex := IniRead(ini, section, 'hex', '')
    return hex != '' ? DecodeHex(hex) : StrReplace(IniRead(ini, section, 'text', ''), '%0A', '`n')
}
EncodeHex(value) {
    buf := Buffer(StrPut(value, 'UTF-8'))
    StrPut(value, buf, 'UTF-8')
    result := ''
    Loop buf.Size - 1
        result .= Format('{:02x}', NumGet(buf, A_Index - 1, 'UChar'))
    return result
}
DecodeHex(hex) {
    if !RegExMatch(hex, 'i)^(?:[0-9a-f]{2})+$')
        throw Error('Invalid template data')
    buf := Buffer(StrLen(hex) // 2 + 1, 0)
    Loop buf.Size - 1
        NumPut('UChar', Integer('0x' SubStr(hex, A_Index * 2 - 1, 2)), buf, A_Index - 1)
    return StrGet(buf, 'UTF-8')
}
ImportWeb(*) {
    global phrases, ini
    path := FileSelect(1, , 'Select exported web snippets', 'Text (*.txt)')
    if path = ''
        return
    incoming := Map()
    try {
        for line in StrSplit(FileRead(path, 'UTF-8'), '`n', '`r') {
            if line = ''
                continue
            parts := StrSplit(line, '`t')
            if parts.Length != 2 || !RegExMatch(parts[1], '^;[a-z0-9_-]+$')
                throw Error('Invalid export')
            incoming[parts[1]] := DecodeHex(parts[2])
        }
        if MsgBox('Replace all desktop snippets with ' incoming.Count ' imported snippets?', 'PhraseFlow', 'YesNo') != 'Yes'
            return
        if FileExist(ini)
            FileCopy ini, ini '.bak', 1
        for key in phrases
            Hotstring(':O:' key, , 'Off')
        if FileExist(ini)
            FileDelete ini
        phrases := incoming
        for key, value in phrases {
            IniWrite EncodeHex(value), ini, 'p' key, 'hex'
            Register(key)
        }
        if !phrases.Count
            FileAppend '', ini
        ClearEditor()
        Refresh()
        MsgBox 'Import complete.'
    } catch as err {
        MsgBox 'Import failed: ' err.Message
    }
}
