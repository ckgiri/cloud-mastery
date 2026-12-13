# What Are HTTP and HTTPS?

> **Day:** 9 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 8](day-08-dns.md) · **Next:** [Day 10: TCP, UDP and Ports](day-10-tcp-udp-and-ports.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what HTTP is and how a request and response look.
- Name the common methods (GET, POST, PUT, DELETE) and status codes.
- Explain what HTTPS adds and why it matters.
- Inspect real HTTP traffic and a TLS certificate with `curl` and `openssl`.

## 1. Simple Explanation

**HTTP** (HyperText Transfer Protocol) is the language browsers and web servers use to talk. The browser asks for something. The server answers.

**HTTPS** is HTTP inside an encrypted tunnel. Nobody between you and the server can read or change the messages.

## 2. Real-Life Example

HTTP is like sending a postcard. Every post office worker who handles it can read it, and someone could change the text.

HTTPS is like sending the same message in a locked box. Only the receiver has the key. The box also carries a stamp from a trusted authority proving who the receiver is.

## 3. Why Do We Need It?

- Every website, mobile app and cloud API uses HTTP. Cloud provider APIs are HTTPS APIs. The `aws`, `gcloud` and `az` tools send HTTPS requests behind the scenes.
- Without HTTPS, passwords and card numbers travel in readable form. Public Wi-Fi users could steal them.
- Browsers mark HTTP pages "Not secure", and many features only work over HTTPS.

## 4. How Does It Work?

```mermaid
sequenceDiagram
    participant C as Browser
    participant S as Web server
    C->>S: TCP connection to port 443
    C->>S: TLS handshake (check certificate, agree keys)
    C->>S: GET /products HTTP/1.1, Host: shop.example.com
    S-->>C: HTTP/1.1 200 OK, Content-Type: text/html, page body
```

1. The browser looks up the IP with DNS (Day 8).
2. It opens a connection to port 80 (HTTP) or 443 (HTTPS).
3. For HTTPS, a **TLS handshake** checks the server's certificate and agrees on encryption keys.
4. The browser sends a **request**: a method, a path, headers and sometimes a body.
5. The server sends a **response**: a status code, headers and a body.

A request looks like this:

```text
GET /products?page=2 HTTP/1.1
Host: shop.example.com
User-Agent: curl/7.81.0
Accept: */*
```

A response looks like this:

```text
HTTP/1.1 200 OK
Content-Type: text/html; charset=utf-8
Content-Length: 5120

<html>...</html>
```

## 5. Important Components

| Method | Meaning | Example |
| --- | --- | --- |
| GET | Read something | Show a product page |
| POST | Create something or send data | Place an order |
| PUT / PATCH | Update something | Change a delivery address |
| DELETE | Remove something | Cancel a saved card |

| Status class | Meaning | Common codes |
| --- | --- | --- |
| 2xx | Success | `200 OK`, `201 Created`, `204 No Content` |
| 3xx | Go somewhere else | `301 Moved Permanently`, `302 Found`, `304 Not Modified` |
| 4xx | The client made a mistake | `400 Bad Request`, `401 Unauthorized`, `403 Forbidden`, `404 Not Found`, `429 Too Many Requests` |
| 5xx | The server failed | `500 Internal Server Error`, `502 Bad Gateway`, `503 Service Unavailable`, `504 Gateway Timeout` |

| Term | Meaning in plain English |
| --- | --- |
| Header | A `Name: value` line with extra information, such as `Content-Type`. |
| Body | The actual content: HTML, JSON, an image. |
| URL | The full address: `https://shop.example.com/products?page=2`. |
| TLS | Transport Layer Security, the encryption used by HTTPS. (Its old name was SSL.) |
| Certificate | A signed file that proves a server owns a domain name. |
| Certificate Authority (CA) | A trusted organization that signs certificates, such as Let's Encrypt. |

## 6. Technical Explanation

- HTTP is **stateless**: each request stands alone. Logins work by sending a **cookie** or a **token** in a header with every request.
- **HTTP/1.1** sends one request at a time per connection. **HTTP/2** sends many at once over one connection. **HTTP/3** runs over QUIC, which uses UDP. Your application usually does not need to change for these.
- TLS gives three guarantees: **encryption** (no one can read), **integrity** (no one can change it silently) and **authentication** (you are talking to the real server, proven by the certificate).
- Certificates expire. Many now last 90 days or less, so renewal must be automated. Let's Encrypt and cloud certificate services (AWS Certificate Manager, Google-managed certificates, Azure Key Vault) do this.
- A `502` or `504` usually means a load balancer or proxy could not get a good answer from the server behind it. You will see these often in cloud systems.

## 7. Practical Example

A customer reports "the checkout page is broken". The engineer runs:

```bash
curl -s -o /dev/null -w "%{http_code}\n" https://shop.example.com/checkout
```

- `200`: the page works. The problem may be in the user's browser.
- `404`: a deployment removed or renamed the page.
- `500`: the application crashed. Check the application logs.
- `503`: the servers are overloaded or down. Check capacity and health.

The status code tells you where to look next.

## 8. Commands and Code

```bash
# Tested on: Ubuntu 22.04 (WSL 2), curl 7.81, OpenSSL 3.0

# Only the response headers
curl -sI https://example.com | head -4

# See the request (>) and response (<) lines
curl -sv http://example.com -o /dev/null 2>&1 | grep -E "^[<>] (GET|Host|User|HTTP)"

# Only the status code
curl -s -o /dev/null -w "%{http_code}\n" https://example.com/nope

# An HTTP-to-HTTPS redirect
curl -sI http://github.com | head -3

# Inspect the TLS certificate
echo | openssl s_client -connect example.com:443 -servername example.com 2>/dev/null \
  | openssl x509 -noout -subject -issuer -dates
```

## 9. Expected Output

```text
HTTP/2 200
date: Sun, 13 Dec 2026 14:17:03 GMT
content-type: text/html; charset=utf-8
server: cloudflare
> GET / HTTP/1.1
> Host: example.com
> User-Agent: curl/7.81.0
< HTTP/1.1 200 OK
404
HTTP/1.1 301 Moved Permanently
Content-Length: 0
Location: https://github.com/
subject=CN = example.com
issuer=C = US, O = SSL Corporation, CN = Cloudflare TLS Issuing ECC CA 3
notBefore=Nov 24 23:48:34 2026 GMT
notAfter=Feb 22 23:53:08 2027 GMT
```

- `HTTP/2 200`: success over HTTP/2.
- `301` with `Location`: the server tells the client to go to the HTTPS address.
- `subject CN = example.com`: the certificate is for this name.
- `notAfter`: the expiry date. After this, browsers show an error.

Dates and issuers change over time. Your output may differ.

## 10. Real-World Application

- Load balancers (Day 79) check server health with HTTP requests and expect `200`.
- REST APIs use methods and status codes exactly as above, with JSON bodies.
- Monitoring alerts on the rate of `5xx` responses.
- Engineers set up redirects from HTTP to HTTPS and automate certificate renewal.

## 11. Common Mistakes

- **Mixing up 401 and 403.** `401` means "who are you?" (not logged in). `403` means "I know you, and you are not allowed".
- **Letting certificates expire.** This takes whole sites offline. Automate renewal and monitor expiry dates.
- **Using GET to change data.** Crawlers and browsers may repeat GET requests. Use POST, PUT or DELETE for changes.
- **Ignoring redirects.** Use `curl -L` to follow them.

## 12. Security and Best Practices

- Use HTTPS everywhere, including internal services where possible.
- Never put passwords, tokens or card numbers in URLs. URLs are stored in logs and browser history.
- Send the `Strict-Transport-Security` header so browsers always use HTTPS for your site.
- Do not disable certificate checks (`curl -k`) except for a quick local test. Never in scripts or production code.

## 13. Hands-on Exercise

1. Get the status codes for three real URLs and one that does not exist.
2. Find a site that redirects HTTP to HTTPS. Follow it with `curl -IL`.
3. Check the certificate expiry date of three sites you use.
4. Start the Day 5 server and request it with `curl -v`. Match each request line to the server log line.

## 14. Knowledge Check

1. What does HTTPS add to HTTP?
2. Which method should create a new order?
3. What is the difference between `4xx` and `5xx` codes?
4. What does `301` mean, and which header tells the client where to go?
5. Why must certificate renewal be automated?

<details>
<summary>Answers</summary>

1. Encryption, integrity and server authentication through TLS.
2. POST.
3. `4xx` means the client sent a bad request. `5xx` means the server failed.
4. The resource moved permanently. The `Location` header has the new URL.
5. Certificates expire often (90 days or less), and an expired certificate takes the site offline for users.

</details>

## 15. Summary

- HTTP is request and response: method, path, headers, body, status code.
- Status code families tell you who failed: 4xx the client, 5xx the server.
- HTTPS wraps HTTP in TLS for encryption, integrity and authentication.
- `curl` is the engineer's main tool for testing HTTP.

## 16. Further Learning

- [MDN: An overview of HTTP](https://developer.mozilla.org/en-US/docs/Web/HTTP/Guides/Overview)
- [MDN: HTTP response status codes](https://developer.mozilla.org/en-US/docs/Web/HTTP/Reference/Status)
- [Let's Encrypt: How it works](https://letsencrypt.org/how-it-works/)
- Next: [Day 10: TCP, UDP and Ports](day-10-tcp-udp-and-ports.md)
