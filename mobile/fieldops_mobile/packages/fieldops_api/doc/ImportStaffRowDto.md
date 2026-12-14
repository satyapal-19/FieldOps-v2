# fieldops_api.model.ImportStaffRowDto

## Load the model package
```dart
import 'package:fieldops_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**employeeCode** | **String** |  | 
**fullName** | **String** |  | 
**fullNameMr** | **String** |  | [optional] 
**phone** | **String** |  | 
**role** | **String** | ADMIN, WARD_INSPECTOR, INSPECTOR, WORKER or OFFICE_STAFF | 
**wardCode** | **String** | Required for WARD_INSPECTOR, INSPECTOR, WORKER | [optional] 
**officeCode** | **String** | Required for OFFICE_STAFF | [optional] 
**reportsToCode** | **String** | Line manager's employee code: an existing person or one earlier in this import | [optional] 
**department** | **String** |  | [optional] 
**shiftStart** | **String** |  | [optional] 
**shiftEnd** | **String** |  | [optional] 
**initialPassword** | **String** | Web roles only (ADMIN, WARD_INSPECTOR, OFFICE_STAFF). Delete the file after importing. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


