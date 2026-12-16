class HelpFaqsModel {
  bool? success;
  String? error;
  List<Data>? data;
  int? statusCode;

  HelpFaqsModel({this.success, this.error, this.data, this.statusCode});

  HelpFaqsModel.fromJson(Map<String, dynamic> json) {
    success = json['success'];
    error = json['error'];
    if (json['data'] != null) {
      data = <Data>[];
      json['data'].forEach((v) {
        data!.add(Data.fromJson(v));
      });
    }
    statusCode = json['status_code'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['success'] = success;
    data['error'] = error;
    if (this.data != null) {
      data['data'] = this.data!.map((v) => v.toJson()).toList();
    }
    data['status_code'] = statusCode;
    return data;
  }
}

class Data {
  dynamic id;
  String? question;
  String? answer;
  String? category;
  int? displayOrder;
  String? createdAt;
  String? updatedAt;
  bool? isExpanded;

  Data({
    this.id,
    this.question,
    this.answer,
    this.category,
    this.displayOrder,
    this.createdAt,
    this.updatedAt,
    this.isExpanded,
  });

  Data.fromJson(Map<String, dynamic> json) {
    isExpanded = json['isExpanded'];
    id = json['_id'] ?? json['id'];
    question = json['question'];
    answer = json['answer'];
    category = json['category'] ?? 'General';
    displayOrder = json['displayOrder'];
    createdAt = json['created_at'] ?? json['createdAt'];
    updatedAt = json['updated_at'] ?? json['updatedAt'];
  }

  Map<String, dynamic> toJson() {
    final Map<String, dynamic> data = <String, dynamic>{};
    data['isExpanded'] = isExpanded;
    data['id'] = id;
    data['question'] = question;
    data['answer'] = answer;
    data['category'] = category;
    data['displayOrder'] = displayOrder;
    data['created_at'] = createdAt;
    data['updated_at'] = updatedAt;
    return data;
  }
}
