# AgriHub project structure

## Spring Boot

Start in `AgriHub/src/main/java/org/bic/agrihub`. Each entry below represents one Java source file.

```text
org.bic.agrihub
├── Controller
│   ├── AdminController
│   ├── AdminLoginController
│   ├── CustomerController
│   ├── FarmerController
│   └── ProductController
├── Cors
│   ├── AppConfig
│   └── Cors
├── Entity
│   ├── AccountRole
│   ├── Admin
│   ├── Customer
│   ├── Evidence
│   ├── Farmer
│   ├── Product
│   └── VerificationStatus
├── exception
│   ├── CustomExceptionHandler
│   ├── ErrorResponse
│   └── RestException
├── Models
│   ├── AccountIdentifier
│   ├── AdminUserResponse
│   ├── CustomerRegistrationRequest
│   ├── CustomerResponse
│   ├── FarmerProfileRequest
│   ├── FarmerRegistrationRequest
│   ├── FarmerResponse
│   ├── ProductRequest
│   ├── ProductResponse
│   ├── ProductUpdateRequest
│   ├── ReviewDecisionRequest
│   └── VerificationRequest
├── Repository
│   ├── AdminRepository
│   ├── CustomerRepository
│   ├── EvidenceRepository
│   ├── FarmerRepository
│   └── ProductRepository
├── Service
│   ├── AdminService
│   ├── AdminServiceImpl
│   ├── AdminUserService
│   ├── AdminUserServiceImpl
│   ├── CustomerService
│   ├── CustomerServiceImpl
│   ├── DocumentService
│   ├── DocumentServiceImpl
│   ├── FarmerService
│   ├── FarmerServiceImpl
│   ├── MobileAccountLookup
│   ├── ProductService
│   ├── ProductServiceImpl
│   ├── RegistrationPolicy
│   ├── ReviewService
│   ├── ReviewServiceImpl
│   ├── SubmissionService
│   └── SubmissionServiceImpl
├── Setup
│   └── AdminSetup
├── AgriHubApplication
└── ServletInitializer
```

An interface lists the operations its callers can use. The class ending in `Impl` provides the code for those operations. Spring supplies the implementation to the controller. Spring Data supplies the implementations of the repository interfaces.

| Action | Controller | Service implementation |
|---|---|---|
| Register, sign in, read or edit a farmer profile | FarmerController | FarmerServiceImpl |
| Register, sign in or read a customer profile | CustomerController | CustomerServiceImpl |
| List or delete farmer and customer accounts | AdminController | AdminUserServiceImpl |
| Submit or replace all three images | FarmerController | SubmissionServiceImpl uses DocumentService to validate each image |
| Publish, list or update products | ProductController | ProductServiceImpl |
| List requests, view images or make a decision | AdminController | ReviewServiceImpl |
| Sign in to the admin panel | AdminLoginController serves the form and Spring Security processes the login | AdminServiceImpl looks up the admin by email |

The one-time setup command invokes `AdminSetup` to create the first account through `AdminService`. The service uses `PasswordEncoder` to hash the password and `AdminRepository` to save the account in `admins`. On each sign-in, Spring Security checks the submitted password against that hash and rejects disabled accounts.

Flutter uses `/api/customer` for Consumer and `/api/farmer` for Farmer. Both support `POST /register`, `POST /login?role=...` and `GET /me`. Spring Security uses `MobileAccountLookup` to find the email or mobile number. The owning table determines the account role. Sign-in requires the matching route and role (`CONSUMER` or `FARMER`). `RegistrationPolicy` checks passwords and prevents duplicate email addresses or mobile numbers across both tables.

On startup, Hibernate creates the `customer` table. The [customer migration](AgriHub/src/main/resources/db/migrate-customers.sql) moves existing consumers out of `farmer` with their password hashes intact. A legacy farmer with a blank role stays in `farmer`. The [ID migration](AgriHub/src/main/resources/db/migrate-account-ids.sql) assigns a full UUID after `AH-F` for farmers and `AH-C` for customers. It updates product ownership in the same statement and skips IDs already in the new format. Refresh open profiles and admin pages after the upgrade. Restart Flutter to load the customer routes.

