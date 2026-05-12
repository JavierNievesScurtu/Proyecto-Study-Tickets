class UserModel {
  final String id;
  final String email;
  final int totalTickets;
  final int minutesToWinTickets;
  final int goldenTickets;
  final List<int> stickersCollection;

  UserModel({
    required this.id,
    required this.email,
    this.totalTickets = 0,
    this.minutesToWinTickets = 60,
    this.goldenTickets = 0,
    this.stickersCollection = const [],
  });

  // convertimos el usuario que nos llega de la base de datos a objeto
  factory UserModel.fromJson(Map<String, dynamic> json) {
    return UserModel(
      id: json['id'] ?? '',
      email: json['email'] ?? '',
      totalTickets: json['totalTickets'] ?? 0,
      minutesToWinTickets: json["minutes_to_win_ticket"] ?? 60,
      goldenTickets: json['goldenTickets'] ?? 0,
      stickersCollection: List<int>.from(json['stickersCollection'] ?? []),
    );
  }

  // Convertir de objeto a Map para guardarlo
  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'totalTickets': totalTickets,
      'minutes_to_win_ticket': minutesToWinTickets,
      'goldenTickets': goldenTickets,
      "stickersCollection": stickersCollection,
    };
  }
}