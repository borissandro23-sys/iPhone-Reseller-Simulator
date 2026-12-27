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


## Local AI chat prototype

The Messages tab now contains an offline seller-chat prototype with a scripted fallback.
The GGUF model and the native `llama.cpp` runtime are **not connected yet**. The app does
not download or execute the model in this prototype.

The selected model candidate is
`bartowski/SmolLM2-360M-Instruct-GGUF`, file
`SmolLM2-360M-Instruct-Q4_K_M.gguf` (about 271 MB). It has 360 million parameters,
so it is larger than the originally discussed 250M target. Device memory and Russian
conversation quality must be tested on real hardware before enabling it by default.
