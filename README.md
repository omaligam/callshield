# CallShield

An open source iOS app that blocks the phone numbers you choose. Built with SwiftUI and Apple's CallKit.

**En español:** app para iPhone que bloquea los números que tú elijas. Pega tu lista, aplica el bloqueo y actívala en Ajustes. La lista se guarda en tu iPhone; la app no tiene código de red.

> **Status:** early stage. There is no App Store release and there are no automated tests yet.

## Features

- Paste one or many numbers at once, separated by new lines, commas or semicolons.
- Duplicates are skipped.
- Blocked numbers are also labeled "Spam" through caller identification.
- Swipe to remove a number.
- No accounts, analytics or network code. The list is stored on the device.

## Limitations

- **Mexican numbers only.** The app keeps the last 10 digits and adds the `52` country code, so numbers from other countries are stored incorrectly.
- It blocks only the numbers you add. It does not detect spam by itself.
- The interface is in Spanish.

## Requirements

- iOS 17 or later
- A Mac with Xcode
- [XcodeGen](https://github.com/yonaskolb/XcodeGen)
- An Apple developer team that can sign App Groups

## Build

```bash
git clone https://github.com/omaligam/callshield.git
cd callshield
brew install xcodegen
xcodegen generate
open CallShield.xcodeproj
```

To run it with your own Apple account, change these values first:

| Value | Where |
|---|---|
| `DEVELOPMENT_TEAM`, bundle identifiers | `project.yml` |
| App Group (`group.com.omaligam.callshield`) | `project.yml` and `Shared/NumberStore.swift` |
| Extension identifier | `App/ContentView.swift` |

Run `xcodegen generate` again after editing `project.yml`.

## Use

1. Paste the numbers and tap **Agregar números**.
2. Tap **Aplicar bloqueo en el iPhone**.
3. Turn on CallShield in the iPhone's Settings, under the Phone app's call blocking and identification options.
4. Tap **Aplicar bloqueo en el iPhone** again after every change to the list.

## How it works

| Path | Purpose |
|---|---|
| `App/` | SwiftUI app for editing the list |
| `CallDirectory/` | CallKit extension that gives the list to iOS |
| `Shared/` | Number parsing and storage, shared through an App Group |

iOS does the blocking. CallShield does not see or record your calls.

`Shared/SeedNumbers.swift` can hold numbers that are always blocked. It is empty in this repository. Do not commit real phone numbers to it.

## Contributing

Issues and pull requests are welcome. Useful places to start are tests for `NumberStore`, support for other countries and an English translation.

Please do not include real phone numbers in issues, tests or commits.

## License

[MIT](LICENSE)
