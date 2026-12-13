# What Is Bash Scripting?

> **Day:** 15 of 90 · **Time:** 90 minutes · **Level:** Beginner
> **Previous:** [Day 14](../week-02/day-14-virtualization.md) · **Next:** Day 16, What Is Cloud Computing? (coming soon, see the [roadmap](../ROADMAP.md))

## Learning Objectives

After this lesson you will be able to:

- Explain what a shell script is and why engineers write them.
- Use variables, arguments, `if` statements, loops and exit codes.
- Write a script that checks a server's disk, memory, load and website.
- Run a script on a schedule with cron.

## 1. Simple Explanation

A **Bash script** is a text file containing commands. Instead of typing ten commands every morning, you put them in a file and run the file.

Everything you learned on Days 3 to 14 can go into a script.

## 2. Real-Life Example

A script is like a checklist a pilot follows before take-off. The steps are the same every time. Writing them down means nothing is forgotten, anyone can follow them, and the result is the same no matter who is on duty.

The difference: the computer follows the checklist for you, in a second, without getting tired.

## 3. Why Do We Need It?

- **Repeatable.** The same steps, the same way, every time.
- **Fast.** One command runs fifty.
- **Shareable.** Teammates run your script instead of reading your notes.
- **First step to automation.** CI/CD pipelines (Day 58), cloud server start-up scripts ("user data") and many container entry points are shell scripts.

## 4. How Does It Work?

1. The first line, `#!/usr/bin/env bash`, is the **shebang**. It tells Linux which program runs the file.
2. You make the file executable with `chmod +x` (Day 11).
3. You run it with `./script.sh`.
4. Bash reads the file top to bottom and runs each line, like you typing it.
5. The script ends with an exit code. `0` means success (Day 3).

## 5. Important Components

| Feature | Example | Meaning |
| --- | --- | --- |
| Variable | `NAME="web-01"` | Store a value. No spaces around `=`. |
| Use a variable | `echo "$NAME"` | Always put variables in double quotes. |
| Command output | `today=$(date +%F)` | Save a command's output in a variable. |
| Arguments | `$1`, `$2`, `$#` | Values given to the script. `$#` is how many. |
| Default value | `${1:-8080}` | Use `$1`, or `8080` if it is empty. |
| Condition | `if [ "$a" -gt 80 ]; then ... fi` | Run code only when something is true. |
| Loop | `for s in web db cache; do ... done` | Repeat for each item. |
| Arithmetic | `count=$((count + 1))` | Whole-number maths. |
| Exit code | `exit 1` | Tell the caller the script failed. |

Number comparisons: `-eq` equal, `-ne` not equal, `-gt` greater than, `-lt` less than. Text comparison: `=` and `!=`.

## 6. Technical Explanation

- `set -u` makes the script stop if it uses a variable that was never set. This catches typos. Many engineers also use `set -e` (stop on any failing command) and `set -o pipefail` (fail if any part of a pipe fails). Learn what each does before adding it, because `set -e` has surprising edge cases.
- Quote variables: `"$file"`. Without quotes, a value with spaces splits into several words.
- `[ ]` is the classic test command. Bash also has `[[ ]]`, which is safer with text but is not available in plain `sh`.
- Check scripts with **ShellCheck** (`sudo apt install shellcheck`). It finds common bugs.
- For larger logic, data processing or API calls, Python (Day 41) is usually a better choice than Bash.

## 7. Practical Example

An operations team checks 20 web servers every morning by hand: disk space, memory, load and whether the site answers. It takes 40 minutes.

They write one script that does all four checks and returns exit code `1` if something fails. Now a scheduler runs it every 5 minutes and sends an alert on failure. The 40-minute manual check becomes automatic. On Day 68 you will replace this script with real monitoring, but the thinking stays the same.

## 8. Commands and Code

### A first script

```bash
# Tested on: Ubuntu 22.04 (WSL 2), bash 5.1
mkdir -p ~/practice/scripts && cd ~/practice/scripts

cat > greet.sh <<'EOF'
#!/usr/bin/env bash
name="${1:-world}"
echo "Hello, $name"
for service in web database cache; do
  echo "Checking $service..."
done
EOF

chmod +x greet.sh
./greet.sh
./greet.sh Alex
```

### A server health check

Save [scripts/health-check.sh](scripts/health-check.sh) in `~/practice/scripts/`:

