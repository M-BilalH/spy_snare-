class Finding {
  final String type; // wifi, optical, magnetometer
  final String message;
  final Map<String, dynamic>? data;

  Finding({required this.type, required this.message, this.data});

  Map<String, dynamic> toJson() => {
        'type': type,
        'message': message,
        'data': data,
        'timestamp': DateTime.now().toIso8601String(),
      };
}
