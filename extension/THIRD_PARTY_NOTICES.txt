# Third-party software and notices

The MIT license in this repository applies to the original Zen Explorer software and documentation to the extent its contributors have the right to license them. It does not relicense third-party software, trademarks, or assets.

## Runtime and optional integrations

| Component | Role | Distribution and terms |
| --- | --- | --- |
| Windows and .NET Framework | Operating system, system APIs and managed runtime | Provided separately by Microsoft; no Microsoft runtime installer or framework assemblies are intentionally bundled. Microsoft terms apply. |
| Zen Browser / Mozilla Firefox | Host browser | Installed separately; their own software licenses and trademark policies apply. |
| Everything and ES (voidtools) | Optional indexed search | User-installed executable(s); not bundled. See [official downloads and license links](https://www.voidtools.com/downloads/) and [ES project](https://github.com/voidtools/ES). |
| 7-Zip | Optional archive operations | User-installed executable; not bundled. 7-Zip is distributed under its own license terms, including LGPL and other provisions. See [official site](https://www.7-zip.org/). |
| Inno Setup 6 | Builds the Windows companion installer | Generated installer contains Inno Setup's installation engine; not covered by the project's MIT license. See [upstream license](https://github.com/jrsoftware/issrc/blob/main/LICENSE.TXT) and [commercial licensing guidance](https://jrsoftware.org/inno-setup/purchase). Record the actual compiler version and verify its version-specific redistribution and commercial-use terms before public binary publication. |

## Development and build tools

Node.js, Python, Playwright, Chromium, Selenium, GeckoDriver and GitHub Actions are used to validate/build the project, not intentionally shipped as application dependencies. Their own licenses apply. If future packaging bundles any third-party tool, library, fonts or assets, document the exact version and include all required notices and source offers before redistribution.

The in-repository SVG and UI graphics are intended as project-created assets; screenshots use synthetic fixtures. Zen Explorer is unofficial and is not endorsed by Zen Browser, Mozilla or Microsoft. Names are used to identify compatible software. Final provenance and trademark review must be completed before public release.
