class PractitionerModel {
  final String id;
  final String firstname;
  final String lastname;
  final String email;
  final String ccode;
  final String mobile;
  final String gender;
  final String serviceType;
  final String professionalExp;
  final String reference;
  final String udp;
  final String auth;
  final String status;
  final String doj;

  PractitionerModel({
    required this.id,
    required this.firstname,
    required this.lastname,
    required this.email,
    required this.ccode,
    required this.mobile,
    required this.gender,
    required this.serviceType,
    required this.professionalExp,
    required this.reference,
    required this.udp,
    required this.auth,
    required this.status,
    required this.doj,
  });

  factory PractitionerModel.fromJson(Map<String, dynamic> json) {
    return PractitionerModel(
      id: json['id']?.toString() ?? '',
      firstname: json['firstname'] ?? '',
      lastname: json['lastname'] ?? '',
      email: json['email'] ?? '',
      ccode: json['ccode'] ?? '',
      mobile: json['mobile'] ?? '',
      gender: json['gender'] ?? '',
      serviceType: json['service_type'] ?? '',
      professionalExp: json['professional_exp'] ?? '',
      reference: json['reference'] ?? '',
      udp: json['udp'] ?? '',
      auth: json['auth'] ?? '',
      status: json['status'] ?? '',
      doj: json['doj'] ?? '',
    );
  }

  Map<String, dynamic> toJson() {
    return {
      'id': id,
      'firstname': firstname,
      'lastname': lastname,
      'email': email,
      'ccode': ccode,
      'mobile': mobile,
      'gender': gender,
      'service_type': serviceType,
      'professional_exp': professionalExp,
      'reference': reference,
      'udp': udp,
      'auth': auth,
      'status': status,
      'doj': doj,
    };
  }
}
