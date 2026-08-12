# Application Architecture & Core Service Standards

## Core UI & Utility References
- **Color Definitions**: Always use `colors.dart` (`lib/application/core/theme/colors.dart`) for all UI colors across pages. Never hardcode colors or color values inline.
- **Text Styles**: Always use `text_styles.dart` (`lib/application/core/theme/text_styles.dart`) for all text styling across the app. Never hardcode `TextStyle` objects inline.
- **Page Navigation & Routing**: Always use `app_route.dart` (`lib/application/core/route/app_route.dart`) for navigating between pages. Never use raw `Navigator.push`/`MaterialPageRoute` directly in Presentation code.
- **Custom Messages & Feedback**: Always use `message_service.dart` (`lib/application/core/utils/message_service.dart`) for displaying custom messages, snackbars, toasts, or UI feedback. Never call `ScaffoldMessenger`/`SnackBar` directly.
- **Asset & Icon References**: Always use `app_assets.dart` (`AppAssets`) to reference images, webp files, and SVG icons. If an asset exists in an asset directory but is not declared in `app_assets.dart`, add its constant definition to `app_assets.dart` first before referencing it in UI code.
- **Extensibility Requirement**: If a required color, text style, route, asset, or message helper is missing from these core files, add the definition to the appropriate file (`colors.dart`, `text_styles.dart`, `app_route.dart`, `app_assets.dart`, or `message_service.dart`) first, and then reference it in the page/component.

## State Management
- Use `flutter_bloc` (`Bloc`/`Cubit`) as the primary state management pattern across the app. Avoid `setState` as much as possible, using it only when strictly necessary for local, transient widget state (e.g. a `TextField` focus toggle, an animation controller tick).
- All BLoC/Cubit **states** and **models** must be built with `Freezed` (`@freezed`) unions. No hand-written model or state class should be added when a Freezed union covers the case — do not reintroduce manual `Equatable` boilerplate for new features.
- Every BLoC must expose a sealed set of states (e.g. `initial`, `loading`, `success`, `failure`) as `Freezed` union factories on a single sealed state class — not boolean flags on one state object, and not hand-rolled subclasses extending an abstract base.
- Every state consumer (`BlocBuilder`, `BlocListener`, etc.) must use the generated `.when`/`.map` (or `.maybeWhen`/`.maybeMap` only where a default branch is intentional) so new states cause a compile error if unhandled, rather than being silently ignored.

### Reference: Freezed State Template
```dart
// application/order_tracking_state.dart
import 'package:freezed_annotation/freezed_annotation.dart';
import '../domain/order_tracking_model.dart';

part 'order_tracking_state.freezed.dart';

@freezed
class OrderTrackingState with _$OrderTrackingState {
  const factory OrderTrackingState.initial() = OrderTrackingInitial;
  const factory OrderTrackingState.loading() = OrderTrackingLoading;
  const factory OrderTrackingState.success(OrderModel order) = OrderTrackingSuccess;
  const factory OrderTrackingState.failure(String message) = OrderTrackingFailure;
}
```

### Reference: Freezed Model Template
```dart
// domain/order_tracking_model.dart
import 'package:freezed_annotation/freezed_annotation.dart';

part 'order_tracking_model.freezed.dart';
part 'order_tracking_model.g.dart';

@freezed
class OrderModel with _$OrderModel {
  const factory OrderModel({
    required String id,
    required String status,
    String? driverName,
  }) = _OrderModel;

  factory OrderModel.fromJson(Map<String, dynamic> json) =>
      _$OrderModelFromJson(json);
}
```

- `copyWith`, `==`/`hashCode`, `toString`, and (with `json_serializable`) `fromJson`/`toJson` are generated — never hand-write these for a Freezed class.
- Run `dart run build_runner build --delete-conflicting-outputs` (or `watch` during active development) after adding/editing any `@freezed` class. Generated `.freezed.dart` / `.g.dart` files must be committed alongside the source file, not left stale or gitignored.

## Reusable UI & Data Widgets
- Any widget designed to display data (e.g., lists, cards, badges, detail rows) that will eventually connect to API endpoints must be built as a modular, decoupled, and reusable component so it can be used seamlessly across multiple pages.
- Reusable widgets must accept data via constructor parameters only — never reach into a BLoC/facade directly from a shared component.

## 4-Layer Feature Architecture
Every feature implementation and API integration must strictly follow this structure and this folder convention:

```
lib/application/features/<feature_name>/
  domain/
    i_<feature_name>_facade.dart      # abstract interface
    <feature_name>_model.dart         # Freezed data models (+ .freezed.dart, .g.dart)
  infrastructure/
    <feature_name>_facade_impl.dart   # implements I<Feature>Facade using DioClient
  application/
    <feature_name>_bloc.dart
    <feature_name>_event.dart
    <feature_name>_state.dart         # Freezed sealed state union
  presentation/
    <feature_name>_page.dart
    widgets/
```

- **Domain**: Abstract facade interfaces (`I[Feature]Facade`) and Freezed data models. No Dio, no `flutter_bloc` imports here.
- **Infrastructure**: Implementation (`I[Feature]FacadeImpl`) using `DioClient`. Must catch `DioException` and map it to a domain-level `Failure`/error type — never let a raw `DioException` escape to the Application layer.
- **Application**: BLoC (`flutter_bloc`) for state management and business logic, driven by a Freezed state union. Calls the facade interface only — never `DioClient` directly.
- **Presentation**: UI widgets, components, and pages. Dispatches events to the BLoC and renders state via `BlocBuilder`/`BlocListener` using `.when`/`.map` — never calls the facade or `DioClient` directly.

