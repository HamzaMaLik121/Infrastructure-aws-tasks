# N9 — Design record: Network game day

## Problem
Diagnose three partner-injected network faults using logs and AWS analysis tools rather than script comparison.

## Options considered
| Option | Description | Benefits | Trade-offs |
|---|---|---|---|
| Evidence-first diagnosis | Flow Logs, Reachability Analyzer, routes, SG/NACL and DNS. | Matches task intent. | Analyzer charges per run; unsupported paths exist. |
| Code diff | Compare live config with scripts. | Fast for drift. | Explicitly disallowed by task. |

## Chosen design
Collect read-only snapshots and diagnose from observed traffic and reachability evidence.

## What I give up
Partner coordination and possible Reachability Analyzer charges.

## Validation
For each acceptance criterion, save the exact command, trimmed output, and one sentence explaining what it proves. A plan is not deployment evidence.

## Region and tags
ap-south-1 is the PDF region; new resources use Project=bootcamp, Owner=Hamza, Env=lab.
