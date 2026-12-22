# PhraseFlow
Static web app for Vercel. No build or database required.

1. Extract ZIP. Create a GitHub repository and upload index.html, vercel.json, PhraseFlow.ahk and this README to its root.
2. In Vercel choose Add New > Project, import the repository, select Other as framework, leave build command empty and use the repository root as output (no override needed). Deploy.
3. Open the generated URL. Create snippets and test them in the playground.
4. Install AutoHotkey v2 from https://www.autohotkey.com/ on Windows. Download and run PhraseFlow.ahk from the dashboard. Export for Windows and use Import web snippets in the companion. Import replaces desktop snippets (previous INI is backed up). Type a keyword followed by Space in Notepad to test.

Browser data is local to the browser/origin; JSON backups are portable. Desktop data is local to Windows. Synchronization is manual and one-way from web to desktop. No login, server database or automatic sync. Avoid storing passwords or secrets. Windows companion has not been executed on Windows in this environment. Some applications may block expansion. Vercel Hobby is intended for personal non-commercial use; check plan terms for work use.
