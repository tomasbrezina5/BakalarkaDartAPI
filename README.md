# IoT data gateway in Dart Frog

[![Powered by Dart Frog](https://img.shields.io/endpoint?url=https://tinyurl.com/dartfrog-badge)](https://dart-frog.dev)

A REST API that collects measurements from IoT devices (an ESP32, for example) and stores them in MongoDB. It is written in Dart with [Dart Frog](https://dart-frog.dev).

I built it as my final project at the Faculty of Electrical Engineering, University of West Bohemia in Pilsen.

> **Status:** school project, not ready for production. Please read [Known limitations](#known-limitations) before you put it on a public network.

## What it does

- **Projects and datasets.** A project groups datasets. Each dataset gets its own MongoDB time series collection.
- **Single or bulk upload.** A device can send one measurement or an array of them in one request, so it doesn't have to connect for every reading.
- **Sessions.** Measurements in a dataset can be labelled with a session, such as one test run.
- **User accounts.** Registration, login and logout. Login tokens are valid for 24 hours.
- **Service accounts.** Devices use a permanent token instead of somebody's password. The author can share the management of a service account with other users.

## Getting started

You need:

- Dart SDK 3.x
- MongoDB 5.0 or newer (older versions don't have time series collections)
- Dart Frog CLI: `dart pub global activate dart_frog_cli`

1. Clone the repository and install the dependencies:

   ```bash
   git clone https://github.com/tomasbrezina5/BakalarkaDartAPI.git
   cd BakalarkaDartAPI
   dart pub get
   ```

2. Copy `.env_example` to `.env` and set `MONGO_CONNECTION_STRING`, for example `mongodb://localhost:27017/iot`.

3. Set `HASH_SALT` as a real environment variable. The code doesn't read this one from `.env` yet.

   ```bash
   export HASH_SALT="some-long-random-text"      # Linux, macOS
   ```

   ```powershell
   $env:HASH_SALT = "some-long-random-text"      # Windows PowerShell
   ```

4. Start the development server:

   ```bash
   dart_frog dev
   ```

The API runs on `http://localhost:8080`. `GET /` works without a login.

## Example

Register, then log in to get a token:

```bash
curl -X POST http://localhost:8080/v1/register \
  -H "Content-Type: application/json" \
  -d '{"first_name": "Jane", "last_name": "Doe", "email": "jane@example.com", "password": "change-me", "role": ["User"]}'

curl -X POST http://localhost:8080/v1/login \
  -H "Content-Type: application/json" \
  -d '{"email": "jane@example.com", "password": "change-me"}'
```

Create a project with `POST /v1/projects` and a dataset with `POST /v1/projects/{id}/datasets`. Both take a JSON body with a `name`. The dataset response contains `dataset_collection_name`, which starts with `data_`. That is where you send measurements:

```bash
curl -X POST http://localhost:8080/v1/data/<dataset_collection_name> \
  -H "Authorization: Bearer <token>" \
  -H "Content-Type: application/json" \
  -d '[
    {"device_id": "esp32-kitchen", "parameter": "temperature", "value": 23.5, "timestamp": "2026-05-01T12:00:00Z"},
    {"device_id": "esp32-kitchen", "parameter": "temperature", "value": 23.7, "timestamp": "2026-05-01T12:01:00Z"}
  ]'
```

For one measurement, send a single object instead of an array. `session_id` is optional. If you leave out `timestamp`, the server uses the current time.

## Endpoints

Everything under `/v1` except register and login needs an `Authorization: Bearer <token>` header.

| Method | Path | Description |
|---|---|---|
| `POST` | `/v1/register` | Create a user |
| `POST` | `/v1/login` | Log in and get a token |
| `POST` | `/v1/logout` | Invalidate the token |
| `GET` | `/v1` | API status |
| `GET` | `/v1/user` | List users |
| `GET` | `/v1/user/me` | The logged-in user |
| `GET`, `POST` | `/v1/projects` | List or create projects |
| `GET`, `PUT`, `DELETE` | `/v1/projects/{id}` | Read, rename or delete a project |
| `POST` | `/v1/projects/{id}/users` | Add a user to a project |
| `POST` | `/v1/projects/{id}/datasets` | Create a dataset |
| `GET`, `POST` | `/v1/projects/{id}/datasets/{collection_name}/sessions` | List or create sessions |
| `GET`, `POST` | `/v1/projects/{id}/service_accounts` | List or create service accounts |
| `PATCH`, `DELETE` | `/v1/projects/{id}/service_accounts/{account_id}` | Update or delete a service account |
| `POST`, `DELETE` | `/v1/projects/{id}/service_accounts/{account_id}/users` | Share a service account or stop sharing it |
| `GET`, `POST` | `/v1/data/{collection_name}` | Read or send measurements |

## Project structure

```
routes/              endpoints (Dart Frog maps the files to URLs)
lib/models/          data models
lib/services/        application logic and database access
bruno_collections/   requests for testing the API by hand
test/                automated tests
```

## Testing

I tested the endpoints by hand in [Bruno](https://www.usebruno.com/downloads). To use the same requests, open the `bruno_collections/Dart Example 01` folder in Bruno and pick the `Test` environment.

There are no useful automated tests yet. The one in `test/` is left over from the Dart Frog template and currently fails, because `GET /` now returns JSON.

## Known limitations

- Passwords are hashed with SHA-256 and one salt shared by all users. If `HASH_SALT` isn't set, a default value from the source code is used.
- Anyone who registers can choose their own role, including `Sys Admin`.
- Access isn't checked per project or dataset. Any valid token can read and write measurements in all of them.
- Setting `is_active` to `false` on a service account is saved, but its token keeps working. Delete the account to block it.
- Tokens come from a random generator that isn't cryptographically secure, and they are stored in the database as plain text.
- Reading a dataset returns all of its data at once, without paging or filtering.

## Plans

- Fix the limitations above, starting with password hashing and access checks
- Write automated tests for the services and routes
- Add an example ESP32 client

## Credits

The project was supervised by Ing. Karel Šíma, Ph.D., who also set up the initial repository.
