# How Do Linux Users, Groups and Permissions Work?

> **Day:** 11 of 90 · **Time:** 90 minutes · **Level:** Beginner
> **Previous:** [Day 10](day-10-tcp-udp-and-ports.md) · **Next:** [Day 12: Processes and Services](day-12-processes-and-services.md)

## Learning Objectives

After this lesson you will be able to:

- Explain users, groups and the root user.
- Read permission strings like `-rwxr-xr--`.
- Change permissions with `chmod` in letter and number form.
- Use `sudo` safely and explain the principle of least privilege.

## 1. Simple Explanation

Linux is built for many users at once. Every file has an **owner** and a **group**, and a set of **permissions** that say who may read it, change it or run it.

- A **user** is an account, for a person or for a program.
- A **group** is a named set of users, such as `developers`.
- **root** is the administrator. Root can do anything, including breaking the system.

## 2. Real-Life Example

Think of a shared office with keys.

- Your own desk drawer: only you have the key (owner).
- The team cupboard: everyone in your team has a key (group).
- The noticeboard in the corridor: anyone can read it (others).
- The building manager has a master key to everything (root).

Giving everyone the master key would be easy and very dangerous. Linux permissions are the key system.

## 3. Why Do We Need It?

- A web server should read website files but must not read your SSH keys.
- If an attacker breaks into one program, permissions limit what they can reach.
- Many cloud breaches start with "too many permissions". The same idea returns in cloud IAM (Day 27): give each person and program only what they need. This is called **least privilege**.

## 4. How Does It Work?

Every file has three sets of three permissions:

```text
-  rwx  r-x  r--
│  │    │    └── others: everyone else
│  │    └─────── group: members of the file's group
│  └──────────── owner (user)
└─────────────── type: - file, d directory, l link
```

| Letter | On a file | On a directory |
| --- | --- | --- |
| `r` read | Read the contents | List the names inside |
| `w` write | Change the contents | Create, delete and rename files inside |
| `x` execute | Run it as a program | Enter it with `cd` |

When you open a file, Linux checks in order: are you the owner? Then use the owner bits. Else, are you in the group? Then use the group bits. Else use the others bits. Root skips most checks.

## 5. Important Components

Permission numbers add up: `r = 4`, `w = 2`, `x = 1`.

| Number | Letters | Typical use |
| --- | --- | --- |
| `7` | `rwx` | Owner of a script or directory |
| `6` | `rw-` | Owner of a normal file |
| `5` | `r-x` | Others on a directory or program |
| `4` | `r--` | Read only |
| `0` | `---` | No access |

Common combinations:

| Mode | Meaning | Used for |
| --- | --- | --- |
| `644` | Owner reads and writes. Everyone reads. | Website files, configs |
| `755` | Owner full. Everyone reads and runs. | Scripts, directories |
| `600` | Only the owner reads and writes. | Private keys, secrets |
| `700` | Only the owner, full access. | `~/.ssh` directory |

| Command | What it does |
| --- | --- |
| `id`, `whoami`, `groups` | Show who you are and your groups |
| `chmod` | Change permissions |
| `chown` | Change owner and group (needs `sudo`) |
| `sudo` | Run one command as root |
| `useradd`, `usermod`, `passwd` | Manage users (need `sudo`) |

## 6. Technical Explanation

- Users and groups are stored by number: the **UID** and **GID**. Root is UID `0`. Names come from `/etc/passwd` and `/etc/group`.
- Password hashes are stored in `/etc/shadow`, readable only by root and the `shadow` group.
- `sudo` checks `/etc/sudoers` to decide who may run what. On Ubuntu, members of the `sudo` group may run any command after entering their own password.
- **Service accounts** are users for programs, such as `www-data` for web servers. They usually cannot log in.
- `umask` sets default permissions for new files. Ubuntu's default `0022` makes new files `644` and new directories `755`.
- Files on a Windows drive under WSL (`/mnt/c/...`) may show `777`, because Windows does not store Linux permissions by default. Practise in your Linux home directory.

## 7. Practical Example

A web team deploys files to `/var/www/shop`.

- The web server runs as `www-data`. It only needs to **read** files.
- Developers in the `webdev` group need to **update** files.
- Setting the owner to `root`, the group to `webdev`, directories to `775` and files to `664` lets the team edit, lets the web server read through "others", and stops the web server from changing the site even if it is hacked.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2), in the home directory

id
ls -l /etc/passwd /etc/shadow
cat /etc/shadow            # expect: Permission denied

