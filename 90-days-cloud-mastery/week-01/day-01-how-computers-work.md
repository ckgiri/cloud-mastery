# What Is a Computer, and How Does It Work?

> **Day:** 1 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Next:** [Day 2: Operating Systems](day-02-operating-systems.md)

## Learning Objectives

After this lesson you will be able to:

- Name the three parts every computer needs: CPU, RAM and storage.
- Explain what each part does with an everyday example.
- Check the CPU, RAM and storage of your own computer.
- Explain why cloud providers sell computers by "vCPU", "GB of memory" and "GB of disk".

## 1. Simple Explanation

A computer is a machine that follows instructions very fast.

Every computer, from a phone to a giant cloud server, has three main parts:

- **CPU** (Central Processing Unit). The part that does the work. It runs instructions one after another, billions of times per second.
- **RAM** (Random Access Memory). Short-term memory. It holds what the computer is working on right now. It is fast, but it is emptied when the power goes off.
- **Storage** (a disk: SSD or hard drive). Long-term memory. It keeps your files, photos and programs, even when the power is off. It is slower than RAM.

## 2. Real-Life Example

Think of a chef cooking in a small restaurant.

- The **chef** is the CPU. The chef does the actual cooking.
- The **kitchen counter** is RAM. Ingredients for the dishes being cooked right now sit there, within easy reach. The counter is small and gets cleared at closing time.
- The **storeroom** is storage. It holds everything, including ingredients not needed today. Walking there takes longer.

A bigger counter (more RAM) means the chef can work on more dishes at once. A faster chef (faster CPU) finishes each dish sooner. A bigger storeroom (more storage) holds more supplies.

The analogy has a limit: a real CPU has several "chefs" called **cores**, which work at the same time.

## 3. Why Do We Need to Know This?

Every cloud service is a computer somewhere. When you create a cloud server, you choose:

- How many CPUs (called **vCPUs**, "virtual CPUs").
- How much RAM.
- How much storage.

You pay for each one. If you pick too little, your application is slow or crashes. If you pick too much, you waste money. Knowing what each part does helps you choose well.

## 4. How Does It Work?

When you open a photo:

1. The photo file sits on **storage**.
2. The computer copies the file into **RAM**, because RAM is much faster to read.
3. The **CPU** reads the data from RAM and runs the instructions that draw the photo on the screen.
4. When you close the photo, RAM is freed for something else. The file stays safe on storage.

```mermaid
flowchart LR
    S[Storage<br/>keeps files long-term] -->|load| R[RAM<br/>holds current work]
    R -->|read and write| C[CPU<br/>runs instructions]
    C -->|results| R
    R -->|save| S
```

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| CPU | The processor. It runs instructions. |
| Core | One independent worker inside the CPU. A 4-core CPU can do 4 things at the same moment. |
| Clock speed (GHz) | How many cycles the CPU runs per second. 2 GHz is 2 billion cycles per second. |
| RAM | Fast, temporary memory. Measured in GB (gigabytes). |
| Storage | Slower, permanent memory: SSD (solid-state drive, no moving parts) or HDD (hard disk drive, spinning disk). |
| Motherboard | The main circuit board that connects all the parts. |
| Network card | The part that connects the computer to a network. |

## 6. Technical Explanation

- The CPU only works with data in RAM (and in its own tiny, very fast memory called **cache**). It cannot work directly on files stored on disk.
- Reading from RAM takes around 100 nanoseconds. Reading from a fast SSD takes around 100 microseconds, about 1,000 times longer. This gap is why RAM size matters for performance.
- When RAM is full, the operating system moves some data to a special area on disk called **swap**. Swap keeps the computer running but makes it much slower.
- In the cloud, a **vCPU** is usually one hardware thread of a physical CPU core, shared through virtualization (Day 14). The exact meaning differs by provider, so always read the provider's documentation.

## 7. Practical Example

An online shop runs on a server with 2 vCPUs and 4 GB RAM. During a sale, traffic triples.

- CPU usage reaches 100%. Pages take 5 seconds to load because the CPU cannot keep up.
- RAM fills up. The server starts using swap and gets even slower.

The engineer moves the shop to a server with 4 vCPUs and 8 GB RAM. Pages load in under a second again. Later in the course (Day 79) you will learn a better approach: adding more servers in place of one bigger server.

