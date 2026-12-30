# AgriHub verification demo

| Folder | Responsibility |
|---|---|
| AgriHub | Spring Boot API, persistence and authentication |
| mobileapp | Flutter farmer client |
| portals/admin | React and TypeScript review panel |
| portals/government | Reserved for the government portal |

The [Final Year design](https://www.figma.com/design/9F99EuqtutHIR6pztmKixD/Final-Year?node-id=1-2) guides the shared login and registration screens, farmer profile and verification screens. Consumers can register and sign in to view their own account. Only farmers can submit documents. The admin panel handles verification decisions. Marketplace features and email password recovery are outside this build.

## Source layout

See the [project structure and SOLID examples](project-structure.md) for the folder tree and the path from a screen to a database record.

## Run locally

Use PostgreSQL 16, Java 17, Maven, Node.js with npm, and Flutter. Spring Boot connects to the local `agrihub` database as `agrihub_app` by default. On a fresh Homebrew installation, run these commands once to start PostgreSQL at login and create the role and database.

```sh
brew services start postgresql@16
export PATH="$(brew --prefix postgresql@16)/bin:$PATH"
createuser -h 127.0.0.1 --no-superuser --no-createdb --no-createrole agrihub_app
createdb -h 127.0.0.1 --owner=agrihub_app agrihub
```

The [database settings](AgriHub/src/main/resources/application.properties) default to `jdbc:postgresql://localhost:5432/agrihub`. Override them with `SPRING_DATASOURCE_URL`, `SPRING_DATASOURCE_USERNAME` and `SPRING_DATASOURCE_PASSWORD`. The blank password assumes a local development server with trust authentication. For password authentication, set a role password and provide it through `SPRING_DATASOURCE_PASSWORD`. Keep credentials out of source control.

Build the admin assets on a fresh checkout. Start in the project root.

```sh
cd portals/admin
npm ci
npm run build
cd ../../AgriHub
```

**First setup on an empty database only.** From `AgriHub`, run the following command in zsh. Enter the admin email and password at the prompts. The password stays hidden while you type.

```sh
./scripts/create-admin.command
```

This runs the `setup-admin` profile once with the web server disabled. The `admins` table stores the lowercase email, BCrypt password hash, active flag and creation time. The setup command refuses to overwrite an existing admin. There is no public admin registration route.

**Normal startup.** From `AgriHub`, run the following command. The account persists across restarts.

```sh
mvn spring-boot:run
```

Hibernate updates the schema on startup. List the tables with `psql -h 127.0.0.1 -U agrihub_app -d agrihub -c '\dt'`. H2 is available only for automated tests.

In another terminal from the project root, run the mobile app.

```sh
cd mobileapp
flutter pub get
flutter run
```

Android emulators use 10.0.2.2 and iOS simulators use 127.0.0.1 on port 8080. Override with `flutter run --dart-define=API_URL=https://your-host`. Release builds require HTTPS. Use fictional records only. The local demo uses HTTP Basic authentication for Flutter, a session with CSRF protection for the admin panel and database storage for unencrypted images. Production deployment needs TLS, secure document storage, retention controls and an administrator account lifecycle.

## Meeting walkthrough

1. Tap **Get started**, choose **Farmer**, continue to login and select **Create an account**. Enter a full name, email address, age in whole years and a matching password and confirmation. Use 8–16 characters with at least one uppercase letter, one digit and one symbol. Farm name is optional. You can add a farm location under **Edit Profile**. Existing accounts keep their current passwords. **Remember me** saves only the email address on this device.
2. Open Farmer Verification, enter a fictional Kisan Card ID and choose three different sample JPEG or PNG files (Kisan Card, citizenship front and citizenship back), each up to 5 MB and 20 megapixels. Submit and check Pending.
3. Open [Admin Panel](http://localhost:8080/login) and sign in with the admin email and password you entered during setup. On the Pending tab, refresh the list, find the farmer and choose **Review Documents**. Open all three previews. Reject with a clear reason.
4. Refresh the verification screen in Flutter. Check the reason, change details if needed, and submit corrected images. Refresh the panel and approve. Refresh the app to see Verified Farmer.
5. Pending and approved profiles are locked against direct editing. Replacing approved documents returns the farmer to Pending. Only the latest submission is retained. Approval records a manual review and does not query a government registry.

## Admin navigation

The login page uses Spring Security. The React app opens the verification queue after sign-in. The dashboard shows live user counts and verification activity. Users lists registered accounts, including people who have not submitted documents. Notifications links to each submitted request. Earlier accounts have no registration timestamp, so the admin panel displays a dash for that date. Disabled marketplace sections have no data source yet.

## Development checks

- Run `mvn test` in AgriHub. Tests use an in-memory database by default. Use a disposable database if overriding the test datasource.
- Run `flutter analyze` and `flutter test` in mobileapp.
- Run `npm run build` in portals/admin after changing the admin source. This checks TypeScript and creates the JavaScript and CSS in dist. Restart Spring Boot to serve the new files.

## Browser demo

With Spring Boot running, open a terminal in mobileapp and run `flutter run -d web-server --web-port=8095 --no-pub` after installing dependencies. Open [the farmer app](http://localhost:8095) and [the admin panel](http://localhost:8080/admin.html). The development server forwards farmer API requests to Spring Boot.

Use three different fictional images for the Kisan Card and the front and back of the citizenship certificate. Submit them for review, then refresh the pending queue in the admin panel. Reject with a reason to try resubmission, or approve and refresh the farmer screen. If a demo profile is already approved, uploading all three images again restarts review.
