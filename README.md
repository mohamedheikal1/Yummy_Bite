# Yummy Bite

Smart Nutrition Assistant — Flutter, Cubit/BLoC, Clean Architecture, Firebase.
Part of the DEPI project.

## Repository layout

    Yummy_Bite/
    ├── docs/                    Project documents
    │   ├── Project-Documentation-Final.pdf
    │   ├── Requirements-Gathering.pdf
    │   └── design/              Figma exports (style guide, components, screens)
    ├── features/                One package per feature, each with its own owner
    │   └── profile_targets/     User data and calorie calculation (Seraj El-Din)
    │       ├── lib/             Package code (src/domain, src/presentation)
    │       ├── test/            Unit and Cubit tests
    │       └── example/         Demo app that hosts the package
    └── .vscode/launch.json      Run configurations

New features follow the same shape: `features/<name>/` as its own package with
`lib/`, `test/` and a barrel file, merged through a reviewed pull request.

## Run the demo

    cd features/profile_targets
    flutter pub get
    flutter test
    cd example
    flutter pub get
    flutter run

See `features/profile_targets/README.md` for details.

## Git rules

Generated files (`build/`, `.dart_tool/`, `.idea/`, `android/.gradle/`,
`local.properties`) are ignored and must never be committed.
