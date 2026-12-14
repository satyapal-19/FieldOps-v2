# fieldops_api.model.RegularizationRequestDto

## Load the model package
```dart
import 'package:fieldops_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**id** | **String** |  | 
**staffId** | **String** |  | 
**status** | **String** |  | 
**reviewedById** | **String** |  | 
**reviewedAt** | [**DateTime**](DateTime.md) |  | 
**reviewNote** | **String** |  | 
**version** | **num** |  | 
**createdAt** | [**DateTime**](DateTime.md) |  | 
**attendanceDate** | **String** |  | 
**reasonType** | **String** |  | 
**explanation** | **String** |  | 
**dueAt** | [**DateTime**](DateTime.md) | The line manager answers by then | 
**isOverdue** | **bool** | Unanswered past dueAt | 
**escalatedAt** | [**DateTime**](DateTime.md) | Passed to the next senior because nobody answered in time | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


