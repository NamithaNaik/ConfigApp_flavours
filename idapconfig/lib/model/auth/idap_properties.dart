import 'package:idap_configuration_app/platform/framework/auth/token_management/vo/idap_prop_config.dart';

class IdapProperties{
  String baseUrl;
  String idapApiBaseUrl;
  String idapAdminApiBaseUrl;
  String loginUrl;
  String ssoLoginUrl;
  String devicesByPlantIdUrl;
  String monitoringLocationByPlantIdUrl;
  String getMetadaUrl;
  String getAllDeviceTypesUrl;
  String addDeviceToPlantUrl;
  String mapDeviceToMonitoringLocationUrl;
  String monitoringLocationFeatureListUrl;
  String mqttSecureForIdeVersionGreaterThan210;
  String httpSecureForIdeVersionGreaterThan210;
  String cert1;
  String cert2;
  String mqttUnsecureForIdeVersionGreaterThan210;
  String httpUnsecureForIdeVersionGreaterThan210;
  String mqttForIdeVersionLessThan112;
  String httpForIdeVersionLessThan112;
  String fftUrl;
  String plantSummaryUrl;
  String appVersionNo;
  String assetImageListUrl;
  String uploadMLImageUrl;
  String updateMLImageUrl;
  String downloadMlImageUrl;
  String mlImageListUrl;
  String deleteMLImageUrl;

  IdapProperties({required this.baseUrl,
                  required this.idapApiBaseUrl,
                  required this.idapAdminApiBaseUrl,
                  required this.loginUrl, 
                  required this.ssoLoginUrl,
                  required this.devicesByPlantIdUrl,
                  required this.monitoringLocationByPlantIdUrl,
                  required this.getMetadaUrl,
                  required this.getAllDeviceTypesUrl,
                  required this.addDeviceToPlantUrl,
                  required this.mapDeviceToMonitoringLocationUrl,
                  required this.monitoringLocationFeatureListUrl,
                  required this.mqttSecureForIdeVersionGreaterThan210,
                  required this.httpSecureForIdeVersionGreaterThan210,
                  required this.cert1,
                  required this.cert2,
                  required this.mqttUnsecureForIdeVersionGreaterThan210,
                  required this.httpUnsecureForIdeVersionGreaterThan210,
                  required this.mqttForIdeVersionLessThan112,
                  required this.httpForIdeVersionLessThan112,
                  required this.fftUrl,
                  required this.plantSummaryUrl,
                  required this.appVersionNo,
                  required this.assetImageListUrl,
                  required this.uploadMLImageUrl,
                  required this.downloadMlImageUrl,
                  required this.mlImageListUrl,
                  required this.updateMLImageUrl,
                  required this.deleteMLImageUrl
                  });

  

  static IdapProperties getAll(){
    String baseUrl = IdapPropConfig.get("base_url");
    String idapAdminApiBaseUrl = IdapPropConfig.get("idap_admin_api_url");
    String idapApiBaseUrl = IdapPropConfig.get("idap_api_url");
    String loginUrl = IdapPropConfig.get("login_url");
    String ssoLoginUrl = IdapPropConfig.get("sso_login_url");
    String devicesByPlantIdUrl = IdapPropConfig.get("devices_by_plant_id_url");
    String monitoringLocationByPlantIdUrl = IdapPropConfig.get("monitoring_locations_by_plant_id_url");
    String getMetadaUrl = IdapPropConfig.get("get_metadata_url");
    String getAllDeviceTypesUrl = IdapPropConfig.get("get_device_types_url");
    String addDeviceToPlantUrl = IdapPropConfig.get("add_device_to_plant_url");
    String mapDeviceToMonitoringLocationUrl = IdapPropConfig.get("map_device_to_monitoring_location_url");
    String monitoringLocationFeatureListUrl = IdapPropConfig.get("monitoring_location_feature_list_url");
    String assetImageListUrl = IdapPropConfig.get("asset_image_list_url");
    String uploadMLImageUrl = IdapPropConfig.get("upload_ml_image_url");

    String fftUrl = IdapPropConfig.get("fft_url");
    String mqttSecureForIdeVersionGreaterThan210 = IdapPropConfig.get("MQTT_SECURE_FOR_IDE__VERSION_GREATER_THAN_210");
    String httpSecureForIdeVersionGreaterThan210 = IdapPropConfig.get("HTTP_SECURE_FOR_IDE__VERSION_GREATER_THAN_210");
    String cert1 = IdapPropConfig.get("Cert1");
    String cert2 = IdapPropConfig.get("Cert2");
    String mqttUnsecureForIdeVersionGreaterThan210 = IdapPropConfig.get("MQTT_UNSECURE_FOR_IDE__VERSION_GREATER_THAN_210");
    String httpUnsecureForIdeVersionGreaterThan210 = IdapPropConfig.get("HTTP_UNSECURE_FOR_IDE__VERSION_GREATER_THAN_210");
    String mqttForIdeVersionLessThan112 = IdapPropConfig.get("MQTT_FOR_IDE__VERSION_LESS_THAN_112");
    String httpForIdeVersionLessThan112 = IdapPropConfig.get("HTTP_FOR_IDE__VERSION_LESS_THAN_112");
    String plantSummaryUrl = IdapPropConfig.get("plant_summary_url");
    String appVersionNo = IdapPropConfig.get("app_version_no");
    String downloadMlImageUrl = IdapPropConfig.get("download_ml_image_url");
    String  mlImageListUrl =  IdapPropConfig.get("ml_image_list_url");
    String updateMLImageUrl = IdapPropConfig.get("update_ml_image_url");
    String deleteMLImageUrl = IdapPropConfig.get("delete_ml_image_url");







    
    return IdapProperties(
              baseUrl: baseUrl,
              idapApiBaseUrl:idapApiBaseUrl,
              idapAdminApiBaseUrl:idapAdminApiBaseUrl,
              loginUrl:loginUrl,
              ssoLoginUrl:ssoLoginUrl,
              devicesByPlantIdUrl:devicesByPlantIdUrl,
              monitoringLocationByPlantIdUrl:monitoringLocationByPlantIdUrl,
              getMetadaUrl:getMetadaUrl,
              getAllDeviceTypesUrl:getAllDeviceTypesUrl,
              addDeviceToPlantUrl:addDeviceToPlantUrl,
              mapDeviceToMonitoringLocationUrl:mapDeviceToMonitoringLocationUrl,
              monitoringLocationFeatureListUrl:monitoringLocationFeatureListUrl,
              mqttSecureForIdeVersionGreaterThan210:mqttSecureForIdeVersionGreaterThan210,
              httpSecureForIdeVersionGreaterThan210:httpSecureForIdeVersionGreaterThan210,
              cert1:cert1,
              cert2:cert2,
              mqttUnsecureForIdeVersionGreaterThan210:mqttUnsecureForIdeVersionGreaterThan210,
              httpUnsecureForIdeVersionGreaterThan210:httpUnsecureForIdeVersionGreaterThan210,
              mqttForIdeVersionLessThan112:mqttForIdeVersionLessThan112,
              httpForIdeVersionLessThan112:httpForIdeVersionLessThan112,
              fftUrl:fftUrl,
              plantSummaryUrl:plantSummaryUrl,
              appVersionNo:appVersionNo,
              assetImageListUrl:assetImageListUrl,
              uploadMLImageUrl:uploadMLImageUrl,
              downloadMlImageUrl:downloadMlImageUrl,
              mlImageListUrl:mlImageListUrl,
              updateMLImageUrl:updateMLImageUrl,
              deleteMLImageUrl:deleteMLImageUrl
              );
  }

}

