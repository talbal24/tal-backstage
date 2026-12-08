# Demo: Backstage + env zero

Ten minutes. Backstage creates the service, GitHub Actions only builds it, env zero runs every
OpenTofu deployment with the project's AWS credential. No cloud credentials live in GitHub.

## Before the demo

- Run [TEST.md](TEST.md) the day before.
- `./scripts/start.sh`, open http://localhost:3000, sign in as Guest.
- Tabs open: Backstage, env zero project (app.env0.com), GitHub `talbal24`, AWS S3 console (us-east-1).
- Pick a service name that doesn't exist yet, e.g. `payments`.

## Run-through

1. **Create the service (1 min).** Backstage > Create > *New service on AWS*. Service name
   `payments`, team `platform`, environment `dev` > Review > Create.
   Say: one form, the platform team's golden path.
2. **Repo created (1 min).** Click *Repository*. Show `.github/workflows/build.yml`: build and test
   only, no AWS credentials, no deploy step. The Actions tab shows the build passing.
3. **PR opened (1 min).** Click *Discovery pull request*. Two files: `env0-discovery.yml` (which
   env zero template, which project) and `env0.tfvars` (the service's values).
4. **env zero plans it (2 min). Key moment.** On the PR, env zero's comment shows
   **Added: payments-dev** and then the plan: S3 bucket and SNS topic, 6 to add.
   Say: reviewers see the infrastructure change in the PR, before anything exists.
5. **Merge (30 s).** Merge the PR. env zero creates the environment and starts the deploy.
6. **Approval (1 min).** dev is approved automatically by the OPA policy
   (`policies/approval/env0.rego`). For the prod story, create a second service with environment
   `prod`: its deploy waits for an approval in env zero.
7. **Deployed to AWS (2 min).** env zero deployment log, then the S3 console: bucket
   `env0-demo-payments-dev`, private, versioned, encrypted, tagged with team and owner.
8. **Back in Backstage (1 min).** Catalog > `payments` > *env zero* tab: environment status and
   deployment history. Backstage links it by name, no copy-paste. If the tab isn't there yet,
   click *Refresh* on the service page.

## Bonus: drift (2 min)

Needs drift detection on the project (docs/ENV0_SETUP.md, item f).

1. S3 console > `env0-demo-payments-dev` > Properties > Tags > change `team` to anything.
2. env zero > environment > *Run drift detection* (or wait for the schedule).
3. The environment shows **Drifted**, with the tag change in the plan. Redeploy to fix it.

## Known gaps

- **OPA doesn't run on PR plans.** env zero approval policies only run on deploys and destroys.
  The PR shows the plan; the policy decides at merge time.
- **Drift-to-PR remediation needs Pilot features on the org.** This demo shows drift detection and
  a redeploy, not an automatic fix PR.
- **GCP.** The architecture doesn't change: swap `infra/aws-service` for a GCP module (e.g. a GCS
  bucket and a Pub/Sub topic) and the project's AWS credential for a GCP one. Backstage, GitHub
  Actions, the discovery file and the policy stay the same.
- **One environment per service.** The form picks dev or prod; a second environment means a
  second entry in `env0-discovery.yml`.

## Reset

`./scripts/reset.sh --dry-run`, then `./scripts/reset.sh` (add `--keep <service>` to keep one).
Destroys ask for an approval in env zero, because the policy treats deletes that way.
