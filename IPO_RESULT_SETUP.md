# IPO Result Feature - Setup Guide

## Overview
This guide explains how to set up and use the IPO Result feature, including the API integration, models, and UI.

## API Response Model Structure

### Response Hierarchy
```
IpoResultResponse
├── success: bool
├── message: String
└── body: IpoResultBody
    ├── companyShareList: List<CompanyShare>
    │   ├── id: int
    │   ├── name: String
    │   ├── scrip: String
    │   └── isFileUploaded: bool
    └── captchaData: CaptchaData
        ├── captcha: String
        ├── audioCaptcha: String
        ├── captchaIdentifier: String
        └── blob: String?
```

## Setup Instructions

### 1. Add Dependencies to pubspec.yaml

```yaml
dependencies:
  flutter:
    sdk: flutter
  flutter_bloc: ^9.0.0
  dio: ^5.0.0
  dartz: ^0.10.0
  json_annotation: ^4.8.0
  get_it: ^7.5.0

dev_dependencies:
  build_runner: ^2.4.0
  json_serializable: ^6.7.0
```

### 2. Initialize Service Locator in main.dart

```dart
import 'package:your_app/core/di/service_locator.dart';

void main() {
  setupServiceLocator();
  runApp(const MyApp());
}

class MyApp extends StatelessWidget {
  const MyApp({super.key});

  @override
  Widget build(BuildContext context) {
    return MaterialApp(
      title: 'Your App',
      theme: ThemeData(primarySwatch: Colors.blue),
      // Provide the cubit to your screen
      home: BlocProvider(
        create: (context) => getIt<IpoResultCubit>(),
        child: const IPOResultScreen(),
      ),
    );
  }
}
```

### 3. Generate JSON Serialization Code

Run the following command to generate the serialization code:

```bash
flutter pub run build_runner build
```

Or use watch mode for continuous generation:

```bash
flutter pub run build_runner watch
```

## File Structure

```
lib/
├── core/
│   └── di/
│       └── service_locator.dart          # Dependency injection setup
├── features/
│   └── ipoResult/
│       ├── data/
│       │   ├── models/
│       │   │   └── ipo_result_response_model.dart    # JSON models
│       │   ├── repositories/
│       │   │   └── ipo_result_repository.dart        # Repository implementation
│       │   └── sources/
│       │       └── ipo_result_remote_source.dart     # API calls
│       └── presentation/
│           ├── cubit/
│           │   ├── ipo_result_cubit.dart             # Business logic
│           │   └── ipo_result_state.dart             # States
│           └── screen/
│               └── ipo_result_screen.dart            # UI
```

## API Details

**Base URL:** `https://iporesult.cdsc.com.np`

**Endpoint:** `/result/companyShares/fileUploaded`

**Method:** GET

**Response:** 
- Success: 200 - Returns `IpoResultResponse`
- Error: Various error codes with error message

## Usage Example

### In Your Widget

```dart
class IPOResultScreen extends StatefulWidget {
  const IPOResultScreen({super.key});

  @override
  State<IPOResultScreen> createState() => _IPOResultScreenState();
}

class _IPOResultScreenState extends State<IPOResultScreen> {
  @override
  void initState() {
    super.initState();
    // Fetch company shares when screen loads
    context.read<IpoResultCubit>().fetchCompanyShares();
  }

  @override
  Widget build(BuildContext context) {
    return BlocBuilder<IpoResultCubit, IpoResultState>(
      builder: (context, state) {
        if (state is IpoResultLoading) {
          return const Center(child: CircularProgressIndicator());
        }

        if (state is IpoResultError) {
          return Center(child: Text('Error: ${state.message}'));
        }

        if (state is IpoResultCompanySharesLoaded) {
          final companies = state.response.body.companyShareList;
          return ListView.builder(
            itemCount: companies.length,
            itemBuilder: (context, index) {
              return ListTile(
                title: Text(companies[index].name),
                subtitle: Text(companies[index].scrip),
              );
            },
          );
        }

        return const SizedBox();
      },
    );
  }
}
```

## Available Cubit Methods

### `fetchCompanyShares()`
Fetches the list of companies from the API.

```dart
context.read<IpoResultCubit>().fetchCompanyShares();
```

### `selectCompany(CompanyShare company)`
Selects a company and updates the state.

```dart
context.read<IpoResultCubit>().selectCompany(company);
```

### `setBoid(String boid)`
Sets the BOID value.

```dart
context.read<IpoResultCubit>().setBoid(boidValue);
```

## State Types

- **IpoResultInitial**: Initial state
- **IpoResultLoading**: Loading state when fetching data
- **IpoResultCompanySharesLoaded**: Companies loaded successfully
- **IpoResultCompanySelected**: Company and BOID selected
- **IpoResultError**: Error state with message

## Troubleshooting

### JSON Serialization Not Generated
Make sure to run:
```bash
flutter pub run build_runner build --delete-conflicting-outputs
```

### Dio Connection Issues
- Check if the API endpoint is accessible
- Verify network connectivity
- Check if the API requires API key or headers

### Models Not Found
Ensure all imports are correct:
```dart
import '../data/models/ipo_result_response_model.dart';
import '../presentation/cubit/ipo_result_cubit.dart';
```

## Next Steps

1. Add error handling and retry logic
2. Implement caching for company list
3. Add form validation for BOID
4. Implement search/result screen
5. Add logging and analytics
