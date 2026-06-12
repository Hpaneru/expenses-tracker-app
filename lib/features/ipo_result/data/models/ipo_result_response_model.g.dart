// GENERATED CODE - DO NOT MODIFY BY HAND

part of 'ipo_result_response_model.dart';

// **************************************************************************
// JsonSerializableGenerator
// **************************************************************************

IpoResultResponse _$IpoResultResponseFromJson(Map<String, dynamic> json) =>
    IpoResultResponse(
      success: json['success'] as bool,
      message: json['message'] as String,
      body: IpoResultBody.fromJson(json['body'] as Map<String, dynamic>),
    );

Map<String, dynamic> _$IpoResultResponseToJson(IpoResultResponse instance) =>
    <String, dynamic>{
      'success': instance.success,
      'message': instance.message,
      'body': instance.body,
    };

IpoResultBody _$IpoResultBodyFromJson(Map<String, dynamic> json) =>
    IpoResultBody(
      companyShareList: (json['companyShareList'] as List<dynamic>)
          .map((e) => CompanyShare.fromJson(e as Map<String, dynamic>))
          .toList(),
      captchaData: CaptchaData.fromJson(
        json['captchaData'] as Map<String, dynamic>,
      ),
    );

Map<String, dynamic> _$IpoResultBodyToJson(IpoResultBody instance) =>
    <String, dynamic>{
      'companyShareList': instance.companyShareList,
      'captchaData': instance.captchaData,
    };

CompanyShare _$CompanyShareFromJson(Map<String, dynamic> json) => CompanyShare(
  id: (json['id'] as num).toInt(),
  name: json['name'] as String,
  scrip: json['scrip'] as String,
  isFileUploaded: json['isFileUploaded'] as bool,
);

Map<String, dynamic> _$CompanyShareToJson(CompanyShare instance) =>
    <String, dynamic>{
      'id': instance.id,
      'name': instance.name,
      'scrip': instance.scrip,
      'isFileUploaded': instance.isFileUploaded,
    };

CaptchaData _$CaptchaDataFromJson(Map<String, dynamic> json) => CaptchaData(
  captcha: json['captcha'] as String,
  audioCaptcha: json['audioCaptcha'] as String,
  captchaIdentifier: json['captchaIdentifier'] as String,
  blob: json['blob'] as String?,
);

Map<String, dynamic> _$CaptchaDataToJson(CaptchaData instance) =>
    <String, dynamic>{
      'captcha': instance.captcha,
      'audioCaptcha': instance.audioCaptcha,
      'captchaIdentifier': instance.captchaIdentifier,
      'blob': instance.blob,
    };
