enum UserRole {
  admin,
  student,
}

enum StudentRole {
  player,
  audience,
}

class User {
  final String id;
  final String email;
  final String name;
  final UserRole role;
  final StudentRole? studentRole; // Only for students
  final String? studentId; // Student ID number

  User({
    required this.id,
    required this.email,
    required this.name,
    required this.role,
    this.studentRole,
    this.studentId,
  });

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'email': email,
      'name': name,
      'role': role.toString(),
      'studentRole': studentRole?.toString(),
      'studentId': studentId,
    };
  }

  factory User.fromJson(Map<String, dynamic> json) {
    return User(
      id: json['id'],
      email: json['email'],
      name: json['name'],
      role: UserRole.values.firstWhere(
        (e) => e.toString() == json['role'],
        orElse: () => UserRole.student,
      ),
      studentRole: json['studentRole'] != null
          ? StudentRole.values.firstWhere(
              (e) => e.toString() == json['studentRole'],
              orElse: () => StudentRole.audience,
            )
          : null,
      studentId: json['studentId'],
    );
  }

  User copyWith({
    String? id,
    String? email,
    String? name,
    UserRole? role,
    StudentRole? studentRole,
    String? studentId,
  }) {
    return User(
      id: id ?? this.id,
      email: email ?? this.email,
      name: name ?? this.name,
      role: role ?? this.role,
      studentRole: studentRole ?? this.studentRole,
      studentId: studentId ?? this.studentId,
    );
  }
}


