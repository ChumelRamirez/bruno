# api-tests

REST and gRPC test collections for my services, kept as plain files in git and run with [Bruno](https://www.usebruno.com/).

Bruno stores every request as a YAML file (the OpenCollection format, Bruno's default), so requests are reviewed and diffed like code. It has no cloud account and no sync service.

## Layout

```
collections/
  courier/                 # one Bruno collection per system
    opencollection.yml     # collection config: bearer auth, proto files
    environments/local.yml # URLs and variables for the local stack
    .env.example           # secrets template; copy to .env (git-ignored)
    protos/                # copied from courier-proto by scripts/sync-protos.ps1
    rest/                  # courier-gateway REST API (/api/v1/...)
    grpc/                  # UserService, ChatService, NotificationService, health
docker/compose.grpc-ports.yaml  # publishes the gRPC ports on localhost
scripts/sync-protos.ps1         # refreshes protos from courier-proto
```

## First-time setup

```powershell
npm install
Copy-Item collections\courier\.env.example collections\courier\.env   # then set a password
```

Open the Bruno app, choose **Open Collection**, pick `collections\courier`, and select the **local** environment.

## Run the Courier stack

Courier's own compose only exposes the gateway (8080). The override also publishes the gRPC ports (50051 user, 50052 chat, 50053 notifications) on 127.0.0.1:

```powershell
docker compose --env-file ..\courier\courier-deploy\.env -f ..\courier\courier-deploy\compose.yaml -f docker\compose.grpc-ports.yaml up -d
```

## Use it

- **REST:** run `rest/auth/register` once, then `rest/auth/login`. Login stores `accessToken` and `userId`, and every other REST request sends the token automatically (collection-level bearer auth). `create room` stores `roomId`.
- **gRPC:** the services take ids in the message, so log in first to fill `userId`, and create a room to fill `roomId`. Methods come from the protos in `protos/`; the services also have server reflection on.
- **From the command line (REST):**

  ```powershell
  npm run test:courier
  npm run test:courier:report   # HTML report in reports/
  ```

  The Bruno CLI (4.4) runs HTTP requests only, so gRPC requests are run from the app.

## Secrets

Real values live only in `collections/<name>/.env`, which git ignores. Environment files reference them as `{{process.env.NAME}}`. Runtime values such as `accessToken` are set by scripts and never written to disk.

## Keep protos current

```powershell
npm run protos:sync        # latest courier-proto
.\scripts\sync-protos.ps1 -Version <tag-or-commit>
```

## Add another service

Create `collections/<service>/` from the Bruno app (Create Collection, location `collections`), add a `local` environment and a `.env.example`, and commit.
