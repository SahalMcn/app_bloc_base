# Application Architecture & Core Service Standards

## Core UI & Utility References
- **Color Definitions**: Always use `colors.dart` (`lib/core/theme/colors.dart`) for all UI colors across pages. Never hardcode colors or color values inline.
- **Text Styles**: Always use `text_styles.dart` (`lib/core/theme/text_styles.dart`) for all text styling across the app. Never hardcode `TextStyle` objects inline.
- **Page Navigation & Routing**: Always use `app_route.dart` (`lib/core/route/app_route.dart`) for navigating between pages. Never use raw `Navigator.push`/`MaterialPageRoute` directly in Presentation code.
- **Custom Messages & Feedback**: Always use `message_service.dart` (`lib/core/utils/message_service.dart`) for displaying custom messages, snackbars, toasts, or UI feedback. Never call `ScaffoldMessenger`/`SnackBar` directly.
- **Asset & Icon References**: Always use `app_assets.dart` (`AppAssets`) to reference images, webp files, and SVG icons. If an asset exists in an asset directory but is not declared in `app_assets.dart`, add its constant definition first before referencing it in UI code.
- **Extensibility Requirement**: If a required color, text style, route, asset, or message helper is missing from these core files, add the definition to the appropriate file first, and then reference it in the page/component.

## State Management
- Use `flutter_bloc` (`Bloc`) as the primary state management pattern across the app. Avoid `setState` as much as possible, using it only when strictly necessary for local, transient widget state (e.g. a `TextField` focus toggle, an animation controller tick).
- All BLoC **states** should be defined using `Freezed` for concise immutable state definitions and union types.
- Every BLoC state should typically expose a `[Feature]Status` enum or utilize Freezed unions (`initial`, `loading`, `success`, `failure`).
- State consumers (`BlocBuilder`, `BlocListener`, `BlocConsumer`) can branch on `.when`/`.map` or `state.status`.
- Events are handled with `on<Event>((event, emit) => ...)` registered in the Bloc constructor.

### Reference: Freezed State Template
```dart
// application/blocs/order_tracking/order_tracking_state.dart
import 'package:equatable/equatable.dart';
import '../../../domain/models/order_model.dart';

enum OrderTrackingStatus { initial, loading, success, failure }

class OrderTrackingState extends Equatable {
  const OrderTrackingState({
    this.status = OrderTrackingStatus.initial,
    this.order,
    this.errorMessage,
  });

  final OrderTrackingStatus status;
  final OrderModel? order;
  final String? errorMessage;

  OrderTrackingState copyWith({
    OrderTrackingStatus? status,
    OrderModel? order,
    String? errorMessage,
  }) {
    return OrderTrackingState(
      status: status ?? this.status,
      order: order ?? this.order,
      errorMessage: errorMessage ?? this.errorMessage,
    );
  }

  @override
  List<Object?> get props => [status, order, errorMessage];
}
```

### Reference: Plain Model Template
```dart
// domain/models/order_model.dart
class OrderModel {
  const OrderModel({
    required this.id,
    required this.status,
    this.driverName,
  });

  final String id;
  final String status;
  final String? driverName;

  factory OrderModel.fromJson(Map<String, dynamic> json) {
    return OrderModel(
      id: json['id'] as String,
      status: json['status'] as String,
      driverName: json['driverName'] as String?,
    );
  }

  Map<String, dynamic> toJson() => {
        'id': id,
        'status': status,
        'driverName': driverName,
      };
}
```

- `copyWith`, `fromJson`, and `toJson` are hand-written on every model/state — no code generation, no `.freezed.dart`/`.g.dart` files, no `build_runner` step for models or states.

## Reusable UI & Data Widgets
- Any widget designed to display data (e.g., lists, cards, badges, detail rows) that will eventually connect to API endpoints must be built as a modular, decoupled, and reusable component so it can be used seamlessly across multiple pages.
- Reusable widgets must accept data via constructor parameters only — never reach into a BLoC/facade directly from a shared component.

## 4-Layer Feature Architecture (MANDATORY)

Every feature implementation and API integration **must** strictly follow this exact structure. Deviating from this layout — merging layers, skipping folders, or placing files outside their designated layer — is not permitted under any circumstances:

