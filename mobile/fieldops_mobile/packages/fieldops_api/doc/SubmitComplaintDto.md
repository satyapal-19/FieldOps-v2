# fieldops_api.model.SubmitComplaintDto

## Load the model package
```dart
import 'package:fieldops_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**clientUuid** | **String** | Makes a double-submitted form a duplicate | [optional] 
**category** | **String** |  | 
**description** | **String** |  | 
**citizenName** | **String** |  | [optional] 
**citizenPhone** | **String** | For a call-back; never shown publicly | [optional] 
**wardId** | **String** | If known; otherwise found from the location | [optional] 
**lat** | **num** |  | [optional] 
**lng** | **num** |  | [optional] 
**accuracyM** | **num** | GPS accuracy in metres; leave out if unknown | [optional] 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


