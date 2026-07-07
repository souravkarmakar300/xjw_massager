class BookingModel {
  final String id;
  final String service;
  final String practitioner;
  final String bdate;
  final String duration;
  final String timeslot;
  final String bookingFor;
  final String recipient;
  final String address;
  final String note;
  final String scharge;
  final String tfee;
  final String total;
  final String status;
  final String paymentStatus;
  final String transactionId;
  final String invoiceId;
  final String uid;
  final String uname;
  final String curTime;

  BookingModel({
    required this.id,
    required this.service,
    required this.practitioner,
    required this.bdate,
    required this.duration,
    required this.timeslot,
    required this.bookingFor,
    required this.recipient,
    required this.address,
    required this.note,
    required this.scharge,
    required this.tfee,
    required this.total,
    required this.status,
    required this.paymentStatus,
    required this.transactionId,
    required this.invoiceId,
    required this.uid,
    required this.uname,
    required this.curTime,
  });

  factory BookingModel.fromJson(Map<String, dynamic> json) {
    return BookingModel(
      id: json['id']?.toString() ?? '',
      service: json['service']?.toString() ?? '',
      practitioner: json['practitioner']?.toString() ?? '',
      bdate: json['bdate']?.toString() ?? '',
      duration: json['duration']?.toString() ?? '',
      timeslot: json['timeslot']?.toString() ?? '',
      bookingFor: json['booking_for']?.toString() ?? '',
      recipient: json['recipient']?.toString() ?? '',
      address: json['address']?.toString() ?? '',
      note: json['note']?.toString() ?? '',
      scharge: json['scharge']?.toString() ?? '',
      tfee: json['tfee']?.toString() ?? '',
      total: json['total']?.toString() ?? '',
      status: json['status']?.toString() ?? '',
      paymentStatus: json['payment_status']?.toString() ?? '',
      transactionId: json['transaction_id']?.toString() ?? '',
      invoiceId: json['invoice_id']?.toString() ?? '',
      uid: json['uid']?.toString() ?? '',
      uname: json['uname']?.toString() ?? '',
      curTime: json['cur_time']?.toString() ?? '',
    );
  }
}
