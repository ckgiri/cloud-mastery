# What Is the Command Line?

> **Day:** 3 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 2](day-02-operating-systems.md) · **Next:** [Day 4: Files and Directories](day-04-files-and-directories.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what a terminal, a shell and a command are.
- Read the parts of a command: name, options and arguments.
- Find help for any command without searching the internet.
- Use keyboard shortcuts that save time every day.

## 1. Simple Explanation

The **command line** is a way to control a computer by typing text instead of clicking.

You type a command, press Enter, and the computer prints the result. That is all.

- The **terminal** is the window where you type.
- The **shell** is the program inside it that understands your commands. On Ubuntu it is **bash**.
- The **prompt** is the text before your cursor, such as `alex@laptop:~$`. It means "ready for your command".

## 2. Real-Life Example

Ordering food with a menu full of pictures is like a graphical interface. You point and tap.

Ordering by telling the waiter "one masala dosa, extra chutney, no onions, pack it to go" is like the command line. You must know what to ask for, but one sentence does exactly what you want, every time.

## 3. Why Do We Need It?

- Cloud servers usually have no screen and no mouse. The command line is the only way in.
- Commands can be saved in a file and run again. Clicks cannot. This is the start of **automation**.
- Every cloud provider has a command-line tool: `aws`, `gcloud` and `az`.
- Commands are exact. "Click the third button on the left" is easy to get wrong. `df -h` is not.

## 4. How Does It Work?

1. You type a command and press Enter.
2. The shell splits the line into words.
3. The first word is the command name. The shell finds the matching program.
4. The shell starts the program and passes it the other words.
5. The program prints its output and finishes. The shell shows the prompt again.

## 5. Important Components

A command has three parts:

```text
ls   -l   /etc
│    │    └── argument: what to work on
│    └─────── option (flag): how to do it
└──────────── command name: what to do
```

| Term | Meaning in plain English |
| --- | --- |
| Command | A program or a shell feature you run by name. |
| Option or flag | Changes how a command behaves. Short form `-l`, long form `--long`. |
| Argument | The thing the command acts on, such as a file name. |
| Prompt | The text that shows the shell is waiting, ending in `$` (normal user) or `#` (root user). |
| `~` | Shortcut for your home directory. |

## 6. Technical Explanation

- Some commands are separate programs on disk, such as `/usr/bin/ls`. Others are built into the shell, such as `cd`. The `type` command tells you which.
- The shell searches for programs in the folders listed in the `PATH` variable.
- Every command finishes with an **exit code**: `0` means success, any other number means an error. `echo $?` shows the last exit code. Scripts (Day 15) use this to make decisions.
- Short options can be combined: `ls -l -a` is the same as `ls -la`.

## 7. Practical Example

An engineer gets an alert: "disk almost full on web-01". They log in and type:

```bash
df -h
```

In one second they see which disk is 95% full. Finding the same information through a graphical tool would take several screens, and many servers do not have one.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

whoami            # your username
pwd               # print working directory: where am I?
date              # current date and time
echo "Hello, cloud"

# Built-in or program?
type cd
type ls

# Help, three ways
ls --help | head -3     # short help from the command itself
man ls                  # full manual page. Press q to quit.
tldr ls                 # optional: needs 'sudo apt install tldr'

# Exit codes
ls /etc > /dev/null; echo $?
ls /does-not-exist; echo $?

# Keep Ubuntu up to date (asks for your password)
sudo apt update
```

## 9. Expected Output

```text
alex
/home/alex
Sun Dec 13 19:36:21 IST 2026
Hello, cloud
cd is a shell builtin
ls is /usr/bin/ls
Usage: ls [OPTION]... [FILE]...
List information about the FILEs (the current directory by default).
Sort entries alphabetically if none of -cftuvSUX nor --sort is specified.
0
ls: cannot access '/does-not-exist': No such file or directory
2
```

- The first `ls` worked, so the exit code is `0`.
- The second failed, so the exit code is `2`, not `0`.

## 10. Real-World Application

- Engineers keep a terminal open all day.
- Cloud work uses commands like `aws s3 ls`, `gcloud compute instances list` and `az vm list`. They follow the same pattern you learned today: command, options, arguments.
- CI/CD pipelines (Day 58) are lists of shell commands run automatically.

## 11. Common Mistakes

- **Wrong capital letters.** `LS` is not `ls`. Linux is case-sensitive.
- **Missing spaces.** `ls-l` is one unknown word. `ls -l` is a command with an option.
- **Getting stuck in `man`.** Press `q` to leave.
- **A command that never ends.** Press `Ctrl+C` to stop it.

## 12. Security and Best Practices

- Never paste a command from the internet without understanding it. A command like `curl ... | bash` runs someone else's code on your machine.
- `sudo` runs a command as the administrator (root). Use it only when needed, and read the command twice first.
- Commands you type are saved in `~/.bash_history`. Do not type passwords or secret keys directly on the command line.

## 13. Hands-on Exercise

Use only the command line and `--help` or `man`:

1. Find the option that makes `ls` show file sizes in human-readable form (KB, MB).
2. Find what `date +%Y-%m-%d` prints.
3. Run a command that fails and print its exit code.
4. Learn these shortcuts and use each once: `Tab` (auto-complete), `↑` (previous command), `Ctrl+C` (stop), `Ctrl+L` (clear screen), `Ctrl+R` (search history).

## 14. Knowledge Check

1. What is the difference between a terminal and a shell?
2. In `ls -l /etc`, which part is the option and which is the argument?
3. How do you leave a `man` page?
4. What does an exit code of `0` mean?
5. Why is the command line important for cloud servers?

<details>
<summary>Answers</summary>

1. The terminal is the window. The shell is the program inside it that reads and runs commands.
2. `-l` is the option. `/etc` is the argument.
3. Press `q`.
4. The command succeeded.
5. Most cloud servers have no graphical interface, and commands can be saved and automated.

</details>

## 15. Summary

- A command is: name, options, arguments.
- `--help` and `man` explain any command.
- Exit code `0` means success.
- `Tab`, `↑`, `Ctrl+C` and `Ctrl+R` save time every day.

## 16. Further Learning

- [GNU Bash manual](https://www.gnu.org/software/bash/manual/)
- [Ubuntu: The Linux command line for beginners](https://ubuntu.com/tutorials/command-line-for-beginners)
- Next: [Day 4: Files and Directories](day-04-files-and-directories.md)
