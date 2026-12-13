# What Is DNS?

> **Day:** 8 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 7](../week-01/day-07-ip-addresses.md) · **Next:** [Day 9: HTTP and HTTPS](day-09-http-and-https.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what DNS does and why it exists.
- Describe how a name is resolved, step by step.
- Name the common record types: A, AAAA, CNAME, MX, TXT, NS.
- Look up DNS records with `dig` and `nslookup`.

## 1. Simple Explanation

DNS (Domain Name System) helps your computer find the IP address of a website.

You type `example.com`. Computers need an IP address like `104.20.23.154`. DNS turns the name into the address.

## 2. Real-Life Example

DNS is like the contacts list on your phone. You tap "Mum" instead of remembering her phone number. If she changes her number, you update the contact once, and "Mum" still works.

Similarly, you type `google.com` instead of remembering its IP address. If Google moves its servers, it updates DNS, and the name keeps working.

## 3. Why Do We Need It?

- People remember names, not numbers.
- Servers change. A company can move its website to a new IP by changing one DNS record.
- One name can point to many servers, which spreads load and helps with failover.
- Email delivery, domain ownership checks and certificate issuing all depend on DNS.

## 4. How Does It Work?

```mermaid
sequenceDiagram
    participant B as Your computer
    participant R as Recursive resolver (ISP, 1.1.1.1, 8.8.8.8)
    participant Root as Root server
    participant TLD as .com server
    participant Auth as example.com's name server
    B->>R: Address of example.com?
    R->>Root: Who handles .com?
    Root-->>R: Ask the .com servers
    R->>TLD: Who handles example.com?
    TLD-->>R: Ask elliott.ns.cloudflare.com
    R->>Auth: Address of example.com?
    Auth-->>R: 104.20.23.154
    R-->>B: 104.20.23.154 (and caches it)
```

1. Your computer checks its own cache and the `/etc/hosts` file.
2. If not found, it asks a **recursive resolver**: a DNS server run by your ISP, company or a public service such as Cloudflare (`1.1.1.1`) or Google (`8.8.8.8`).
3. The resolver asks a **root server**, which points to the `.com` servers.
4. The `.com` server points to the domain's **authoritative name servers**.
5. The authoritative server gives the final answer.
6. The resolver **caches** the answer for the time set by the record's **TTL** (time to live), so the next lookup is instant.

## 5. Important Components

| Record | Meaning | Example |
| --- | --- | --- |
| A | Name to IPv4 address | `example.com → 104.20.23.154` |
| AAAA | Name to IPv6 address | `example.com → 2606:4700:...` |
| CNAME | Name to another name (an alias) | `www.shop.com → shop.com` |
| MX | Which servers receive email for the domain | `google.com → smtp.google.com` |
| TXT | Free text, used for ownership checks and email security (SPF) | `"v=spf1 -all"` |
| NS | Which servers are authoritative for the domain | `elliott.ns.cloudflare.com` |

| Term | Meaning in plain English |
| --- | --- |
| Domain | A name you register, such as `example.com`. |
| Registrar | The company you buy the domain from. |
| Zone | All the DNS records of one domain. |
| TTL | How many seconds resolvers may cache a record. |
| Resolver | The DNS server that does the lookup work for you. |

## 6. Technical Explanation

- DNS queries normally use UDP port 53, falling back to TCP for large answers (Day 10).
- A CNAME cannot exist at the root of a domain (`example.com` itself) alongside other records. Many DNS providers offer a workaround called ALIAS or ANAME records, and AWS Route 53 has "alias" records.
- TTL is a trade-off. A long TTL (86,400 s = 1 day) means fast lookups but slow changes. A short TTL (60 s) means quick changes but more queries.
- "DNS propagation" means waiting for old cached answers to expire, up to the old TTL.
- Cloud DNS services: AWS Route 53, Google Cloud DNS and Azure DNS.

## 7. Practical Example

An online shop moves to a new server at `203.0.113.50`.

1. Two days before, the engineer lowers the TTL of `shop.example.com` from 86,400 to 300 seconds.
2. On moving day, they change the A record to `203.0.113.50`.
3. Within about 5 minutes, all resolvers fetch the new address.
4. After the move is stable, they raise the TTL again.

Without step 1, some customers could reach the old server for up to a day.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2)
# If dig is missing: sudo apt install dnsutils

