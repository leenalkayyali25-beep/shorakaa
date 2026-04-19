class AddCustomerResponse {
  final int success;
  final String msg;

  AddCustomerResponse({
    required this.success,
    required this.msg,
  });

  factory AddCustomerResponse.fromJson(Map<String, dynamic> json) {
    return AddCustomerResponse(
      success: json['success'],
      msg: json['msg'] ?? '',
    );
  }
}

