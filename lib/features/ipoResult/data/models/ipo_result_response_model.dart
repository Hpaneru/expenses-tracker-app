import 'package:json_annotation/json_annotation.dart';

part 'ipo_result_response_model.g.dart';

@JsonSerializable()
class IpoResultResponse {
  final bool success;
  final String message;
  final IpoResultBody body;

  IpoResultResponse({
    required this.success,
    required this.message,
    required this.body,
  });

  factory IpoResultResponse.fromJson(Map<String, dynamic> json) =>
      _$IpoResultResponseFromJson(json);

  Map<String, dynamic> toJson() => _$IpoResultResponseToJson(this);
}

@JsonSerializable()
class IpoResultBody {
  final List<CompanyShare> companyShareList;
  final CaptchaData captchaData;

  IpoResultBody({required this.companyShareList, required this.captchaData});

  factory IpoResultBody.fromJson(Map<String, dynamic> json) =>
      _$IpoResultBodyFromJson(json);

  Map<String, dynamic> toJson() => _$IpoResultBodyToJson(this);
}

@JsonSerializable()
class CompanyShare {
  final int id;
  final String name;
  final String scrip;
  @JsonKey(name: 'isFileUploaded')
  final bool isFileUploaded;

  CompanyShare({
    required this.id,
    required this.name,
    required this.scrip,
    required this.isFileUploaded,
  });

  factory CompanyShare.fromJson(Map<String, dynamic> json) =>
      _$CompanyShareFromJson(json);

  Map<String, dynamic> toJson() => _$CompanyShareToJson(this);
}

@JsonSerializable()
class CaptchaData {
  final String captcha;
  final String audioCaptcha;
  @JsonKey(name: 'captchaIdentifier')
  final String captchaIdentifier;
  final String? blob;

  CaptchaData({
    required this.captcha,
    required this.audioCaptcha,
    required this.captchaIdentifier,
    this.blob,
  });

  factory CaptchaData.fromJson(Map<String, dynamic> json) =>
      _$CaptchaDataFromJson(json);

  Map<String, dynamic> toJson() => _$CaptchaDataToJson(this);
}
