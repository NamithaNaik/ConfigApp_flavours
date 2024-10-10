class ModbusConfig {
  ModbusSlaveConfig modbusSlaveConfig;

  ModbusConfig({required this.modbusSlaveConfig});

  // Factory method to create an instance from a JSON map
  factory ModbusConfig.fromJson(Map<String, dynamic> json) {
    return ModbusConfig(
      modbusSlaveConfig: ModbusSlaveConfig.fromJson(json['modbusSlaveConfig']),
    );
  }

  // Method to convert an instance of ModbusConfig to JSON map
  Map<String, dynamic> toJson() {
    return {
      'modbusSlaveConfig': modbusSlaveConfig.toJson(),
    };
  }
}

class ModbusSlaveConfig {
  String baudrate;
  String databit;
  String stopbit;
  String parity;
  String slaveid;

  ModbusSlaveConfig({
    required this.baudrate,
    required this.databit,
    required this.stopbit,
    required this.parity,
    required this.slaveid,
  });

  // Factory method to create an instance from a JSON map
  factory ModbusSlaveConfig.fromJson(Map<String, dynamic> json) {
    return ModbusSlaveConfig(
      baudrate: json['baudrate'],
      databit: json['databit'],
      stopbit: json['stopbit'],
      parity: json['parity'],
      slaveid: json['slaveid'],
    );
  }

  // Method to convert an instance of ModbusSlaveConfig to JSON map
  Map<String, dynamic> toJson() {
    return {
      'baudrate': baudrate,
      'databit': databit,
      'stopbit': stopbit,
      'parity': parity,
      'slaveid': slaveid,
    };
  }
}