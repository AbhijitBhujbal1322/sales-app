// class AppConfig {
//
//   // CHANGE THIS ONLY
//   static const String baseUrl = "https://securisglobal.com/tracking/sales/api";
//   static const login ="https://securisglobal.com/tracking/api/auth/login_api.php";
//   static const String imageBaseUrl =      "https://securisglobal.com";
//   static const String dashboardApi ="$baseUrl/dashboard_api.php?action=get_stats";
//   static const getCustomers = "$baseUrl/customer_api.php?action=get_list";
//   static const createCustomers = "$baseUrl/customer_api.php";
//   static const getProjects = "$baseUrl/projectlist_api.php";
//   static const createProjects="$baseUrl/configurator_post_api.php";
//   // static const addQuotations ="$baseUrl/quotation_api.php";
//   static const getQuotations ="$baseUrl/quotation_api.php";
//   static const projectType="$baseUrl/project_type_api.php";
//   static const getprofile="$baseUrl/profile_api.php";
//   static const getProducts="$baseUrl/configurator_get_api.php";
// }

class AppConfig {

  // =========================
  // BASE URL
  // =========================
  static const String baseUrl =
      'http://187.127.104.207/tracking/sales/api';


  // =========================
  // AUTH
  // =========================
  static const String login =
      "http://187.127.104.207/tracking/api/auth/login_api.php";


  // =========================
  // DASHBOARD
  // =========================
  static const String dashboardApi =
      "$baseUrl/dashboard_api.php?action=get_stats";


  // =========================
  // PROFILE
  // =========================
  static const String getprofile =
      "$baseUrl/profile/profile_api.php";


  // =========================
  // CRM
  // =========================
  static const String getQuotations =
      "$baseUrl/crm/quotations_api.php";

  static const String crmBuilder =
      "$baseUrl/crm/builder_api.php";

  static const String visitHistory =
      "$baseUrl/crm/visit_history_api.php";

  static const String requirements =
      "$baseUrl/crm/requirements_api.php";

  static const String objections =
      "$baseUrl/crm/objections_api.php";

  static const String crmDashboard =
      "$baseUrl/crm/crm_dashboard_api.php";


  // =========================
  // PIPELINE
  // =========================
  static const String pipeline =
      "$baseUrl/pipeline/pipeline_api.php";


  // =========================
  // NOTIFICATIONS
  // =========================
  static const String notifications =
      "$baseUrl/notifications/notifications_api.php";


  // =========================
  // REVENUE
  // =========================
  static const String revenue =
      "$baseUrl/revenue/revenue_api.php";


  // =========================
  // SALESPERSON
  // =========================
  static const String salesperson =
      "$baseUrl/salesperson/salesperson_api.php";


  // =========================
  // SETTINGS
  // =========================
  static const String settings =
      "$baseUrl/settings/settings_api.php";


  // =========================
  // IMAGE BASE URL
  // =========================
  static const String imageBaseUrl =
      "http://187.127.104.207";

  // static const String dashboardApi ="$baseUrl/dashboard_api.php?action=get_stats";
  static const getCustomers = "$baseUrl/customer_api.php?action=get_list";
  static const createCustomers = "$baseUrl/customer_api.php";
  static const getProjects = "$baseUrl/projectlist_api.php";
  static const createProjects="$baseUrl/configurator_post_api.php";
  // static const addQuotations ="$baseUrl/quotation_api.php";
  static const projectType="$baseUrl/project_type_api.php";
  static const getProducts="$baseUrl/configurator_get_api.php";
}