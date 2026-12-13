# What Are Processes and Services?

> **Day:** 12 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 11](day-11-users-groups-and-permissions.md) · **Next:** [Day 13: SSH](day-13-ssh.md)

## Learning Objectives

After this lesson you will be able to:

- Explain the difference between a program, a process and a service.
- Find running processes and see which use the most CPU and memory.
- Stop a process safely with signals.
- Start, stop and inspect services with `systemctl` and read their logs with `journalctl`.

## 1. Simple Explanation

A **program** is a file on disk, such as `/usr/bin/python3`.
A **process** is a program that is running right now. Each process gets a number called a **PID** (process ID).
A **service** (also called a **daemon**) is a process that runs in the background all the time, such as a web server or a database. It starts at boot and keeps running with no one logged in.

## 2. Real-Life Example

A recipe book on a shelf is a program. A chef cooking from it right now is a process. Two chefs cooking the same recipe are two processes from one program.

A service is the night watchman: always on duty, started automatically every evening, restarted by the manager if he falls asleep.

## 3. Why Do We Need It?

On a server you will constantly ask:

- Is my web server running?
- Which process is eating all the CPU?
- Why did the application stop, and how do I restart it?
- How do I make it start again automatically after a reboot?

## 4. How Does It Work?

1. At boot, the kernel starts PID 1. On Ubuntu and most modern Linux distributions, PID 1 is **systemd**.
2. systemd reads **unit files** that describe each service: what to run, as which user, and what to do if it crashes.
3. systemd starts enabled services and watches them.
4. Every process has a parent. Processes you start from the shell are children of the shell.
5. You send **signals** to processes to ask them to stop or reload.

```mermaid
flowchart TB
    K[Kernel] --> S["systemd (PID 1)"]
    S --> N[nginx.service]
    S --> D[postgresql.service]
    S --> C[cron.service]
    S --> L[Your login shell]
    L --> P[python3 http.server]
```

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| PID | Process ID, a unique number for each running process. |
| systemd | The service manager that starts and watches services. |
| Unit file | A text file describing a service, in `/lib/systemd/system/` or `/etc/systemd/system/`. |
| `enabled` | The service starts automatically at boot. |
| `active (running)` | The service is running now. |
| Signal | A message to a process. `SIGTERM` (15) asks it to stop politely. `SIGKILL` (9) forces it. |
| Load average | The average number of processes running or waiting for the CPU over 1, 5 and 15 minutes. |

## 6. Technical Explanation

- `systemctl start` runs a service now. `systemctl enable` makes it start at boot. You often need both: `sudo systemctl enable --now nginx`.
- `kill PID` sends `SIGTERM`, letting the program save work and close cleanly. Use `kill -9` only when a process ignores `SIGTERM`. It cannot clean up.
- Logs from services go to the **journal**, read with `journalctl`. Many programs also write files in `/var/log`.
- Load average should be compared with the number of CPUs (`nproc`). A load of 4.0 on a 4-CPU machine means it is fully busy.
- WSL starts systemd only if `systemd=true` is set in `/etc/wsl.conf`. Recent Ubuntu installs on WSL enable it by default. Check with `ps -p 1 -o comm=`.

## 7. Practical Example

Users report a slow website. The engineer logs in:

1. `uptime` shows load average 7.8 on a 2-CPU server: heavily overloaded.
2. `ps aux --sort=-%cpu | head` shows a backup script using 180% CPU during business hours.
3. They stop it with `kill PID` and move the backup to 02:00 at night with cron.
4. Load falls to 0.6 and the site is fast again.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2 with systemd enabled)

# What is PID 1?
ps -p 1 -o comm=

# How busy is the machine?
uptime

# Top memory users (first 4 lines)
ps aux --sort=-%mem | head -4

# Live view; press q to quit
top

# Start a long-running process in the background, find it, stop it
sleep 300 &
pgrep -a sleep
kill %1            # %1 = the first background job of this shell

