class user {
  String? uid;
  String? name;
  String? email;

  user({this.uid, this.name, this.email});


  Map<String, dynamic> toMap() {
    return {
      'uid': uid,
      'name': name,
      'email': email,
    };
  }


  factory user.fromMap(Map<String, dynamic> map) {
    return user(
      uid: map['uid'],
      name: map['name'],
      email: map['email'],
    );
  }
}