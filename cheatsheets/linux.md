# Linux Cheatsheet

Tested on Ubuntu 22.04. Commands marked `sudo` need administrator rights.

## Where am I and who am I?

| Command | Does |
| --- | --- |
| `pwd` | Print the current directory |
| `whoami`, `id` | Show your user and groups |
| `uname -srm` | Kernel and CPU type |
| `head -3 /etc/os-release` | Distribution and version |

## Files

| Command | Does |
| --- | --- |
| `ls -la` | List all files with details |
| `cd dir`, `cd ..`, `cd ~` | Change directory, go up, go home |
| `mkdir -p a/b/c` | Create directories with parents |
| `cp src dst`, `mv src dst` | Copy, move or rename |
| `rm file`, `rm -r dir` | Delete (no Recycle Bin) |
| `cat`, `less`, `head -n 20`, `tail -n 20` | Read files |
| `tail -f /var/log/syslog` | Follow a log as it grows |
| `find . -name "*.log"` | Find files by name |
| `grep -r "error" /var/log` | Search inside files |

## Permissions

| Command | Does |
| --- | --- |
| `chmod 644 file` | Owner read/write, others read |
| `chmod 600 key` | Owner only |
| `chmod u+x script.sh` | Make executable for the owner |
| `sudo chown user:group file` | Change owner and group |

## Resources

| Command | Does |
| --- | --- |
| `nproc`, `lscpu` | CPU count and details |
| `free -h` | Memory (read the `available` column) |
| `df -h` | Disk space per file system |
| `du -sh dir` | Size of a directory |
| `uptime` | Load average |

## Processes and services

| Command | Does |
| --- | --- |
| `ps aux --sort=-%cpu \| head` | Top CPU users |
| `top` | Live view (`q` quits) |
| `pgrep -a name` | Find processes by name |
| `kill PID`, `kill -9 PID` | Stop politely, force stop |
| `systemctl status name` | Service status |
| `sudo systemctl restart name` | Restart a service |
| `sudo systemctl enable --now name` | Start now and at boot |
| `journalctl -u name -n 50` | Last 50 log lines of a service |

## SSH

| Command | Does |
| --- | --- |
| `ssh-keygen -t ed25519` | Create a key pair |
| `ssh user@host` | Log in |
| `scp file user@host:/path` | Copy a file to a server |
| `ssh-copy-id user@host` | Install your public key on a server |
