# AgriHub Nepal

AgriHub lets farmers in Nepal submit documents for review, publish products after approval and update prices and stock. Administrators review submissions in a web panel. Consumers can register and view their profiles.

[Project structure and SOLID examples](project-structure.md) · [Figma design](https://www.figma.com/design/9F99EuqtutHIR6pztmKixD/Final-Year?node-id=1-2)

| Component | Technology | Location |
| --- | --- | --- |
| Backend | Spring Boot and PostgreSQL | [AgriHub](AgriHub/) |
| Mobile app | Flutter and Dart | [mobileapp](mobileapp/) |
| Admin panel | React and TypeScript | [portals/admin](portals/admin/) |

## Run locally

The commands below use macOS, Homebrew and zsh. Install PostgreSQL 16, Java 17, Maven, Node.js with npm, and Flutter with Dart 3.14.3 or later in the Dart 3 series. Start in the repository root.

If the database, admin account and admin build are ready, skip to [starting the backend](#4-start-the-backend-and-admin-panel).

### 1. Set up PostgreSQL

Start PostgreSQL and add its tools to the current terminal.

```sh
brew services start postgresql@16
export PATH="$(brew --prefix postgresql@16)/bin:$PATH"
```

On a fresh installation, create the application role and database once.

```sh
createuser -h localhost --no-superuser --no-createdb --no-createrole agrihub_app
createdb -h localhost --owner=agrihub_app agrihub
```

Spring Boot connects to `jdbc:postgresql://localhost:5432/agrihub` as `agrihub_app`. The [default configuration](AgriHub/src/main/resources/application.properties) assumes local passwordless access. If your database requires a password, set `SPRING_DATASOURCE_PASSWORD` in the backend terminal. Use `SPRING_DATASOURCE_URL` and `SPRING_DATASOURCE_USERNAME` to override the connection details.

### 2. Build the admin panel

Run this once after cloning and again after changing the admin source.

```sh
cd portals/admin
npm ci
npm run build
cd ../..
```

### 3. Create the first administrator

Skip this step if an admin account already exists. Enter an email address and a password of at least eight characters when prompted. The setup script stores a BCrypt hash in PostgreSQL.

```sh
./AgriHub/scripts/create-admin.command
```

### 4. Start the backend and admin panel

```sh
cd AgriHub
mvn spring-boot:run
```

Keep this terminal running. Spring Boot updates the database schema and serves the [admin sign-in page](http://localhost:8080/login) on port 8080. Sign in with the account created in step 3.

### 5. Start the Flutter app

Open a second terminal in the repository root. Start an emulator or simulator, then run the following commands.

```sh
cd mobileapp
flutter run
```

If your terminal is already in `mobileapp`, run only `flutter run`. Select a device if prompted.

| Target | Local backend connection |
| --- | --- |
| Android emulator | `http://10.0.2.2:8080` |
| iOS simulator | `http://127.0.0.1:8080` |
| Browser | The [development proxy](mobileapp/web_dev_config.yaml) forwards farmer requests to `http://127.0.0.1:8080`. |

To test in a browser, run the following command from `mobileapp` and open [localhost:8095](http://localhost:8095).

```sh
flutter run -d web-server --web-port=8095
```

For a physical phone, use a reachable backend URL with `flutter run --dart-define=API_URL=https://your-host`. The default backend listens only on the development computer. Release builds require HTTPS.

## Sign in

Choose **Consumer** or **Farmer** and sign in with your email or mobile number and password. Both roles require a phone number at registration. Enter ten digits starting with 9, with or without the Nepal country code (`+977`). Older accounts can still use email.

**Remember me** saves the last successful email or phone number separately for each role on this device. Turning it off clears only the selected role’s saved login. The server checks that the selected role matches the account.

## Verify a farmer

> **Use fictional documents only.** The local demo stores uploaded images without encryption. An administrator reviews each request manually. AgriHub does not query a government registry.

1. In the app, select **Farmer → Create an account**. Enter your name, email address, phone number, age and matching passwords. The password must contain 8–16 characters, including an uppercase letter, a digit and a symbol. Farm name is optional.
2. Open **Farmer Verification** from your profile. Enter a sample Kisan Card ID and upload three different images. Use one for the Kisan Card, one for the citizenship certificate front and one for the back. Each JPEG or PNG must be at most 5 MB and 20 megapixels.
3. Submit the request. In the [admin panel](http://localhost:8080/login), open **Farmer Verification → Pending → Review Documents**. Check all three images, then approve the request or reject it with a reason.
4. Refresh the farmer profile in Flutter. If rejected, correct the submission and try again. Replacing approved documents returns the account to **Pending** until another review.

## Publish and update products

Approved farmers can manage only their own listings.

1. Open **Products → Add product**. Enter the product name, category, unit, price in NPR and stock. For example, enter tomatoes at NPR 75 per kg with 20 kg available.
2. Select **Publish product**. New listings require a positive price and at least one unit of stock.
3. Select **Edit** to change the price or stock, then **Save changes**. Set stock to zero to mark the product out of stock.

## Development checks

| Working directory | Command | Purpose |
| --- | --- | --- |
| `AgriHub` | `mvn test` | Run backend tests with H2 by default. Use a disposable database if overriding the test connection. |
| `mobileapp` | `flutter analyze` and `flutter test` | Check Dart code and run Flutter tests. |
| `portals/admin` | `npm run build` | Check TypeScript and build the admin assets. Restart Spring Boot to serve the changes. |

Copyright © 2024 AgriHub Nepal. All rights reserved.