## 8. Commands and Code

Open a terminal. On Windows, use the Ubuntu terminal from the [Study Guide](../STUDY-GUIDE.md). You will learn the command line properly on Day 3. For now, type each line and press Enter.

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

# How many CPU cores can I use?
nproc

# Details about the CPU
lscpu | grep -E "^(Architecture|CPU\(s\)|Model name)"

# How much RAM do I have, in human-readable units?
free -h

# How much storage does the main disk have?
df -h /
```

## 9. Expected Output

Your numbers will differ. That is normal.

```text
4
Architecture:                            x86_64
CPU(s):                                  4
Model name:                              Intel(R) Core(TM) i3-10110U CPU @ 2.10GHz
               total        used        free      shared  buff/cache   available
Mem:           3.7Gi       695Mi       1.7Gi       6.0Mi       1.4Gi       2.9Gi
Swap:          1.0Gi          0B       1.0Gi
Filesystem      Size  Used Avail Use% Mounted on
/dev/sdd       1007G   22G  935G   3% /
```

How to read it:

- `4`: four CPU threads are available.
- `x86_64`: the CPU type. Many cloud servers also use `aarch64` (ARM), which is often cheaper.
- `Mem: total 3.7Gi`: total RAM. Look at `available`, not `free`. Linux uses spare RAM as a file cache and gives it back when programs need it.
- `Swap: 0B used`: good. Heavy swap use means you need more RAM.
- `df`: the disk is 1007 GB, with 3% used.

## 10. Real-World Application

Engineers check these numbers every day:

- **Choosing a server size.** AWS calls them "instance types", for example `t3.micro` (2 vCPU, 1 GiB RAM).
- **Troubleshooting.** A slow server is usually short of CPU, RAM, disk space or disk speed. The commands above are the first checks.
- **Monitoring.** Tools like Prometheus (Day 68) collect these same numbers every few seconds and alert when they get too high.

## 11. Common Mistakes

- **Confusing RAM with storage.** "My laptop has 512 GB of memory" usually means storage. RAM is typically 8 to 32 GB.
- **Reading `free` instead of `available`.** Low "free" RAM on Linux is normal. "Available" is what matters.
- **Assuming more CPU always helps.** If the bottleneck is RAM or disk, a faster CPU changes nothing. Measure first.

## 12. Security and Best Practices

- RAM is cleared when power is lost, but data on storage stays. Old disks must be wiped or encrypted before they are thrown away. Cloud providers handle this for their hardware. You handle it for your own laptop.
- Encrypting storage (BitLocker on Windows, FileVault on macOS, LUKS on Linux) protects your files if the device is stolen.

## 13. Hands-on Exercise

1. Run the four commands above and write down your CPU count, total RAM and disk size.
2. Open a few heavy programs (a browser with many tabs). Run `free -h` again. What changed?
3. Search the AWS EC2 instance types page for `t3.micro` and `t3.large`. Write down their vCPU and RAM. Which one is closest to your computer?

## 14. Knowledge Check

1. What are the three main parts of every computer?
2. Which part keeps data when the power is off?
3. Why does the computer copy a file from storage into RAM before using it?
4. On Linux, which column of `free -h` shows how much RAM programs can still use?
5. What is a vCPU?

<details>
<summary>Answers</summary>

1. CPU, RAM and storage.
2. Storage (SSD or hard drive). RAM loses its data.
3. RAM is much faster than storage, and the CPU works with data in memory.
4. The `available` column.
5. A virtual CPU. In the cloud it is usually one hardware thread of a physical core, shared through virtualization.

</details>

## 15. Summary

- The CPU runs instructions. RAM holds current work. Storage keeps data long-term.
- RAM is fast and temporary. Storage is slower and permanent.
- Cloud servers are sold by vCPU, RAM and storage, so these words matter from day one.
- `nproc`, `lscpu`, `free -h` and `df -h` show the resources of a Linux machine.

## 16. Further Learning

- [Amazon EC2 instance types](https://aws.amazon.com/ec2/instance-types/)
- [Linux `free` manual page](https://man7.org/linux/man-pages/man1/free.1.html)
- Next: [Day 2: Operating Systems](day-02-operating-systems.md)
