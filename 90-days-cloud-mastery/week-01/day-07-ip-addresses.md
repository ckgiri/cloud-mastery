# What Is an IP Address?

> **Day:** 7 of 90 · **Time:** 90 minutes · **Level:** Beginner
> **Previous:** [Day 6](day-06-how-the-internet-works.md) · **Next:** [Day 8: DNS](../week-02/day-08-dns.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what an IP address is.
- Tell public from private addresses, and IPv4 from IPv6.
- Read CIDR notation such as `10.0.0.0/16` and count its addresses.
- Find your own private and public IP addresses.

## 1. Simple Explanation

An **IP address** is the address of a device on a network. Packets use it to find their destination, just like a letter uses a postal address.

An IPv4 address looks like `192.168.1.10`: four numbers from 0 to 255, separated by dots.

## 2. Real-Life Example

Think of a large office building.

- The building has one **street address** that the outside world uses. That is the **public IP**.
- Inside, every desk has an **extension number** like 204 or 315. Those numbers only work inside the building. That is a **private IP**.
- Many buildings can each have a desk 204. Private addresses repeat across networks too.
- The reception desk passes calls between the street and the extensions. Your router does the same job with **NAT**.

## 3. Why Do We Need It?

- Every device that sends or receives data needs an address.
- IPv4 has only about 4.3 billion addresses. There are far more devices than that. Private addresses and NAT let many devices share one public address. IPv6 solves the shortage properly.
- In the cloud you design address ranges for your networks (Day 25). Wrong choices cause overlaps that are painful to fix later.

## 4. How Does It Work?

1. Your laptop joins Wi-Fi. The router gives it a private address, such as `192.168.1.23`. This is done by **DHCP** (Dynamic Host Configuration Protocol).
2. You open a website. Your laptop sends packets from `192.168.1.23`.
3. The router replaces the private source address with its public address (**NAT**, Network Address Translation) and remembers the swap.
4. The website replies to the public address.
5. The router uses its memory of the swap to send the reply back to `192.168.1.23`.

```mermaid
flowchart LR
    L["Laptop<br/>192.168.1.23 (private)"] --> R["Home router<br/>NAT"]
    P["Phone<br/>192.168.1.24 (private)"] --> R
    R -->|"106.192.196.151 (public)"| I((Internet))
    I --> W["Website<br/>104.20.23.154"]
```

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| IPv4 | 32-bit address, like `203.0.113.10`. About 4.3 billion possible. |
| IPv6 | 128-bit address, like `2606:4700:90c5::1`. Enough for every device. |
| Public IP | Reachable on the internet. Unique worldwide. |
| Private IP | Only valid inside a private network. Reused everywhere. |
| NAT | Rewrites private addresses to a public one at the network edge. |
| DHCP | Hands out IP addresses to devices automatically. |
| CIDR | A way to write an address range, like `10.0.0.0/16`. |
| Subnet | A smaller range cut out of a bigger network. |
| Gateway | The router a device sends traffic to when the destination is outside its network. |

Private IPv4 ranges (defined in RFC 1918):

| Range | CIDR | Typical use |
| --- | --- | --- |
| 10.0.0.0 to 10.255.255.255 | `10.0.0.0/8` | Companies and cloud networks |
| 172.16.0.0 to 172.31.255.255 | `172.16.0.0/12` | Companies, Docker, WSL |
| 192.168.0.0 to 192.168.255.255 | `192.168.0.0/16` | Home routers |

Special addresses: `127.0.0.1` is localhost. `169.254.x.x` usually means DHCP failed (though clouds also use `169.254.169.254` for an internal metadata service).

## 6. Technical Explanation

### CIDR and subnets

An IPv4 address is 32 bits. In CIDR notation, the number after `/` says how many bits are fixed (the **network part**). The rest can change (the **host part**).

- `/24` fixes 24 bits and leaves 8 bits: 2⁸ = 256 addresses.
- `/16` leaves 16 bits: 2¹⁶ = 65,536 addresses.
- Smaller number after the slash = bigger range.

| CIDR | Addresses | Example |
| --- | --- | --- |
| `/32` | 1 | One single host |
| `/28` | 16 | Very small subnet |
| `/24` | 256 | `10.0.1.0` to `10.0.1.255` |
| `/16` | 65,536 | A whole cloud network (VPC) |

In a normal subnet, the first address is the network address and the last is the broadcast address, so they are not given to hosts. Cloud providers reserve a few more. AWS reserves 5 addresses in every subnet, so a `/24` gives you 251 usable addresses.

### IPv6

IPv6 addresses are written in 8 groups of hexadecimal digits. Leading zeros can be dropped, and one run of zero groups can be written as `::`. Addresses starting with `fe80::` are **link-local**: they only work on the local network segment. Most cloud providers support IPv6, but details differ by provider and service.

## 7. Practical Example

A company plans two cloud networks that will later be connected:

- Production: `10.0.0.0/16`
- Development: `10.0.0.0/16`

They overlap. When the company tries to connect them, routers cannot tell which `10.0.1.5` is meant. The fix is to plan different ranges from the start, such as `10.0.0.0/16` and `10.1.0.0/16`.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

# My private IPv4 address on the main interface
ip -4 addr show eth0 | grep inet

# My default gateway
ip route | head -2

# My public IP, as the internet sees it
curl -s https://ifconfig.me; echo

# CIDR math with Python's built-in ipaddress module
python3 -c '
import ipaddress as i
n = i.ip_network("10.0.0.0/16")
print(n.num_addresses, n.netmask)
print(i.ip_address("192.168.1.5").is_private, i.ip_address("8.8.8.8").is_private)
s = i.ip_network("10.0.1.0/24")
print(next(s.hosts()), s.broadcast_address)
'
```

On WSL the interface is usually `eth0`. On other machines use `ip addr` to see all interface names.

## 9. Expected Output

```text
    inet 172.24.204.68/20 brd 172.24.207.255 scope global eth0
default via 172.24.192.1 dev eth0 proto kernel onlink
172.24.192.0/20 dev eth0 proto kernel scope link src 172.24.204.68
106.192.196.151
65536 255.255.0.0
True False
10.0.1.1 10.0.1.255
```

- `172.24.204.68/20`: a private address (in `172.16.0.0/12`) on a `/20` network.
- `default via 172.24.192.1`: the gateway for all other traffic.
- `106.192.196.151`: the public address. It belongs to your ISP's router, not your laptop.
- A `/16` holds 65,536 addresses. Its netmask is `255.255.0.0`.
- `192.168.1.5` is private. `8.8.8.8` (Google's public DNS) is not.

## 10. Real-World Application

- Every cloud network (VPC) starts with a CIDR range you choose.
- Firewall rules allow or block traffic by IP range, for example "allow SSH only from `203.0.113.0/24`".
- Databases normally get only private IPs, so they cannot be reached from the internet.

## 11. Common Mistakes

- **Overlapping ranges** between networks that must connect later.
- **Thinking your laptop has a public IP.** It usually has a private one behind NAT.
- **Choosing a tiny cloud network.** A `/28` fills up fast. Start with `/16` for a VPC and `/24` for subnets, unless you have a reason not to.
- **Confusing `/24` with "24 addresses".** It means 24 fixed bits, which gives 256 addresses.

## 12. Security and Best Practices

- Keep databases and internal services on private IPs only.
- Never open management ports (SSH, database ports) to `0.0.0.0/0`, which means "the whole internet".
- Public IPs in documentation should use the ranges reserved for examples: `192.0.2.0/24`, `198.51.100.0/24`, `203.0.113.0/24`.

## 13. Hands-on Exercise

1. Find your private IP, gateway and public IP.
2. Using Python's `ipaddress` module, find how many addresses are in `10.0.0.0/20` and `172.16.0.0/12`.
3. Split `10.0.0.0/16` into `/24` subnets. Write the first three. (Hint: `list(i.ip_network("10.0.0.0/16").subnets(new_prefix=24))[:3]`.)
4. Decide which of these are private: `10.5.5.5`, `172.32.0.1`, `192.168.0.1`, `100.64.0.1`, `8.8.4.4`.

## 14. Knowledge Check

1. What is the difference between a public and a private IP address?
2. How many addresses does a `/24` contain?
3. What does NAT do?
4. Why must two cloud networks that will be connected use different ranges?
5. What does `0.0.0.0/0` mean in a firewall rule?

<details>
<summary>Answers</summary>

1. A public IP is unique and reachable on the internet. A private IP only works inside a private network and is reused in many networks.
2. 256 addresses.
3. It rewrites private source addresses to a public address and tracks replies so they reach the right device.
4. Routers cannot tell which network an overlapping address belongs to.
5. Every IPv4 address, meaning the whole internet.

</details>

Exercise 4 answer: `10.5.5.5` and `192.168.0.1` are private. `172.32.0.1` is just outside `172.16.0.0/12`. `100.64.0.1` is "carrier-grade NAT" space (RFC 6598), used inside ISP networks, and is not one of the RFC 1918 ranges. `8.8.4.4` is public.

## 15. Summary

- An IP address identifies a device on a network.
- Private ranges are `10.0.0.0/8`, `172.16.0.0/12` and `192.168.0.0/16`.
- NAT lets many private devices share one public IP.
- CIDR `/N` fixes N bits. Smaller N means a bigger range.
- Plan cloud address ranges so they never overlap.

## 16. Further Learning

- [RFC 1918: Address Allocation for Private Internets](https://datatracker.ietf.org/doc/html/rfc1918)
- [AWS: Subnet CIDR blocks and reserved addresses](https://docs.aws.amazon.com/vpc/latest/userguide/subnet-sizing.html)
- [Python `ipaddress` module](https://docs.python.org/3/library/ipaddress.html)
- Next: [Day 8: DNS](../week-02/day-08-dns.md)
