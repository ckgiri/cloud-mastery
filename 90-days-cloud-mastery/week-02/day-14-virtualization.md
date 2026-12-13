# What Is Virtualization?

> **Day:** 14 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Previous:** [Day 13](day-13-ssh.md) · **Next:** [Day 15: Bash Scripting Basics](../week-03/day-15-bash-scripting-basics.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what a virtual machine (VM) is.
- Explain what a hypervisor does, and the two types of hypervisor.
- Explain why virtualization made cloud computing possible.
- Check whether your own Linux environment is virtualized.

## 1. Simple Explanation

**Virtualization** lets one physical computer act like many separate computers.

Each pretend computer is a **virtual machine (VM)**. It has its own operating system, its own memory and its own disk. Programs inside it believe it is a real computer.

The software that creates and runs VMs is called a **hypervisor**.

## 2. Real-Life Example

Think of a large house divided into flats.

- The building (the physical server) has one foundation, one water supply and one electricity connection.
- Each flat (VM) has its own front door, its own kitchen and its own lock. Neighbours cannot walk in.
- The building manager (the hypervisor) decides how much space, water and power each flat gets.

The analogy is not perfect: a hypervisor can resize a VM or move it to another building while it runs, which no real flat can do.

## 3. Why Do We Need It?

Before virtualization, companies ran one application per physical server, to keep applications apart. Most servers sat around 5 to 15% busy. That wasted money, power and space.

Virtualization solves this:

- **Better use of hardware.** Many VMs share one powerful machine.
- **Isolation.** A crash or a hack in one VM does not directly affect the others.
- **Speed.** A new VM takes minutes to create. A new physical server takes weeks to buy and install.
- **The cloud itself.** When you "create a server" on AWS, Google Cloud or Azure, you usually get a VM on the provider's hardware.

## 4. How Does It Work?

```mermaid
flowchart TB
    subgraph Physical server
        HW[Hardware: CPUs, RAM, disks, network]
        HV[Hypervisor]
        HW --- HV
        HV --> VM1[VM 1<br/>Ubuntu + web server]
        HV --> VM2[VM 2<br/>Windows Server + database]
        HV --> VM3[VM 3<br/>Debian + cache]
    end
```

1. The hypervisor runs directly on the hardware or on top of an OS.
2. It gives each VM a share of CPU time, a slice of RAM and virtual disks (usually large files or network storage).
3. Each VM boots its own operating system, called the **guest OS**.
4. Modern CPUs include special features (Intel VT-x, AMD-V) that let guest systems run almost as fast as on real hardware.

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| Host | The physical machine (or its OS) that runs the VMs. |
| Guest | An operating system running inside a VM. |
| Hypervisor | Software that creates, runs and isolates VMs. |
| Type 1 hypervisor | Runs directly on hardware. Examples: KVM, VMware ESXi, Microsoft Hyper-V, Xen. Used in data centres and clouds. |
| Type 2 hypervisor | Runs as an app on a normal OS. Examples: VirtualBox, VMware Workstation. Used on laptops. |
| Image | A saved disk template used to create new VMs, such as "Ubuntu 24.04". |
| Snapshot | A saved copy of a VM's disk at one moment, for quick rollback. |

## 6. Technical Explanation

- Clouds use Type 1 hypervisors. AWS's current instances run on the **Nitro** system, based on KVM. Google Compute Engine uses KVM. Azure uses Hyper-V.
- **Overcommitment**: a host can promise its VMs more total vCPUs than it has physical cores, because VMs are rarely all busy at once. Providers manage this carefully. Some instance types (such as burstable types) share CPU more openly than others.
- **Noisy neighbours**: a busy VM can slow others sharing the same host. Dedicated hosts or instance types avoid this at higher cost.
- **Live migration**: some hypervisors can move a running VM to another host with almost no pause, for example during hardware maintenance.
- **Containers** (Day 46) are a lighter form of isolation. Containers share the host's kernel. VMs each have their own kernel. Clouds often run containers inside VMs, getting both.

## 7. Practical Example

A small company owns 10 physical servers, each running one application at about 10% CPU.

They move all 10 applications into VMs on 2 powerful hosts. Hardware, electricity and rack space fall sharply. Each application is still isolated in its own VM. When an application needs more RAM, they change a setting and restart the VM, with no screwdriver needed.

The cloud takes this one step further: the company owns no hosts at all and rents VMs by the second or hour.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

# Am I inside a VM? Prints the virtualization type, or "none".
systemd-detect-virt

# Does the CPU report virtualization support or a hypervisor?
lscpu | grep -E "Virtualization|Hypervisor"
```

On Windows PowerShell:

```powershell
# True if a hypervisor (such as Hyper-V, used by WSL 2) is running
(Get-CimInstance Win32_ComputerSystem).HypervisorPresent
```

## 9. Expected Output

```text
wsl
Virtualization:                          VT-x
Hypervisor vendor:                       Microsoft
Virtualization type:                     full
```

```text
True
```

- `wsl`: you are inside WSL 2, which runs in a lightweight VM on Hyper-V.
- `Hypervisor vendor: Microsoft`: the hypervisor is Microsoft's.
- On a cloud server you might see `kvm`, `amazon` or `microsoft`. On a laptop running Linux directly you see `none`.

## 10. Real-World Application

- Every "create instance" or "create VM" button in a cloud console makes a VM.
- Engineers choose instance types (vCPU and RAM) and images (operating systems) for each VM.
- Snapshots and images are used for backups and for building identical servers quickly.
- Understanding shared hardware explains why performance can vary and why dedicated options exist.

## 11. Common Mistakes

- **Thinking a VM is "not a real server".** To the software inside, it is a real server. It needs patching, monitoring and security like any other.
- **Treating snapshots as backups.** A snapshot may live on the same storage system as the VM. Real backups are stored separately (Day 73).
- **Confusing VMs and containers.** A VM has its own kernel. A container shares the host's kernel.

## 12. Security and Best Practices

- Isolation between VMs is strong but not perfect. Highly regulated workloads may need dedicated hosts.
- Patch the guest OS. The cloud provider patches the hypervisor. You patch what runs inside your VM. This split is the shared responsibility model (Day 21).
- Delete unused images and snapshots. They can hold old data, and they cost money.

## 13. Hands-on Exercise

1. Run `systemd-detect-virt` on every Linux system you can reach.
2. Look at the AWS, Google Cloud or Azure page about their virtualization (links below). Write down which hypervisor each one uses.
3. Optional: install VirtualBox or Multipass and create an Ubuntu VM. Compare `free -h` inside the VM with your host.

## 14. Knowledge Check

1. What is a hypervisor?
2. What is the difference between a Type 1 and a Type 2 hypervisor?
3. Give two reasons virtualization saves money.
4. What does a VM have that a container does not?
5. Who patches the guest OS of a cloud VM: you or the provider?

<details>
<summary>Answers</summary>

1. Software that creates and runs virtual machines and keeps them isolated.
2. Type 1 runs directly on hardware (data centres, clouds). Type 2 runs as an app on a normal OS (laptops).
3. Higher hardware use (many VMs per server), and less spending on power, space and new hardware. Faster setup also saves staff time.
4. Its own operating system kernel.
5. You do. The provider patches the hardware and hypervisor.

</details>

## 15. Summary

- Virtualization runs many isolated VMs on one physical machine.
- The hypervisor shares CPU, RAM, disk and network between VMs.
- Clouds use Type 1 hypervisors such as KVM, Nitro and Hyper-V.
- A cloud server is usually a VM. You are responsible for what runs inside it.

## 16. Further Learning

- [AWS Nitro System](https://aws.amazon.com/ec2/nitro/)
- [Red Hat: What is KVM?](https://www.redhat.com/en/topics/virtualization/what-is-KVM)
- [Microsoft: Hyper-V overview](https://learn.microsoft.com/windows-server/virtualization/hyper-v/overview)
- Next: [Day 15: Bash Scripting Basics](../week-03/day-15-bash-scripting-basics.md)
