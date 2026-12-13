# What Is a Server, and How Does Client-Server Work?

> **Day:** 5 of 90 · **Time:** 60 minutes · **Level:** Beginner
> **Previous:** [Day 4](day-04-files-and-directories.md) · **Next:** [Day 6: How the Internet Works](day-06-how-the-internet-works.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what a server is and what a client is.
- Describe the request and response cycle.
- Run a real web server on your computer and connect to it.
- Read a server's access log.

## 1. Simple Explanation

A **server** is a program (or the computer running it) that waits for requests and answers them.

A **client** is a program that sends requests. Your web browser is a client. A mobile app is a client.

"Server" can mean the software or the machine. Context tells you which. Any computer can be a server. Your laptop will be one in a few minutes.

## 2. Real-Life Example

A server is like a restaurant kitchen.

1. You (the client) order from the menu.
2. The waiter carries the order to the kitchen (the request).
3. The kitchen prepares the dish and sends it back (the response).
4. The kitchen serves many tables at once, and never comes to your table uninvited.

The kitchen waits. The customer starts the conversation. Client-server works the same way.

## 3. Why Do We Need It?

If every phone stored every bank account and every product, devices would be huge and the data would never agree. With a server:

- Data lives in one place, so everyone sees the same balance.
- Clients stay small and simple.
- The company updates the server once, for every user.

## 4. How Does It Work?

```mermaid
sequenceDiagram
    participant C as Client (browser)
    participant S as Server (web server)
    C->>S: Request: GET /index.html
    S->>S: Find the file or run code
    S-->>C: Response: 200 OK + page content
    C->>C: Show the page
```

1. The server starts and **listens** on a **port** (a numbered door, Day 10), such as 80 or 8080.
2. The client connects to the server's address and port.
3. The client sends a request.
4. The server processes it and sends a response.
5. The server writes a log line and waits for the next request.

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| Server | A program that listens for and answers requests. |
| Client | A program that sends requests. |
| Request | The message the client sends ("give me this page"). |
| Response | The message the server returns (the page, or an error). |
| Port | A number that says which program on a machine gets the message. |
| `localhost` | A name that always means "this same computer". Address `127.0.0.1`. |
| Access log | A record of every request the server received. |

## 6. Technical Explanation

- Common server types: **web servers** (Nginx, Apache), **application servers** (Node.js, Python, Java apps), **database servers** (PostgreSQL, MySQL), **DNS servers** and **mail servers**.
- One machine can run many server programs, each on its own port.
- A typical website chains servers: a web server receives the request, an application server runs the code, a database server stores the data. This is three-tier architecture (Day 77).
- **Peer-to-peer** is the other model: every computer is both client and server (for example BitTorrent). Most web and cloud systems use client-server.

## 7. Practical Example

When you open a food delivery app:

1. The app (client) asks the API server: "restaurants near me?"
2. The API server asks the database server for restaurants in your area.
3. The database answers the API server.
4. The API server answers your app with a list.

The API server is a server to your phone and a client to the database at the same time.

## 8. Commands and Code

Python 3 is already installed on Ubuntu. Its built-in web server is good for learning. It is not for production.

```bash
# Tested on: Ubuntu 22.04 (WSL 2), Python 3.10

mkdir -p ~/practice/site && cd ~/practice/site
echo "<h1>Hello from my server</h1>" > index.html

# Start a web server on port 8080. It keeps running.
python3 -m http.server 8080
```

Open a **second** terminal and act as the client:

```bash
curl http://localhost:8080
```

You can also open `http://localhost:8080` in your browser. On WSL, the Windows browser reaches it at the same address.

Stop the server with `Ctrl+C` in the first terminal.

## 9. Expected Output

In the client terminal:

```text
<h1>Hello from my server</h1>
```

In the server terminal:

```text
Serving HTTP on 0.0.0.0 port 8080 (http://0.0.0.0:8080/) ...
127.0.0.1 - - [13/Dec/2026 19:37:20] "GET / HTTP/1.1" 200 -
```

- `127.0.0.1`: the client's address (your own machine).
- `GET /`: the client asked for the main page.
- `200`: the server answered "OK".

Try `curl http://localhost:8080/missing.html`. The log shows `404`, meaning "not found".

## 10. Real-World Application

- In the cloud you rent servers (Day 23) or let the provider run them for you (serverless, Day 29).
- Engineers read access logs to answer "how many requests failed in the last hour?"
- Production web servers like Nginx do the same job as today's Python server, faster and with security features.

## 11. Common Mistakes

- **Closing the server terminal.** The server stops, and the client gets "connection refused".
- **"Address already in use".** Another program already uses that port. Pick another, such as 8081.
- **Thinking a server must be special hardware.** A server is defined by what it does.

## 12. Security and Best Practices

- `python3 -m http.server` shares every file in the current directory. Run it only in a folder with nothing private.
- It listens on `0.0.0.0` (all network interfaces), so other devices on your network may reach it. Add `--bind 127.0.0.1` to allow only your computer.
- Never use it in production. It has no security hardening.

## 13. Hands-on Exercise

1. Add `about.html` and request it with `curl`.
2. Request a page that does not exist. Find the `404` line.
3. Start the server with `--bind 127.0.0.1` on port `9000`. Connect to it.
4. Draw the client-server diagram for watching a video on a streaming site. Who is the client? Which servers are involved?

## 14. Knowledge Check

1. Which side starts the conversation, the client or the server?
2. What is `localhost`?
3. What does status `200` mean in the log? What about `404`?
4. Can a program be both a client and a server? Give an example.
5. Why should you not run `python3 -m http.server` in your home directory?

<details>
<summary>Answers</summary>

1. The client.
2. A name for the same computer, address `127.0.0.1`.
3. `200` means OK. `404` means the item was not found.
4. Yes. An API server answers apps (server) and queries a database (client).
5. It would share every file there, including private ones, possibly with other devices on the network.

</details>

## 15. Summary

- Servers wait and answer. Clients ask.
- Every exchange is a request followed by a response.
- One machine can run many servers on different ports.
- You ran a real web server and read its log.

## 16. Further Learning

- [Python `http.server` documentation](https://docs.python.org/3/library/http.server.html)
- [MDN: Client-server overview](https://developer.mozilla.org/en-US/docs/Learn_web_development/Extensions/Server-side/First_steps/Client-Server_overview)
- Next: [Day 6: How the Internet Works](day-06-how-the-internet-works.md)