mkdir -p ~/practice/perms && cd ~/practice/perms
echo hi > notes.txt
echo '#!/bin/bash' > hello.sh
echo 'echo "Hello from a script"' >> hello.sh

ls -l hello.sh
./hello.sh                 # expect: Permission denied (no x yet)

chmod u+x hello.sh         # letter form: add execute for the user (owner)
ls -l hello.sh
./hello.sh

chmod 600 notes.txt        # number form: only the owner reads and writes
ls -l notes.txt

chmod 755 hello.sh
stat -c "%a %A %n" hello.sh
```

The next commands need administrator rights. They are standard Ubuntu commands.

> Untested in the reference environment: running them needs a sudo password. They are shown as written in the Ubuntu documentation.

```bash
sudo useradd -m -s /bin/bash testuser   # create a user with a home directory
sudo groupadd webdev                    # create a group
sudo usermod -aG webdev testuser        # add the user to the group (-a: append!)
id testuser
sudo userdel -r testuser                # clean up: remove user and home
sudo groupdel webdev
```

## 9. Expected Output

```text
uid=1000(alex) gid=1000(alex) groups=1000(alex),4(adm),27(sudo)
-rw-r--r-- 1 root root   1542 Feb  4  2025 /etc/passwd
-rw-r----- 1 root shadow  891 Feb  4  2025 /etc/shadow
cat: /etc/shadow: Permission denied
-rw-r--r-- 1 alex alex 39 Dec 13 19:37 hello.sh
bash: ./hello.sh: Permission denied
-rwxr--r-- 1 alex alex 39 Dec 13 19:37 hello.sh
Hello from a script
-rw------- 1 alex alex 3 Dec 13 19:37 notes.txt
755 -rwxr-xr-x hello.sh
```

- `groups=...27(sudo)`: this user may use `sudo`.
- `/etc/shadow` is `rw-r-----`: others have no access, so `cat` is denied.
- After `chmod u+x`, the owner has `rwx` and the script runs.

## 10. Real-World Application

- SSH refuses private keys that others can read. Keys must be `600` (Day 13).
- Web servers and databases run as their own service accounts, never as root.
- Cloud IAM applies the same idea to cloud resources: identities, groups, and permissions that should be as small as possible.

## 11. Common Mistakes

- **`chmod 777` to "fix" a permission error.** It lets every user and every hacked program change the file. Find the real owner or group problem instead.
- **`usermod -G` without `-a`.** It replaces all of the user's groups. Always use `-aG`.
- **Working as root all the time.** One typo can destroy the system. Use `sudo` for single commands.
- **Forgetting that group changes need a new login.** Log out and in again, or run `newgrp`.

## 12. Security and Best Practices

- Apply least privilege: give each user and program only the access it needs.
- Use `sudo` for single commands. Disable direct root login over SSH (Day 13).
- Keep secrets at `600` and their directories at `700`.
- Review who is in the `sudo` group regularly.

## 13. Hands-on Exercise

1. Create `secret.txt` and make it readable and writable only by you. Check with `ls -l`.
2. Create a directory `shared` with mode `750`. Explain who can do what.
3. Write a one-line script, make it executable for the owner only, and run it.
4. Convert these to numbers: `rw-r--r--`, `rwxr-x---`, `rw-------`.

## 14. Knowledge Check

1. What are the three permission groups on a Linux file?
2. What does `chmod 644 file` allow?
3. Why is `chmod 777` dangerous?
4. What does the `x` permission mean on a directory?
5. What is the principle of least privilege?

<details>
<summary>Answers</summary>

1. Owner (user), group and others.
2. The owner can read and write. The group and others can only read.
3. Every user and every program can change or replace the file, including attackers who break into any account.
4. Permission to enter the directory (`cd` into it) and reach files inside.
5. Give each user and program only the access it needs to do its job, and nothing more.

</details>

Exercise 4 answers: `644`, `750`, `600`.

## 15. Summary

- Every file has an owner, a group and permissions for owner, group and others.
- `r = 4`, `w = 2`, `x = 1`. `644`, `755`, `600` and `700` cover most needs.
- Root can do anything. Use `sudo` for single commands only.
- Least privilege is the same idea you will use in cloud IAM.

## 16. Further Learning

- [Ubuntu Server: User management](https://documentation.ubuntu.com/server/how-to/security/user-management/)
- [`chmod` manual page](https://man7.org/linux/man-pages/man1/chmod.1.html)
- Next: [Day 12: Processes and Services](day-12-processes-and-services.md)
