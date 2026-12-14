# fieldops_api.model.ConsentStateDto

## Load the model package
```dart
import 'package:fieldops_api/api.dart';
```

## Properties
Name | Type | Description | Notes
------------ | ------------- | ------------- | -------------
**staffId** | **String** |  | 
**status** | **String** |  | 
**needsAnswer** | **bool** | No answer yet, or the notice changed since | 
**hasConsent** | **bool** | Face enrolment is allowed | 
**currentVersion** | **num** | The notice in force | 
**answeredVersion** | **num** |  | 
**method** | **String** |  | 
**paperRef** | **String** |  | 
**decidedAt** | [**DateTime**](DateTime.md) |  | 

[[Back to Model list]](../README.md#documentation-for-models) [[Back to API list]](../README.md#documentation-for-api-endpoints) [[Back to README]](../README.md)


