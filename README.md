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


## Local AI model download

The Messages tab can download the selected GGUF model directly from Hugging Face:
- Model: `bartowski/SmolLM2-360M-Instruct-GGUF`
- File: `SmolLM2-360M-Instruct-Q4_K_M.gguf`
- Download size: about 271 MB
- Storage: the app's Documents/Models directory

The app shows download progress, supports cancellation, and detects an already downloaded file. The download is pinned to a specific Hugging Face revision.

**Inference is not connected yet.** The downloaded GGUF file is stored locally, but seller replies still use the scripted demo logic until a compatible `llama.cpp` runtime is integrated and tested on-device. The model card identifies English as its language, so Russian response quality needs testing.
