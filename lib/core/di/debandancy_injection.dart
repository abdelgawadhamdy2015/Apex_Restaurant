import 'package:apex_restaurant/core/router/router.dart';
import 'package:apex_restaurant/core/service/calculation_api_service.dart';
import 'package:apex_restaurant/core/service/calculation_dio_factory.dart';
import 'package:apex_restaurant/core/shared/language_service/language_service.dart';
import 'package:apex_restaurant/core/shared/datasource/shared_datasource.dart';
import 'package:apex_restaurant/core/shared/repo/shared_repo.dart';
import 'package:apex_restaurant/core/shared/usescase/shared_usescase.dart';
import 'package:apex_restaurant/featchers/calculation/data/datasources/calculation_remote_data_source.dart';
import 'package:apex_restaurant/featchers/calculation/data/repositories/calculation_repository_impl.dart';
import 'package:apex_restaurant/featchers/calculation/domain/repositories/calculation_repository.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/add_item_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/apply_discount_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/clear_calculation_items_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/edit_calculation_item_usecase.dart.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/edit_list_of_item_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/open_new_cart_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/remove_calculation_cart_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/remove_calculation_item_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/set_pos_type_usecase.dart';
import 'package:apex_restaurant/featchers/calculation/domain/usecases/voucher_usecases.dart';
import 'package:apex_restaurant/featchers/more_actions/data/datasource/more_action_datasource.dart';
import 'package:apex_restaurant/featchers/more_actions/data/repo/more_action_repo_imp.dart';
import 'package:apex_restaurant/featchers/more_actions/domain/repo/more_actions_repo.dart';
import 'package:apex_restaurant/featchers/more_actions/domain/usescase/more_actions_usescase.dart';
import 'package:apex_restaurant/featchers/more_actions/presentation/bloc/more_actions_bloc.dart';
import 'package:material_ui/material_ui.dart';

import '../service/api_service.dart';
import '../service/dio_factory.dart';
import '../settings/settings_cubit.dart';
import '../../featchers/cart/data/datasource/cart_remote_datasource.dart';
import '../../featchers/cart/data/repo/cart_repo_imp.dart';
import '../../featchers/cart/domain/repo/cart_repo.dart';
import '../../featchers/cart/domain/usescase/cart_usescase.dart';
import '../../featchers/cart/presentation/bloc/cart_bloc.dart';
import '../../featchers/home/data/datasource/menu_remote_datasource.dart';
import '../../featchers/home/data/repo_imp/home_repo_imp.dart';
import '../../featchers/home/domain/repo/home_repo.dart';
import '../../featchers/home/domain/usecases/home_usecases.dart';
import '../../featchers/home/presentation/bloc/home_bloc.dart';
import '../../featchers/auth/data/datasource/auth_datasource.dart';
import '../../featchers/auth/data/repo_imp/login_repo.dart';
import '../../featchers/auth/domain/repo/auth_repo.dart';
import '../../featchers/auth/domain/usecases/auth_usecase.dart';
import '../../featchers/auth/presentation/bloc/auth_bloc.dart';
import '../../featchers/orders/data/datasource/orders_remote_data_source.dart';
import '../../featchers/orders/data/repo/order_repository_imp.dart';
import '../../featchers/orders/domain/repo/orders_repository.dart';
import '../../featchers/orders/domain/usescase/orders_usescase.dart';
import '../../featchers/orders/presentation/bloc/orders_bloc.dart';
import '../../featchers/payment/data/datasource/payment_remote_data_source.dart';
import '../../featchers/payment/data/repo/payment_repository_impl.dart';
import '../../featchers/payment/domain/repo/payment_repository.dart';
import '../../featchers/payment/domain/usecase/process_payment_usecase.dart';
import '../../featchers/payment/presentation/bloc/payment_bloc.dart';
import '../../featchers/pos/data/datasources/pos_remote_datasource.dart';
import '../../featchers/pos/data/repositories/pos_repository_impl.dart';
import '../../featchers/pos/domain/repositories/pos_repository.dart';
import '../../featchers/pos/domain/usecases/pos_usecases.dart';
import '../../featchers/pos/presentation/bloc/pos_bloc.dart';
import '../../featchers/tables/data/datasource/tables_remote_data_source.dart';
import '../../featchers/tables/data/repo/tables_repository_impl.dart';
import '../../featchers/tables/domain/repo/tables_repository.dart';
import '../../featchers/tables/domain/usescase/tables_usecase.dart';
import '../../featchers/tables/presentation/bloc/tables_bloc.dart';
import 'package:get_it/get_it.dart';
import 'package:shared_preferences/shared_preferences.dart';

