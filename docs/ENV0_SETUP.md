# env zero setup checklist

One-time setup in the env zero UI (app.env0.com) for the demo project.

- Organization: `bde19c6d-d0dc-4b11-a951-8f43fe49db92`
- Project: `e24abfb7-8d2c-4da2-974e-65efacb82bb5`
- Region: `us-east-1`

## a) Template

Templates > Create New Template:
- Type: **OpenTofu**, version 1.6 or later.
- VCS: GitHub, repository `talbal24/tal-backstage`, branch `main`, path `infra/aws-service`.
- Name: `aws-service` (the discovery file references this name).
- Variables: none needed on the template; each service's discovery PR supplies them.
- Save, then assign the template to the demo project (template > Settings > Projects).

## b) AWS credential

Project Settings > Credentials: confirm the project's AWS assume-role credential is selected
for deployments. The module has no credentials of its own, so this is what it runs with.
The role needs S3 and SNS permissions for resources named `env0-demo-*`.

## c) GitHub VCS connection

Organization Settings > VCS Connections: the GitHub connection that can read
`talbal24/*` repositories must be type **Deployment**. Discovery by file requires it.
The env zero GitHub App must have access to **all repositories** of `talbal24` (GitHub >
Settings > Applications > env zero > Repository access). The Backstage template creates a new
private repo per service; with "Only select repositories" env zero can't see it.

## d) Discovery by file

Project Settings > Environment Discovery > File Discovery:
- Enable it.
- Repository scope regex: `talbal24/env0-demo-svc-.*` (env zero requires the "org/repo" form)

## e) Approval policy

Project Settings > Policies > + Add Approval Policy:
- Repository `talbal24/tal-backstage`, folder `policies/approval`.
- env zero loads every `.rego` file in that folder (tests live in `policies/tests` on purpose).
- Adding an approval policy turns off the template's "Approve plan automatically".
- dev deploys are approved automatically; prod deploys and any plan that deletes resources wait
  for one approval. Policies don't run on PR plans.

## f) Drift detection (optional)

Project Settings > Policies: enable drift detection with a schedule, for the drift bonus in
DEMO.md.
