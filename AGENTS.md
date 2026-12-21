# How To Copy And Paste With The Pasteboard

HarmonyOS PC codelab: copies a record to the system pasteboard as plain text, HTML or a custom type, pastes it with `PasteButton` by reading the richest supported type, lists the types on the clipboard and logs clipboard updates. A `TextArea` shows the system Ctrl+C and Ctrl+V. Part of the [Explore-In-HMOS sample catalog](https://github.com/Explore-In-HMOS/hmos-index).

## Project

| | |
|---|---|
| Platform | HarmonyOS PC, `deviceTypes: ["2in1"]` |
| Language | ArkTS with ArkUI, Stage model |
| SDK | HarmonyOS 6.1.1(24), target and compatible (`build-profile.json5`) |
| Kits | Basic Services Kit (`pasteboard`), ArkTS (`util` text encoder and decoder), ArkUI (`PasteButton`) |
| Permissions | None |
| Tested on | HUAWEI MateBook Pro S and other HarmonyOS PC (2in1) devices |

## Layout

| Path | Role |
|---|---|
| `entry/src/main/ets/pages/Index.ets` | Record list, copy buttons, paste panel, event log |
| `entry/src/main/ets/services/Clipboard.ets` | `copy`, `paste`, `availableTypes`, `watch`/`unwatch` over `SystemPasteboard` |
| `entry/src/main/ets/model/DeskRecord.ets` | Record model with `asText`, `asHtml`, `asJson`, `escapeHtml`, `recordFromJson`, `RECORD_MIME` |
| `entry/src/main/ets/common/Logger.ets` | `hilog` wrapper |

## How the clipboard works

- One pasteboard record carries several representations. Plain text is always included; HTML and `application/x-desk-record+json` are added by `CopyFormat`.
- The custom type is stored as a UTF-8 `ArrayBuffer`; encode and decode it with the helpers in `Clipboard.ets`.
- `PREFERRED` sets the paste order: custom record, HTML, plain text. An invalid record falls through to the next type.
- Call `paste()` only from a `PasteButton` click that returned `SUCCESS`: the button grants one-time read access, and the app declares no pasteboard permission.
- Call `unwatch()` in `aboutToDisappear` to remove the `update` listener.

## Build and run

1. Open the repository root in DevEco Studio 6.1 or later; the first sync runs `ohpm install`.
2. Signing: `signingConfigs` in `build-profile.json5` is empty on purpose. Use File > Project Structure > Signing Configs > Automatically generate signature.
3. Build: Build > Build Hap(s), or `hvigorw assembleHap --mode module -p product=default` with the DevEco command line tools.
4. Run on a HarmonyOS PC or the 2in1 emulator; paste into another app to see the text and HTML fallbacks.

## Conventions

- Write "HarmonyOS", never "HarmonyOS NEXT" or "Harmony OS", in code, strings and docs.
- The first line of `README.md` is the catalog index note; keep it first. README titles use "How To ..." with every word capitalized.
- Escape every value placed in the HTML representation with `escapeHtml`.
- Never commit signing material (`*.p12`, `*.cer`, `*.p7b`).
- License: MIT, `Copyright (c) <year> Explore-In-HMOS`.
