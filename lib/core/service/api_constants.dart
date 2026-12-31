import 'package:dio/dio.dart';

class ApiConstants {
  static const String baseUsrl = resturantUrl;

  static const String localUrl = "http://192.168.1.253:2222/";
  static const String url = "https://taifback.apex-program.com/";
  static const String hamadaUrl = "https://j4wl8h2z-65417.euw.devtunnels.ms/";
  static const String hamadaUrl2 = "http://192.168.1.62:1414/";

  static const String resturantUrl = "https://restaurantback.erp-apex.com/";
  static const String login = "api/Login";
  static const String getUserData = "api/General/UsersManager/getUserById";

  // Restaurants apis
  static const String updatedSelectedBranch =
      "api/Store/GeneralAPIs/updatedSelectedBranch";
  static const String getSettings = "api/Store/InvGeneralSettings/GetSettings";
  static const String getUserOtherSettings =
      "api/General/UsersManager/GetOtherSettings/";

  static const String openRestaurantPos =
      "api/Restaurants/RestaurantPos/OpenRestaurantPos";
  static const String openRestaurantPosSession =
      "api/Restaurants/RestaurantPos/OpenRestaurantPosSession";
  static const String closePOSSeassion =
      "api/Store/POSSession/ClosePOSSeassion";
  static const String currentPOSsession =
      "api/Store/POSSession/currentPOSsession";

  static const String getAllFloors = "api/Restaurants/Floors/GetAllFloorsPOS";
  static const String getAllFoodTables =
      "api/Restaurants/FoodTables/GetAllFoodTablesPOS";
  static const String getAllReservations =
      "api/Restaurants/FoodTables/GetAllReservations";
  static const String reserveFoodTable =
      "api/Restaurants/FoodTables/ReserveFoodTable";
  static const String cancelReserveFoodTable =
      "api/Restaurants/FoodTables/CancelReserveFoodTable";
  static const String editReserveFoodTable =
      "api/Restaurants/FoodTables/EditReserveFoodTable";

  static const String getAllFoodAdditives =
      "api/Restaurants/FoodAdditives/GetAllFoodAdditivesForPOS";

  static const String getAllCategoriesDropDown =
      "api/Restaurants/RestaurantPos/GetRestaurantCategoryPOS";
  static const String getRestaurantItemsPOS =
      "api/Restaurants/RestaurantPos/GetRestaurantItemsPOS";
  static const String getAllDeliveryAgents = '/api/DeliveryAgent/GetAll';
  static const String getAllDeliveryCompany =
      "api/Restaurants/DeliveryCompany/GetAllDeliveryCompanyPOS";
  static const String getListOfWaiters = 'api/Store/Employee/GetListOfWaiter';
  static const String getListOfDeliveryMen =
      'api/Store/Employee/GetListOfDeliveryMen';
  static const String applyDiscountCode = 'api/Order/ApplyDiscount';
  static const String holdOrder = 'api/Order/Hold';
  static const String getAllVouchers =
      'api/Restaurants/Vouchers/GetAllVouchers';
  static const String checkPOSVoucher =
      'api/Restaurants/Vouchers/CheckPOSVoucher';
  static const String getRestaurantInvoiceAccreditingData =
      "api/Restaurants/RestaurantPos/getRestaurantInvoiceAccreditingData";
  static const String accreditePOSInvoices =
      "api/Restaurants/RestaurantPos/AccreditePOSInvoices";

  static const String addPOSReturnInvoice = 'api/Store/POS/AddPOSReturnInvoice';

  static const String getAllPersons = "api/Store/Persons/GetListOfPersonsPOS";
  static const String getPendingRestaurantPosInvoiceDetails =
      "api/Restaurants/RestaurantPos/GetPendingRestaurantPosInvoiceDetails";
  static const String getRestaurantPosBookingTable =
      "api/Restaurants/RestaurantPos/GetRestaurantPosBookingTable";

  static const String updatePosClient = "api/Store/Persons/UpdatePosClient";
  static const String addPosClient = "api/Store/Persons/AddPosClient";
  static const String saveRestaurantPosInvoice =
      "api/Restaurants/RestaurantPos/SaveRestaurantPosInvoice";
  static const String savePendingRestaurantPosInvoice =
      "api/Restaurants/RestaurantPos/SavePendingRestaurantPosInvoice";
  static const String saveBookingTableRestaurantPosInvoice =
      "api/Restaurants/RestaurantPos/SaveBookingTableRestaurantPosInvoice";
  static const String deletetPendingInvoiceAndBokkingTable =
      "api/Restaurants/RestaurantPos/DeletetPendingInvoiceAndBokkingTable";

  static const String getListPosInvoiceData =
      "api/Restaurants/RestaurantPos/GetListPosInvoiceData";
  static const String getPosInvoiceDataById =
      "api/Restaurants/RestaurantPos/GetPosInvoiceDataById";
  static const String getItemById = "api/Store/RestaurantItemCard/GetItemById";

  static const String getDynamicInvoiceDiscounts =
      "api/Restaurants/ItemDiscounts/GetInvoiceDiscounts";

  // return
  static const String getAllPOSInvoices = "api/Store/POS/GetAllPOSInvoices";
  static const String saveRestaurantPosReturnInvoice =
      "api/Restaurants/RestaurantPos/SaveRestaurantPosReturnInvoice";

  // close custody
  static const String addCashTransactionForSession =
      "api/Restaurants/RestaurantPos/AddCashTransactionForSession";
  static const String getCashTransactionForSession =
      "api/Restaurants/RestaurantPos/getCashTransactionForSession";

  // General apis
  static const String getEmployeeBranches =
      "api/Store/GeneralAPIs/getEmployeeBranchs";

  // invoice report
  static const String getInvoiceReport = "api/InvioceReport/InvoiceReport";
  static const String printKitchen = "api/Store/POS/PrintKitchen";

  static const String getAllTreasuryByUserDropDown =
      "api/GeneralLedger/Treasury/GetAllTreasuryByUserDropDown";
  static const String getListOfPaymentMethods =
      "api/Store/PaymentMethods/GetPaymentMethodsDropdown";
  static DioExceptionType dioExceptionType = DioExceptionType.unknown;

  static int? userId;

  static int? empId;
  static bool? isDeliveryCompanyActive;
}

class ApiErrors {
  static const String methodNotAllowed = "method Not Allowed Error";

  static const String badRequestError = "bad request Error";
  static const String noContent = "no Content";
  static const String forbiddenError = "forbiddenError";
  static const String unauthorizedError = "unauthorized Error";
  static const String notFoundError = "not Found Error";
  static const String conflictError = "conflict Error";
  static const String internalServerError = "internal Server Error";
  static const String unknownError = "unknown Error";
  static const String timeoutError = "timeout Error";
  static const String defaultError = "default Error";
  static const String cacheError = "cache Error";
  static const String noInternetError = "no Internet Connection";
  static const String loadingMessage = "loading";
  static const String retryAgainMessage = "retry again";
}
