# What Is SSH?

> **Day:** 13 of 90 · **Time:** 60 to 90 minutes · **Level:** Beginner
> **Previous:** [Day 12](day-12-processes-and-services.md) · **Next:** [Day 14: Virtualization](day-14-virtualization.md)

## Learning Objectives

After this lesson you will be able to:

- Explain what SSH is and why it replaced older tools.
- Explain public and private keys in simple terms.
- Create an SSH key pair and protect it.
- Connect to a server, copy files, and use an SSH config file.

## 1. Simple Explanation

**SSH** (Secure Shell) lets you log in to another computer over the network and type commands there, as if you were sitting in front of it. Everything you send is encrypted.

It is the main way engineers manage Linux servers in the cloud.

## 2. Real-Life Example

SSH key login works like a padlock and its key.

- You make a matching pair: a **padlock** (the public key) and a **key** (the private key).
- You can give copies of the padlock to any server. Putting it on the server's door is harmless, because a padlock cannot open anything.
- Only your key opens it. You never hand the key to anyone.

## 3. Why Do We Need It?

- Cloud servers have no screen or keyboard. You manage them remotely.
- Older tools like Telnet sent everything, including passwords, as plain readable text.
- Passwords can be guessed. Servers on the internet receive password-guessing attempts every few minutes. Keys are practically impossible to guess.

## 4. How Does It Work?

```mermaid
sequenceDiagram
    participant L as Your laptop (private key)
    participant S as Server (public key in authorized_keys)
    L->>S: Connect to port 22
    S-->>L: Server proves its identity (host key)
    L->>L: Check host key against known_hosts
    S-->>L: Challenge: prove you hold the private key
    L->>S: Signed answer, made with the private key
    S->>S: Verify with the stored public key
    S-->>L: Logged in, encrypted session
```

1. You create a key pair on your laptop.
2. The **public key** is placed in `~/.ssh/authorized_keys` on the server. Cloud providers do this for you when you choose a key while creating a server.
3. When you connect, the server first proves its own identity with its **host key**. Your laptop remembers it in `~/.ssh/known_hosts`.
4. The server challenges your laptop. Your laptop signs the challenge with the private key. The private key never leaves your laptop.
5. The server checks the signature with the public key and lets you in.

## 5. Important Components

| Term | Meaning in plain English |
| --- | --- |
| Private key | Secret file that proves who you are. Never share it. Example: `~/.ssh/id_ed25519`. |
| Public key | Shareable file that goes on servers. Ends in `.pub`. |
| `authorized_keys` | File on the server listing public keys allowed to log in. |
| `known_hosts` | File on your laptop remembering servers you have connected to. |
| Fingerprint | A short summary of a key, used to compare keys quickly. |
| Passphrase | A password that encrypts your private key file. |
| `sshd` | The SSH server program, listening on TCP port 22. |

## 6. Technical Explanation

- Use the **Ed25519** key type for new keys. It is short, fast and secure. RSA keys should be at least 3072 bits if a system cannot use Ed25519.
- SSH refuses private keys that other users can read. Private keys must be mode `600`, and `~/.ssh` must be `700` (Day 11).
- The first connection asks you to confirm the server's fingerprint. If the fingerprint changes later, SSH warns loudly: either the server was rebuilt, or someone is intercepting the connection.
- Server security settings live in `/etc/ssh/sshd_config`. Important ones: `PasswordAuthentication no` and `PermitRootLogin no`.
- Cloud providers also offer ways to reach servers without opening port 22, such as AWS Systems Manager Session Manager, Google Cloud IAP TCP forwarding and Azure Bastion.

## 7. Practical Example

A company launches a new cloud server for its shop.

1. The engineer creates the server and selects their public key.
2. They connect: `ssh ubuntu@203.0.113.10`. (Default usernames depend on the image, for example `ubuntu` on Ubuntu images on AWS.)
3. They disable password logins in `sshd_config`.
4. The firewall allows port 22 only from the office IP range.

Bots that try passwords on port 22 now get nothing.

## 8. Commands and Code

Creating keys (tested on Ubuntu 22.04, WSL 2, OpenSSH 8.9):

```bash
ssh -V

# Create a key pair. Press Enter for the default path and choose a passphrase.
ssh-keygen -t ed25519 -C "alex@laptop"

ls -l ~/.ssh/
ssh-keygen -lf ~/.ssh/id_ed25519.pub     # show the fingerprint
cat ~/.ssh/id_ed25519.pub                # this part is safe to share
```

Connecting to a server. You need a server for these, which you will create on Day 23.