For example, the Flutter app sends the card ID and three images (`kisan`, `citizenshipFront` and `citizenshipBack`) to `POST /api/farmer/verification`. Spring binds them to `VerificationRequest`. The controller gets the signed-in farmer's email and calls `SubmissionService.submit`. The implementation checks the profile, validates all three images, saves the evidence and marks the farmer Pending in one transaction. The response excludes the password hash and image bytes.

## Flutter

```text
mobileapp/lib
├── main.dart
├── constants/colors.dart
├── models
│   ├── document_image.dart
│   ├── farmer_profile.dart
│   ├── product.dart
│   └── registration.dart
├── screens
│   ├── auth
│   │   ├── farmer_login_screen.dart
│   │   ├── registration_form.dart
│   │   └── role_screen.dart
│   ├── farmer
│   │   ├── farmer_profile_screen.dart
│   │   ├── product_form_screen.dart
│   │   ├── products_screen.dart
│   │   └── verification_screen.dart
│   └── onboarding
│       ├── onboarding_screen.dart
│       └── splash_screen.dart
├── services
│   ├── interfaces
│   │   ├── farmer_session.dart
│   │   ├── product_service.dart
│   │   ├── profile_service.dart
│   │   └── verification_service.dart
│   ├── document_picker.dart
│   └── farmer_api.dart
└── widgets
    ├── auth_layout.dart
    ├── brand.dart
    ├── farmer_page.dart
    ├── form_widgets.dart
    ├── profile_form.dart
    └── verification_status.dart
```

The role screen passes the API constructor into the login screen. The shared registration form checks the name, age, email, phone number and passwords before sending a request. Spring Boot repeats the checks and stores only a password hash. The database role controls access to verification. To change the upload limit, check the document picker, Spring multipart settings and database column sizes together. To change a rejection message, look in `verification_status.dart`.

The onboarding screens use the generated [harvest illustration](mobileapp/assets/images/harvest.png). Font licenses are in [assets/fonts](mobileapp/assets/fonts/).

## Product API

[FarmerApi](mobileapp/lib/services/farmer_api.dart) implements the Flutter product service. [ProductServiceImpl](AgriHub/src/main/java/org/bic/agrihub/Service/ProductServiceImpl.java) checks the signed-in farmer’s approval status for every operation. Spring derives ownership from the authenticated account.

| Method | Route | Operation |
| --- | --- | --- |
| GET | `/api/farmer/products` | List the farmer’s own products, newest first. |
| POST | `/api/farmer/products` | Publish a listing with `name`, `category`, `unit`, `price` and `stock`. |
| PUT | `/api/farmer/products/{id}` | Update `price` and `stock` for an owned listing. |

## Admin portal

```text
portals/admin
├── public
│   ├── admin.html
│   └── admin-assets
│       ├── base.css
│       ├── login.css
│       └── login.js
├── templates/login.html
├── src
│   ├── AdminApp.tsx
│   ├── main.tsx
│   ├── components
│   │   ├── DocumentPreview.tsx
│   │   ├── Layout.tsx
│   │   └── RequestTable.tsx
│   ├── models
│   │   ├── AdminUser.ts
│   │   └── FarmerRequest.ts
│   ├── pages
│   │   ├── DashboardPage.tsx
│   │   ├── ReviewPage.tsx
│   │   ├── UsersPage.tsx
│   │   └── VerificationPage.tsx
│   ├── services
│   │   ├── VerificationService.ts
│   │   └── verificationApi.ts
│   └── styles/admin.css
├── package.json
├── package-lock.json
├── tsconfig.json
└── dist/  (generated by npm run build)
```

Spring serves the login form with a CSRF token. Maven includes the shared fonts and icons from `mobileapp/assets`. AdminApp selects a page using the URL hash and keeps the queue filters when you open a request. ReviewPage shows the Kisan Card and both citizenship previews and collects a decision and reason. The API module handles HTTP and the CSRF token. The government portal remains separate under `portals/government`.

## Where SOLID applies

| Principle | Example in AgriHub |
|---|---|
| Single responsibility | DocumentServiceImpl validates images. ReviewServiceImpl handles the review queue and decisions. |
| Open/closed | A different image validator can implement DocumentService without changing the submission workflow. |
| Liskov substitution | The Flutter verification test supplies a test implementation of VerificationService. The same screen works with both implementations. |
| Interface segregation | The profile form only needs ProfileService. The decision page only needs ReviewActions. |
| Dependency inversion | Controllers receive service interfaces. Flutter and React connect screens to concrete HTTP clients at their entry points. |
