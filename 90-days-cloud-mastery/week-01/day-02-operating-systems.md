# What Is an Operating System?

> **Day:** 2 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 1](day-01-how-computers-work.md) · **Next:** [Day 3: The Command Line](day-03-command-line.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what an operating system (OS) does.
- Name the main operating systems and where each is used.
- Explain why most cloud servers run Linux.
- Have a working Ubuntu Linux terminal for the rest of the course.

## 1. Simple Explanation

An **operating system** is the main program that runs a computer. It starts when you switch the computer on, and it stays running until you switch it off.

Every other program (a browser, a game, a database) asks the operating system for what it needs: CPU time, memory, files, network access.

Examples: Windows, macOS, Linux, Android and iOS.

## 2. Real-Life Example

Think of a hotel manager.

Guests (programs) do not walk into the kitchen or open other guests' rooms. They ask the front desk. The manager decides who gets which room (memory), who is served first (CPU time) and who may enter which areas (permissions).

Without a manager, guests would fight over rooms. Without an operating system, programs would overwrite each other's memory and crash the computer.

## 3. Why Do We Need It?

Before operating systems, each program had to control the hardware itself. Every program needed its own code for the disk, the screen and the keyboard. Only one program could run at a time.

The operating system solves this:

- It hides hardware details. A program says "save this file" and the OS handles the disk.
- It lets many programs run at the same time safely.
- It keeps users and programs separated, so one cannot read another's data.

## 4. How Does It Work?

1. You press the power button. Firmware on the motherboard (UEFI or BIOS) starts.
2. The firmware loads the **bootloader**, which loads the **kernel**.
3. The kernel takes control of the CPU, RAM, disks and network.
4. The kernel starts the first program (on most Linux systems it is called `systemd`). That program starts everything else: networking, logins, services.
5. You log in and run programs. Each program asks the kernel for resources through **system calls**.

```mermaid
flowchart TB
    U[You] --> A[Applications<br/>browser, database, web server]
    A -->|system calls| K[Kernel]
    K --> H[Hardware<br/>CPU, RAM, disk, network]
```

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| Kernel | The core of the OS. It talks to the hardware directly. |
| System call | A request from a program to the kernel, like "open this file". |
| Shell | A program that reads the commands you type and runs them. On Linux it is usually `bash`. |
| Distribution (distro) | A complete Linux OS: the Linux kernel plus tools and a package manager. Ubuntu, Debian, Red Hat Enterprise Linux and Amazon Linux are distros. |
| GUI | Graphical User Interface: windows, icons and a mouse. |
| CLI | Command-Line Interface: you type text commands. |

## 6. Technical Explanation

- **Linux** is a kernel first released by Linus Torvalds in 1991. It is open source, so anyone can read and change the code.
- Most cloud servers run Linux because it is free to license, small, stable and easy to control remotely without a screen.
- Servers usually have **no GUI**. Engineers manage them through the command line over the network (Day 13, SSH).
- Windows Server is also common in the cloud, especially for .NET and Active Directory workloads.
- **WSL 2** (Windows Subsystem for Linux) runs a real Linux kernel inside a small, lightweight virtual machine on Windows.

## 7. Practical Example

A video streaming company runs 2,000 servers. With Windows Server licences, every server adds licence cost. With Ubuntu or Amazon Linux, the OS itself costs nothing extra, and the same automation scripts work on every machine. This is a common reason companies choose Linux for large fleets.

## 8. Commands and Code

First, get a Linux terminal. Follow the [Study Guide](../STUDY-GUIDE.md#getting-a-linux-terminal). On Windows:

```powershell
# Run in PowerShell as administrator. Restart when asked.
wsl --install -d Ubuntu
```

Then open the Ubuntu terminal and run:

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

# Which kernel and CPU type?
uname -srm

# Which Linux distribution?
head -3 /etc/os-release

# Who am I logged in as?
whoami
```

## 9. Expected Output

```text
Linux 6.18.58.1-microsoft-standard-WSL2 x86_64
PRETTY_NAME="Ubuntu 22.04.5 LTS"
NAME="Ubuntu"
VERSION_ID="22.04"
alex
```

- `Linux 6.18...`: the kernel name and version. On WSL the version contains `microsoft-standard-WSL2`.
- `Ubuntu 22.04.5 LTS`: the distribution. **LTS** means Long-Term Support: security updates for at least 5 years.
- `alex`: your username. Yours will differ.

## 10. Real-World Application

- Cloud providers offer ready-made OS images: Ubuntu, Debian, Amazon Linux, Red Hat, Windows Server and more. You pick one when you create a server.
- Engineers pick LTS versions for servers, because they get security fixes for years without big changes.
- Containers (Day 46) share the host's Linux kernel. That is one reason Linux knowledge matters even when you never log in to a server.

## 11. Common Mistakes

- **Thinking "Linux" means one product.** Linux is a kernel. Ubuntu, Debian and Amazon Linux are different distributions with different tools.
- **Using a non-LTS release on a server.** Non-LTS Ubuntu releases get updates for only 9 months.
- **Forgetting your WSL password.** You need it for `sudo` (Day 11). Write it down somewhere safe.

## 12. Security and Best Practices

- Keep the OS updated. Most attacks use known bugs that already have fixes.
- Use supported versions only. An OS past end-of-life gets no security fixes.
- On Ubuntu, update with `sudo apt update && sudo apt upgrade` (explained on Day 3 and Day 11).

## 13. Hands-on Exercise

1. Install Ubuntu (WSL, Multipass or Cloud Shell).
2. Run the three commands above. Save the output in your learning log.
3. Find the end-of-support date of your Ubuntu version on the [Ubuntu release cycle page](https://ubuntu.com/about/release-cycle).

## 14. Knowledge Check

1. What does an operating system do, in one sentence?
2. What is the kernel?
3. Give two reasons most cloud servers run Linux.
4. What does LTS mean, and why does it matter for servers?
5. Is Ubuntu the same thing as Linux? Explain.

<details>
<summary>Answers</summary>

1. It manages the hardware and lets programs share it safely.
2. The core part of the OS that controls the hardware and answers requests (system calls) from programs.
3. No licence cost, stable, small, and easy to manage remotely and automate. (Any two.)
4. Long-Term Support. The version gets security updates for years, so servers stay safe without major upgrades.
5. No. Linux is the kernel. Ubuntu is a distribution built on the Linux kernel plus many tools.

</details>

## 15. Summary

- The OS manages hardware and shares it between programs.
- The kernel is the core. The shell is how you talk to it with commands.
- Most cloud servers run a Linux distribution, usually an LTS release.
- You now have a Linux terminal for the rest of the course.

## 16. Further Learning

- [Install WSL (Microsoft)](https://learn.microsoft.com/windows/wsl/install)
- [Ubuntu release cycle](https://ubuntu.com/about/release-cycle)
- [The Linux Kernel documentation](https://docs.kernel.org/)
- Next: [Day 3: The Command Line](day-03-command-line.md)
