class AppManager {
  final bool isLoggedIn;
  final User user;

  AppManager(this.isLoggedIn, this.user);
}

class User {
  final String id;
  final String name;
  final String token;

  User(this.id, this.name, this.token);
}