class Message {
  final String id;
  final String text;
  // Add other fields as necessary

  Message({required this.id, required this.text});

  factory Message.fromJson(Map<String, dynamic> json) {
    return Message(
      id: json['id'] ?? '',
      text: json['text'] ?? '',
      // Initialize other fields here
    );
  }
} 