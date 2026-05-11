class UserModel {
  final String id;
  final String email;
  final int totalTickets;
  final int minutesToWinTickets;
  final int goldenTickets;

  UserModel({
    required this.id,
    required this.email,
    this.totalTickets = 0,
    this.minutesToWinTickets = 60,
    this.goldenTickets = 0,
  });

  // convertimos el Usuario que nos llega de la base de datos a objeto
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      totalTickets: json['total_tickets'] ?? 0,
      minutesToWinTickets: json["minutes_to_win_ticket"] ?? 60,
      goldenTickets: json['golden_tickets'] ?? 0,
    );
  }

  // Convertir de objeto a Map para guardar
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'total_tickets': totalTickets, // Corregido el nombre (era total_ickets)
      'minutes_to_win_ticket': minutesToWinTickets, // Agregado para que no se pierda al guardar
      'golden_tickets': goldenTickets
    };
  }
}
