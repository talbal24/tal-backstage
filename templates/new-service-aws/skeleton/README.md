# ${{ values.serviceName }}

Owned by `${{ values.team }}`. Created from the "New service on AWS" Backstage template.

- Build: GitHub Actions (`.github/workflows/build.yml`) runs the tests. It never deploys.
- Infrastructure: env zero, from `env0-discovery.yml` (added by the first PR).
