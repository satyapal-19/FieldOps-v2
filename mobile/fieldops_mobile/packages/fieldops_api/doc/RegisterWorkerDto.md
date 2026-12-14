# fieldops_api.model.RegisterWorkerDto

## Load the model package
```dart
import 'package:fieldops_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**employeeCode** | **String** | 2-20 letters, digits or hyphens; stored upper-case | 
**fullName** | **String** |  | 
**fullNameMr** | **String** |  | [optional] 
**phone** | **String** | Indian mobile; the worker signs in with it | 
**department** | **String** | Defaults to the inspector's | [optional] 
**shiftStart** | **String** | IST HH:MM; defaults to the inspector's | [optional] 
**shiftEnd** | **String** | IST HH:MM; defaults to the inspector's | [optional] 
**inspectorId** | **String** | Ward inspectors: whose squad the worker joins. Inspectors leave it out. | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


