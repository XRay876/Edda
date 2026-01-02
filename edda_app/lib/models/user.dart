class User {
  final String id, email, name;
  final int? age;
  final List<String> interests;
  User({required this.id, required this.email, required this.name,
        this.age, required this.interests});
  factory User.fromJson(Map j) => User(
      id: j['id'], email: j['email'], name: j['name'] ?? '',
      age: j['age'], interests: List<String>.from(j['interests'] ?? []));
}