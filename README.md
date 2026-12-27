# iPhone Reseller Simulator

A small iOS game about buying used iPhones, negotiating prices, checking condition, and reselling for profit.

## Requirements
- Xcode 15+
- iOS 15.0+
- iPhone 6s or newer

## Build
Open `project.yml` with XcodeGen installed, or run:

```sh
xcodegen generate
xcodebuild -project iPhoneResellerSimulator.xcodeproj -scheme iPhoneResellerSimulator -sdk iphoneos -configuration Release -archivePath build/App.xcarchive archive CODE_SIGNING_ALLOWED=NO
```

The GitHub Actions workflow creates an **unsigned** IPA artifact. An unsigned IPA must be signed before it can be installed on a physical iPhone (for example with AltStore). The workflow does not contain signing certificates or Apple credentials.

## Gameplay
- Start with 25,000 ₽.
- Browse randomly selected used iPhones.
- Make offers, accept counteroffers, or skip listings.
- Buy and resell devices while tracking your balance and reputation.

This is a fictional simulator. Device prices and condition details are game data, not real market quotes.