```
lib/
  main.dart
  core/
    theme/
      colors.dart
      text_styles.dart
    route/
      app_route.dart
    utils/
      message_service.dart
      logger.dart
    network/
      dio_client.dart
    di/
      injection.dart              # get_it + injectable setup
  domain/
    i_facades/
      i_<feature_name>_facade.dart   # MANDATORY: Abstract interface
    models/
      <feature_name>_model.dart      # MANDATORY: plain Dart model, manual fromJson/toJson
    failures/
      main_failure.dart              # Shared MainFailure union
  infrastructure/
    facades_impl/
      <feature_name>_facade_impl.dart  # MANDATORY: Impl using DioClient, @LazySingleton(as: I<Feature>Facade)
  application/
    blocs/
      <feature_name>/
        <feature_name>_bloc.dart       # MANDATORY: flutter_bloc implementation
        <feature_name>_event.dart      # MANDATORY
        <feature_name>_state.dart      # MANDATORY: Equatable state w/ status enum
  presentation/
   <feature_name>/
      <feature_name>_page.dart         # MANDATORY: UI components and pages
      widgets/                 # MANDATORY: feature-scoped reusable widgets
```

- **This structure is required for every new feature, with no exceptions.** A feature is not considered complete or mergeable unless all four layers (`domain/`, `infrastructure/`, `application/`, `presentation/`) are represented for it and populated according to their designated responsibility.
- **Domain**: Abstract facade interfaces (`I[Feature]Facade`) and plain data models only. No Dio, no `flutter_bloc` imports here — this is a hard boundary.
- **Infrastructure**: Implementation (`I[Feature]FacadeImpl`) using `DioClient`. Must catch `DioException` and map it to `MainFailure` — a raw `DioException` must never escape to the Application layer. Annotated `@LazySingleton(as: I[Feature]Facade)`.
- **Application**: BLoC (`flutter_bloc`) for state management and business logic, driven by an `Equatable` state with a status enum. Calls the facade interface only, injected via `get_it` — direct `DioClient` access or manual facade instantiation from this layer is prohibited.
- **Presentation**: UI widgets, components, and pages. Dispatches events to the BLoC and renders state via `BlocBuilder`/`BlocListener`/`BlocConsumer` switching on `state.status` — direct calls to the facade or `DioClient` from this layer are prohibited.
- **Refactor requirement**: Any existing feature found not conforming to this exact folder/layer structure must be refactored to match it before further work is added to that feature.

### Reference: Facade Interface, Impl & DI Template
```dart
// domain/i_facades/i_order_tracking_facade.dart
import 'package:dartz/dartz.dart';
import '../failures/main_failure.dart';
import '../models/order_model.dart';

typedef ResultFuture<T> = Future<Either<MainFailure, T>>;

abstract class IOrderTrackingFacade {
  ResultFuture<OrderModel> fetchOrder(String orderId);
}
```

```dart
// infrastructure/facades_impl/order_tracking_facade_impl.dart
import 'package:injectable/injectable.dart';
import 'package:dartz/dartz.dart';
import 'package:dio/dio.dart';
import '../../core/network/dio_client.dart';
import '../../core/utils/logger.dart';
import '../../domain/i_facades/i_order_tracking_facade.dart';
import '../../domain/failures/main_failure.dart';
import '../../domain/models/order_model.dart';

@LazySingleton(as: IOrderTrackingFacade)
class OrderTrackingFacadeImpl implements IOrderTrackingFacade {
  OrderTrackingFacadeImpl(this._dioClient);
  final DioClient _dioClient;

  @override
  ResultFuture<OrderModel> fetchOrder(String orderId) async {
    try {
      final response = await _dioClient.get('/orders/$orderId');
      return Right(OrderModel.fromJson(response.data));
    } on DioException catch (e) {
      Logger.logError('fetchOrder failed', e);
      return Left(MainFailure.fromDioException(e));
    }
  }
}
```

```dart
// application/blocs/order_tracking/order_tracking_bloc.dart
import 'package:flutter_bloc/flutter_bloc.dart';
import '../../../domain/i_facades/i_order_tracking_facade.dart';
import 'order_tracking_event.dart';
import 'order_tracking_state.dart';

class OrderTrackingBloc extends Bloc<OrderTrackingEvent, OrderTrackingState> {
  OrderTrackingBloc(this._facade) : super(const OrderTrackingState()) {
    on<FetchOrderRequested>((event, emit) async {
      emit(state.copyWith(status: OrderTrackingStatus.loading));
      final result = await _facade.fetchOrder(event.orderId);
      result.fold(
        (failure) => emit(state.copyWith(
          status: OrderTrackingStatus.failure,
          errorMessage: failure.message,
        )),
        (order) => emit(state.copyWith(
          status: OrderTrackingStatus.success,
          order: order,
        )),
      );
    });
  }

  final IOrderTrackingFacade _facade;
}
```

- Facades are **never instantiated manually**. Blocs receive them via constructor injection, resolved through `get_it` (`getIt<IOrderTrackingFacade>()`) at the point the Bloc is provided (typically in a `BlocProvider` using `getIt<OrderTrackingBloc>()`, itself registered with `@injectable`/`@LazySingleton`).

