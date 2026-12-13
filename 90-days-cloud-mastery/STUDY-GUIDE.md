# Study Guide

## What you need

- A computer with Windows 10/11, macOS or Linux.
- About 1 to 2 hours a day.
- A free [GitHub account](https://github.com/signup) (needed from Project 1).
- No cloud account until Day 22. Day 22 shows how to create one safely.

## Getting a Linux terminal

Most cloud servers run Linux. From Day 3 you need a Linux terminal. Pick one option:

| Your computer | Easiest option | Guide |
| --- | --- | --- |
| Windows 10/11 | WSL (Windows Subsystem for Linux) with Ubuntu | [Install WSL](https://learn.microsoft.com/windows/wsl/install) |
| macOS | Multipass Ubuntu VM, or the built-in Terminal for most lessons | [Multipass](https://canonical.com/multipass/install) |
| Linux | You already have it | |
| Any computer, nothing installed | Google Cloud Shell (free, browser-based, needs a Google account) | [Cloud Shell](https://cloud.google.com/shell/docs) |

On Windows, open PowerShell as administrator and run:

```powershell
wsl --install -d Ubuntu
```

Restart when asked, then open "Ubuntu" from the Start menu and create a username and password.

The lessons were tested on Ubuntu 22.04 under WSL 2. Ubuntu 24.04 works the same for these lessons.

## How to study each day

1. Read the "Simple Explanation" and "Real-Life Example" first. Do not rush.
2. Type every command yourself. Copy-paste teaches your hands nothing.
3. Compare your output with "Expected Output". Small differences (names, numbers, dates) are normal.
4. Do the hands-on exercise.
5. Answer the five questions without looking. Then check the answers.
6. Write one sentence in your own notes: "Today I learned that...".

## When you get stuck

- Read the error message slowly. It usually says what is wrong.
- Check spelling, spaces and capital letters. Linux is case-sensitive.
- Search the exact error message.
- Ask in the repository's GitHub Discussions or open an issue.

## Keep a learning log

Create a private Git repository called `cloud-learning-log`. Save notes, scripts and screenshots there each day. By Day 90 it becomes a record of your work.
