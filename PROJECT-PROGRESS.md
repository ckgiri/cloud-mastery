# Project Progress

Last updated: 2026-12-13.

## Summary

| Area | Done | Planned |
| --- | --- | --- |
| Repository foundation | README, roadmap, learning paths, community files, CI, templates | |
| 90-day lessons | Days 1 to 15 | Days 16 to 90 |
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

Reference environment: Ubuntu 22.04.5 LTS on WSL 2, Windows 11, bash 5.1, curl 7.81, OpenSSH 8.9, Python 3.10.

## Validation

- markdownlint-cli2: run locally on all Markdown files.
- Internal links: checked with a script. External links are checked by lychee in CI.
- Spell check: runs in CI with cspell.

## Next batch

1. Project 1: Deploy Your First Website (local server, then GitHub Pages).
2. Days 16 to 22: cloud concepts, pricing, shared responsibility, safe account setup.
3. Days 23 to 30 and Project 2.
