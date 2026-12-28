# Salesforce CI/CD with GitHub Actions

Release checks for Salesforce metadata. Every pull request is checked for code quality, then validated against a Salesforce org with Apex tests before it can be reviewed and merged.

> Built by Michael Mischke, Salesforce Administrator.

## How it works

```mermaid
flowchart LR
  A[Change on a branch] --> B[Pull request]
  B --> C[Formatting, lint, LWC tests]
  C --> D[Validate against the org and run Apex tests]
  D --> E[Review and merge]
```

| Check                         | What it catches                                                                                   |
| ----------------------------- | ------------------------------------------------------------------------------------------------- |
| Formatting and lint           | Inconsistent or risky code                                                                        |
| LWC unit tests                | Broken components (none in the project yet)                                                       |
| Validation deploy, Apex tests | Metadata that won't deploy, or a change that breaks a business rule. Nothing is saved in the org. |

## Example change: no Closed Won without an Amount

The `Closed_Won_Requires_Amount` validation rule stops an Opportunity from being saved as Closed Won unless it has an Amount above zero, so revenue reports aren't missing won deals.

`OpportunityValidationTest` covers the rule: blank and zero amounts are blocked, valid deals and open deals still save, and a mixed batch of 200 records blocks only the 100 invalid ones.

## Setup

1. Log in to the org locally: `sf org login web --alias dev`
2. Show its auth URL: `sf org auth show-sfdx-auth-url --target-org dev`
3. In GitHub, go to **Settings → Secrets and variables → Actions** and add the URL as a repository secret named `SFDX_AUTH_URL`.

Treat the auth URL like a password. Anyone who has it can log in to the org.

## Next steps

- Deploy to the org automatically after a merge to `main`
- Validate in a separate sandbox or scratch org instead of one Developer Edition org
