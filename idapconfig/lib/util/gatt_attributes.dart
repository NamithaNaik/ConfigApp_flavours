import 'package:flutter_blue_plus/flutter_blue_plus.dart';

class UartChar {
  final String service;
  final String rxChar;
  final String txChar;

  UartChar(this.service, this.rxChar, this.txChar);
}

class GattAttributes {
  static const String TAG = 'GattAttributes';
  static final Guid UUID_CLIENT_CHARACTERISTIC_CONFIG = Guid("00002902-0000-1000-8000-00805f9b34fb");
  static const int REFRESH_MONITOR = 1;
  static const int REFRESH_DB_STATUS = 4;
  static const int REFRESH_24HOUR_MONITOR = 7;
  static const int RECORD_START = 9;
  static const int REFRESH_WIFI_STATUS = 11;
  static const int REFRESH_WIFI_NOSAVEDCRED = 12;
  static const int REFRESH_MODBUS_STATUS = 13;
  static const int REFRESH_MQTT_STATUS = 14;
  static const int CEHCKING_COMMAND = 20;
  static const int INIT_SERVICE = 200;
  static const int UPDATE_CONNECT_STATE = 300;
  static const int HIDE_TOAST_MESSAGE = 400;
  static const int MSG_LOCK = 1000;
  static const int BUFFER_COUNT = 30;
  static const int EMPTY_DATA_DELAY = 100;
  static const int SENDING_DATA_DELAY = 1;
  static const int MONITOR_TOOL_ID_DELAY = 1000;
  static const int MONITOR_24_HOUR_DELAY = 60000;
  static const int TOAST_SHOWING_TIME = 1500;
  static const int MSG_UNLOCK_DELAY = 1000 * 30 * 30;
  static const String UUID_POSTURE_SENSING_SERVICE = "0000ffe0-0000-1000-8000-00805f9b34fb";
  static const String UUID_HM10_UART_RX_TX = "0000ffe1-0000-1000-8000-00805f9b34fb";
  static const String UUID_POSTURE_SENSING_SERVICE1 = "6e400001-b5a3-f393-e0a9-e50e24dcca9e";
  static const String UUID_HM10_UART_RX1 = "6e400002-b5a3-f393-e0a9-e50e24dcca9e";
  static const String UUID_HM10_UART_TX1 = "6e400003-b5a3-f393-e0a9-e50e24dcca9e";
  static const String RECORD_START_CMD = "3000000000000000000";
  static const String RECORD_STOP_CMD = "4000000000000000000";
  static const String GET_ERROR_CMD = "5000000000000000000";
  static const String MONITORING_FEATURES_CMD = "6000000:";
  static const String GROUP_FEATURE_CMD = "GROUP-";
  static final Map<String, String> attributes = {};

  static final List<UartChar> uarts = [
    UartChar("6e400001-b5a3-f393-e0a9-e50e24dcca9e","6e400002-b5a3-f393-e0a9-e50e24dcca9e","6e400003-b5a3-f393-e0a9-e50e24dcca9e"),
    UartChar("49535343-fe7d-4ae5-8fa9-9fafd205e455","49535343-8841-43f4-a8d4-ecbe34729bb3","49535343-1e4d-4bd9-ba61-23c647249616"),
    UartChar("0000fff0-0000-1000-8000-00805f9b34fb","0000fff1-0000-1000-8000-00805f9b34fb","0000fff2-0000-1000-8000-00805f9b34fb"),
    UartChar("0000ffe0-0000-1000-8000-00805f9b34fb","0000ffe1-0000-1000-8000-00805f9b34fb","0000ffe1-0000-1000-8000-00805f9b34fb"),
    UartChar("0000fefb-0000-1000-8000-00805f9b34fb","00000001-0000-1000-8000-008025000000","00000002-0000-1000-8000-008025000000"),
    UartChar("569a1101-b87f-490c-92cb-11ba5ea5167c","569a2001-b87f-490c-92cb-11ba5ea5167c","569a2000-b87f-490c-92cb-11ba5ea5167c"),
  ];

