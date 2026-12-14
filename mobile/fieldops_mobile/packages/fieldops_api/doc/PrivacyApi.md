# fieldops_api.api.PrivacyApi

## Load the API package
```dart
import 'package:fieldops_api/api.dart';
```

All URIs are relative to *http://localhost*

Method | HTTP request | Description
------------- | ------------- | -------------
[**privacyControllerAnswer**](PrivacyApi.md#privacycontrolleranswer) | **POST** /api/v1/privacy/consents/me | Accept, decline or withdraw; anything but accepting erases my face data
[**privacyControllerMine**](PrivacyApi.md#privacycontrollermine) | **GET** /api/v1/privacy/consents/me | My current answer to the privacy notice
[**privacyControllerOf**](PrivacyApi.md#privacycontrollerof) | **GET** /api/v1/privacy/consents/{staffId} | A person&#39;s current answer (needed before face enrolment)
[**privacyControllerRecordPaper**](PrivacyApi.md#privacycontrollerrecordpaper) | **POST** /api/v1/privacy/consents/{staffId}/paper | Record a signed paper form, for staff without a phone of their own


# **privacyControllerAnswer**
> ConsentStateDto privacyControllerAnswer(answerPrivacyNoticeDto)

Accept, decline or withdraw; anything but accepting erases my face data

### Example
```dart
import 'package:fieldops_api/api.dart';

final api = FieldopsApi().getPrivacyApi();
final AnswerPrivacyNoticeDto answerPrivacyNoticeDto = ; // AnswerPrivacyNoticeDto | 

try {
    final response = api.privacyControllerAnswer(answerPrivacyNoticeDto);
    print(response);
} catch on DioException (e) {
    print('Exception when calling PrivacyApi->privacyControllerAnswer: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **answerPrivacyNoticeDto** | [**AnswerPrivacyNoticeDto**](AnswerPrivacyNoticeDto.md)|  | 

### Return type

[**ConsentStateDto**](ConsentStateDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **privacyControllerMine**
> ConsentStateDto privacyControllerMine()

My current answer to the privacy notice

### Example
```dart
import 'package:fieldops_api/api.dart';

final api = FieldopsApi().getPrivacyApi();

try {
    final response = api.privacyControllerMine();
    print(response);
} catch on DioException (e) {
    print('Exception when calling PrivacyApi->privacyControllerMine: $e\n');
}
```

### Parameters
This endpoint does not need any parameter.

### Return type

[**ConsentStateDto**](ConsentStateDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **privacyControllerOf**
> ConsentStateDto privacyControllerOf(staffId)

A person's current answer (needed before face enrolment)

### Example
```dart
import 'package:fieldops_api/api.dart';

final api = FieldopsApi().getPrivacyApi();
final String staffId = staffId_example; // String | 

try {
    final response = api.privacyControllerOf(staffId);
    print(response);
} catch on DioException (e) {
    print('Exception when calling PrivacyApi->privacyControllerOf: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **staffId** | **String**|  | 

### Return type

[**ConsentStateDto**](ConsentStateDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: Not defined
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

# **privacyControllerRecordPaper**
> ConsentStateDto privacyControllerRecordPaper(staffId, recordPaperConsentDto)

Record a signed paper form, for staff without a phone of their own

### Example
```dart
import 'package:fieldops_api/api.dart';

final api = FieldopsApi().getPrivacyApi();
final String staffId = staffId_example; // String | 
final RecordPaperConsentDto recordPaperConsentDto = ; // RecordPaperConsentDto | 

try {
    final response = api.privacyControllerRecordPaper(staffId, recordPaperConsentDto);
    print(response);
} catch on DioException (e) {
    print('Exception when calling PrivacyApi->privacyControllerRecordPaper: $e\n');
}
```

### Parameters

Name | Type | Description  | Notes
------------- | ------------- | ------------- | -------------
 **staffId** | **String**|  | 
 **recordPaperConsentDto** | [**RecordPaperConsentDto**](RecordPaperConsentDto.md)|  | 

### Return type

[**ConsentStateDto**](ConsentStateDto.md)

### Authorization

[bearer](../README.md#bearer)

### HTTP request headers

 - **Content-Type**: application/json
 - **Accept**: application/json

[[Back to top]](#) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to Model list]](../README.md#documentation-for-models) [[Back to README]](../README.md)

