# Shop — Flutter E-Commerce (Clean Architecture)

A Flutter e-commerce app built for the PRM393 lab, using **Clean Architecture**
(Data / Domain / Presentation), **Provider** for state management, and the
public [**dummyjson**](https://dummyjson.com) products API. It features a product
catalogue with search and category filtering, a product detail screen, favourites
that persist on-device, a shopping cart, and an AI-style "Recommended for You"
carousel.

Supported platforms: **Android**, **Web**, and **Windows**.

---

## Getting started

### Prerequisites

| Tool          | Version                              | Notes                                              |
|---------------|--------------------------------------|----------------------------------------------------|
| Flutter SDK   | latest stable (Dart `^3.11.5`)       | `flutter doctor` should pass for your target       |
| Dart SDK      | bundled with Flutter                 | no separate install needed                         |
| An emulator / device | Android, Chrome, or Windows   | pick whichever platform you want to run            |

Per-platform toolchains (only the one you target):

- **Android** — Android Studio + an Android SDK and an emulator or a physical device with USB debugging.
- **Web** — Google Chrome (or any Chromium-based browser).
- **Windows** — Visual Studio with the *"Desktop development with C++"* workload.

Verify your setup before continuing:

```bash
flutter doctor
```

### 1. Get the code

```bash
cd "d:\FPTseason\Ky8\PRM393_Hoc lieu\lab8"
```

### 2. Install dependencies

```bash
flutter pub get
```

This pulls the packages declared in `pubspec.yaml`:

| Package                 | Purpose                                            |
|-------------------------|----------------------------------------------------|
| `http`                  | Calling the dummyjson REST API                     |
| `provider`              | State management (`ChangeNotifier`)                |
| `shared_preferences`    | Persisting favourites on-device                    |
| `cached_network_image`  | Efficient, cached product image loading            |
| `cupertino_icons`       | iOS-style icons                                    |

> **Network note:** the app fetches live data from `https://dummyjson.com`, so an
> internet connection is required at runtime. No API key or `.env` file is needed.

---

## Running the app

List the devices Flutter can see:

```bash
flutter devices
```

Then run on your chosen target:

```bash
# Let Flutter pick / prompt for a device
flutter run

# Or target a specific platform explicitly
flutter run -d chrome      # Web (Chrome)
flutter run -d windows     # Windows desktop
flutter run -d emulator-5554   # a specific Android device/emulator id
```

While running, press `r` for hot reload, `R` for hot restart, and `q` to quit.

### Building release artifacts

```bash
flutter build apk          # Android APK
flutter build appbundle    # Android App Bundle (Play Store)
flutter build web          # Web bundle -> build/web
flutter build windows      # Windows executable
```

---

## Testing

```bash
flutter test                       # all unit / widget / navigation tests
flutter test integration_test      # end-to-end flow (needs a running device)
```

| Test                                      | What it covers                          |
|-------------------------------------------|-----------------------------------------|
| `test/widget_test.dart`                   | Product list renders on Home            |
| `test/navigation_test.dart`               | Tapping a product opens Detail          |
| `test/cart_integration_test.dart`         | Adding an item updates the cart total   |
| `test/recommendation_test.dart`           | The recommender is data-driven          |
| `integration_test/app_test.dart`          | Full add-to-cart flow                   |

---

## Architecture

```
lib/
├── core/                      # Cross-cutting concerns (no business rules)
│   ├── constants/             # API endpoints (the only place that knows the URL)
│   ├── di/                    # Composition root (object graph wiring)
│   ├── error/                 # Exceptions (data) & Failures (domain)
│   └── theme/                 # App theme / colours
│
├── domain/                    # Pure business layer — NO Flutter / HTTP / JSON
│   ├── entities/              # Product
│   ├── repositories/          # Abstract interfaces (ProductRepository, ...)
│   └── usecases/              # GetProducts, SearchProducts, GetRecommendations...
│
├── data/                      # Implements the domain contracts
│   ├── datasources/           # Remote (http) + Local (shared_preferences)
│   ├── models/                # ProductModel (JSON <-> entity mapping)
│   └── repositories/          # *RepositoryImpl
│
└── presentation/              # UI only — talks to use cases, never to APIs
    ├── app/                   # App widget, provider wiring, main shell
    ├── providers/             # ChangeNotifiers (Product, Favorites, Cart, Reco)
    ├── widgets/               # Shared widgets (cached image, rating stars)
    ├── home/                  # Home screen + widgets
    ├── detail/                # Product detail screen
    ├── favorites/             # Favorites screen (with empty state)
    └── cart/                  # Cart screen + quantity selector
```

`lib/main.dart` is the entry point: it initialises `SharedPreferences`, builds the
dependency graph via `Dependencies.create(...)` (the composition root in
`core/di/injection.dart`), and runs `EcommerceApp`.

### The golden rule

> The Presentation layer never touches an API service or local storage directly.

Dependency direction is **Presentation → Domain → Data**:

* Widgets read `ChangeNotifier` providers.
* Providers depend on **use cases** (`GetProducts`, `SearchProducts`,
  `GetRecommendations`) and **repository interfaces** (`FavoritesRepository`).
* Those interfaces live in the **Domain** layer; the **Data** layer implements
  them with `http` (network) and `shared_preferences` (local storage).
* The only types that perform I/O are the data sources
  (`ProductRemoteDataSource`, `FavoritesLocalDataSource`), wired together in
  `core/di/injection.dart`.

## State management (Provider)

| Provider                 | Responsibility                                         |
|--------------------------|--------------------------------------------------------|
| `ProductProvider`        | Catalogue load, search query, category filter, history |
| `FavoritesProvider`      | Toggle/persist favourite ids                           |
| `CartProvider`           | Quantities, line totals, grand total, savings          |
| `RecommendationProvider` | Bridges cart + catalogue into the recommender          |

All business logic lives in providers / use cases — widgets only render and
forward events.

## AI Smart Recommendations

`GetRecommendations` (domain) scores every candidate product against the user's
behaviour — a weighted blend of **category affinity, brand affinity, tag
overlap, price affinity, and intrinsic rating**. Cart items weigh more than
merely-viewed items; with no signal it falls back to top-rated products (never
random). Surfaced as the **"Recommended for You"** carousel on Home.

## Performance

* `ListView.builder` / `SliverGrid` with builder delegates everywhere.
* `const` constructors throughout; `ValueKey`s on list items.
* `Selector` widgets isolate rebuilds (e.g. the favourite heart and cart badge
  rebuild independently of their lists).
* `CachedNetworkImage` for efficient, cached image loading with placeholders.
* `IndexedStack` preserves tab state and scroll position.

---

## Troubleshooting

| Problem                                   | Fix                                                          |
|-------------------------------------------|-------------------------------------------------------------|
| Stale build / odd errors after upgrading  | `flutter clean && flutter pub get`                          |
| Products don't load                       | Check internet connectivity (the app needs dummyjson.com)   |
| Windows build fails                       | Install VS "Desktop development with C++"; re-run `flutter doctor` |
| No devices listed                         | Start an emulator, plug in a device, or use `-d chrome`     |
