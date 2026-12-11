# Open Archiver on Render

Deploy [Open Archiver](https://github.com/LogicLabs-OU/OpenArchiver), an open
source email archiving platform, on Render. It archives mail from Google
Workspace, Microsoft 365, IMAP and PST/EML/mbox files, and gives you full-text
search over messages and attachments.

[![Deploy to Render](https://render.com/images/deploy-to-render-button.svg)](https://render.com/deploy?repo=https://github.com/render-examples/open-archiver)

## What this creates

The Blueprint creates an `open-archiver` project with a `production`
environment, all in the Virginia region:

| Resource | Type | Plan | Notes |
|---|---|---|---|
| `open-archiver` | Web service (Docker) | Pro | Frontend, API and background workers; 50 GB disk at `/var/data/open-archiver` |
| `open-archiver-search` | Private service (image) | Standard | Meilisearch v1.38; 10 GB disk at `/meili_data` |
| `open-archiver-tika` | Private service (image) | Standard | Apache Tika 4.1, extracts text from attachments |
| `open-archiver-db` | Postgres 17 | Basic 1 GB | Internal connections only |
| `open-archiver-kv` | Key Value | Starter | Job queues; `noeviction` policy; internal connections only |
| `open-archiver-app` | Environment group | | App settings, generated JWT secret and encryption key |
| `open-archiver-search` | Environment group | | Generated Meilisearch master key, shared by the app and Meilisearch |

The app is built from a thin wrapper around the official
`logiclabshq/open-archiver` image. `render-start.sh` turns Render's
private-service addresses into the Meilisearch and Tika URLs, and sets
`APP_URL` and `ORIGIN` from `RENDER_EXTERNAL_URL`, so you don't need to set
them unless you add a custom domain. Then the upstream entrypoint runs
database migrations and starts the app. The services talk over Render's
private network.

## Deploy

1. Click **Deploy to Render** above, or create a Blueprint in the Render
   Dashboard that points at this repository.
2. When the `open-archiver` service is live, open its `onrender.com` URL
   **right away**. The first visitor is sent to `/setup` and creates the
   admin account, so do this before you share the URL.
3. Add an ingestion source under **Ingestions**. See the
   [Open Archiver docs](https://docs.openarchiver.com/) for each email provider.

## Configuration

Change settings in the `open-archiver-app` environment group. Every
variable in the upstream
[`.env.example`](https://github.com/LogicLabs-OU/OpenArchiver/blob/main/.env.example)
works. Some you may want to set:

- **`APP_URL`**: set this to `https://<your-domain>` if you add a custom
  domain. OAuth mailbox sources use `{APP_URL}/api/v1/oauth/callback` as the
  redirect URI.
- **`STORAGE_ENCRYPTION_KEY`**: encrypts archived files at rest. It must be a
  64-character hex string (`openssl rand -hex 32`). Set it before you archive
  any mail, and keep a copy: files can't be read without it.
- **`STORAGE_TYPE=s3`** and the `STORAGE_S3_*` variables: store mail in S3
  instead of on the disk.
- **`ENABLE_DELETION=true`**: allows deleting emails and ingestion sources.

Keep a copy of `ENCRYPTION_KEY` too. It encrypts the stored mailbox
credentials.

## Notes

- **Sizing.** The app container runs five Node processes. The indexing
  worker alone may use 2 GB of heap (`INDEXING_WORKER_MAX_OLD_SPACE_MB`). On
  large imports, raise the plan or lower `INDEXING_WORKER_CONCURRENCY` and
  `INGESTION_WORKER_CONCURRENCY`. Grow the disks in the Dashboard as the
  archive grows.
- **One instance.** Services with a disk run as one instance and have a few
  seconds of downtime on each deploy.
- **Large uploads.** `BODY_SIZE_LIMIT` is `5G`, for PST and mbox uploads.
- **Image version.** The `Dockerfile` uses the `latest` tag, so each deploy
  picks up the newest release. To pin a version, change the `FROM` line to a
  tag from
  [Docker Hub](https://hub.docker.com/r/logiclabshq/open-archiver/tags).