dig example.com A +noall +answer     # IPv4 address, with TTL
dig example.com AAAA +short          # IPv6 address
dig google.com MX +short             # mail servers
dig example.com NS +short            # authoritative name servers
dig example.com TXT +short           # text records

dig @1.1.1.1 example.com +short      # ask a specific resolver
dig +trace example.com               # follow the whole chain from the root

nslookup example.com                 # older tool, also on Windows

grep nameserver /etc/resolv.conf     # which resolver does my system use?
```

## 9. Expected Output

```text
example.com.            347     IN      A       104.20.23.154
example.com.            347     IN      A       172.66.147.243
2606:4700:90c5:72db:f2ef:83e:ef6b:ff98
10 smtp.google.com.
elliott.ns.cloudflare.com.
hera.ns.cloudflare.com.
"v=spf1 -all"
```

- `347`: seconds left before the cached answer expires.
- Two A records: the name points to two servers. Clients can use either.
- `10 smtp.google.com.`: `10` is the priority. Lower numbers are tried first.
- `v=spf1 -all`: an email security record saying "no server sends mail for this domain".

Addresses change over time. Your output may differ.

## 10. Real-World Application

- Pointing a domain at a cloud load balancer or CDN.
- Proving domain ownership to get TLS certificates (Day 63) or to verify a domain with Google or Microsoft (TXT records).
- Failover: some DNS services stop returning an address when health checks fail.
- Service discovery inside Kubernetes uses DNS names (Day 54).

## 11. Common Mistakes

- **Forgetting the TTL during migrations.** Lower it before the change.
- **Pointing a CNAME at an IP address.** CNAMEs point to names. Use an A record for IPs.
- **Testing only from your own machine.** Your cache may hide the problem. Query a public resolver with `dig @1.1.1.1`.
- **Trailing dot confusion.** In zone files, `www.example.com.` with a dot is a full name. Without the dot, some tools append the domain again.

## 12. Security and Best Practices

- Enable multi-factor authentication on your registrar and DNS accounts. Whoever controls DNS controls where your users go.
- Delete DNS records that point to resources you have deleted. Otherwise an attacker may claim the old resource and take over your subdomain ("subdomain takeover").
- Use SPF, DKIM and DMARC TXT records to stop others sending email as your domain.
- DNSSEC adds signatures to DNS answers. Consider it for important domains.

## 13. Hands-on Exercise

1. Find the A, AAAA, MX and NS records of three websites you use.
2. Run `dig +trace` for one of them. Find the root, the TLD and the authoritative step.
3. Compare `dig @1.1.1.1` and `dig @8.8.8.8` for the same name. Are the TTLs the same?
4. Add `127.0.0.1 myshop.test` to `/etc/hosts` with `sudo`, run the Day 5 web server, and open `http://myshop.test:8080`. Remove the line afterwards.

## 14. Knowledge Check

1. What does DNS do, in one sentence?
2. What is the difference between an A record and a CNAME?
3. What does TTL control?
4. Which record tells the world where to deliver email for a domain?
5. Why should you lower the TTL before moving a website?

<details>
<summary>Answers</summary>

1. It translates names like `example.com` into IP addresses.
2. An A record points a name to an IPv4 address. A CNAME points a name to another name.
3. How long resolvers may cache the record.
4. The MX record.
5. So cached old answers expire quickly and users reach the new server sooner.

</details>

## 15. Summary

- DNS turns names into IP addresses.
- Resolvers walk from root to TLD to the authoritative server, then cache the answer.
- A, AAAA, CNAME, MX, TXT and NS are the records you will use most.
- TTL trades speed of lookup against speed of change.
- Protect your DNS account. It controls where your users go.

## 16. Further Learning

- [Cloudflare: What is DNS?](https://www.cloudflare.com/learning/dns/what-is-dns/)
- [AWS Route 53 developer guide](https://docs.aws.amazon.com/Route53/latest/DeveloperGuide/Welcome.html)
- [RFC 1034: Domain names, concepts and facilities](https://datatracker.ietf.org/doc/html/rfc1034)
- Next: [Day 9: HTTP and HTTPS](day-09-http-and-https.md)
