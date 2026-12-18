# bruno

REST and gRPC API tests for my projects, kept as plain files and run with [Bruno](https://www.usebruno.com/).

Each top-level folder is one project and is one Bruno collection. Inside a project, requests are grouped by **feature**, and each feature has a `rest/` and a `grpc/` folder, so you can see both ways of calling the same thing side by side. Requests are YAML files (OpenCollection, Bruno's default format), so they are reviewed and diffed like code.

## Layout

```
courier/                      # Bruno collection for Courier
  opencollection.yml          # collection config: bearer auth, proto files
  environments/local.yml      # URLs and variables for the local stack
  .env.example                # secrets template; copy to .env (git-ignored)
  protos/                     # synced from courier-proto
  health/   rest/ grpc/       # gateway healthz/readyz, gRPC health per service
  auth/     rest/ grpc/       # register, login (stores accessToken + userId)
  users/    rest/ grpc/       # me, batch lookup / GetUser, BatchGetUsers
  rooms/    rest/ grpc/       # create (stores roomId), list, join, send, history
  notifications/ rest/ grpc/  # list, unread count, mark read
  logout/                     # last: revokes the token
docker/courier.grpc-ports.yaml   # publishes Courier's gRPC ports on localhost
scripts/courier-sync-protos.ps1  # refreshes courier/protos from courier-proto
```

Every `rest/` folder is tagged `rest` and every `grpc/` folder is tagged `grpc`, so runs can filter by protocol.

## First-time setup

```powershell
npm install
Copy-Item courier\.env.example courier\.env   # then set a password
```

In the Bruno app choose **Open Collection**, pick the `courier` folder, and select the **local** environment.

## Courier

Start the stack from this repo's root. Courier's own compose only exposes the gateway (8080); the override also publishes the gRPC ports (50051 user, 50052 chat, 50053 notifications) on 127.0.0.1:

```powershell
docker compose --env-file ..\courier\courier-deploy\.env -f ..\courier\courier-deploy\compose.yaml -f docker\courier.grpc-ports.yaml up -d
```

- Run `auth` first. Register once, then login; login fills `accessToken` and `userId`, and every REST request sends the token automatically. Create room fills `roomId`.
- The gRPC services take ids in the message, so they use the same `userId` and `roomId` (gRPC Login and CreateRoom set them too).
- From the terminal (REST only; the Bruno CLI 4.4 does not run gRPC requests, so run those in the app):

  ```powershell
  npm run courier:test
  npm run courier:report   # HTML report in reports/
  ```

- Refresh protos after courier-proto changes: `npm run courier:protos` (or `.\scripts\courier-sync-protos.ps1 -Version <tag-or-commit>`).

## Secrets

Real values live only in `<project>/.env`, which git ignores. Environments reference them as `{{process.env.NAME}}`. Runtime values such as `accessToken` are set by scripts and never written to disk.

## Adding a project

1. In Bruno, **Create Collection** with this repo as the location, named after the project (for example `stockroom`).
2. Add a `local` environment and a `.env.example`.
3. Group requests by feature, with `rest/` and `grpc/` subfolders tagged `rest` and `grpc`.
4. Put helpers in `docker/<project>.*.yaml` and `scripts/<project>-*.ps1`, and add `<project>:test` to `package.json`.
