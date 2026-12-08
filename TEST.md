# Pre-demo check

Proves the env zero half of the flow by hand, without Backstage. About 15 minutes.
Then run the Backstage template once with a throwaway name to check the Backstage half.

## Prerequisites

docs/ENV0_SETUP.md items a to e are done, and the env zero GitHub App can see all `talbal24` repos.

## Steps

1. **Create the repo.**
   ```bash
   gh repo create talbal24/env0-demo-svc-test --private --add-readme
   ```
2. **Add the discovery file on a branch.**
   ```bash
   gh repo clone talbal24/env0-demo-svc-test /tmp/env0-demo-svc-test && cd /tmp/env0-demo-svc-test
   git switch -c add-env0-discovery
   ```
   Create `env0-discovery.yml`:
   ```yaml
   environments:
     test-dev:
       name: test-dev
       templateId: fe1cedd8-786f-4c21-8fac-f92f79f9ad44
       projectId: e24abfb7-8d2c-4da2-974e-65efacb82bb5
       variableFiles:
         - path: env0.tfvars
       pullRequestPlanDeployments: true
       vcsPrCommentsEnabled: true
   ```
   Create `env0.tfvars`:
   ```hcl
   service_name = "test"
   environment  = "dev"
   team         = "platform"
   owner        = "platform"
   region       = "us-east-1"
   ```
3. **Open a PR.**
   ```bash
   git add . && git commit -m "Add env0 environment test-dev" && git push -u origin add-env0-discovery
   gh pr create --fill
   ```
4. **Confirm env zero comments.** Within a few minutes: an `env0/Discovery` check, then a
   comment with **Added: test-dev** and a plan of 6 to add.
   No comment? Check the GitHub App's repository access. A plan only runs when
   `env0-discovery.yml` changes, so an empty commit won't retrigger it.
5. **Merge.** `gh pr merge --merge`. env zero starts the deploy; dev is approved by the policy.
6. **Confirm it deployed.** The environment is Active in env zero, and bucket
   `env0-demo-test-dev` is in the S3 console.
7. **Check Backstage.** Within a minute `test` appears in the catalog; its env zero tab shows
   the deploy.
8. **Destroy it.**
   ```bash
   ./scripts/reset.sh --keep demo1
   ```
   Approve the destroy in env zero when the script asks. It then deletes the repo.