## Architecture Skepticism & Anti-Patterns
Never use:
- `ChangeNotifier` / `Provider` for business state.
- Direct API calls (`Dio`, `http`) from Presentation/UI layers.
- Raw `ScaffoldMessenger`/`SnackBar` calls outside `message_service.dart`.
- Raw `Navigator` calls outside `app_route.dart`.
- Manually instantiated facades (`OrderTrackingFacadeImpl()`) anywhere outside DI registration — always resolve via `get_it`.
- Raw exception types (`DioException`, etc.) or plain strings surfacing in Bloc states — always map to `MainFailure` first.

Refactor any such attempts to adhere strictly to the 4-layer Facade / BLoC / Equatable / dartz / injectable / `MessageService` architecture.

## Package & Dependency Organization
- When modifying or refactoring packages in `pubspec.yaml`, strictly separate runtime application packages under `dependencies` from development, linting, build, and code generation packages under `dev_dependencies`.
- Required additions for this convention:
  - `dependencies`: `flutter_bloc`, `equatable`, `dartz`, `dio`, `injectable`, `get_it`
  - `dev_dependencies`: `injectable_generator`, `build_runner`
- Remove any dependencies that do not align with or violate the architecture requirements defined in this file, including `provider` and `freezed`/`freezed_annotation`/`json_serializable` (not used in this project).

## Multi-Device Responsive Design & Layout Adaptation
During image/design to UI conversion:
- Ensure full responsiveness across small, medium, and large Android & iOS phones, as well as Android tablets and iPads in both portrait and landscape orientations.
- Use adaptive layout strategies (e.g., split-view / dual-pane layouts in landscape mode) whenever it enhances UI/UX.
- Strictly use `responsive_layout.dart` and `responsive.utils.dart` for all sizing, spacing, padding, and layout breakpoints.

## Performance Optimization & Code Quality
- Strictly use `const` constructors for Widgets, styles, and collections everywhere possible to reduce GC rebuild overhead.
- Never use deprecated Dart/Flutter APIs, methods, or parameters. Replace deprecated code immediately with current recommended practices.
- Avoid dead code, unreferenced functions/variables, or unused imports across the codebase.
- Run `build_runner` before committing any change to an `@injectable`/`@LazySingleton` class so the DI config (`injection.config.dart`) stays in sync; CI should fail the build if generated DI output is out of date.

## Animation Performance & Jank Warnings
After implementing UI or animations, evaluate for potential high jank risks (e.g., un-cached heavy builds inside animation callbacks, excessive Opacity/ClipRRect widgets during motion, missing `RepaintBoundary`, or un-optimized list scrolling). Proactively warn the user about any jank risks and provide optimized alternatives.

## Loading UI & Skeletonizer
For all loading states across screens and widgets, use the `skeletonizer` package configured with the `.shimmer` effect to provide smooth, consistent visual placeholders. Loading is driven by `state.status == [Feature]Status.loading`.

## Error Handling Contract
- Every `IFacadeImpl` method must catch `DioException` at the boundary and translate it into a `MainFailure` (e.g. `NetworkFailure`, `ServerFailure`, `UnauthorizedFailure`) — never propagate a raw `DioException` past Infrastructure.
- All facade methods return `ResultFuture<T>` (`Future<Either<MainFailure, T>>`) and are resolved in the Bloc using `.fold()` — never `try/catch` around a facade call in the Bloc, and never `.getOrElse`/unsafe unwrapping.
- BLoCs must never throw uncaught exceptions from event handlers; every branch of `.fold()` maps to either a `failure` or `success` status update.
- User-facing error text shown via `MessageService` should be derived from the typed `MainFailure` (e.g. via a `when`/switch on the failure variant), not the raw exception message, so messaging stays consistent and localizable. Use `MessageService.showApiError` for these.
- Mandatory logging: every caught error in Infrastructure and every failure branch reached in a Bloc must call `Logger.logError`; significant lifecycle events (facade calls issued, states emitted) should use `Logger.logInfo` where useful for debugging.

## Testing Expectations
- New facades should be written against the abstract interface (`I[Feature]Facade`) so they can be mocked in BLoC tests without hitting `DioClient`.
- BLoC tests should use `bloc_test` and assert exact state sequences (including intermediate `loading` states) using `Equatable`'s `==` (via `props`), not just the final state.
- Model equality/serialization round-trip tests should manually construct expected models and assert against `toJson`/`fromJson` output field-by-field, since there is no generated `==`/serialization to lean on.
- DI wiring should be tested (or at minimum sanity-checked) by resolving each registered facade via `getIt<IFeatureFacade>()` in a test harness to catch missing/misconfigured `@LazySingleton` registrations early.