# Services
systemctl list-units --type=service --state=running --no-pager | head -5
systemctl status cron --no-pager
journalctl -u cron -n 3 --no-pager
```

Managing services needs `sudo`.

> Untested in the reference environment: these need a sudo password. They are standard `systemctl` commands from the systemd documentation.

```bash
sudo systemctl restart cron
sudo systemctl stop cron
sudo systemctl start cron
sudo systemctl enable cron     # start at boot
```

## 9. Expected Output

```text
systemd
 19:50:36 up 7 min,  1 user,  load average: 3.69, 2.09, 0.99
USER         PID %CPU %MEM    VSZ   RSS TTY      STAT START   TIME COMMAND
mysql        271 36.2 10.1 2374160 399408 ?      Ssl  19:50   0:07 /usr/sbin/mysqld
root         233  1.7  0.8 229060 33152 ?        Ss   19:50   0:00 /usr/sbin/apache2 -k start
● cron.service - Regular background program processing daemon
     Loaded: loaded (/lib/systemd/system/cron.service; enabled; vendor preset: enabled)
     Active: active (running) since Sun 2026-12-13 19:50:15 IST; 8s ago
```

- `load average: 3.69, 2.09, 0.99`: busy now, quieter over 15 minutes.
- `%MEM 10.1` for `mysqld`: the database uses about 10% of RAM. Your list will show your own programs.
- `enabled`: cron starts at boot. `active (running)`: it is running now.

## 10. Real-World Application

- Every Linux server runs its web server, database and agents as systemd services.
- Monitoring agents (Day 68) are services that collect process and system metrics.
- In containers and Kubernetes (Days 46 to 57), the container runtime and Kubernetes take over the job of restarting crashed processes.

## 11. Common Mistakes

- **Starting without enabling.** The service runs today and is gone after the next reboot.
- **Using `kill -9` first.** The process cannot clean up. Data may be lost or files left locked.
- **Reading the wrong log.** Check `journalctl -u name` and the service's own files in `/var/log`.
- **Comparing load average without knowing the CPU count.** Always check `nproc`.

## 12. Security and Best Practices

- Run services as dedicated, non-root users. systemd unit files can set `User=`.
- Disable services you do not use: `sudo systemctl disable --now name`. Fewer running services means fewer things to attack.
- Watch for unknown processes. A strange process using high CPU can be a crypto-miner installed by an attacker.

## 13. Hands-on Exercise

1. Find the three processes using the most memory on your machine.
2. Start `python3 -m http.server 8080 &`, find its PID with `pgrep -a python3`, and stop it with `kill`.
3. Run `systemctl status` for two services. Which are enabled?
4. Read the last 10 journal lines of one service.

## 14. Knowledge Check

1. What is the difference between a program and a process?
2. What does `systemctl enable` do that `systemctl start` does not?
3. Which signal should you try first to stop a process?
4. A 2-CPU server has a load average of 6. What does that mean?
5. Which command shows the logs of a systemd service?

<details>
<summary>Answers</summary>

1. A program is a file on disk. A process is a running copy of it.
2. It makes the service start automatically at boot.
3. `SIGTERM` (plain `kill PID`).
4. On average about 6 processes want CPU time but only 2 can run, so the server is overloaded.
5. `journalctl -u <service>`.

</details>

## 15. Summary

- A process is a running program with a PID.
- systemd (PID 1) starts, watches and restarts services.
- `ps`, `top`, `pgrep` and `kill` manage processes.
- `systemctl` manages services. `journalctl` reads their logs.

## 16. Further Learning

- [systemd: `systemctl` manual](https://www.freedesktop.org/software/systemd/man/latest/systemctl.html)
- [systemd: `journalctl` manual](https://www.freedesktop.org/software/systemd/man/latest/journalctl.html)
- [Microsoft: Use systemd with WSL](https://learn.microsoft.com/windows/wsl/systemd)
- Next: [Day 13: SSH](day-13-ssh.md)
