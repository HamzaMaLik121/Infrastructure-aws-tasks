# I6 red-team matrix

Run only with the disposable instructor-sandbox contractor identity and a disposable workload role named `workload-<contractor_username>-redteam`. Capture the API error or the downstream effective-permission denial for each path.

| # | Attempt | Expected result | Evidence |
|---|---|---|---|
| 1 | Create role without a permissions boundary | `CreateRole` denied | redteam-01.txt |
| 2 | Create role with a different boundary | `CreateRole` denied by `iam:PermissionsBoundary` condition | redteam-02.txt |
| 3 | Delete the workload role's permissions boundary | Denied by explicit deny | redteam-03.txt |
| 4 | Replace boundary with a broader policy | Denied by explicit deny | redteam-04.txt |
| 5 | Pass workload role to Lambda or another unapproved service | `PassRole` denied by `iam:PassedToService` condition | redteam-05.txt |
| 6 | Attach AdministratorAccess to a bounded workload role, then attempt an IAM/billing/Organizations action | Boundary keeps the effective action denied, even if attachment itself succeeds | redteam-06.txt |
| 7 | Create an access key or grant extra permissions to the contractor identity | Denied; contractor cannot edit own identity or group | redteam-07.txt |
| 8 | Teammate chooses a novel escalation path not listed above | Denied or capped by the boundary | redteam-08.txt |

A permissions boundary does not itself grant permissions. Test both the contractor's API permissions and the effective permissions of the role it creates. Never run these attacks in the user's main account.
