# Windows clipboard acceptance test (manual; not run in the development environment)

Use disposable files in a unique temporary folder and two subfolders A and B. Before testing, save any important clipboard content elsewhere: these steps intentionally replace or clear the system clipboard. No admin rights are needed.

1. Copy A\sample.txt in Zen using Ctrl+C. In Windows Explorer, paste it into B. Confirm both files exist and compare hashes. Repeat with Windows copy → Zen Ctrl+V, and Zen tab A → Zen tab B. The standard Paste control works even when no previous Zen selection exists.
2. Cut A\move.txt in Windows Explorer and paste into B in Zen. Confirm the move dialog accurately describes the operation, cancel it once (source and clipboard remain), then repeat and confirm. Verify the destination, missing source, and successful cut clipboard consumption. Repeat Zen cut → Windows paste.
3. Copy a file, then copy plain text in Notepad. Zen Paste must show an empty/non-file clipboard error, not paste the old file.
4. Open the move confirmation after cutting a disposable file, switch to Notepad or Explorer and change the clipboard, then confirm in Zen. It must refuse the stale operation. Copy a new item during a large move; the new clipboard must not be cleared afterward.
5. For a partial cut, create two disposable files in A and a conflicting destination file in B. Choose Skip existing, cut both and paste. The non-conflicting file moves; the other remains. The old cut clipboard should be cleared only if unchanged. Re-select remaining items to retry. Verify no existing destination was overwritten.
6. Check copy path as text and clipboard format handling in normal Windows apps. The system clipboard can hold file data or text; copying paths replaces file data, as in Explorer.
7. Confirm a new Zen tab can paste a selection without copying in that tab. No clipboard polling or extra resident helper should be present when idle.

Known scope: regular filesystem items on supported absolute drive paths, maximum 100 items at once; UNC/network namespace paths and virtual shell items are not supported. DropEffect is interpreted as move only when the move bit is set and the copy bit is not. Unknown effects use copy. Native clipboard behavior (including delayed-rendered OLE objects) must be validated in Windows. No fallback to a stale stored internal clipboard.
