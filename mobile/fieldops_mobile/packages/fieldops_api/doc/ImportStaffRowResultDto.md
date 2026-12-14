# fieldops_api.model.ImportStaffRowResultDto

## Load the model package
```dart
import 'package:fieldops_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**row** | **num** | 1-based data row in the request (header not counted) | 
**employeeCode** | **String** |  | 
**status** | **String** | EXISTS: that employee code is already on file (left unchanged) | 
**code** | **String** | Error code when FAILED | [optional] 
**reason** | **String** | Why the row failed (English) | [optional] 
**staffId** | **String** |  | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