```bash
#!/usr/bin/env bash
# health-check.sh: print a short health report for a Linux server.
# Usage: ./health-check.sh [url]
# Exit code: 0 if everything is OK, 1 if any check fails.

set -u

DISK_LIMIT=80                       # warn when the root disk is fuller than this (%)
URL="${1:-http://localhost:8080}"   # web address to test; first argument or default
problems=0

echo "Health report for $(hostname) at $(date '+%Y-%m-%d %H:%M:%S')"
echo "------------------------------------------------------------"

# 1. Disk usage of the root file system, as a plain number
disk_used=$(df --output=pcent / | tail -n 1 | tr -dc '0-9')
if [ "$disk_used" -gt "$DISK_LIMIT" ]; then
  echo "[FAIL] Disk: ${disk_used}% used (limit ${DISK_LIMIT}%)"
  problems=$((problems + 1))
else
  echo "[ OK ] Disk: ${disk_used}% used"
fi

# 2. Available memory in MB
mem_available=$(free -m | awk '/^Mem:/ {print $7}')
echo "[INFO] Memory available: ${mem_available} MB"

# 3. Load average compared with CPU count
cpus=$(nproc)
load=$(cut -d ' ' -f 1 /proc/loadavg)
echo "[INFO] Load average (1 min): ${load} on ${cpus} CPUs"

# 4. Is the website answering?
status=$(curl -s -o /dev/null -w '%{http_code}' --max-time 5 "$URL")
if [ "$status" = "200" ]; then
  echo "[ OK ] Website ${URL} returned ${status}"
else
  echo "[FAIL] Website ${URL} returned ${status}"
  problems=$((problems + 1))
fi

echo "------------------------------------------------------------"
if [ "$problems" -eq 0 ]; then
  echo "All checks passed."
  exit 0
else
  echo "${problems} check(s) failed."
  exit 1
fi
```

Run it with the Day 5 web server running in another terminal:

```bash
chmod +x health-check.sh
./health-check.sh; echo "exit=$?"
./health-check.sh http://localhost:9999; echo "exit=$?"
```

### Run it on a schedule with cron

```bash
crontab -e
```

Add this line to run the check every 5 minutes and save the output:

```text
*/5 * * * * $HOME/practice/scripts/health-check.sh >> $HOME/practice/scripts/health.log 2>&1
```

The five fields are minute, hour, day of month, month and day of week. `*/5` in the minute field means "every 5 minutes". Remove the line with `crontab -e` when you are done.

> Untested in the reference environment: the crontab entry. The script itself was tested.

## 9. Expected Output

```text
Hello, world
Checking web...
Checking database...
Checking cache...
Hello, Alex
Checking web...
Checking database...
Checking cache...
```

```text
Health report for laptop at 2026-12-13 19:54:48
------------------------------------------------------------
[ OK ] Disk: 3% used
[INFO] Memory available: 2966 MB
[INFO] Load average (1 min): 3.00 on 4 CPUs
[ OK ] Website http://localhost:8080 returned 200
------------------------------------------------------------
All checks passed.
exit=0
```

With a port where nothing listens:

```text
[FAIL] Website http://localhost:9999 returned 000
------------------------------------------------------------
1 check(s) failed.
exit=1
```

`000` means curl got no HTTP answer at all: the connection was refused (Day 10).

## 10. Real-World Application

- Cloud servers run a script at first boot ("user data" on AWS, "startup script" on Google Cloud, "custom data" on Azure) to install software.
- Deployment and backup jobs are often shell scripts.
- Health-check scripts feed monitoring systems through their exit codes.

## 11. Common Mistakes

- **Spaces around `=`.** `name = "x"` fails. Write `name="x"`.
- **Missing spaces inside `[ ]`.** `["$a" -gt 5]` fails. Write `[ "$a" -gt 5 ]`.
- **Unquoted variables.** File names with spaces break. Quote everything.
- **Windows line endings.** A script saved in a Windows editor may fail with `bad interpreter`. Save with LF line endings, or fix with `sed -i 's/\r$//' script.sh`.
- **No exit code.** Without `exit 1` on failure, automation thinks everything worked.

## 12. Security and Best Practices

- Never put passwords or API keys inside scripts. Read them from environment variables or a secrets manager (Day 64).
- Do not run scripts from the internet without reading them first.
- Give scripts the smallest permissions they need. Avoid running them as root unless required.
- Check scripts with ShellCheck before using them in production.

## 13. Hands-on Exercise

1. Change `health-check.sh` so the disk limit can be passed as a second argument.
2. Add a check that fails if available memory is below 200 MB.
3. Add a `for` loop that checks three URLs.
4. Run ShellCheck on your script and fix every warning.

## 14. Knowledge Check

1. What does the first line `#!/usr/bin/env bash` do?
2. How do you make a script executable?
3. What does `${1:-8080}` mean?
4. Why should a failing script end with `exit 1`?
5. What does `*/5 * * * *` mean in a crontab?

<details>
<summary>Answers</summary>

1. It tells Linux to run the file with Bash.
2. `chmod +x script.sh`.
3. Use the first argument, or `8080` if no argument was given.
4. So the person or program that ran it knows it failed and can react, for example by sending an alert.
5. Run every 5 minutes.

</details>

## 15. Summary

- A Bash script is a file of commands with a shebang line.
- Variables, arguments, `if`, `for` and exit codes cover most daily scripts.
- Quote variables and check scripts with ShellCheck.
- Scripts are the first step to automation. Cron runs them on a schedule.

You have finished the foundations. Next, put it all together in Project 1: Deploy Your First Website (coming soon, see [projects](../../projects/README.md)).

## 16. Further Learning

- [GNU Bash manual](https://www.gnu.org/software/bash/manual/bash.html)
- [ShellCheck](https://www.shellcheck.net/)
- [`crontab` manual page](https://man7.org/linux/man-pages/man5/crontab.5.html)
