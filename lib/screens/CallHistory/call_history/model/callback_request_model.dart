class CallbackListModel {
  bool? success;
  List<CallbackRequestItem>? data;

  CallbackListModel({this.success, this.data});

  CallbackListModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    if (json['data'] != null) {
      data = <CallbackRequestItem>[];
      for (final v in json['data']) {
        data!.add(CallbackRequestItem.fromJson(v));
      }
    }
  }
}

class CallbackRequestItem {
  String? id;
  String? channelName;
  String? reason;
  String? qrType;
  String? roomNumber;
  String? hotelName;
  String? callerName;
  String? visitorPhoto;
  String? status; // pending, initiating, completed, failed, expired
  String? expiresAt;
  String? createdAt;

  CallbackRequestItem({
    this.id,
    this.channelName,
    this.reason,
    this.qrType,
    this.roomNumber,
    this.hotelName,
    this.callerName,
    this.visitorPhoto,
    this.status,
    this.expiresAt,
    this.createdAt,
  });

  CallbackRequestItem.fromJson(Map<String, dynamic> json) {
    id = json['_id']?.toString();
    channelName = json['channelName']?.toString();
    reason = json['reason']?.toString();
    qrType = json['qrType']?.toString();
    roomNumber = json['roomNumber']?.toString();
    hotelName = json['hotelName']?.toString();
    callerName = json['callerName']?.toString();
    visitorPhoto = json['visitorPhoto']?.toString();
    status = json['status']?.toString();
    expiresAt = json['expiresAt']?.toString();
    createdAt = json['createdAt']?.toString();
  }

  bool get isExpired {
    if (status == 'expired') return true;
    if (expiresAt == null) return false;
    final exp = DateTime.tryParse(expiresAt!);
    if (exp == null) return false;
    return DateTime.now().isAfter(exp);
  }

  bool get canCallBack =>
      !isExpired && (status == 'pending' || status == 'failed');

  String get expiresInLabel {
    if (isExpired) return 'Expired';
    if (expiresAt == null) return '';
    final exp = DateTime.tryParse(expiresAt!);
    if (exp == null) return '';
    final diff = exp.difference(DateTime.now());
    if (diff.isNegative) return 'Expired';
    if (diff.inHours >= 1) {
      final mins = diff.inMinutes % 60;
      return mins > 0 ? 'Expires in ${diff.inHours}h ${mins}m' : 'Expires in ${diff.inHours}h';
    }
    return 'Expires in ${diff.inMinutes.clamp(1, 59)}m';
  }
}
