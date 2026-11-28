# Native cross-drive move manual acceptance

Only use disposable fixtures. Two distinct local writable drives are required. Back up important data and do not test with real documents.

1. Install this build, load manifest.json, create a fresh unique folder on each drive (e.g. C:\Temp\ZenTestSource and D:\ZenTestDest), and create sample text and a larger disposable binary in the source. Record Get-FileHash values.
2. Right-click a file → Transfer to → Move to folder; choose or type the destination. Confirm. Check that the source is absent, the destination exists and its SHA-256 matches the recorded value. Check the success message.
3. Repeat with a pre-existing destination file and conflict mode Skip. The source and destination should remain unchanged. Keep both must choose a new name instead.
4. For a large file, click Cancel while data is moving. If cancellation reaches Windows before completion, source should remain and incomplete output should be removed. If it completes first, check both locations and hashes; never delete either copy based solely on a UI message.
5. If Windows cannot remove a source after copying, verify the operation reports incomplete/failure and does not count the item as a completed cut. Inspect both paths.
6. Try a cross-drive folder: stop only after the current folder operation. Cross-drive undo is not supported. Test same-drive rename/move undo and attribute undo/redo separately.
7. Try Verified copy to folder using a disposable source; compare resulting hashes. Cancel during verification if possible, and inspect the destination for staging residue. Clean only your known test fixtures.
