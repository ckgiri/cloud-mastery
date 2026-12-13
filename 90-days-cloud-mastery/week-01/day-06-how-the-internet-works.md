# How Does the Internet Work?

> **Day:** 6 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 5](day-05-servers-and-client-server.md) · **Next:** [Day 7: IP Addresses](day-07-ip-addresses.md)

## Learning Objectives

After this lesson you will be able to:

- Explain the internet as a network of networks.
- Describe packets, routers and ISPs.
- Follow what happens when you open a website, step by step.
- Use `ping` and `tracepath` to test a network path.

## 1. Simple Explanation

A **network** is two or more computers connected so they can send data to each other.

The **internet** is millions of networks connected together: home networks, company networks, mobile networks and cloud networks.

Data does not travel as one big piece. It is cut into small pieces called **packets**. Each packet carries the address of where it is going. Devices called **routers** pass packets along, hop by hop, until they arrive.

## 2. Real-Life Example

Imagine sending a 300-page book by post, but each envelope can hold only 10 pages.

1. You split the book into 30 numbered envelopes, all with the same destination address.
2. Each envelope goes through several sorting offices. Some may take different routes.
3. At the destination, someone puts the pages back in order using the numbers.
4. If an envelope is lost, they ask you to send that one again.

Packets, routers and reassembly work the same way.

## 3. Why Do We Need It?

- Small packets share the network fairly. One huge download does not block everyone else.
- If one link breaks, routers send packets another way. No single cable failure stops the internet.
- Every cloud service is reached over the internet or over private networks built the same way.

## 4. How Does It Work?

What happens when you type `example.com` in a browser:

```mermaid
sequenceDiagram
    participant B as Your browser
    participant D as DNS resolver
    participant R as Routers (ISP and internet)
    participant S as example.com server
    B->>D: What is the IP address of example.com?
    D-->>B: 104.20.23.154
    B->>R: Packets to 104.20.23.154
    R->>S: Forwarded hop by hop
    S-->>R: Response packets
    R-->>B: Forwarded back
    B->>B: Reassemble and show the page
```

1. **DNS lookup** (Day 8): the browser turns the name into an IP address.
2. **Connection** (Day 10): the browser opens a TCP connection to the server.
3. **Encryption** (Day 9): for HTTPS, browser and server agree on encryption keys.
4. **Request and response**: the browser asks for the page. The server sends it back in packets.
5. **Routing**: each router reads the destination and sends the packet one hop closer.

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| Packet | A small piece of data with source and destination addresses. |
| Router | A device that forwards packets between networks. Your home Wi-Fi box is a router. |
| ISP | Internet Service Provider: the company that connects you to the internet. |
| Hop | One step from one router to the next. |
| Latency | How long a packet takes to travel. Measured in milliseconds (ms). |
| Bandwidth | How much data a link can carry per second, such as 100 Mbps. |
| Protocol | An agreed set of rules for communicating, such as IP, TCP or HTTP. |

## 6. Technical Explanation

Networking is described in **layers**. Each layer has one job and uses the layer below it. The simple **TCP/IP model** has four:

| Layer | Job | Examples |
| --- | --- | --- |
| Application | What the program wants to say | HTTP, DNS, SSH |
| Transport | Reliable delivery between programs, using ports | TCP, UDP |
| Internet | Addressing and routing between networks | IP |
| Link | Moving bits over one physical link | Ethernet, Wi-Fi |

You will also see the 7-layer **OSI model** in books and interviews. It splits the same ideas into more layers. "Layer 4" means transport. "Layer 7" means application. Load balancers (Day 79) are often described this way.

- Big networks connect at **Internet Exchange Points** and through private links. The routing protocol between them is **BGP** (Border Gateway Protocol).
- Cloud providers run their own global fibre networks. Traffic between their regions often stays on those networks.

## 7. Practical Example

A user in Mumbai opens a shop hosted in a data centre in Virginia, USA. Light in fibre needs time to cover that distance, so each round trip takes roughly 200 ms or more. A page that needs 10 round trips feels slow.

Fixes you will learn later: host the shop in a closer region (Day 19), or cache content near users with a CDN (Content Delivery Network).

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

# Send 3 test packets and measure the round trip
ping -c 3 example.com

# Show each router hop on the way (-n: numbers only, -m 8: max 8 hops)
tracepath -n -m 8 example.com

# Optional: a live view combining ping and traceroute
# sudo apt install mtr-tiny
# mtr example.com
```

On Windows PowerShell the equivalents are `ping example.com` and `tracert example.com`.

## 9. Expected Output

```text
--- example.com ping statistics ---
3 packets transmitted, 3 received, 0% packet loss, time 2005ms
rtt min/avg/max/mdev = 26.942/32.969/37.032/4.347 ms
```

- `0% packet loss`: every packet came back.
- `avg 32.969 ms`: the average round trip.

```text
 1?: [LOCALHOST]                      pmtu 1450
 1:  172.24.192.1                                          0.598ms
 2:  172.20.10.1                                           4.063ms
 3:  no reply
 4:  192.168.116.18                                       62.443ms
```

- Each line is one hop. Times usually grow with each hop.
- `no reply` is normal. Many routers are configured not to answer these tests. It does not mean the path is broken.

## 10. Real-World Application

- Engineers use `ping` and `tracepath` (or `mtr`) as first checks when "the site is down".
- Cloud architects choose regions close to users to cut latency.
- Network diagrams for cloud systems (Day 25) use the same ideas: networks, routers and routes.

## 11. Common Mistakes

- **"Ping fails, so the server is down."** Many servers and cloud firewalls block ping. Test the real service (for example with `curl`) before deciding.
- **Confusing bandwidth and latency.** A fat pipe (high bandwidth) can still be far away (high latency).
- **Thinking data takes one fixed path.** Routes change all the time.

## 12. Security and Best Practices

- Anything sent without encryption can be read by routers along the way. Always use encrypted protocols (HTTPS, SSH).
- Public Wi-Fi networks are untrusted. Use HTTPS and a VPN on them.
- Do not run network scans against systems you do not own. It can be illegal.

## 13. Hands-on Exercise

1. Ping three websites hosted in different countries. Compare the average times.
2. Run `tracepath -n` to one of them. Count the hops.
3. Write the six steps of "opening a website" in your own words.

## 14. Knowledge Check

1. What is a packet?
2. What does a router do?
3. What is the difference between latency and bandwidth?
4. Which layer handles addresses and routing in the TCP/IP model?
5. A server does not answer ping. Is it definitely down?

<details>
<summary>Answers</summary>

1. A small piece of data with a source and destination address.
2. It forwards packets between networks, one hop closer to the destination.
3. Latency is travel time. Bandwidth is how much data per second a link can carry.
4. The internet layer (IP).
5. No. Many servers block ping. Test the actual service.

</details>

## 15. Summary

- The internet is a network of networks.
- Data travels in packets, forwarded by routers hop by hop.
- Opening a website involves DNS, a connection, encryption and a request.
- `ping` measures round trips. `tracepath` shows the path.

## 16. Further Learning

- [MDN: How does the Internet work?](https://developer.mozilla.org/en-US/docs/Learn_web_development/Howto/Web_mechanics/How_does_the_Internet_work)
- [Cloudflare: What is BGP?](https://www.cloudflare.com/learning/security/glossary/what-is-bgp/)
- Next: [Day 7: IP Addresses](day-07-ip-addresses.md)