final getIt = GetIt.instance;
Future<void> setupGetIt() async {
  /// ─────────────────────────────────────────────────────────
  /// Core
  /// ─────────────────────────────────────────────────────────

  /// Calcualtion System
  final calculationDio = CalculationDioFactory.create();

  getIt.registerLazySingleton<CalculationApiService>(
    () => CalculationApiService(calculationDio),
  );

  getIt.registerLazySingleton<CalculationRemoteDataSource>(
    () => CalculationRemoteDataSourceImpl(getIt<CalculationApiService>()),
  );

  getIt.registerLazySingleton<CalculationRepository>(
    () => CalculationRepositoryImpl(getIt<CalculationRemoteDataSource>()),
  );

  getIt.registerLazySingleton(
    () => OpenNewCalculationCartUseCase(getIt<CalculationRepository>()),
  );

  getIt.registerLazySingleton(
    () => AddCalculationItemUseCase(getIt<CalculationRepository>()),
  );
  getIt.registerLazySingleton(
    () => EditCalculationItemUseCase(getIt<CalculationRepository>()),
  );

  getIt.registerLazySingleton(
    () => RemoveCalculationItemUsecase(getIt<CalculationRepository>()),
  );
  getIt.registerLazySingleton(
    () => ClearCalculationItemsUseCase(getIt<CalculationRepository>()),
  );

  getIt.registerLazySingleton(
    () => RemoveCalculationCartUseCase(getIt<CalculationRepository>()),
  );

  getIt.registerLazySingleton(
    () => SetCalculationPosTypeUseCase(getIt<CalculationRepository>()),
  );
  getIt.registerLazySingleton(
    () => SetDiscountOnTotalUseCase(getIt<CalculationRepository>()),
  );
  getIt.registerLazySingleton(
    () => AddCalculationVoucherUseCase(getIt<CalculationRepository>()),
  );
  getIt.registerLazySingleton(
    () => RemoveCalculationVoucherUseCase(getIt<CalculationRepository>()),
  );
  getIt.registerLazySingleton(
    () => EditListOfItemUsecase(getIt<CalculationRepository>()),
  );

  // core
  final dio = await DioFactory.getDio();

  getIt.registerLazySingleton<ApiService>(() => ApiService(dio));

  getIt.registerLazySingleton<GlobalKey<NavigatorState>>(
    () => AppRouter.navigatorKey,
  );
  // settings
  final prefs = await SharedPreferences.getInstance();
  getIt.registerLazySingleton<SharedPreferences>(() => prefs);
  getIt.registerLazySingleton<SettingsCubit>(
    () => SettingsCubit(getIt<SharedPreferences>()),
  );

  /// ─────────────────────────────────────────────────────────
  /// Data Sources
  /// ─────────────────────────────────────────────────────────

  // Shared
  getIt.registerLazySingleton<SharedDatasource>(
    () => SharedDatasourceImpl(getIt<ApiService>()),
  );
  getIt.registerLazySingleton<LanguageService>(
    () => LanguageServiceImpl(getIt<GlobalKey<NavigatorState>>()),
  );
  // AUTH
  getIt.registerLazySingleton<AuthDatasource>(
    () => AuthDatasourceImp(getIt<ApiService>()),
  );

  //HOME
  getIt.registerLazySingleton<HomeDatasource>(
    () => HomeDatasourceImpl(getIt<ApiService>()),
  );
  //POS
  getIt.registerLazySingleton<PosRemoteDataSource>(
    () => PosRemoteDataSourceImpl(getIt<ApiService>()),
  );

  //Cart
  getIt.registerLazySingleton<CartRemoteDataSource>(
    () => CartRemoteDataSourceImpl(getIt<ApiService>()),
  );

  //Payment
  getIt.registerLazySingleton<PaymentRemoteDataSource>(
    () => PaymentRemoteDataSourceImpl(getIt<ApiService>()),
  );

  //Orders
  getIt.registerLazySingleton<OrdersRemoteDataSource>(
    () => OrdersRemoteDataSourceImpl(getIt<ApiService>()),
  );

  // Tables
  getIt.registerLazySingleton<TablesRemoteDataSource>(
    () => TablesRemoteDataSourceImpl(getIt<ApiService>()),
  );

  // More Actions
  getIt.registerLazySingleton<MoreActionDatasource>(
    () => MoreActionsRemoteDataSourceImpl(getIt<ApiService>()),
  );

  /// ─────────────────────────────────────────────────────────
  /// Repositories
  /// ─────────────────────────────────────────────────────────

  //  Shared
  getIt.registerLazySingleton<SharedRepository>(
    () => SharedRepositoryImpl(getIt<SharedDatasource>()),
  );
  // AUTH
  getIt.registerLazySingleton<AuthRepo>(
    () => AuthRepoImp(getIt<AuthDatasource>()),
  );

  //HOME
  getIt.registerLazySingleton<HomeRepository>(
    () => HomeRepoImpl(getIt<HomeDatasource>()),
  );

  //POS
  getIt.registerLazySingleton<PosRepository>(
    () => PosRepositoryImpl(getIt<PosRemoteDataSource>()),
  );

  // Cart
  getIt.registerLazySingleton<CartRepository>(
    () => CartRepositoryImpl(getIt<CartRemoteDataSource>()),
  );

  // Payment
  getIt.registerLazySingleton<PaymentRepository>(
    () => PaymentRepositoryImpl(getIt<PaymentRemoteDataSource>()),
  );

  // Orders
  getIt.registerLazySingleton<OrdersRepository>(
    () => OrdersRepositoryImpl(getIt<OrdersRemoteDataSource>()),
  );

  // Tables
  getIt.registerLazySingleton<TablesRepository>(
    () => TablesRepositoryImpl(getIt<TablesRemoteDataSource>()),
  );
  // More Actions
  getIt.registerLazySingleton<MoreActionsRepo>(
    () => MoreActionRepoImp(getIt<MoreActionDatasource>()),
  );

  /// ─────────────────────────────────────────────────────────
  /// Use Cases
  /// ─────────────────────────────────────────────────────────

  // Shared
  getIt.registerLazySingleton(
    () => PrintKitchenUseCase(getIt<SharedRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetInvoiceReportUseCase(getIt<SharedRepository>()),
  );
  getIt.registerLazySingleton(
    () => SaveRestaurantPosReturnInvoiceUseCase(getIt<SharedRepository>()),
  );
  // AUTH
  getIt.registerLazySingleton(() => LoginUsecase(getIt<AuthRepo>()));

  //HOME
  getIt.registerLazySingleton(
    () => GetEmployeeBranchesUseCase(getIt<HomeRepository>()),
  );

  getIt.registerLazySingleton(
    () => GetUserDataUseCase(getIt<HomeRepository>()),
  );

  getIt.registerLazySingleton(
    () => OpenRestaurantPosUseCase(getIt<HomeRepository>()),
  );

  getIt.registerLazySingleton(
    () => OpenRestaurantPosSessionUseCase(getIt<HomeRepository>()),
  );

  getIt.registerLazySingleton(
    () => GetAllTreasuryByUserDropDownUseCase(getIt<HomeRepository>()),
  );
  getIt.registerLazySingleton(
    () => UpdatedSelectedBranchUseCase(getIt<HomeRepository>()),
  );

  //POS
  getIt.registerLazySingleton(
    () => GetMenuCategoriesUseCase(getIt<PosRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetPosMenuItemsUseCase(getIt<PosRepository>()),
  );

  getIt.registerLazySingleton(
    () => GetFoodAdditivesUseCase(getIt<PosRepository>()),
  );

  getIt.registerLazySingleton(() => GetSettingsUseCase(getIt<PosRepository>()));
  getIt.registerLazySingleton(
    () => GetUserSettingsUseCase(getIt<PosRepository>()),
  );

  getIt.registerLazySingleton(
    () => CloseRestaurantPosSessionUseCase(getIt<PosRepository>()),
  );

  getIt.registerLazySingleton(
    () => CurrentRestaurantPosSessionUseCase(getIt<PosRepository>()),
  );

  // cart
  getIt.registerLazySingleton(() => GetWaitersUseCase(getIt<CartRepository>()));
  getIt.registerLazySingleton(
    () => GetDeliveryAgentsUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => ApplyDiscountUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetAllDeliveryCompanyUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => SavePendingRestaurantPosInvoiceUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => SaveBookingTableRestaurantPosInvoiceUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetAllPosClientsUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => AddPosClientUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => UpdatePosClientUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetDynamicInvoiceDiscountUseCase(getIt<CartRepository>()),
  );
  getIt.registerLazySingleton(
    () => CheckVoucherUseCase(getIt<CartRepository>()),
  );

  // Payment
  getIt.registerLazySingleton(
    () => SavePaymentRestaurantPosInvoiceUseCase(getIt<PaymentRepository>()),
  );

  getIt.registerLazySingleton(
    () => PaymentMethodsUseCase(getIt<PaymentRepository>()),
  );
  // Orders
  getIt.registerLazySingleton(
    () => GetPindingInvoicesUseCase(getIt<OrdersRepository>()),
  );

  getIt.registerLazySingleton(
    () => GetPreviousOrdersUseCase(getIt<OrdersRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetPosInvoiceDataByIdUseCase(getIt<OrdersRepository>()),
  );
  getIt.registerLazySingleton(
    () => DeleteHeldOrderUseCase(getIt<OrdersRepository>()),
  );

  // Tables
  getIt.registerLazySingleton(
    () => GetFloorsUseCase(getIt<TablesRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetTablesUseCase(getIt<TablesRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetReservationsUseCase(getIt<TablesRepository>()),
  );
  getIt.registerLazySingleton(
    () => CreateReservationUseCase(getIt<TablesRepository>()),
  );
  getIt.registerLazySingleton(
    () => CancelReservationUseCase(getIt<TablesRepository>()),
  );
  getIt.registerLazySingleton(
    () => GetPindingTableInvoiceUseCase(getIt<TablesRepository>()),
  );
  getIt.registerLazySingleton(
    () => EditReservationUseCase(getIt<TablesRepository>()),
  );

  // More Actions
  getIt.registerLazySingleton(
    () => GetAllPOSInvoicesUseCase(getIt<MoreActionsRepo>()),
  );

  getIt.registerLazySingleton(
    () => AddCashTransactionForSessionUseCase(getIt<MoreActionsRepo>()),
  );
  getIt.registerLazySingleton(
    () => GetCashTransactionForSessionUseCase(getIt<MoreActionsRepo>()),
  );

  getIt.registerLazySingleton(
    () => GetInvoiceAccreditingDataUseCase(getIt<MoreActionsRepo>()),
  );
  getIt.registerLazySingleton(
    () => AccreditePOSInvoicesUseCase(getIt<MoreActionsRepo>()),
  );

  /// ─────────────────────────────────────────────────────────
  /// BLoCs
  /// ─────────────────────────────────────────────────────────

  // AUTH
  getIt.registerFactory<AuthBloc>(
    () => AuthBloc(loginUsecase: getIt<LoginUsecase>()),
  );

  //HOME
  getIt.registerFactory(
    () => HomeBloc(
      getAllTreasuryByUserDropDownUseCase:
          getIt<GetAllTreasuryByUserDropDownUseCase>(),
      getUseDataUseCase: getIt<GetUserDataUseCase>(),
      getEmployeeBranches: getIt<GetEmployeeBranchesUseCase>(),
      openRestaurantPosSessionUseCase: getIt<OpenRestaurantPosSessionUseCase>(),
      openRestaurantPosUseCase: getIt<OpenRestaurantPosUseCase>(),
      updatedSelectedBranchUseCase: getIt<UpdatedSelectedBranchUseCase>(),
    ),
  );

  //POS
  getIt.registerLazySingleton<PosBloc>(
    () => PosBloc(
      getSettingsUseCase: getIt<GetSettingsUseCase>(),
      getUserSettingsUseCase: getIt<GetUserSettingsUseCase>(),
      getMenuCategories: getIt<GetMenuCategoriesUseCase>(),
      getfoodAdditivesUseCase: getIt<GetFoodAdditivesUseCase>(),
      itemsByCategoryUseCase: getIt<GetPosMenuItemsUseCase>(),
      closeRestaurantPosSessionUseCase:
          getIt<CloseRestaurantPosSessionUseCase>(),
      currentRestaurantPosSessionUseCase:
          getIt<CurrentRestaurantPosSessionUseCase>(),
    ),
  );

  // Cart
  getIt.registerFactory<CartBloc>(
    () => CartBloc(
      getMenuItemsByCompanyIdUseCase: getIt<GetPosMenuItemsUseCase>(),
      getAllDeliveryCompanyUseCase: getIt<GetAllDeliveryCompanyUseCase>(),
      getDeliveryAgentsUseCase: getIt<GetDeliveryAgentsUseCase>(),
      getWaitersUseCase: getIt<GetWaitersUseCase>(),
      applyDiscountUseCase: getIt<ApplyDiscountUseCase>(),
      savePendingRestaurantPosInvoiceUseCase:
          getIt<SavePendingRestaurantPosInvoiceUseCase>(),
      saveBookingTableRestaurantPosInvoiceUseCase:
          getIt<SaveBookingTableRestaurantPosInvoiceUseCase>(),
      getInvoiceReportUseCase: getIt<GetInvoiceReportUseCase>(),
      getAllPersonsUseCase: getIt<GetAllPosClientsUseCase>(),
      addPosClientUseCase: getIt<AddPosClientUseCase>(),
      updatePosClientUseCase: getIt<UpdatePosClientUseCase>(),
      getDynamicInvoiceDiscountUseCase:
          getIt<GetDynamicInvoiceDiscountUseCase>(),
      getSettingsUseCase: getIt<GetSettingsUseCase>(),
      getUserSettingsUseCase: getIt<GetUserSettingsUseCase>(),
      checkVoucherUseCase: getIt<CheckVoucherUseCase>(),
      openNewCalculationCartUseCase: getIt<OpenNewCalculationCartUseCase>(),
      addCalculationItemUseCase: getIt<AddCalculationItemUseCase>(),
      editCalculationItemUseCase: getIt<EditCalculationItemUseCase>(),
      clearCalculationItemsUseCase: getIt<ClearCalculationItemsUseCase>(),
      removeCalculationCartUseCase: getIt<RemoveCalculationCartUseCase>(),
      setPosTypeUseCase: getIt<SetCalculationPosTypeUseCase>(),
      setDiscountOnTotalUseCase: getIt<SetDiscountOnTotalUseCase>(),
      addVoucherUseCase: getIt<AddCalculationVoucherUseCase>(),
      removeVoucherUseCase: getIt<RemoveCalculationVoucherUseCase>(),
      editListOfItemUsecase: getIt<EditListOfItemUsecase>(),
      removeCalculationItemUsecase: getIt<RemoveCalculationItemUsecase>(),
    ),
  );

  // Payment
  getIt.registerFactory<PaymentBloc>(
    () => PaymentBloc(
      languageService: getIt<LanguageService>(),
      paymentMethodsUseCase: getIt<PaymentMethodsUseCase>(),
      processPaymentUseCase: getIt<SavePaymentRestaurantPosInvoiceUseCase>(),
      saveRestaurantPosReturnInvoiceUseCase:
          getIt<SaveRestaurantPosReturnInvoiceUseCase>(),
      printKitchenUseCase: getIt<PrintKitchenUseCase>(),
    ),
  );

  // Orders
  getIt.registerFactory(
    () => OrdersBloc(
      printKitchenUseCase: getIt<PrintKitchenUseCase>(),
      getPreviousOrdersUseCase: getIt<GetPreviousOrdersUseCase>(),
      getPindingInvoicesUseCase: getIt<GetPindingInvoicesUseCase>(),

      getPosInvoiceDataByIdUseCase: getIt<GetPosInvoiceDataByIdUseCase>(),
      deleteHeldOrderUseCase: getIt<DeleteHeldOrderUseCase>(),
      getInvoiceReportUseCase: getIt<GetInvoiceReportUseCase>(),
    ),
  );

  // Tables
  getIt.registerFactory(
    () => TablesBloc(
      restoreHeldOrderUseCase: getIt<GetPosInvoiceDataByIdUseCase>(),
      getPindingTableInvoiceUseCase: getIt<GetPindingTableInvoiceUseCase>(),
      getReservationsUseCase: getIt<GetReservationsUseCase>(),
      createReservationUseCase: getIt<CreateReservationUseCase>(),
      cancelReservationUseCase: getIt<CancelReservationUseCase>(),
      getFloorsUseCase: getIt<GetFloorsUseCase>(),
      getTablesUseCase: getIt<GetTablesUseCase>(),
      editReservationUseCase: getIt<EditReservationUseCase>(),
    ),
  );

  // More Actions
  getIt.registerFactory(
    () => MoreActionsBloc(
      accreditePOSInvoicesUseCase: getIt<AccreditePOSInvoicesUseCase>(),
      addCashTransactionForSessionUseCase:
          getIt<AddCashTransactionForSessionUseCase>(),
      getCashTransactionForSessionUseCase:
          getIt<GetCashTransactionForSessionUseCase>(),
      getPosInvoiceDataByIdUseCase: getIt<GetPosInvoiceDataByIdUseCase>(),
      getAllPOSInvoicesUseCase: getIt<GetAllPOSInvoicesUseCase>(),
      saveRestaurantPosReturnInvoiceUseCase:
          getIt<SaveRestaurantPosReturnInvoiceUseCase>(),
      getInvoiceAccreditingDataUseCase:
          getIt<GetInvoiceAccreditingDataUseCase>(),
    ),
  );
}
