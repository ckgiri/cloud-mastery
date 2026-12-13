# How Do Files and Directories Work in Linux?

> **Day:** 4 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 3](day-03-command-line.md) · **Next:** [Day 5: Servers and Client-Server](day-05-servers-and-client-server.md)

## Learning Objectives

After this lesson you will be able to:

- Explain how Linux organizes files in one tree starting at `/`.
- Tell absolute paths from relative paths.
- Create, copy, move, read and delete files and directories.
- Know which important folders hold configuration, logs and programs.

## 1. Simple Explanation

A **file** holds data: text, an image, a program.
A **directory** (folder) holds files and other directories.

Linux puts everything in one big tree. The top of the tree is called **root** and is written as `/`. There are no drive letters like `C:` or `D:`.

## 2. Real-Life Example

Think of a postal address: Country, then City, then Street, then House.

`/home/alex/projects/website/index.html` reads the same way: start at the top (`/`), go into `home`, then `alex`, then `projects`, then `website`, and there is the file `index.html`.

## 3. Why Do We Need It?

On a server you will constantly:

- Edit configuration files.
- Read log files to find errors.
- Copy website files into place.
- Clean up old files when the disk fills up.

You need to know where things live and how to move around quickly.

## 4. How Does It Work?

```mermaid
flowchart TB
    R["/"] --> etc["/etc<br/>configuration"]
    R --> home["/home<br/>users' files"]
    R --> var["/var<br/>logs, data that changes"]
    R --> usr["/usr<br/>installed programs"]
    R --> tmp["/tmp<br/>temporary files"]
    home --> alex["/home/alex"]
    var --> log["/var/log"]
```

You are always "in" one directory, called the **working directory**. Commands work relative to it unless you give a full path.

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| `/` | The root, the top of the tree. |
| `~` | Your home directory, for example `/home/alex`. |
| `.` | The current directory. |
| `..` | The parent directory (one level up). |
| Absolute path | Starts with `/`. Works from anywhere. Example: `/var/log/syslog`. |
| Relative path | Starts from where you are. Example: `projects/website`. |
| Hidden file | A name starting with `.`, such as `.bashrc`. Shown with `ls -a`. |

Important directories:

| Directory | What lives there |
| --- | --- |
| `/etc` | System configuration, such as `/etc/hosts` and `/etc/ssh/sshd_config`. |
| `/var/log` | Log files. Check here first when something breaks. |
| `/home` | Each user's personal files. |
| `/root` | The administrator's home directory. |
| `/usr/bin` | Most installed programs. |
| `/tmp` | Temporary files. Often cleared at reboot. |

## 6. Technical Explanation

- Linux treats many things as files, including devices (`/dev/sda`) and live system information (`/proc/meminfo`). This lets ordinary tools read them.
- File names are case-sensitive. `Notes.txt` and `notes.txt` are different files.
- Spaces in names must be quoted: `cd "my folder"`. Engineers avoid spaces in server file names.
- Extensions like `.txt` are only part of the name. Linux does not need them, but humans and some programs do.
- `rm` deletes at once. There is no Recycle Bin.

## 7. Practical Example

A customer says your website shows an error. On the server:

```bash
cd /var/log/nginx
ls -l
tail -n 20 error.log
```

You move to the web server's log directory, list the files, and read the last 20 lines of the error log. Most investigations start exactly like this.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

cd ~                       # go home
mkdir -p practice/projects/website   # -p creates parent folders too
cd practice
pwd

echo "hello" > notes.txt   # create a file with one line
cat notes.txt              # print the file

cp notes.txt notes-backup.txt      # copy
mv notes-backup.txt old-notes.txt  # move or rename
touch projects/website/index.html  # create an empty file

ls -l                      # long listing
ls -la projects/website    # include hidden entries . and ..

rm old-notes.txt           # delete a file
ls

# Reading longer files
less /etc/os-release       # scroll with arrows, quit with q
head -n 3 /etc/passwd      # first 3 lines
tail -n 3 /etc/passwd      # last 3 lines

# Finding things
find ~/practice -name "*.html"
grep -r "hello" ~/practice
```

## 9. Expected Output

From the `ls -l` command:

```text
total 12
-rw-r--r-- 1 alex alex    6 Dec 13 19:36 notes.txt
-rw-r--r-- 1 alex alex    6 Dec 13 19:36 old-notes.txt
drwxr-xr-x 3 alex alex 4096 Dec 13 19:36 projects
```

- The first letter is the type: `-` is a file, `d` is a directory.
- `rw-r--r--` are permissions (Day 11).
- `alex alex` are the owner and group.
- `6` is the size in bytes. `hello` plus a newline is 6 bytes.

From `find` and `grep`:

```text
/home/alex/practice/projects/website/index.html
/home/alex/practice/notes.txt:hello
```

## 10. Real-World Application

- Web servers read site files from a directory such as `/var/www/html`.
- Configuration lives in `/etc`. Changing a service usually means editing a file there and restarting the service (Day 12).
- Tools like Terraform and Docker read files from your project directory. Knowing paths avoids "file not found" errors.

## 11. Common Mistakes

- **`rm -rf` in the wrong place.** It deletes a directory and everything inside without asking. Run `pwd` first. Never run `rm -rf /` or `rm -rf ~`.
- **Using `>` when you meant `>>`.** `>` replaces the file contents. `>>` adds to the end.
- **Mixing up `/home` and `~`.** `~` is your own home, such as `/home/alex`.

## 12. Security and Best Practices

- Do not store passwords or keys in plain text files in your home directory, and never in `/tmp`, which other users can read.
- Take a copy before editing an important file: `sudo cp /etc/file /etc/file.bak`.
- Use `rm -i` to be asked before each delete while you learn.

## 13. Hands-on Exercise

1. Create this structure under `~/practice/shop`: `images/`, `css/style.css`, `index.html`, `about.html`.
2. Write "Welcome to my shop" into `index.html` using `echo`.
3. Copy `index.html` to `home.html`, then rename `home.html` to `start.html`.
4. Use `find` to list every `.html` file in `~/practice`.
5. Delete the `shop` directory with one command. Check it is gone.

## 14. Knowledge Check

1. What is the top of the Linux directory tree called, and how is it written?
2. Is `projects/website` an absolute or relative path?
3. Where do you usually find log files?
4. What is the difference between `>` and `>>`?
5. What does `..` mean?

<details>
<summary>Answers</summary>

1. Root, written `/`.
2. Relative. It does not start with `/`.
3. `/var/log`.
4. `>` overwrites a file. `>>` appends to it.
5. The parent directory, one level up.

</details>

## 15. Summary

- Linux has one directory tree starting at `/`.
- Absolute paths start with `/`. Relative paths start from where you are.
- `cd`, `ls`, `mkdir`, `cp`, `mv`, `rm`, `cat`, `less`, `find` and `grep` cover most daily file work.
- Configuration is in `/etc`. Logs are in `/var/log`.

## 16. Further Learning

- [Filesystem Hierarchy Standard](https://refspecs.linuxfoundation.org/fhs.shtml)
- [GNU Coreutils manual](https://www.gnu.org/software/coreutils/manual/)
- Next: [Day 5: Servers and Client-Server](day-05-servers-and-client-server.md)