### Reference: Facade Interface & Impl Template
```dart
// domain/i_order_tracking_facade.dart
abstract class IOrderTrackingFacade {
  Future<Either<Failure, OrderModel>> fetchOrder(String orderId);
}

// infrastructure/order_tracking_facade_impl.dart
class OrderTrackingFacadeImpl implements IOrderTrackingFacade {
  OrderTrackingFacadeImpl(this._dioClient);
  final DioClient _dioClient;

  @override
  Future<Either<Failure, OrderModel>> fetchOrder(String orderId) async {
    try {
      final response = await _dioClient.get('/orders/$orderId');
      return Right(OrderModel.fromJson(response.data));
    } on DioException catch (e) {
      return Left(Failure.fromDioException(e));
    }
  }
}
```
> Note: `Either`/`Failure` here is illustrative of consistent error propagation — confirm which result-wrapping pattern (custom `Result` class, `Either`, or try/catch bubbling to BLoC) this project has standardized on, and use that consistently across every facade. `Failure` itself should also be a `@freezed` union (e.g. `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`) so it benefits from the same exhaustive-matching guarantees as state classes.

## Architecture Skepticism & Anti-Patterns
Never use:
- Hand-written `Equatable` boilerplate for new models/states where a `Freezed` union covers the case — this project standardizes on `Freezed` + `json_serializable` to eliminate manual `copyWith`/`==`/`props` bugs and get compiler-enforced exhaustive state handling. Do not introduce hand-rolled Equatable classes "just for one feature."
- `ChangeNotifier` / `Provider` for business state.
- Direct API calls (`Dio`, `http`) from Presentation/UI layers.
- Raw `ScaffoldMessenger`/`SnackBar` calls outside `message_service.dart`.
- Raw `Navigator` calls outside `app_route.dart`.
- Committing code with stale or missing generated files (`.freezed.dart` / `.g.dart` out of sync with source, or generated files left out of version control).

Refactor any such attempts to adhere strictly to the 4-layer Facade / BLoC / Freezed / `MessageService` architecture.

## Package & Dependency Organization
- When modifying or refactoring packages in `pubspec.yaml`, strictly separate runtime application packages under `dependencies` from development, linting, build, and code generation packages under `dev_dependencies`.
- Required additions for this convention:
  - `dependencies`: `freezed_annotation`, `json_annotation`
  - `dev_dependencies`: `freezed`, `build_runner`, `json_serializable`
- Remove any dependencies that do not align with or violate the architecture requirements defined in this file, including `provider`. (`freezed`/`freezed_annotation` are now required, not banned.)

## Multi-Device Responsive Design & Layout Adaptation
During image/design to UI conversion:
- Ensure full responsiveness across small, medium, and large Android & iOS phones, as well as Android tablets and iPads in both portrait and landscape orientations.
- Use adaptive layout strategies (e.g., split-view / dual-pane layouts in landscape mode) whenever it enhances UI/UX.
- Strictly use `responsive_layout.dart` and `responsive.utils.dart` for all sizing, spacing, padding, and layout breakpoints.

## Performance Optimization & Code Quality
- Strictly use `const` constructors for Widgets, styles, and collections everywhere possible to reduce GC rebuild overhead.
- Never use deprecated Dart/Flutter APIs, methods, or parameters. Replace deprecated code immediately with current recommended practices.
- Avoid dead code, unreferenced functions/variables, or unused imports across the codebase.
- Run `build_runner` before committing any change to a `@freezed`/`@JsonSerializable` file; CI should fail the build if generated output is out of date (`build_runner build --delete-conflicting-outputs` should produce a clean diff).

## Animation Performance & Jank Warnings
After implementing UI or animations, evaluate for potential high jank risks (e.g., un-cached heavy builds inside animation callbacks, excessive Opacity/ClipRRect widgets during motion, missing `RepaintBoundary`, or un-optimized list scrolling). Proactively warn the user about any jank risks and provide optimized alternatives.

## Loading UI & Skeletonizer
For all loading states across screens and widgets, use the `skeletonizer` package configured with the `.shimmer` effect to provide smooth, consistent visual placeholders.

## Error Handling Contract
- Every `IFacadeImpl` method must catch `DioException` at the boundary and translate it into a typed `Failure` union (e.g. `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`) — never propagate a raw `DioException` past Infrastructure.
- BLoCs must never throw uncaught exceptions from event handlers; all facade calls are awaited and their failure branch mapped to a `*Failure` state via the Freezed state union.
- User-facing error text shown via `MessageService` should be derived from the typed `Failure` (e.g. via `.when`/`.map` on the `Failure` union), not the raw exception message, so messaging stays consistent and localizable.

## Testing Expectations
- New facades should be written against the abstract interface (`I[Feature]Facade`) so they can be mocked in BLoC tests without hitting `DioClient`.
- BLoC tests should use `bloc_test` and assert exact state sequences (including intermediate `loading` states) using Freezed's generated `==`, not just the final state.
- Model equality/serialization round-trip tests should rely on Freezed's generated `==`/`toJson`/`fromJson` rather than manual field-by-field assertions.