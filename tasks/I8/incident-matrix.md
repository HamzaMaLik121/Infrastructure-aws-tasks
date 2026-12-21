# I8 incident matrix

| # | Symptom | Inspect | Required proof |
|---|---|---|---|
| 1 | GetObject works but ListBucket fails | Bucket ARN vs object ARN; s3:prefix condition | Both API calls before/after |
| 2 | RunInstances fails when instance profile selected | iam:PassRole, role trust, profile association | Policy simulation + disposable launch |
| 3 | MFA works in console but CLI keys still work | Long-term key context and MFA deny condition | No-MFA CLI denied; MFA session allowed |
| 4 | Region restriction blocks IAM console | Global IAM actions and aws:RequestedRegion exception | IAM action works; other-region EC2 denied |
| 5 | Home-folder access all denied | s3:prefix condition and object ARN interpolation | Own prefix allowed; other prefix denied |
| 6 | Some S3 objects denied | KMS key policy/grant and object encryption | KMS-encrypted and unencrypted object tests |

The instructor supplies the broken fixtures. Use the designated sandbox only; do not create deliberately broken permissions in the main account.
