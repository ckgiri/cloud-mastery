# Project Progress

Last updated: 2026-12-14.

## Summary

| Area | Done | Planned |
| --- | --- | --- |
| Repository foundation | README, roadmap, learning paths, community files, CI, templates | |
| 90-day lessons | Days 1 to 30 | Days 31 to 90 |
| Domain READMEs | All 15 domains | Deep-dive lessons per domain |
| Projects | | Projects 1 to 6 (Project 1 next) |
| Labs | | First 5 labs |
| Cheatsheets | Linux, networking | Git, Docker, kubectl, Terraform, cloud CLIs |
| Glossary | 40 terms | Grows with each lesson |

## Lessons

| Day | Lesson | Commands tested |
| --- | --- | --- |
| 1 | How computers work | Yes |
| 2 | Operating systems | Yes (`wsl --install` not re-run) |
| 3 | The command line | Yes |
| 4 | Files and directories | Yes |
| 5 | Servers and client-server | Yes |
| 6 | How the internet works | Yes |
| 7 | IP addresses | Yes |
| 8 | DNS | Yes (`/etc/hosts` edit needs sudo, not run) |
| 9 | HTTP and HTTPS | Yes |
| 10 | TCP, UDP and ports | Yes |
| 11 | Users, groups and permissions | Partly. `sudo` user management marked untested |
| 12 | Processes and services | Partly. `sudo systemctl` marked untested |
| 13 | SSH | Partly. Key creation tested. Remote login marked untested |
| 14 | Virtualization | Yes |
| 15 | Bash scripting basics | Yes (crontab entry marked untested) |
| 16 | What is cloud computing | Yes (public AWS IP ranges endpoint) |
| 17 | IaaS, PaaS and SaaS | No commands to test. Examples marked untested |
| 18 | Public, private and hybrid cloud | Research exercise only |
| 19 | Regions and availability zones | Partly. Latency test run. Cloud CLI commands marked untested |
| 20 | Cloud pricing and budgets | Partly. Cost script run. `aws budgets` marked untested |
| 21 | Shared responsibility model | Cloud CLI checks marked untested |
| 22 | Creating cloud accounts safely | CLI install and login marked untested |
| 23 | Virtual machines in the cloud | Cloud commands marked untested |
| 24 | Object, block and file storage | Cloud commands marked untested |
| 25 | VPCs, subnets and route tables | Partly. Subnet planner run. Cloud commands marked untested |
| 26 | Cloud firewalls | Cloud commands marked untested |
| 27 | Cloud IAM | Partly. Policy JSON validated. Cloud commands marked untested |
| 28 | Managed databases | Cloud and SQL commands marked untested |
| 29 | Serverless functions | Partly. Function tested locally. Deployment marked untested |
| 30 | Comparing cloud providers | Partly. Comparison script run. Cloud CLI commands marked untested |

Reference environment: Ubuntu 22.04.5 LTS on WSL 2, Windows 11, bash 5.1, curl 7.81, OpenSSH 8.9, Python 3.10.

Cloud commands in Days 17 to 30 were not run against a live account. They follow each provider's official CLI reference and are marked `Untested` in the lessons. A test pass on real free-tier accounts is pending.

## Validation

- markdownlint-cli2: 0 issues across all Markdown files.
- cspell: 0 issues.
- Internal links: checked with a script, 0 broken. External links are checked by lychee in CI.

## Next batch

1. Project 1: Deploy Your First Website.
2. Project 2: Build Your First Cloud Server.
3. Test the Days 22 to 29 cloud commands on free-tier accounts and remove the `Untested` notes that pass.
4. Days 31 to 45: Infrastructure as Code, Terraform and Ansible.
