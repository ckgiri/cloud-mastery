# Networking Cheatsheet

Tested on Ubuntu 22.04. Install `dig` with `sudo apt install dnsutils` if it is missing.

## Addresses

| Command | Does |
| --- | --- |
| `ip addr` | Show interfaces and IP addresses |
| `ip route` | Show routes and the default gateway |
| `curl -s https://ifconfig.me` | Show your public IP |

## DNS

| Command | Does |
| --- | --- |
| `dig example.com` | A record lookup |
| `dig example.com AAAA +short` | IPv6 address only |
| `dig example.com MX +short` | Mail servers |
| `dig @1.1.1.1 example.com` | Ask a specific resolver |
| `dig +trace example.com` | Follow the chain from the root |

## HTTP

| Command | Does |
| --- | --- |
| `curl -I URL` | Response headers only |
| `curl -v URL` | Show request and response details |
| `curl -L URL` | Follow redirects |
| `curl -s -o /dev/null -w "%{http_code}\n" URL` | Status code only |

## Ports and paths

| Command | Does |
| --- | --- |
| `ss -tuln` | Listening TCP and UDP ports |
| `sudo ss -tulnp` | Same, with process names |
| `nc -zv host 443` | Test one TCP port |
| `ping -c 3 host` | Round-trip time (may be blocked) |
| `tracepath -n host` | Router hops on the path |

## Private IPv4 ranges

`10.0.0.0/8`, `172.16.0.0/12`, `192.168.0.0/16`

## Common ports

22 SSH · 53 DNS · 80 HTTP · 443 HTTPS · 3306 MySQL · 5432 PostgreSQL · 6379 Redis · 3389 RDP
