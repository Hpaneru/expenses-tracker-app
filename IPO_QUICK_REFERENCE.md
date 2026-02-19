# IPO Result Feature - Quick Reference

## ✅ What's Been Created

### 1. **Response Models** (`ipo_result_response_model.dart`)
- `IpoResultResponse` - Main response object
- `IpoResultBody` - Contains companies and captcha
- `CompanyShare` - Individual company data
- `CaptchaData` - Captcha information

All models use `@JsonSerializable()` for automatic JSON serialization.

### 2. **API Service** (`ipo_result_remote_source.dart`)
- `IpoResultRemoteSource` - Abstract interface
- `IpoResultRemoteSourceImpl` - Implementation with Dio
- Handles HTTP GET request to the API
- Error handling and exceptions

### 3. **Repository** (`ipo_result_repository.dart`)
- `IpoResultRepository` - Abstract interface
- `IpoResultRepositoryImpl` - Implementation
- Uses Either<Failure, T> for error handling
- Bridges data layer and business logic

### 4. **Cubit (State Management)** (`ipo_result_cubit.dart`)
- `IpoResultCubit` - Business logic container
- Methods:
  - `fetchCompanyShares()` - Fetch from API
  - `selectCompany()` - Select a company
  - `setBoid()` - Set BOID value
- Emits different states based on operations

### 5. **States** (`ipo_result_state.dart`)
- `IpoResultInitial` - Initial state
- `IpoResultLoading` - Loading state
- `IpoResultCompanySharesLoaded` - Companies loaded
- `IpoResultCompanySelected` - Company and BOID selected
- `IpoResultError` - Error occurred

### 6. **UI Screen** (`ipo_result_screen.dart`)
- Company dropdown selection
- BOID input field
- Loading/Error/Success states
- Selected company preview
- Search button

### 7. **Service Locator** (`service_locator.dart`)
- Dependency injection setup
- Registers all instances
- Single function: `setupServiceLocator()`

### 8. **Documentation**
- `IPO_RESULT_SETUP.md` - Complete setup guide
- `IPO_ARCHITECTURE.md` - Architecture overview
- `main_example.dart` - Integration example

---

## 🚀 Installation Steps

### Step 1: Add Dependencies
```bash
flutter pub add flutter_bloc dio dartz json_annotation get_it
flutter pub add -d build_runner json_serializable
```

### Step 2: Generate JSON Serialization
```bash
flutter pub run build_runner build
```

### Step 3: Initialize in main.dart
```dart
import 'core/di/service_locator.dart';

void main() {
  setupServiceLocator();  // ← Add this line
  runApp(const MyApp());
}
```

### Step 4: Provide Cubit to Screen
```dart
BlocProvider<IpoResultCubit>(
  create: (context) => getIt<IpoResultCubit>(),
  child: const IPOResultScreen(),
)
```

---

## 📱 Usage

### In Your Widget
```dart
// The screen automatically fetches companies on init
const IPOResultScreen()

// User selects company → state updates → UI rebuilds
// User enters BOID → state updates → UI rebuilds
// User clicks Search → Your search logic here
```

### Accessing Cubit
```dart
// Read cubit
context.read<IpoResultCubit>().fetchCompanyShares();

// Watch cubit state
BlocBuilder<IpoResultCubit, IpoResultState>(
  builder: (context, state) {
    // UI based on state
  },
)

// Listen to cubit state changes
BlocListener<IpoResultCubit, IpoResultState>(
  listener: (context, state) {
    if (state is IpoResultError) {
      ScaffoldMessenger.of(context).showSnackBar(
        SnackBar(content: Text(state.message)),
      );
    }
  },
  child: const IPOResultScreen(),
)
```

---

## 🔄 API Response Example

```json
{
  "success": true,
  "message": "Company shares retrieved.",
  "body": {
    "companyShareList": [
      {
        "id": 253,
        "name": "Suryakunda Hydro Electric Ltd. (For General Public)",
        "scrip": "SURYAKUND",
        "isFileUploaded": true
      }
    ],
    "captchaData": {
      "captcha": "base64_encoded_image",
      "audioCaptcha": "base64_encoded_audio",
      "captchaIdentifier": "4eae1832-6541-414b-ae85-7e68da3845e0",
      "blob": null
    }
  }
}
```

---

## 📊 State Tree

```
Initial Screen Load
  ↓
onInit: fetchCompanyShares()
  ↓
IpoResultLoading
  ↓
API Call: GET .../companyShares/fileUploaded
  ↓
IpoResultCompanySharesLoaded (response received)
  ↓
Dropdown populated with companies
  ↓
User selects company
  ↓
IpoResultCompanySelected (company stored)
  ↓
User enters BOID
  ↓
IpoResultCompanySelected (BOID stored)
  ↓
User clicks Search
  ↓
[Your search logic here]
```

---

## ✨ Features Included

✅ Full API integration with Dio
✅ BLoC state management (Cubit)
✅ Error handling with Either<Failure, T>
✅ JSON serialization
✅ Dependency injection
✅ UI with dropdown and text input
✅ Loading, error, and success states
✅ Automatic data fetching on screen load

---

## 🔧 Customization

### Change API Endpoint
Edit `ipo_result_remote_source.dart`:
```dart
final response = await dio.get(
  'YOUR_NEW_ENDPOINT_HERE',  // ← Change this
);
```

### Add Headers
```dart
final response = await dio.get(
  'https://iporesult.cdsc.com.np/result/companyShares/fileUploaded',
  options: Options(
    headers: {
      'Authorization': 'Bearer YOUR_TOKEN',
      'Content-Type': 'application/json',
    },
  ),
);
```

### Change Timeout
Edit `service_locator.dart`:
```dart
getIt.registerSingleton<Dio>(
  Dio(
    BaseOptions(
      connectTimeout: const Duration(seconds: 60),  // ← Change this
      receiveTimeout: const Duration(seconds: 60),  // ← Change this
    ),
  ),
);
```

---

## 🆘 Troubleshooting

### Models not generated?
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Type not found errors?
- Ensure all imports are correct
- Run `flutter pub get`
- Clean: `flutter clean`

### API not responding?
- Check network connectivity
- Verify URL is correct
- Check if API requires authentication
- Look at Dio error message in logs

### Cubit not found?
- Ensure `setupServiceLocator()` is called in `main()`
- Check if `get_it` package is added
- Verify cubit is provided to widget

---

## 📚 Next Steps

1. Implement search results screen
2. Add CAPTCHA verification
3. Add local caching
4. Add input validation
5. Add error recovery
6. Add analytics/logging
7. Add tests

---

## 🎯 File Checklist

- [x] `ipo_result_response_model.dart` - Response models
- [x] `ipo_result_remote_source.dart` - API calls
- [x] `ipo_result_repository.dart` - Repository pattern
- [x] `ipo_result_cubit.dart` - Business logic
- [x] `ipo_result_state.dart` - State definitions
- [x] `ipo_result_screen.dart` - UI
- [x] `service_locator.dart` - DI setup
- [x] Documentation files

All files are created and ready to use!
