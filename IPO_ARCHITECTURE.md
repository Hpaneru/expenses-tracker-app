# IPO Result Feature - Architecture Overview

## Architecture Diagram

```
┌─────────────────────────────────────────────────────────────────────┐
│                         UI Layer (Presentation)                      │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  IPOResultScreen (StatefulWidget)                                   │
│  ├── Displays Company Dropdown                                      │
│  ├── Displays BOID Input Field                                      │
│  └── Shows Loading/Error/Data States                                │
│                                                                       │
│  Uses: BlocBuilder<IpoResultCubit, IpoResultState>                 │
└─────────────────────────────────────────────────────────────────────┘
                              ↑ ↓
┌─────────────────────────────────────────────────────────────────────┐
│                   Business Logic Layer (Cubit)                       │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  IpoResultCubit                                                     │
│  ├── fetchCompanyShares()   → API call                             │
│  ├── selectCompany()         → Update state                        │
│  └── setBoid()              → Update state                         │
│                                                                       │
│  States:                                                             │
│  ├── IpoResultInitial                                              │
│  ├── IpoResultLoading                                              │
│  ├── IpoResultCompanySharesLoaded                                  │
│  ├── IpoResultCompanySelected                                      │
│  └── IpoResultError                                                │
└─────────────────────────────────────────────────────────────────────┘
                              ↑ ↓
┌─────────────────────────────────────────────────────────────────────┐
│                    Repository Pattern Layer                          │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  IpoResultRepository (Abstract)                                     │
│  IpoResultRepositoryImpl                                            │
│  └── fetchCompanyShares() → calls Remote Source                    │
│      └── Returns Either<Failure, IpoResultResponse>               │
└─────────────────────────────────────────────────────────────────────┘
                              ↑ ↓
┌─────────────────────────────────────────────────────────────────────┐
│                      Data Sources Layer                              │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  IpoResultRemoteSource (Abstract)                                  │
│  IpoResultRemoteSourceImpl                                          │
│  └── fetchCompanyShares()                                          │
│      └── Makes HTTP GET request to:                                │
│          https://iporesult.cdsc.com.np/result/companyShares/      │
│          fileUploaded                                              │
└─────────────────────────────────────────────────────────────────────┘
                              ↑ ↓
┌─────────────────────────────────────────────────────────────────────┐
│                       External API                                   │
├─────────────────────────────────────────────────────────────────────┤
│                                                                       │
│  GET https://iporesult.cdsc.com.np/result/companyShares/          │
│       fileUploaded                                                  │
│                                                                       │
│  ↓ Response                                                          │
│                                                                       │
│  {                                                                   │
│    "success": true,                                                 │
│    "message": "Company shares retrieved.",                         │
│    "body": {                                                        │
│      "companyShareList": [                                         │
│        {                                                            │
│          "id": 253,                                                │
│          "name": "Suryakunda Hydro Electric Ltd.",                │
│          "scrip": "SURYAKUND",                                    │
│          "isFileUploaded": true                                  │
│        },                                                          │
│        ...                                                         │
│      ],                                                            │
│      "captchaData": { ... }                                       │
│    }                                                               │
│  }                                                                 │
└─────────────────────────────────────────────────────────────────────┘
```

## Data Flow

### 1. Initial Load
```
User opens screen → initState() → fetchCompanyShares()
                                      ↓
                          IpoResultLoading (state)
                                      ↓
                          API call to remote source
                                      ↓
                          Parse JSON response
                                      ↓
                          IpoResultCompanySharesLoaded (state)
                                      ↓
                          UI rebuilds with dropdown list
```

### 2. Company Selection
```
User selects company from dropdown → selectCompany(company)
                                            ↓
                            IpoResultCompanySelected (state)
                                            ↓
                        UI shows selected company info
```

### 3. BOID Input
```
User types BOID → onChanged() → setBoid(boid)
                                     ↓
         IpoResultCompanySelected with boid (state)
                                     ↓
            UI enables search button and shows preview
```

## Model Structure

### IpoResultResponse
- Root response object from API

### IpoResultBody
- Contains companyShareList and captchaData

### CompanyShare
- Represents a single company
- Fields: id, name, scrip, isFileUploaded

### CaptchaData
- Contains CAPTCHA information for verification
- Fields: captcha (image), audioCaptcha, captchaIdentifier, blob

## Dependency Injection Setup

```
Service Locator (GetIt)
├── Dio (HTTP client)
├── IpoResultRemoteSource
├── IpoResultRepository
└── IpoResultCubit
```

## State Management Flow

```
IpoResultInitial
    ↓
[fetchCompanyShares() called]
    ↓
IpoResultLoading
    ↓
[Success] → IpoResultCompanySharesLoaded
    ↓
[selectCompany() called]
    ↓
IpoResultCompanySelected → [setBoid() called] → IpoResultCompanySelected (with BOID)

[Error] → IpoResultError
    ↓
[User clicks Retry]
    ↓
Back to IpoResultLoading
```

## File-to-File Dependencies

```
ipo_result_screen.dart
    ├── imports IpoResultCubit
    ├── imports IpoResultState
    ├── imports CompanyShare
    └── imports IpoResultResponse

ipo_result_cubit.dart
    ├── imports IpoResultRepository
    ├── imports CompanyShare
    └── imports IpoResultResponse

ipo_result_repository.dart
    ├── imports IpoResultRemoteSource
    ├── imports IpoResultResponse
    └── imports Failure (error handling)

ipo_result_remote_source.dart
    ├── imports Dio
    └── imports IpoResultResponse

ipo_result_response_model.dart
    └── imports json_annotation (for @JsonSerializable)

service_locator.dart
    ├── imports Dio
    ├── imports IpoResultRemoteSource
    ├── imports IpoResultRepository
    └── imports IpoResultCubit

main_example.dart
    ├── imports service_locator
    ├── imports IpoResultCubit
    └── imports IPOResultScreen
```

## Error Handling Strategy

```
User Action
    ↓
API Call
    ├─ Success → Parse JSON → State: IpoResultCompanySharesLoaded
    │
    ├─ Network Error → State: IpoResultError (with message)
    │
    ├─ Parse Error → State: IpoResultError (with message)
    │
    └─ Server Error → State: IpoResultError (with message)

IpoResultError state:
    └─ Option to Retry (calls fetchCompanyShares() again)
```

## Next Features to Implement

1. **Search Functionality**
   - Use selectedCompany and boid to search results
   - Show results in a new screen

2. **CAPTCHA Verification**
   - Display CAPTCHA image
   - Verify CAPTCHA before search
   - Use captchaIdentifier for verification

3. **Result Display**
   - Show IPO results for selected company and BOID
   - Format and display results in a readable way

4. **Caching**
   - Cache company list to avoid repeated API calls
   - Implement cache invalidation

5. **Validation**
   - Validate BOID format
   - Show validation errors to user

6. **Offline Support**
   - Store company list locally
   - Show cached data when offline