  static void init() {

    attributes["00001800-0000-1000-8000-00805f9b34fb"] = "Generic Access";
    attributes["00001801-0000-1000-8000-00805f9b34fb"] = "Generic Attribute";
    attributes["00001802-0000-1000-8000-00805f9b34fb"] = "Immediate Alert";
    attributes["00001803-0000-1000-8000-00805f9b34fb"] = "Link Loss";
    attributes["00001804-0000-1000-8000-00805f9b34fb"] = "Tx Power";
    attributes["00001805-0000-1000-8000-00805f9b34fb"] = "Current Time Service";
    attributes["00001806-0000-1000-8000-00805f9b34fb"] = "Reference Time Update Service";
    attributes["00001807-0000-1000-8000-00805f9b34fb"] = "Next DST Change Service";
    attributes["00001808-0000-1000-8000-00805f9b34fb"] = "Glucose";
    attributes["00001809-0000-1000-8000-00805f9b34fb"] = "Health Thermometer";
    attributes["0000180a-0000-1000-8000-00805f9b34fb"] = "Device Information";
    attributes["0000180b-0000-1000-8000-00805f9b34fb"] = "Network Availability";
    attributes["0000180c-0000-1000-8000-00805f9b34fb"] = "Watchdog";
    attributes["0000180d-0000-1000-8000-00805f9b34fb"] = "Heart Rate";
    attributes["0000180e-0000-1000-8000-00805f9b34fb"] = "Phone Alert Status Service";
    attributes["0000180f-0000-1000-8000-00805f9b34fb"] = "Battery Service";
    attributes["00001810-0000-1000-8000-00805f9b34fb"] = "Blood Pressure";
    attributes["00001811-0000-1000-8000-00805f9b34fb"] = "Alert Notification Service";
    attributes["00001812-0000-1000-8000-00805f9b34fb"] = "Human Interface Device";
    attributes["00001813-0000-1000-8000-00805f9b34fb"] = "Scan Parameters";
    attributes["00001814-0000-1000-8000-00805f9b34fb"] = "Running Speed and Cadence";
    attributes["00001815-0000-1000-8000-00805f9b34fb"] = "Automation IO";
    attributes["00001816-0000-1000-8000-00805f9b34fb"] = "Cycling Speed and Cadence";
    attributes["00001818-0000-1000-8000-00805f9b34fb"] = "Cycling Power";
    attributes["00001819-0000-1000-8000-00805f9b34fb"] = "Location and Navigation";
    attributes["0000181a-0000-1000-8000-00805f9b34fb"] = "Environmental Sensing";
    attributes["0000181b-0000-1000-8000-00805f9b34fb"] = "Body Composition";
    attributes["0000181c-0000-1000-8000-00805f9b34fb"] = "User Data";
    attributes["0000181d-0000-1000-8000-00805f9b34fb"] = "Weight Scale";
    attributes["0000181e-0000-1000-8000-00805f9b34fb"] = "Bond Management";
    attributes["0000181f-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose Monitoring";
    attributes["00001820-0000-1000-8000-00805f9b34fb"] = "Internet Protocol Support";
    attributes["00002700-0000-1000-8000-00805f9b34fb"] = "unitless";
    attributes["00002701-0000-1000-8000-00805f9b34fb"] = "length (metre)";
    attributes["00002702-0000-1000-8000-00805f9b34fb"] = "mass (kilogram)";
    attributes["00002703-0000-1000-8000-00805f9b34fb"] = "time (second)";
    attributes["00002704-0000-1000-8000-00805f9b34fb"] = "electric current (ampere)";
    attributes["00002705-0000-1000-8000-00805f9b34fb"] = "thermodynamic temperature (kelvin)";
    attributes["00002706-0000-1000-8000-00805f9b34fb"] = "amount of substance (mole)";
    attributes["00002707-0000-1000-8000-00805f9b34fb"] = "luminous intensity (candela)";
    attributes["00002710-0000-1000-8000-00805f9b34fb"] = "area (square metres)";
    attributes["00002711-0000-1000-8000-00805f9b34fb"] = "volume (cubic metres)";
    attributes["00002712-0000-1000-8000-00805f9b34fb"] = "velocity (metres per second)";
    attributes["00002713-0000-1000-8000-00805f9b34fb"] = "acceleration (metres per second squared)";
    attributes["00002714-0000-1000-8000-00805f9b34fb"] = "wavenumber (reciprocal metre)";
    attributes["00002715-0000-1000-8000-00805f9b34fb"] = "density (kilogram per cubic metre)";
    attributes["00002716-0000-1000-8000-00805f9b34fb"] = "surface density (kilogram per square metre)";
    attributes["00002717-0000-1000-8000-00805f9b34fb"] = "specific volume (cubic metre per kilogram)";
    attributes["00002718-0000-1000-8000-00805f9b34fb"] = "current density (ampere per square metre)";
    attributes["00002719-0000-1000-8000-00805f9b34fb"] = "magnetic field strength (ampere per metre)";
    attributes["0000271a-0000-1000-8000-00805f9b34fb"] = "amount concentration (mole per cubic metre)";
    attributes["0000271b-0000-1000-8000-00805f9b34fb"] = "mass concentration (kilogram per cubic metre)";
    attributes["0000271c-0000-1000-8000-00805f9b34fb"] = "luminance (candela per square metre)";
    attributes["0000271d-0000-1000-8000-00805f9b34fb"] = "refractive index";
    attributes["0000271e-0000-1000-8000-00805f9b34fb"] = "relative permeability";
    attributes["00002720-0000-1000-8000-00805f9b34fb"] = "plane angle (radian)";
    attributes["00002721-0000-1000-8000-00805f9b34fb"] = "solid angle (steradian)";
    attributes["00002722-0000-1000-8000-00805f9b34fb"] = "frequency (hertz)";
    attributes["00002723-0000-1000-8000-00805f9b34fb"] = "force (newton)";
    attributes["00002724-0000-1000-8000-00805f9b34fb"] = "pressure (pascal)";
    attributes["00002725-0000-1000-8000-00805f9b34fb"] = "energy (joule)";
    attributes["00002726-0000-1000-8000-00805f9b34fb"] = "power (watt)";
    attributes["00002727-0000-1000-8000-00805f9b34fb"] = "electric charge (coulomb)";
    attributes["00002728-0000-1000-8000-00805f9b34fb"] = "electric potential difference (volt)";
    attributes["00002729-0000-1000-8000-00805f9b34fb"] = "capacitance (farad)";
    attributes["0000272a-0000-1000-8000-00805f9b34fb"] = "electric resistance (ohm)";
    attributes["0000272b-0000-1000-8000-00805f9b34fb"] = "electric conductance (siemens)";
    attributes["0000272c-0000-1000-8000-00805f9b34fb"] = "magnetic flux (weber)";
    attributes["0000272d-0000-1000-8000-00805f9b34fb"] = "magnetic flux density (tesla)";
    attributes["0000272e-0000-1000-8000-00805f9b34fb"] = "inductance (henry)";
    attributes["0000272f-0000-1000-8000-00805f9b34fb"] = "Celsius temperature (degree Celsius)";
    attributes["00002730-0000-1000-8000-00805f9b34fb"] = "luminous flux (lumen)";
    attributes["00002731-0000-1000-8000-00805f9b34fb"] = "illuminance (lux)";
    attributes["00002732-0000-1000-8000-00805f9b34fb"] = "activity referred to a radionuclide (becquerel)";
    attributes["00002733-0000-1000-8000-00805f9b34fb"] = "absorbed dose (gray)";
    attributes["00002734-0000-1000-8000-00805f9b34fb"] = "dose equivalent (sievert)";
    attributes["00002735-0000-1000-8000-00805f9b34fb"] = "catalytic activity (katal)";
    attributes["00002740-0000-1000-8000-00805f9b34fb"] = "dynamic viscosity (pascal second)";
    attributes["00002741-0000-1000-8000-00805f9b34fb"] = "moment of force (newton metre)";
    attributes["00002742-0000-1000-8000-00805f9b34fb"] = "surface tension (newton per metre)";
    attributes["00002743-0000-1000-8000-00805f9b34fb"] = "angular velocity (radian per second)";
    attributes["00002744-0000-1000-8000-00805f9b34fb"] = "angular acceleration (radian per second squared)";
    attributes["00002745-0000-1000-8000-00805f9b34fb"] = "heat flux density (watt per square metre)";
    attributes["00002746-0000-1000-8000-00805f9b34fb"] = "heat capacity (joule per kelvin)";
    attributes["00002747-0000-1000-8000-00805f9b34fb"] = "specific heat capacity (joule per kilogram kelvin)";
    attributes["00002748-0000-1000-8000-00805f9b34fb"] = "specific energy (joule per kilogram)";
    attributes["00002749-0000-1000-8000-00805f9b34fb"] = "thermal conductivity (watt per metre kelvin)";
    attributes["0000274a-0000-1000-8000-00805f9b34fb"] = "energy density (joule per cubic metre)";
    attributes["0000274b-0000-1000-8000-00805f9b34fb"] = "electric field strength (volt per metre)";
    attributes["0000274c-0000-1000-8000-00805f9b34fb"] = "electric charge density (coulomb per cubic metre)";
    attributes["0000274d-0000-1000-8000-00805f9b34fb"] = "surface charge density (coulomb per square metre)";
    attributes["0000274e-0000-1000-8000-00805f9b34fb"] = "electric flux density (coulomb per square metre)";
    attributes["0000274f-0000-1000-8000-00805f9b34fb"] = "permittivity (farad per metre)";
    attributes["00002750-0000-1000-8000-00805f9b34fb"] = "permeability (henry per metre)";
    attributes["00002751-0000-1000-8000-00805f9b34fb"] = "molar energy (joule per mole)";
    attributes["00002752-0000-1000-8000-00805f9b34fb"] = "molar entropy (joule per mole kelvin)";
    attributes["00002753-0000-1000-8000-00805f9b34fb"] = "exposure (coulomb per kilogram)";
    attributes["00002754-0000-1000-8000-00805f9b34fb"] = "absorbed dose rate (gray per second)";
    attributes["00002755-0000-1000-8000-00805f9b34fb"] = "radiant intensity (watt per steradian)";
    attributes["00002756-0000-1000-8000-00805f9b34fb"] = "radiance (watt per square metre steradian)";
    attributes["00002757-0000-1000-8000-00805f9b34fb"] = "catalytic activity concentration (katal per cubic metre)";
    attributes["00002760-0000-1000-8000-00805f9b34fb"] = "time (minute)";
    attributes["00002761-0000-1000-8000-00805f9b34fb"] = "time (hour)";
    attributes["00002762-0000-1000-8000-00805f9b34fb"] = "time (day)";
    attributes["00002763-0000-1000-8000-00805f9b34fb"] = "plane angle (degree)";
    attributes["00002764-0000-1000-8000-00805f9b34fb"] = "plane angle (minute)";
    attributes["00002765-0000-1000-8000-00805f9b34fb"] = "plane angle (second)";
    attributes["00002766-0000-1000-8000-00805f9b34fb"] = "area (hectare)";
    attributes["00002767-0000-1000-8000-00805f9b34fb"] = "volume (litre)";
    attributes["00002768-0000-1000-8000-00805f9b34fb"] = "mass (tonne)";
    attributes["00002780-0000-1000-8000-00805f9b34fb"] = "pressure (bar)";
    attributes["00002781-0000-1000-8000-00805f9b34fb"] = "pressure (millimetre of mercury)";
    attributes["00002782-0000-1000-8000-00805f9b34fb"] = "length (angstrom)";
    attributes["00002783-0000-1000-8000-00805f9b34fb"] = "length (nautical mile)";
    attributes["00002784-0000-1000-8000-00805f9b34fb"] = "area (barn)";
    attributes["00002785-0000-1000-8000-00805f9b34fb"] = "velocity (knot)";
    attributes["00002786-0000-1000-8000-00805f9b34fb"] = "logarithmic radio quantity (neper)";
    attributes["00002787-0000-1000-8000-00805f9b34fb"] = "logarithmic radio quantity (bel)";
    attributes["000027a0-0000-1000-8000-00805f9b34fb"] = "length (yard)";
    attributes["000027a1-0000-1000-8000-00805f9b34fb"] = "length (parsec)";
    attributes["000027a2-0000-1000-8000-00805f9b34fb"] = "length (inch)";
    attributes["000027a3-0000-1000-8000-00805f9b34fb"] = "length (foot)";
    attributes["000027a4-0000-1000-8000-00805f9b34fb"] = "length (mile)";
    attributes["000027a5-0000-1000-8000-00805f9b34fb"] = "pressure (pound-force per square inch)";
    attributes["000027a6-0000-1000-8000-00805f9b34fb"] = "velocity (kilometre per hour)";
    attributes["000027a7-0000-1000-8000-00805f9b34fb"] = "velocity (mile per hour)";
    attributes["000027a8-0000-1000-8000-00805f9b34fb"] = "angular velocity (revolution per minute)";
    attributes["000027a9-0000-1000-8000-00805f9b34fb"] = "energy (gram calorie)";
    attributes["000027aa-0000-1000-8000-00805f9b34fb"] = "energy (kilogram calorie)";
    attributes["000027ab-0000-1000-8000-00805f9b34fb"] = "energy (kilowatt hour)";
    attributes["000027ac-0000-1000-8000-00805f9b34fb"] = "thermodynamic temperature (degree Fahrenheit)";
    attributes["000027ad-0000-1000-8000-00805f9b34fb"] = "percentage";
    attributes["000027ae-0000-1000-8000-00805f9b34fb"] = "per mille";
    attributes["000027af-0000-1000-8000-00805f9b34fb"] = "period (beats per minute)";
    attributes["000027b0-0000-1000-8000-00805f9b34fb"] = "electric charge (ampere hours)";
    attributes["000027b1-0000-1000-8000-00805f9b34fb"] = "mass density (milligram per decilitre)";
    attributes["000027b2-0000-1000-8000-00805f9b34fb"] = "mass density (millimole per litre)";
    attributes["000027b3-0000-1000-8000-00805f9b34fb"] = "time (year)";
    attributes["000027b4-0000-1000-8000-00805f9b34fb"] = "time (month)";
    attributes["000027b5-0000-1000-8000-00805f9b34fb"] = "concentration (count per cubic metre)";
    attributes["000027b6-0000-1000-8000-00805f9b34fb"] = "irradiance (watt per square metre)";
    attributes["000027b7-0000-1000-8000-00805f9b34fb"] = "milliliter (per kilogram per minute)";
    attributes["000027b8-0000-1000-8000-00805f9b34fb"] = "mass (pound)";
    attributes["00002800-0000-1000-8000-00805f9b34fb"] = "GATT Primary Service Declaration";
    attributes["00002801-0000-1000-8000-00805f9b34fb"] = "GATT Secondary Service Declaration";
    attributes["00002802-0000-1000-8000-00805f9b34fb"] = "GATT Include Declaration";
    attributes["00002803-0000-1000-8000-00805f9b34fb"] = "GATT Characteristic Declaration";
    attributes["00002900-0000-1000-8000-00805f9b34fb"] = "Characteristic Extended Properties";
    attributes["00002901-0000-1000-8000-00805f9b34fb"] = "Characteristic User Description";
    attributes["00002902-0000-1000-8000-00805f9b34fb"] = "Client Characteristic Configuration";
    attributes["00002903-0000-1000-8000-00805f9b34fb"] = "Server Characteristic Configuration";
    attributes["00002904-0000-1000-8000-00805f9b34fb"] = "Characteristic Presentation Format";
    attributes["00002905-0000-1000-8000-00805f9b34fb"] = "Characteristic Aggregate Format";
    attributes["00002906-0000-1000-8000-00805f9b34fb"] = "Valid Range";
    attributes["00002907-0000-1000-8000-00805f9b34fb"] = "External Report Reference";
    attributes["00002908-0000-1000-8000-00805f9b34fb"] = "Report Reference";
    attributes["00002909-0000-1000-8000-00805f9b34fb"] = "Number of Digits";
    attributes["0000290a-0000-1000-8000-00805f9b34fb"] = "Trigger Setting";
    attributes["0000290b-0000-1000-8000-00805f9b34fb"] = "Environmental Sensing Configuration";
    attributes["0000290c-0000-1000-8000-00805f9b34fb"] = "Environmental Sensing Measurement";
    attributes["0000290d-0000-1000-8000-00805f9b34fb"] = "Environmental Sensing Trigger Setting";
    attributes["00002a00-0000-1000-8000-00805f9b34fb"] = "Device Name";
    attributes["00002a01-0000-1000-8000-00805f9b34fb"] = "Appearance";
    attributes["00002a02-0000-1000-8000-00805f9b34fb"] = "Peripheral Privacy Flag";
    attributes["00002a03-0000-1000-8000-00805f9b34fb"] = "Reconnection Address";
    attributes["00002a04-0000-1000-8000-00805f9b34fb"] = "Peripheral Preferred Connection Parameters";
    attributes["00002a05-0000-1000-8000-00805f9b34fb"] = "Service Changed";
    attributes["00002a06-0000-1000-8000-00805f9b34fb"] = "Alert Level";
    attributes["00002a07-0000-1000-8000-00805f9b34fb"] = "Tx Power Level";
    attributes["00002a08-0000-1000-8000-00805f9b34fb"] = "Date Time";
    attributes["00002a09-0000-1000-8000-00805f9b34fb"] = "Day of Week";
    attributes["00002a0a-0000-1000-8000-00805f9b34fb"] = "Day Date Time";
    attributes["00002a0b-0000-1000-8000-00805f9b34fb"] = "Exact Time 100";
    attributes["00002a0c-0000-1000-8000-00805f9b34fb"] = "Exact Time 256";
    attributes["00002a0d-0000-1000-8000-00805f9b34fb"] = "DST Offset";
    attributes["00002a0e-0000-1000-8000-00805f9b34fb"] = "Time Zone";
    attributes["00002a0f-0000-1000-8000-00805f9b34fb"] = "Local Time Information";
    attributes["00002a10-0000-1000-8000-00805f9b34fb"] = "Secondary Time Zone";
    attributes["00002a11-0000-1000-8000-00805f9b34fb"] = "Time with DST";
    attributes["00002a12-0000-1000-8000-00805f9b34fb"] = "Time Accuracy";
    attributes["00002a13-0000-1000-8000-00805f9b34fb"] = "Time Source";
    attributes["00002a14-0000-1000-8000-00805f9b34fb"] = "Reference Time Information";
    attributes["00002a15-0000-1000-8000-00805f9b34fb"] = "Time Broadcast";
    attributes["00002a16-0000-1000-8000-00805f9b34fb"] = "Time Update Control Point";
    attributes["00002a17-0000-1000-8000-00805f9b34fb"] = "Time Update State";
    attributes["00002a18-0000-1000-8000-00805f9b34fb"] = "Glucose Measurement";
    attributes["00002a19-0000-1000-8000-00805f9b34fb"] = "Battery Level";
    attributes["00002a1a-0000-1000-8000-00805f9b34fb"] = "Battery Power State";
    attributes["00002a1b-0000-1000-8000-00805f9b34fb"] = "Battery Level State";
    attributes["00002a1c-0000-1000-8000-00805f9b34fb"] = "Temperature Measurement";
    attributes["00002a1d-0000-1000-8000-00805f9b34fb"] = "Temperature Type";
    attributes["00002a1e-0000-1000-8000-00805f9b34fb"] = "Intermediate Temperature";
    attributes["00002a1f-0000-1000-8000-00805f9b34fb"] = "Temperature Celsius";
    attributes["00002a20-0000-1000-8000-00805f9b34fb"] = "Temperature Fahrenheit";
    attributes["00002a21-0000-1000-8000-00805f9b34fb"] = "Measurement Interval";
    attributes["00002a22-0000-1000-8000-00805f9b34fb"] = "Boot Keyboard Input Report";
    attributes["00002a23-0000-1000-8000-00805f9b34fb"] = "System ID";
    attributes["00002a24-0000-1000-8000-00805f9b34fb"] = "Model Number String";
    attributes["00002a25-0000-1000-8000-00805f9b34fb"] = "Serial Number String";
    attributes["00002a26-0000-1000-8000-00805f9b34fb"] = "Firmware Revision String";
    attributes["00002a27-0000-1000-8000-00805f9b34fb"] = "Hardware Revision String";
    attributes["00002a28-0000-1000-8000-00805f9b34fb"] = "Software Revision String";
    attributes["00002a29-0000-1000-8000-00805f9b34fb"] = "Manufacturer Name String";
    attributes["00002a2a-0000-1000-8000-00805f9b34fb"] = "IEEE 11073-20601 Regulatory Certification Data List";
    attributes["00002a2b-0000-1000-8000-00805f9b34fb"] = "Current Time";
    attributes["00002a2c-0000-1000-8000-00805f9b34fb"] = "Elevation";
    attributes["00002a2d-0000-1000-8000-00805f9b34fb"] = "Latitude";
    attributes["00002a2e-0000-1000-8000-00805f9b34fb"] = "Longitude";
    attributes["00002a2f-0000-1000-8000-00805f9b34fb"] = "Position 2D";
    attributes["00002a30-0000-1000-8000-00805f9b34fb"] = "Position 3D";
    attributes["00002a31-0000-1000-8000-00805f9b34fb"] = "Scan Refresh";
    attributes["00002a32-0000-1000-8000-00805f9b34fb"] = "Boot Keyboard Output Report";
    attributes["00002a33-0000-1000-8000-00805f9b34fb"] = "Boot Mouse Input Report";
    attributes["00002a34-0000-1000-8000-00805f9b34fb"] = "Glucose Measurement Context";
    attributes["00002a35-0000-1000-8000-00805f9b34fb"] = "Blood Pressure Measurement";
    attributes["00002a36-0000-1000-8000-00805f9b34fb"] = "Intermediate Cuff Pressure";
    attributes["00002a37-0000-1000-8000-00805f9b34fb"] = "Heart Rate Measurement";
    attributes["00002a38-0000-1000-8000-00805f9b34fb"] = "Body Sensor Location";
    attributes["00002a39-0000-1000-8000-00805f9b34fb"] = "Heart Rate Control Point";
    attributes["00002a3a-0000-1000-8000-00805f9b34fb"] = "Removable";
    attributes["00002a3b-0000-1000-8000-00805f9b34fb"] = "Service Required";
    attributes["00002a3c-0000-1000-8000-00805f9b34fb"] = "Scientific Temperature Celsius";
    attributes["00002a3d-0000-1000-8000-00805f9b34fb"] = "String";
    attributes["00002a3e-0000-1000-8000-00805f9b34fb"] = "Network Availability";
    attributes["00002a3f-0000-1000-8000-00805f9b34fb"] = "Alert Status";
    attributes["00002a40-0000-1000-8000-00805f9b34fb"] = "Ringer Control Point";
    attributes["00002a41-0000-1000-8000-00805f9b34fb"] = "Ringer Setting";
    attributes["00002a42-0000-1000-8000-00805f9b34fb"] = "Alert Category ID Bit Mask";
    attributes["00002a43-0000-1000-8000-00805f9b34fb"] = "Alert Category ID";
    attributes["00002a44-0000-1000-8000-00805f9b34fb"] = "Alert Notification Control Point";
    attributes["00002a45-0000-1000-8000-00805f9b34fb"] = "Unread Alert Status";
    attributes["00002a46-0000-1000-8000-00805f9b34fb"] = "New Alert";
    attributes["00002a47-0000-1000-8000-00805f9b34fb"] = "Supported New Alert Category";
    attributes["00002a48-0000-1000-8000-00805f9b34fb"] = "Supported Unread Alert Category";
    attributes["00002a49-0000-1000-8000-00805f9b34fb"] = "Blood Pressure Feature";
    attributes["00002a4a-0000-1000-8000-00805f9b34fb"] = "HID Information";
    attributes["00002a4b-0000-1000-8000-00805f9b34fb"] = "HID Report Map";
    attributes["00002a4c-0000-1000-8000-00805f9b34fb"] = "HID Control Point";
    attributes["00002a4e-0000-1000-8000-00805f9b34fb"] = "Protocol Mode";
    attributes["00002a4f-0000-1000-8000-00805f9b34fb"] = "Scan Interval Windows";
    attributes["00002a50-0000-1000-8000-00805f9b34fb"] = "PnP ID";
    attributes["00002a51-0000-1000-8000-00805f9b34fb"] = "Glucose Feature";
    attributes["00002a52-0000-1000-8000-00805f9b34fb"] = "Glucose RACP";
    attributes["00002a53-0000-1000-8000-00805f9b34fb"] = "RSC Measurement";
    attributes["00002a54-0000-1000-8000-00805f9b34fb"] = "RSC Feature";
    attributes["00002a55-0000-1000-8000-00805f9b34fb"] = "RSC/CSC Control Point";
    attributes["00002a56-0000-1000-8000-00805f9b34fb"] = "Digital Input";
    attributes["00002a57-0000-1000-8000-00805f9b34fb"] = "Digital Output";
    attributes["00002a58-0000-1000-8000-00805f9b34fb"] = "Analog Input";
    attributes["00002a59-0000-1000-8000-00805f9b34fb"] = "Analog Output";
    attributes["00002a5A-0000-1000-8000-00805f9b34fb"] = "Aggregate Input";
    attributes["00002a5b-0000-1000-8000-00805f9b34fb"] = "CSC Measurement";
    attributes["00002a5c-0000-1000-8000-00805f9b34fb"] = "CSC Feature";
    attributes["00002a5d-0000-1000-8000-00805f9b34fb"] = "Sensor Location";
    attributes["00002a5f-0000-1000-8000-00805f9b34fb"] = "Oximetry Continuous Measure Temp";
    attributes["00002a60-0000-1000-8000-00805f9b34fb"] = "Oximetry Pulsatile Event Temp";
    attributes["00002a61-0000-1000-8000-00805f9b34fb"] = "Oximetry Feature Temp";
    attributes["00002a62-0000-1000-8000-00805f9b34fb"] = "Oximetry Control Point Temp";
    attributes["00002a63-0000-1000-8000-00805f9b34fb"] = "Cycling Power Measurement";
    attributes["00002a64-0000-1000-8000-00805f9b34fb"] = "Cycling Power Vector";
    attributes["00002a65-0000-1000-8000-00805f9b34fb"] = "Cycling Power Feature";
    attributes["00002a66-0000-1000-8000-00805f9b34fb"] = "Cycling Power Control Point";
    attributes["00002a67-0000-1000-8000-00805f9b34fb"] = "Location and Speed";
    attributes["00002a68-0000-1000-8000-00805f9b34fb"] = "Navigation";
    attributes["00002a69-0000-1000-8000-00805f9b34fb"] = "Position Quality";
    attributes["00002a6a-0000-1000-8000-00805f9b34fb"] = "LN Feature";
    attributes["00002a6b-0000-1000-8000-00805f9b34fb"] = "LN Control Point";
    attributes["00002a6c-0000-1000-8000-00805f9b34fb"] = "Elevation";
    attributes["00002a6d-0000-1000-8000-00805f9b34fb"] = "Pressure";
    attributes["00002a6f-0000-1000-8000-00805f9b34fb"] = "Humidity";
    attributes["00002a72-0000-1000-8000-00805f9b34fb"] = "Apparent Wind Speed";
    attributes["00002a73-0000-1000-8000-00805f9b34fb"] = "Apparent Wind Direction?";
    attributes["00002a74-0000-1000-8000-00805f9b34fb"] = "Gust Factor";
    attributes["00002a75-0000-1000-8000-00805f9b34fb"] = "Pollen Concentration";
    attributes["00002a77-0000-1000-8000-00805f9b34fb"] = "Irradiance";
    attributes["00002a7a-0000-1000-8000-00805f9b34fb"] = "Heat Index";
    attributes["00002a7b-0000-1000-8000-00805f9b34fb"] = "Dew Point";
    attributes["00002a7d-0000-1000-8000-00805f9b34fb"] = "Descriptor Value Changed";
    attributes["00002a7e-0000-1000-8000-00805f9b34fb"] = "Aerobic Heart Rate Lower Limit";
    attributes["00002a7f-0000-1000-8000-00805f9b34fb"] = "Aerobic Threshold";
    attributes["00002a80-0000-1000-8000-00805f9b34fb"] = "Age";
    attributes["00002a81-0000-1000-8000-00805f9b34fb"] = "Anaerobic Heart Rate Lower Limit";
    attributes["00002a82-0000-1000-8000-00805f9b34fb"] = "Anaerobic Heart Rate Upper Limit";
    attributes["00002a83-0000-1000-8000-00805f9b34fb"] = "Anaerobic Threshold";
    attributes["00002a84-0000-1000-8000-00805f9b34fb"] = "Aerobic Heart Rate Upper Limit";
    attributes["00002a85-0000-1000-8000-00805f9b34fb"] = "Date of Birth";
    attributes["00002a86-0000-1000-8000-00805f9b34fb"] = "Date of Threshold Assessment";
    attributes["00002a87-0000-1000-8000-00805f9b34fb"] = "Email Address";
    attributes["00002a88-0000-1000-8000-00805f9b34fb"] = "Fat Burn Heart Rate Lower Limit";
    attributes["00002a89-0000-1000-8000-00805f9b34fb"] = "Fat Burn Heart Rate Upper Limit";
    attributes["00002a8a-0000-1000-8000-00805f9b34fb"] = "First Name";
    attributes["00002a8b-0000-1000-8000-00805f9b34fb"] = "Five Zone Heart Rate Limits";
    attributes["00002a8c-0000-1000-8000-00805f9b34fb"] = "Gender";
    attributes["00002a8d-0000-1000-8000-00805f9b34fb"] = "Heart Rate Max";
    attributes["00002a8e-0000-1000-8000-00805f9b34fb"] = "Height";
    attributes["00002a8f-0000-1000-8000-00805f9b34fb"] = "Hip Circumference";
    attributes["00002a90-0000-1000-8000-00805f9b34fb"] = "Last Name";
    attributes["00002a91-0000-1000-8000-00805f9b34fb"] = "Maximum Recommended Heart Rate";
    attributes["00002a99-0000-1000-8000-00805f9b34fb"] = "Database Change Increment";
    attributes["00002a9b-0000-1000-8000-00805f9b34fb"] = "Body Composition Feature";
    attributes["00002a9c-0000-1000-8000-00805f9b34fb"] = "Body Composition Measurement";
    attributes["00002aa0-0000-1000-8000-00805f9b34fb"] = "Magnetic Flux Density - 2D";
    attributes["00002aa1-0000-1000-8000-00805f9b34fb"] = "Magnetic Flux Density - 3D";
    attributes["00002aa2-0000-1000-8000-00805f9b34fb"] = "Language";
    attributes["00002aa3-0000-1000-8000-00805f9b34fb"] = "Barometric Pressure Trend";
    attributes["00002aa4-0000-1000-8000-00805f9b34fb"] = "Bond Management Control Point";
    attributes["00002aa5-0000-1000-8000-00805f9b34fb"] = "Bond Management Feature";
    attributes["00002aa6-0000-1000-8000-00805f9b34fb"] = "Central Address Resolution";
    attributes["00002aa7-0000-1000-8000-00805f9b34fb"] = "CGM Measurement";
    attributes["00002aa8-0000-1000-8000-00805f9b34fb"] = "CGM Feature";
    attributes["00002aa9-0000-1000-8000-00805f9b34fb"] = "CGM Status";
    attributes["00002aaa-0000-1000-8000-00805f9b34fb"] = "CGM Session Start Time";
    attributes["00002aab-0000-1000-8000-00805f9b34fb"] = "CGM Session Run Time";
    attributes["00002aac-0000-1000-8000-00805f9b34fb"] = "CGM Specific Ops Control Point";
    attributes["0000b000-0000-1000-8000-00805f9b34fb"] = "Weight Scale";
    attributes["0000b001-0000-1000-8000-00805f9b34fb"] = "Weight Scale Measurement";
    attributes["0000c000-0000-1000-8000-00805f9b34fb"] = "Continuout Gluecose Measurement";
    attributes["0000c001-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose Measurement";
    attributes["0000c002-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose Features";
    attributes["0000c003-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose Status";
    attributes["0000c004-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose Session";
    attributes["0000c005-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose Runtime";
    attributes["0000c006-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose RACP";
    attributes["0000c007-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose ASCP";
    attributes["0000c008-0000-1000-8000-00805f9b34fb"] = "Continuous Glucose CGMCP";
    attributes["0000d000-0000-1000-8000-00805f9b34fb"] = "Pedometer";
    attributes["0000d001-0000-1000-8000-00805f9b34fb"] = "Pedometer Measurement";
    attributes["0000e000-0000-1000-8000-00805f9b34fb"] = "Audio Temp";
    attributes["0000e001-0000-1000-8000-00805f9b34fb"] = "Audio Battery Level Temp";
    attributes["0000e002-0000-1000-8000-00805f9b34fb"] = "Audio LeftRight Temp";
    attributes["0000e003-0000-1000-8000-00805f9b34fb"] = "Audio Hi ID Temp";
    attributes["0000e004-0000-1000-8000-00805f9b34fb"] = "Audio Other Hi ID Temp";
    attributes["0000e005-0000-1000-8000-00805f9b34fb"] = "Audio Mic Attenuation Temp";
    attributes["0000e006-0000-1000-8000-00805f9b34fb"] = "Audio 2nd Stream Attenuation Temp";
    attributes["0000e007-0000-1000-8000-00805f9b34fb"] = "Audio Available Programs Bitmap Temp";
    attributes["0000e008-0000-1000-8000-00805f9b34fb"] = "Audio Stream Programs Bitmap Temp";
    attributes["0000e009-0000-1000-8000-00805f9b34fb"] = "Audio Current Active Program Temp";
    attributes["0000e00a-0000-1000-8000-00805f9b34fb"] = "Audio Program Data Version Temp";
    attributes["0000e00b-0000-1000-8000-00805f9b34fb"] = "Audio Program ID Name Selector Temp";
    attributes["0000e00c-0000-1000-8000-00805f9b34fb"] = "Audio Program Name Temp";
    attributes["0000e00d-0000-1000-8000-00805f9b34fb"] = "Audio Program Catogory Temp";
    attributes["0000ffe0-0000-1000-8000-00805f9b34fb"] = "HM-10 UART Service";
    attributes["0000ffe1-0000-1000-8000-00805f9b34fb"] = "HM-10 UART RX/TX";
    attributes["0000ffe0-0000-1000-8000-00805f9b34fb"] = "Posture Sensing Service";
    attributes["0000ffe5-0000-1000-8000-00805f9b34fb"] = "Control Service";
    attributes["0000ffe9-0000-1000-8000-00805f9b34fb"] = "UART TX";
    attributes["0000fff0-0000-1000-8000-00805f9b34fb"] = "ISSC Transparent Service";
    attributes["0000fff1-0000-1000-8000-00805f9b34fb"] = "ISSC Transparent RX";
    attributes["0000fff2-0000-1000-8000-00805f9b34fb"] = "ISSC Transparent TX";
    attributes["0000fff6-0000-1000-8000-00805f9b34fb"] = "RX";
    attributes["0000fff7-0000-1000-8000-00805f9b34fb"] = "TX";
    attributes["6e400001-b5a3-f393-e0a9-e50e24dcca9e"] = "Nodric UART Service";
    attributes["6e400002-b5a3-f393-e0a9-e50e24dcca9e"] = "Nodric UART Rx Char";
    attributes["6e400003-b5a3-f393-e0a9-e50e24dcca9e"] = "Nodric UART Tx Char";
    attributes["00001530-1212-efde-1523-785feabcd123"] = "Nodric DFU Service";
    attributes["00001531-1212-efde-1523-785feabcd123"] = "Nodric DFU Control Point";
    attributes["00001532-1212-efde-1523-785feabcd123"] = "Nodric DFU Packet";
    attributes["713d0000-503e-4c75-ba94-3148f18d941e"] = "RedBearLab Service";
    attributes["713d0002-503e-4c75-ba94-3148f18d941e"] = "RedBearLab RX Service";
    attributes["713d0003-503e-4c75-ba94-3148f18d941e"] = "RedBearLab TX Service";
    attributes["b0702881-a295-a8ab-f734-031a98a512d"] = "RedBear B1 iBeacon";
    attributes["b0702882-a295-a8ab-f734-031a98a512d"] = "RedBear B1 Major ID";
    attributes["b0702883-a295-a8ab-f734-031a98a512d"] = "RedBear B1 Minor ID";
    attributes["b0702884-a295-a8ab-f734-031a98a512d"] = "RedBear B1 Measured Power";
    attributes["b0702885-a295-a8ab-f734-031a98a512d"] = "RedBear B1 LED Switch ";
    attributes["b0702886-a295-a8ab-f734-031a98a512d"] = "RedBear B1 Advertising Interval";
    attributes["b0702887-a295-a8ab-f734-031a98a512d"] = "RedBear B1 Output Power";
    attributes["b0702888-a295-a8ab-f734-031a98a512d"] = "RedBear B1 Firmware Version";
    attributes["49535343-fe7d-4ae5-8fa9-9fafd205e455"] = "ISSC Proprietary Service";
    attributes["49535343-1e4d-4bd9-ba61-23c647249616"] = "ISSC Transparent TX";
    attributes["49535343-8841-43f4-a8d4-ecbe34729bb3"] = "ISSC Transparent RX";
    attributes["49535343-6daa-4d02-abf6-19569aca69fe"] = "ISSC Update Connection Parameter";
    attributes["49535343-6daa-4d02-abf6-19569aca69fe"] = "ISSC Update Connection Parameter";
    attributes["49535343-aca3-481c-91ec-d85e28a60318"] = "ISSC Air Patch";
    attributes["0000fefb-0000-1000-8000-00805f9b34fb"] = "Stollmann Terminal IO Service";
    attributes["00000001-0000-1000-8000-008025000000"] = "Stollmann UART RX";
    attributes["00000002-0000-1000-8000-008025000000"] = "Stollmann UART TX";
    attributes["00000004-0000-1000-8000-008025000000"] = "Stollmann Credits UART RX";
    attributes["7905f431-b5ce-4e99-a40f-4b1e122d00d0"] = "Apple Notification Center Service";
    attributes["9fbf120d-6301-42d9-8c58-25e699a21dbd"] = "Notification Source";
    attributes["69d1d8f3-45e1-49a8-9821-9bbdfdaad9d9"] = "Control Point UUID";
    attributes["22eac6e9-24d6-4bb5-be44-b36ace7c7bfb"] = "Data Source";
    attributes["569a1101-b87f-490c-92cb-11ba5ea5167c"] = "BL600 vSP Service";
    attributes["569a2000-b87f-490c-92cb-11ba5ea5167c"] = "TX FIFO";
    attributes["569a2001-b87f-490c-92cb-11ba5ea5167c"] = "RX FIFO";
    attributes["569a2002-b87f-490c-92cb-11ba5ea5167c"] = "Modem Out";
    attributes["569a2003-b87f-490c-92cb-11ba5ea5167c"] = "Modem In";
  }

  static int isUartCharacteristic(Guid uuid) {
    for (int i = 0; i < uarts.length; i++) {
      if (uuid == Guid(uarts[i].rxChar) || uuid == Guid(uarts[i].txChar)) {
        return i;
      }
    }
    return -1;
  }

  static int isUartRxCharacteristic(Guid uuid) {
    for (int i = 0; i < uarts.length; i++) {
      if (uuid == Guid(uarts[i].rxChar)) {
        return i;
      }
    }
    return -1;
  }

  static int isUartService(Guid uuid) {
    for (int i = 0; i < uarts.length; i++) {
      if (uuid == Guid(uarts[i].service)) {
        return i;
      }
    }
    return -1;
  }

  static int isUartTxCharacteristic(Guid uuid) {
    for (int i = 0; i < uarts.length; i++) {
      if (uuid == Guid(uarts[i].txChar)) {
        return i;
      }
    }
    return -1;
  }

  static String lookup(String uuid, String defaultName) {
    return attributes[uuid] ?? defaultName;
  }
}