> Untested in the reference environment: no SSH server was available. These are standard OpenSSH commands. Replace the placeholders.

```bash
# Copy your public key to a server that still allows password login
ssh-copy-id <user>@<server-ip>

# Log in
ssh <user>@<server-ip>

# Log in with a specific key
ssh -i ~/.ssh/id_ed25519 <user>@<server-ip>

# Copy a file to and from the server
scp ./index.html <user>@<server-ip>:/tmp/
scp <user>@<server-ip>:/var/log/syslog ./syslog-copy

# Run one command remotely and come back
ssh <user>@<server-ip> "uptime"
```

An SSH config file saves typing. Create `~/.ssh/config`:

```text
Host shop-web
    HostName 203.0.113.10
    User ubuntu
    IdentityFile ~/.ssh/id_ed25519
```

Now `ssh shop-web` is enough.

## 9. Expected Output

From key creation (the fingerprint is shown as a placeholder):

```text
OpenSSH_8.9p1 Ubuntu-3ubuntu0.16, OpenSSL 3.0.2 15 Mar 2022
-rw------- 1 alex alex 411 Dec 13 19:37 id_ed25519
-rw-r--r-- 1 alex alex  98 Dec 13 19:37 id_ed25519.pub
256 SHA256:<fingerprint> alex@laptop (ED25519)
```

- The private key is `-rw-------` (600): only you can read it.
- The public key is readable by others. That is fine.

On the first connection to a new server you see a question like:

```text
The authenticity of host '203.0.113.10' can't be established.
ED25519 key fingerprint is SHA256:<fingerprint>.
Are you sure you want to continue connecting (yes/no/[fingerprint])?
```

## 10. Real-World Application

- Logging in to cloud servers for setup and troubleshooting.
- Git hosting: GitHub and GitLab use SSH keys for `git push`.
- Automation tools like Ansible (Day 43) use SSH to configure many servers at once.
- Secure tunnels: `ssh -L` forwards a local port to a private database through a bastion host.

## 11. Common Mistakes

- **"Permissions are too open".** The private key is readable by others. Fix with `chmod 600 ~/.ssh/id_ed25519`.
- **Sharing the private key** instead of the `.pub` file.
- **Ignoring a "host key changed" warning.** Find out why before you type `yes`.
- **Wrong default username.** Each cloud image has its own, such as `ubuntu`, `ec2-user` or `azureuser`. Check the image documentation.
- **Locking yourself out.** Test key login in a second terminal before disabling password login.

## 12. Security and Best Practices

- Use Ed25519 keys with a passphrase. Use `ssh-agent` so you type it once per session.
- Disable password login and direct root login on servers.
- Never open port 22 to `0.0.0.0/0` on production servers. Allow known IPs, or use the provider's session tools.
- Use one key per person. Remove a person's key when they leave.
- Never commit private keys to Git. If it happens, treat the key as stolen: remove it from every server and create a new one.

## 13. Hands-on Exercise

1. Create an Ed25519 key pair with a passphrase.
2. Check the permissions of `~/.ssh` and both key files. Fix anything that is too open.
3. Add the public key to your GitHub account (Settings, then SSH and GPG keys). Test with `ssh -T git@github.com`.
4. Write an SSH config entry for a pretend server called `practice`.

## 14. Knowledge Check

1. Which key do you put on the server, and which never leaves your computer?
2. What file on the server lists the keys allowed to log in?
3. Why are SSH keys safer than passwords?
4. What permission must a private key have?
5. SSH warns that the host key has changed. What could that mean?

<details>
<summary>Answers</summary>

1. The public key goes on the server. The private key stays on your computer.
2. `~/.ssh/authorized_keys` in the user's home directory.
3. They cannot realistically be guessed, and the private key itself is never sent over the network.
4. `600` (read and write for the owner only).
5. The server was rebuilt or its keys changed, or someone may be intercepting the connection. Check before continuing.

</details>

## 15. Summary

- SSH gives an encrypted remote shell on TCP port 22.
- Key pairs replace passwords: public key on the server, private key safe on your machine.
- Protect keys with `600` permissions and a passphrase.
- Disable password and root login on servers, and limit who can reach port 22.

## 16. Further Learning

- [OpenSSH manual pages](https://www.openssh.com/manual.html)
- [GitHub: Connecting with SSH](https://docs.github.com/en/authentication/connecting-to-github-with-ssh)
- [Ubuntu Server: OpenSSH server](https://documentation.ubuntu.com/server/how-to/security/openssh-server/)
- Next: [Day 14: Virtualization](day-14-virtualization.md)
