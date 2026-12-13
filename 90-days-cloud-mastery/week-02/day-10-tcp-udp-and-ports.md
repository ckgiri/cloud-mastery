# What Are TCP, UDP and Ports?

> **Day:** 10 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Previous:** [Day 9](day-09-http-and-https.md) · **Next:** [Day 11: Users, Groups and Permissions](day-11-users-groups-and-permissions.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what a port is.
- Compare TCP and UDP and say when each is used.
- Name the common ports every cloud engineer meets.
- See which ports are open on a machine and test a remote port.

## 1. Simple Explanation

An IP address finds the **computer**. A **port** finds the **program** on that computer.

A port is a number from 0 to 65535. A web server usually listens on port 443. An SSH server listens on port 22. One machine can run both because they use different ports.

**TCP** and **UDP** are two ways of sending data between programs:

- **TCP** is careful. It checks that every piece arrives, in order. If a piece is lost, it sends it again.
- **UDP** is fast and simple. It sends pieces and does not check. Lost pieces stay lost.

## 2. Real-Life Example

An apartment building has one street address (the IP) and many flat numbers (the ports). A parcel needs both to reach the right person.

TCP is like a registered parcel: the receiver signs for it, and the courier tries again if no one answers.
UDP is like dropping flyers in letterboxes: quick, cheap, and nobody checks whether each one arrived.

## 3. Why Do We Need It?

- Ports let many services share one machine and one IP.
- Different applications need different trade-offs. A bank transfer must never lose data, so it uses TCP. A video call prefers a short glitch to a long delay, so it often uses UDP.
- Cloud firewalls (security groups, Day 26) are written in ports: "allow TCP 443 from anywhere, allow TCP 22 only from my office".

## 4. How Does It Work?

TCP starts every connection with a **three-way handshake**:

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server (port 443)
    C->>S: SYN (I want to connect)
    S-->>C: SYN-ACK (OK, I am ready)
    C->>S: ACK (Great, starting)
    C->>S: Data...
    S-->>C: ACK (received)
```

After the handshake, TCP numbers each piece, waits for acknowledgements, resends lost pieces and puts everything back in order.

UDP skips all of that. The client just sends.

A connection is identified by five things: protocol, source IP, source port, destination IP and destination port. The client's source port is picked at random from a high range, so one browser can hold many connections to the same server.

## 5. Important Components

| Port | Protocol | Service |
| --- | --- | --- |
| 22 | TCP | SSH, secure remote login |
| 53 | UDP and TCP | DNS |
| 80 | TCP | HTTP |
| 443 | TCP (and UDP for HTTP/3) | HTTPS |
| 3306 | TCP | MySQL |
| 5432 | TCP | PostgreSQL |
| 6379 | TCP | Redis |
| 3389 | TCP | Windows Remote Desktop |

| Term | Meaning in plain English |
| --- | --- |
| Listening | A program is waiting for connections on a port. |
| Socket | One end of a connection: an IP address plus a port. |
| Well-known ports | 0 to 1023. Ordinary users cannot listen on them on Linux without extra permission. |
| Ephemeral ports | High-numbered ports picked automatically for the client side of a connection. |
| Connection refused | Nothing is listening on that port. |
| Timeout | No answer at all, often because a firewall drops the packets. |

## 6. Technical Explanation

| | TCP | UDP |
| --- | --- | --- |
| Connection setup | Yes, handshake | No |
| Delivery guaranteed | Yes | No |
| Order guaranteed | Yes | No |
| Speed and overhead | Slower, more overhead | Faster, less overhead |
| Used by | HTTP/1.1, HTTP/2, SSH, databases, email | DNS, video calls, games, QUIC (HTTP/3) |

- **"Connection refused" versus "timeout"** is a key troubleshooting clue. Refused means the machine answered but no program listens. Timeout usually means a firewall silently dropped the packets, or the machine is unreachable.
- A program listening on `127.0.0.1` only accepts connections from the same machine. One listening on `0.0.0.0` accepts connections on every network interface.

## 7. Practical Example

A developer cannot connect to the company's PostgreSQL database in the cloud.

1. `nc -zv db.internal 5432` gives "timeout". Something blocks the traffic.
2. The engineer checks the database's firewall rule. It allows port 5432 only from the application servers, not from the developer's laptop. That is correct and safe.
3. The developer connects through an approved route (a bastion host or VPN) in place of opening the database to the internet.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2)

# Which ports are listening on this machine?
# -t TCP, -u UDP, -l listening, -n numbers, -p show the program (needs sudo for other users' programs)
ss -tuln

# Start the Day 5 web server in the background, then look for it
cd ~ && python3 -m http.server 8080 &
ss -tlnp | grep 8080

# Test whether a port accepts TCP connections (-z just check, -v verbose)
nc -zv localhost 8080
nc -zv -w 2 localhost 8081
nc -zv -w 3 example.com 443

# Stop the background server
kill %1

# Look up well-known port names
grep -wE "^(ssh|http|https|domain)" /etc/services
```

## 9. Expected Output

```text
LISTEN 0      5             0.0.0.0:8080       0.0.0.0:*    users:(("python3",pid=490,fd=3))
Connection to localhost (127.0.0.1) 8080 port [tcp/http-alt] succeeded!
nc: connect to localhost (127.0.0.1) port 8081 (tcp) failed: Connection refused
Connection to example.com (172.66.147.243) 443 port [tcp/https] succeeded!
ssh             22/tcp                          # SSH Remote Login Protocol
domain          53/tcp                          # Domain Name Server
domain          53/udp
http            80/tcp          www             # WorldWideWeb HTTP
https           443/tcp                         # http protocol over TLS/SSL
```

- `0.0.0.0:8080` with `python3`: the server listens on all interfaces, port 8080.
- Port 8081 is refused: nothing listens there.
- Port 443 on example.com succeeded: a web server is listening.

## 10. Real-World Application

- Writing firewall and security group rules.
- Choosing ports for containers and Kubernetes services (Days 49 and 54).
- Health checks: load balancers test a TCP port or an HTTP path to decide whether a server is alive.
- Troubleshooting: "refused" and "timeout" point to different problems.

## 11. Common Mistakes

- **Opening a database port to the internet** "just to test". Bots scan the whole internet for open database ports.
- **App listens on `127.0.0.1` inside a server or container** and nobody outside can reach it. Listen on `0.0.0.0` (or the right interface) when outside access is intended.
- **Forgetting UDP in firewall rules.** DNS needs UDP 53.
- **Assuming a port number proves the service.** Port 443 usually means HTTPS, but anything can listen on any port.

## 12. Security and Best Practices

- Open only the ports you need, to only the sources that need them.
- Keep management ports (22, 3389) and database ports off the public internet. Use a VPN, a bastion host or the provider's session tools.
- Regularly check what is listening with `ss -tuln` and close anything unexpected.
- Only test ports on systems you own or have permission to test.

## 13. Hands-on Exercise

1. Run `ss -tuln` and write down every listening port. Look up what each one is.
2. Start two web servers on ports 8080 and 8081 at the same time. Prove both work with `curl`.
3. Start a server with `--bind 127.0.0.1`. Compare the `ss` output with `0.0.0.0`.
4. Explain in one sentence the difference between "connection refused" and "timeout".

## 14. Knowledge Check

1. What does a port identify?
2. Name two services that use TCP and two that often use UDP.
3. Which ports do SSH, HTTPS and PostgreSQL use by default?
4. A test gives "connection refused". What does that tell you?
5. Why should database ports not be open to `0.0.0.0/0`?

<details>
<summary>Answers</summary>

1. The program (service) on a computer that should receive the data.
2. TCP: HTTP/1.1 or HTTP/2, SSH, databases. UDP: DNS, video calls, games, HTTP/3 (QUIC).
3. 22, 443 and 5432.
4. The machine was reached, but nothing is listening on that port.
5. Attackers constantly scan the internet for open database ports and try to break in.

</details>

## 15. Summary

- IP finds the machine. The port finds the program.
- TCP is reliable and ordered. UDP is fast with no guarantees.
- `ss -tuln` shows listening ports. `nc -zv` tests a remote port.
- Refused means nothing listens. Timeout usually means a firewall.

## 16. Further Learning

- [IANA service name and port number registry](https://www.iana.org/assignments/service-names-port-numbers/service-names-port-numbers.xhtml)
- [`ss` manual page](https://man7.org/linux/man-pages/man8/ss.8.html)
- [MDN: TCP handshake](https://developer.mozilla.org/en-US/docs/Glossary/TCP_handshake)
- Next: [Day 11: Users, Groups and Permissions](day-11-users-groups-and-permissions.md)
