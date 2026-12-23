# Bogner Chess for iOS

The source of the Bogner Chess app for iPhone, the companion app of
[bognerchess.com](https://www.bognerchess.com). Each tag is the exact source of
one build released in the App Store: the version in the app's About screen,
for example `0.1.0 (145)`, is the tag `v0.1.0+145`.

## Licence

GPL-3.0-or-later, full text in [`LICENSE`](LICENSE). Files written for this app
also carry the additional permission in
[`LICENSE-APP-STORE-PERMISSION.md`](LICENSE-APP-STORE-PERMISSION.md), which
allows distribution through the App Store. Code adapted from Lichess projects,
bundled assets and third-party packages keep their own licences; see
[`NOTICE`](NOTICE).

Bogner Chess is not affiliated with or endorsed by Lichess.

## Building

macOS with Xcode, git, and Flutter in the exact version pinned in
`pubspec.yaml` under `environment.flutter`. CocoaPods is not used.

The speech recogniser for spoken moves is built from source and its models are
downloaded, once per checkout (needs autoconf, automake and libtool; about
15 minutes):

    tool/vosk/build_ios.sh
    tool/vosk/fetch_models.sh

Then an unsigned release build, the way the App Store build is made:

    flutter pub get
    flutter build ios --release --no-codesign --dart-define-from-file=config/prod.json

The result is `build/ios/iphoneos/Runner.app`. For the simulator:

    flutter build ios --simulator --debug --dart-define-from-file=config/prod.json

No account, key or signing identity is needed. `config/prod.json` holds no
secret, only server addresses and public client ids. Generated code is
checked in; `tool/gen.sh` regenerates it from `graphql/`, the drift tables and
the ARB files.
