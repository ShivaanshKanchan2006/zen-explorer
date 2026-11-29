# Extension signing

The XPI is unsigned until Mozilla signs it. Do not disable signature enforcement. The native companion installer is separate and unsigned.

## Data declaration and consent

The submission candidate uses Firefox's built-in data consent (minimum Gecko 140). The required declarations cover identifying information in paths, local search terms and sensitive contents that may be present in arbitrary user-selected files or clipboard/path strings: authentication, financial, health, personal communications and location information. The project does not specifically seek or classify these contents; the data is processed locally for the requested file operation. No browser-history, bookmarks, website tracking, telemetry or remote file uploads are implemented. There is no optional analytics permission. The extension fails closed if the required browser consent API or grants are unavailable. This is a conservative proposed classification of content-neutral local file management; Mozilla may request changes. Do not claim that Mozilla has already approved it.

See [data-consent documentation](https://extensionworkshop.com/documentation/develop/firefox-builtin-data-consent/) and [add-on policies](https://extensionworkshop.com/documentation/publish/add-on-policies/), and [privacy disclosure](../PRIVACY.md).

## Submission

- Use the [Developer Hub](https://addons.mozilla.org/developers/) and [submission instructions](https://extensionworkshop.com/documentation/publish/submitting-an-add-on/). Upload only the unsigned extension XPI to the version upload field. Provide the source archive separately for reviewers if requested, including the Windows companion source and build steps. Preserve extension ID `zen-explorer@local.dev`.
- Select desktop Firefox and explain the Windows-only companion requirement. Supply the privacy policy and reviewer notes in AMO, including that native messaging is local and arbitrary selected content can contain sensitive categories; request reviewer feedback on the taxonomy as part of review.
- Reviewers can access the [exact submitted candidate source](https://github.com/ShivaanshKanchan2006/zen-explorer/tree/207ccede24a5929db21d9774ff8904ab23723445) in the public repository. It contains Install.cmd and companion source. The maintainer reports submission to AMO; approval is not verified. The [public companion prerelease](https://github.com/ShivaanshKanchan2006/zen-explorer/releases/tag/v1.1.0) is available; provide reviewers the installer and checksum links. Never provide account credentials or signing keys.
- After signing, verify installation/update consent prompts, native messaging, restart persistence and compatibility in Firefox and Zen. Public distribution requires maintainer approval and the remaining release gates.
