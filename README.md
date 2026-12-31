> **Note:** To access all shared projects, get information about environment setup, and view other guides, please visit [Explore-In-HMOS Index](https://github.com/Explore-In-HMOS/hmos-index).
>
> **Catalog:** See this project with related samples on the [catalog website](https://explore-in-hmos.github.io/projects/pc-how-to-copy-and-paste-with-the-pasteboard/), or [browse all samples](https://explore-in-hmos.github.io/). New here? Read the [introduction article](https://medium.com/huawei-developers/600-open-source-samples-for-building-harmonyos-apps-24bbb370caf6).

# How To Copy And Paste With The Pasteboard

This HarmonyOS PC sample demonstrates copy and paste with the system pasteboard, built with ArkTS and ArkUI. A record is copied as one pasteboard record with a custom type, escaped HTML and plain text; PasteButton reads the richest type the app understands and rebuilds the record, the app reacts to clipboard updates, and a text field uses the system Ctrl+C and Ctrl+V.

# Preview

<div>
  <img src="screenshots/1.png" width="24%" />
  <img src="screenshots/2.png" width="24%" />
  <img src="screenshots/3.png" width="24%" />
  <img src="screenshots/4.png" width="24%" />
</div>

# Use Cases

- Copy a record as plain text, as HTML with plain text, or with a custom record type
- Escape special characters in the HTML representation
- Paste with PasteButton without requesting a runtime permission
- Choose the richest type on the clipboard and fall back to simpler ones
- Show the types on the clipboard and react to clipboard updates
- Use Ctrl+C and Ctrl+V in a text field without extra code

# Technology

## Stack

- **Languages**: ArkTS, ArkUI
- **Frameworks**: HarmonyOS Stage Model
- **Tools**: DevEco Studio, Hvigor
- **Libraries**:
    - `@kit.ArkUI`
    - `@kit.AbilityKit`
    - `@kit.ArkTS`
    - `@kit.CoreFileKit`
    - `@kit.BasicServicesKit`
    - `@kit.PerformanceAnalysisKit`

## Required Permissions

- None. `PasteButton` grants one-time read access to the pasteboard when the user clicks it, so the app declares no pasteboard permission.

## Dependencies

- No third-party ohpm dependencies.

# Directory Structure

```
entry/
|   src/
|       main/
│   module.json5
│
├───ets
│   ├───common
│   │       Logger.ets
│   │
│   ├───entryability
│   │       EntryAbility.ets
│   │
│   ├───entrybackupability
│   │       EntryBackupAbility.ets
│   │
│   ├───model
│   │       DeskRecord.ets
│   │
│   ├───pages
│   │       Index.ets
│   │
│   └───services
│           Clipboard.ets

```

# Constraints and Restrictions

## Supported Device

- HUAWEI MateBook Pro S (HarmonyOS PC, 2in1)
- HarmonyOS PC (2in1) devices

# License

**How To Copy And Paste With The Pasteboard** is distributed under the terms of the MIT License.
See the [LICENSE](./LICENSE) for more information.
