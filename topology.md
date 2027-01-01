It really is fascinating. What you've built is essentially your own **private remote development infrastructure**, using your ThinkPad as a personal development server and your MacBook Neo as a lightweight workstation.

Companies build entire products around this idea, such as GitHub Codespaces and Gitpod. You're implementing some of the same underlying principles using your own hardware.

The interesting part is how several independent networking technologies work together to make this possible.

# 1. The original networking problem

Imagine you're sitting in a coffee shop using your mobile hotspot, while your ThinkPad is running at home.

```text
        HOME                              COFFEE SHOP
┌───────────────────┐              ┌───────────────────┐
│ ThinkPad          │              │ MacBook Neo       │
│ 192.168.99.39     │              │ 172.20.10.2       │
└─────────┬─────────┘              └─────────┬─────────┘
          │                                  │
     Home Router                       Mobile Hotspot
          │                                  │
       Home ISP                         Mobile ISP
          │                                  │
          └────────── Internet ──────────────┘
```

Your ThinkPad has a private IP address:

```text
192.168.99.39
```

That address is only meaningful within your home network.

If you try this from your mobile hotspot:

```sh
ssh oung@192.168.99.39
```

It won't reach your ThinkPad at home.

Why?

Because private IP addresses are not globally routable over the Internet.

Additionally, your router performs **NAT (Network Address Translation)**. Your ISP may also perform **CGNAT (Carrier-Grade NAT)**.

These mechanisms generally allow your devices to initiate outgoing connections but prevent unsolicited incoming connections from reaching them.

Traditionally, solving this would require some combination of:

- A public IP address.
- Router port forwarding.
- Dynamic DNS.
- Firewall configuration.
- Exposing an SSH server to the Internet.

We avoided all of that.

# 2. How Cloudflare Tunnel solves this problem

Instead of asking the Internet to establish a new connection directly into your ThinkPad, we reverse the direction of connection establishment.

**Your ThinkPad initiates the connection to Cloudflare.**

```text
                   Cloudflare Network
                  ┌──────────────────┐
                  │                  │
                  │ ssh.mondevhub.com│
                  │                  │
                  └────────▲─────────┘
                           │
                   Outbound connection
                           │
                  ┌────────┴─────────┐
                  │   cloudflared    │
                  │                  │
                  │    ThinkPad      │
                  └──────────────────┘
```

Remember that your home router allows outgoing connections.

The `cloudflared` service running on your ThinkPad establishes persistent, encrypted connections to Cloudflare's network.

I checked your actual running service, and all four registered tunnel connections use **QUIC**.

QUIC is a modern transport protocol built on UDP, also used by HTTP/3. Cloudflare Tunnel normally uses UDP port `7844` for QUIC, with HTTP/2 over TCP available as a fallback.

Why four connections?

They provide redundancy. If one connection or Cloudflare location becomes unavailable, the other connections can continue serving traffic.

Your router already knows about these outbound connections, so Cloudflare can send traffic back through them.

This is called a **reverse tunnel**.

You don't need to know your home's public IP address anymore.

# 3. What happens when you run `ssh home-dev`

This is where everything comes together.

When you type:

```sh
ssh home-dev
```

SSH reads the configuration that Home Manager generated on your MacBook.

It is effectively equivalent to:

```sshconfig
Host home-dev
    HostName ssh.mondevhub.com
    User oung
    IdentityFile ~/.ssh/id_ed25519_suvannabhumi
    IdentitiesOnly yes
    HostKeyAlias suvannabhumi
    StrictHostKeyChecking yes
    ServerAliveInterval 15

    ProxyCommand cloudflared access ssh --hostname %h

    LocalForward localhost:3000 localhost:3000
    LocalForward localhost:4173 localhost:4173
    LocalForward localhost:5173 localhost:5173
    LocalForward localhost:6006 localhost:6006
    LocalForward localhost:8080 localhost:8080
```

The most interesting line is:

```sshconfig
ProxyCommand cloudflared access ssh --hostname %h
```

Normally, SSH establishes a direct TCP connection to port `22` on a remote server.

But `ProxyCommand` tells SSH:

> Instead of establishing the network connection yourself, run this program and use its input and output as your communication channel.

That program is `cloudflared`.

Now the architecture becomes:

```text
 MACBOOK NEO
┌─────────────────────────────┐
│ Ghostty                     │
│    │                        │
│    ▼                        │
│ OpenSSH Client              │
│    │                        │
│    ▼                        │
│ cloudflared access ssh      │
└─────────────┬───────────────┘
              │
              │ WebSocket over TLS (443)
              ▼
┌─────────────────────────────┐
│       CLOUDFLARE            │
│                             │
│ DNS                         │
│ Cloudflare Access           │
│ Tunnel Routing              │
└─────────────┬───────────────┘
              │
              │ Existing QUIC tunnel
              │ established by ThinkPad
              ▼
┌─────────────────────────────┐
│ THINKPAD                    │
│                             │
│ cloudflared                 │
│    │                        │
│    ▼                        │
│ 127.0.0.2:22                │
│    │                        │
│    ▼                        │
│ OpenSSH Server              │
│    │                        │
│    ▼                        │
│ Zsh → Nix → tmux → Neovim   │
└─────────────────────────────┘
```

Notice something important:

**Neither laptop needs to establish a direct Internet connection to the other laptop's IP address.**

Both establish connections to Cloudflare, which carries the communication between them.

# 4. Why did you need Gmail authentication AND an SSH key?

Because we implemented multiple layers of authentication.

## Layer 1 — Cloudflare Access

When you connect to:

```text
ssh.mondevhub.com
```

Cloudflare asks:

> Is this person authorized to access this application?

That's why a browser opened and requested your email address and one-time PIN.

Cloudflare checks your identity against the Access policy we configured.

If you're authorized, Cloudflare issues a signed authentication token for your session.

Your ThinkPad's tunnel connector also validates that token against the expected Cloudflare Access application.

## Layer 2 — SSH host verification

Remember this error?

```text
No ED25519 host key is known for suvannabhumi
and you have requested strict checking.
```

This was your MacBook asking:

> Am I actually talking to my ThinkPad, or is somebody impersonating it?

That's why we verified the fingerprint and saved it in:

```text
~/.ssh/known_hosts
```

## Layer 3 — SSH user authentication

Now your ThinkPad asks:

> Is this person authorized to log in as oung?

Your MacBook proves possession of its private SSH key using a digital signature.

Your ThinkPad verifies the signature using the corresponding public key in:

```text
/home/oung/.ssh/authorized_keys
```

The private key never needs to travel across the network.

### The three layers

| Layer | Question |
|---|---|
| Cloudflare Access | Are you allowed to reach this application? |
| SSH host verification | Is this really your ThinkPad? |
| SSH public key authentication | Are you allowed to log in as `oung`? |

Even if somebody knows your domain name, that alone doesn't give them access.

We also configured the ThinkPad to reject password authentication specifically for SSH connections arriving through the tunnel.

# 5. Why we used `127.0.0.2` instead of `127.0.0.1`

You probably already know:

```text
127.0.0.1 = localhost
```

But did you know that the entire IPv4 range `127.0.0.0/8` is reserved for loopback?

That includes:

```text
127.0.0.1
127.0.0.2
127.0.0.3
...
```

On Linux, these addresses refer back to the local machine.

We took advantage of that to distinguish two types of SSH connections.

| Destination | Purpose | Authentication |
|---|---|---|
| `192.168.99.39:22` | Home Wi-Fi SSH | Password or key |
| `127.0.0.2:22` | Cloudflare Tunnel SSH | Key only |

Your NixOS configuration contains:

```nix
services.openssh.extraConfig = ''
  Match LocalAddress 127.0.0.2
    AllowUsers oung
    AuthenticationMethods publickey
    PasswordAuthentication no
    AllowTcpForwarding local
'';
```

This lets us apply different authentication rules to the same SSH server without running a second SSH daemon.

# 6. The most interesting part — how localhost works

This is probably the part that feels most like magic.

You have a Svelte application running on your ThinkPad:

```text
http://localhost:5173
```

And somehow you can open the same address on your MacBook:

```text
http://localhost:5173
```

But isn't localhost supposed to mean the current machine?

**Yes. It still does.**

Your MacBook and ThinkPad have completely independent localhost environments.

We connected them using **SSH Local Port Forwarding**.

```sshconfig
LocalForward localhost:5173 localhost:5173
```

The syntax is:

```text
LocalForward  LOCAL_ADDRESS:PORT  REMOTE_ADDRESS:PORT
```

In your case:

```text
              MacBook                  ThinkPad
                 │                        │
                 ▼                        ▼
LocalForward localhost:5173         localhost:5173
```

When you establish the SSH session, the SSH client starts listening on your MacBook's local port `5173`.

```text
MACBOOK NEO                          THINKPAD

┌──────────────────┐                 ┌──────────────────┐
│ Safari / Chrome  │                 │ SvelteKit / Vite │
└────────┬─────────┘                 └────────▲─────────┘
         │                                    │
         │ HTTP                               │ HTTP
         ▼                                    │
┌──────────────────┐                 ┌────────┴─────────┐
│ localhost:5173   │                 │ localhost:5173   │
│                  │                 │                  │
│ Owned by SSH     │                 │ Owned by Node.js │
└────────┬─────────┘                 └────────▲─────────┘
         │                                    │
         └════ Encrypted SSH connection ══════┘
                    via Cloudflare
```

The two ports have the same number, but they're completely different network sockets on completely different computers.

In fact, I just checked your ThinkPad, and your Vite server is listening on:

```text
[::1]:5173
```

`::1` is the IPv6 equivalent of `127.0.0.1`.

That means your current Vite server is only accepting connections from the ThinkPad itself.

**Yet your MacBook can still access it.**

Why? Because from Vite's perspective, the connection is coming from the SSH server running locally on the ThinkPad.

Vite doesn't need to know that your browser is actually on a different computer in a different location.

# 7. What happens when you open a Svelte page?

Let's trace an actual request.

You open this on your MacBook:

```text
http://localhost:5173/products
```

### Step 1 — Browser creates a request

Safari creates an HTTP request similar to:

```http
GET /products HTTP/1.1
Host: localhost:5173
```

### Step 2 — The request reaches SSH

Your MacBook's operating system sees that the destination is localhost.

It delivers the connection to the SSH client listening on port `5173`.

### Step 3 — SSH creates a forwarding channel

SSH creates a logical channel inside the existing encrypted SSH connection.

It asks the remote SSH server to establish a connection to:

```text
localhost:5173
```

### Step 4 — The ThinkPad contacts Vite

The SSH server on your ThinkPad creates a new local TCP connection to your Vite server.

Vite processes the request, performs any necessary compilation, and runs the relevant SvelteKit server-side code.

### Step 5 — The response travels back

```text
Vite
  ↓
ThinkPad SSH server
  ↓
Encrypted SSH channel
  ↓
Cloudflare Tunnel
  ↓
MacBook SSH client
  ↓
Safari
```

Your MacBook receives the HTML, CSS, JavaScript, images and other assets.

Safari renders them locally.

From Safari's perspective, it's communicating with an ordinary local development server.

# 8. Why Vite Hot Module Replacement also works

Vite uses WebSockets for Hot Module Replacement (HMR).

Unlike an ordinary HTTP request, a WebSocket establishes a long-lived, bidirectional communication channel between the browser and the development server.

SSH forwarding operates at the TCP level. It doesn't need to understand HTTP, SvelteKit, Vite or WebSockets.

It simply transports the bytes.

So when you edit:

```text
src/routes/+page.svelte
```

The following happens:

```text
You press :w in Neovim
          │
          ▼
File saved on ThinkPad
          │
          ▼
Vite detects filesystem change
          │
          ▼
Vite recompiles affected module
          │
          ▼
WebSocket HMR notification
          │
          ▼
SSH port forwarding
          │
          ▼
MacBook browser updates the page
```

There are actually two different uses of WebSockets here:

- Cloudflare uses a WebSocket connection to transport SSH from your MacBook to its network.
- Vite uses a WebSocket connection inside the SSH forwarding channel to communicate with your browser.

One communication protocol is being carried inside another.

This is called **encapsulation**.

# 9. How one SSH connection handles multiple applications

You might think we need five separate connections for five development ports.

We don't.

SSH supports a concept called **multiplexing**, where multiple independent logical channels can travel through a single SSH transport connection.

```text
             One encrypted SSH connection
┌─────────────────────────────────────────────────┐
│                                                 │
│  Channel 1    Interactive terminal               │
│  Channel 2    SvelteKit HTTP request              │
│  Channel 3    Vite HMR WebSocket                 │
│  Channel 4    Storybook HTTP request             │
│  Channel 5    API request                        │
│  Channel 6    Another browser connection         │
│                                                 │
└─────────────────────────────────────────────────┘
```

The channels are created and closed as needed. A single forwarded port can support many simultaneous browser connections.

That's why you can simultaneously:

- Write code in Neovim.
- Run database migrations.
- Browse your Svelte application.
- Test API endpoints.
- View Storybook.
- Run builds.

All through one SSH session.

And because the forwarding is TCP-based, it isn't limited to web development.

You could also forward:

| Technology | Default port |
|---|---:|
| PostgreSQL | 5432 |
| MySQL | 3306 |
| Redis | 6379 |
| MongoDB | 27017 |
| Jupyter Notebook | 8888 |

For example, you could run PostgreSQL on your ThinkPad and use a native database GUI on your MacBook without exposing PostgreSQL publicly.

# 10. What role does your existing VPN play?

Your V2Ray setup and Cloudflare Tunnel solve different problems.

| Technology | Responsibility |
|---|---|
| Throne / V2Box | Internet connectivity |
| AWS Lightsail | Hosts your V2Ray server |
| Cloudflare DNS | Provides a stable hostname |
| Cloudflare Tunnel | Makes your ThinkPad reachable behind NAT |
| Cloudflare Access | Identity-based access control |
| SSH | Encrypted remote shell and TCP forwarding |
| tmux | Persistent terminal sessions |
| Nix | Reproducible development environments |

Your VPN handles the underlying Internet connectivity according to its routing rules.

Cloudflare Tunnel establishes its own connections using that available connectivity.

SSH then runs through Cloudflare.

Your application protocols run inside SSH.

Conceptually, you have several layers:

```text
┌──────────────────────────────────────────┐
│ Application: SvelteKit, API, Storybook   │
├──────────────────────────────────────────┤
│ HTTP / WebSocket                         │
├──────────────────────────────────────────┤
│ SSH encryption and port forwarding       │
├──────────────────────────────────────────┤
│ Cloudflare Access and Tunnel transport   │
├──────────────────────────────────────────┤
│ Existing VPN routing, where applicable   │
├──────────────────────────────────────────┤
│ Wi-Fi / Mobile hotspot / Internet        │
└──────────────────────────────────────────┘
```

We didn't need to replace your VPN or turn it off.

# 11. Can Cloudflare read your code?

This is another interesting aspect of the architecture.

Cloudflare terminates its own encrypted transport connections, but **SSH establishes another layer of encryption directly between your MacBook and ThinkPad.**

```text
MacBook                Cloudflare                ThinkPad
   │                       │                         │
   │◄──── SSH end-to-end encrypted connection ──────►│
   │                       │                         │
   │◄── TLS connection ───►│◄── QUIC connection ───►│
```

Cloudflare can see connection metadata, identity information, traffic volume and timing, but it cannot ordinarily read the encrypted SSH application payload.

That includes your:

- Terminal contents.
- Source code displayed in Neovim.
- Forwarded HTTP requests.
- Forwarded API responses.
- Database traffic inside SSH forwarding.

This is also why verifying your ThinkPad's SSH host key was important.

If we had instead exposed each development application directly through an HTTP Cloudflare Tunnel, the encryption and trust boundaries would have been different.

Keeping the development ports inside SSH was a deliberate architectural choice.

# 12. Why everything survives when you shut down your MacBook

This is where tmux comes in.

Normally, an interactive remote terminal has a lifecycle tied to its SSH connection.

```text
SSH connection
    └── Zsh
         └── Neovim
```

When SSH disconnects, the terminal disappears, and processes associated with it may terminate.

With tmux, the architecture is different.

```text
ThinkPad
│
├── cloudflared-suvannabhumi.service
│
├── sshd.service
│    └── SSH connection
│         └── tmux client
│
└── tmux server
     ├── Neovim
     ├── Vite
     ├── API server
     └── Build processes
```

The tmux server lives independently of the current SSH client.

I checked your actual running Vite process earlier. Its process ancestry was:

```text
systemd
  └── tmux: server
       └── zsh
            └── npm run dev
                 └── turbo
                      └── pnpm
                           └── Node.js
```

That's why your application continued running after you closed Ghostty.

When you reconnect, you're not restoring a development environment from scratch. You're reconnecting to an environment that never stopped running.

Of course, an actual ThinkPad reboot would still terminate those processes.

# 13. Where is the computation happening?

This is the biggest practical benefit for your particular hardware combination.

| Operation | ThinkPad | MacBook Neo |
|---|:---:|:---:|
| Git repository storage | ✅ | |
| Nix development shell | ✅ | |
| Neovim | ✅ | |
| Language servers | ✅ | |
| TypeScript checking | ✅ | |
| Svelte compilation | ✅ | |
| Server-side rendering | ✅ | |
| Backend API | ✅ | |
| Database | ✅ | |
| Docker containers | ✅ | |
| Build processes | ✅ | |
| Terminal rendering | | ✅ |
| Browser rendering | | ✅ |
| Client-side JavaScript | | ✅ |
| Browser DevTools | | ✅ |

Unlike remote desktop software, SSH doesn't continuously transmit a video of your ThinkPad's screen.

When you type in Neovim, the MacBook sends keyboard input and receives terminal updates.

This generally requires remarkably little bandwidth. Browser assets, large API responses and file transfers will still consume mobile data, of course.

The main trade-off is latency. Terminal responsiveness depends on the network round-trip time. Your editor is executing remotely, so a poor mobile connection may introduce noticeable typing delay.

# 14. You can actually observe the networking yourself

If you're interested in learning networking further, try these commands.

### On your MacBook, before connecting

```sh
lsof -nP -iTCP:5173 -sTCP:LISTEN
```

Assuming nothing else is using that port, you'll see nothing.

Now connect:

```sh
ssh home-dev
```

Open another Ghostty window on your MacBook and run:

```sh
lsof -nP -iTCP:5173 -sTCP:LISTEN
```

You should see that the process listening on port `5173` is **`ssh`**, not Node.js.

### On your ThinkPad

Inside your SSH session, run:

```sh
ss -ltnp 'sport = :5173'
```

You'll see that the process listening on port `5173` is **Node.js**, not SSH.

Same port number. Two machines. Two different processes. Connected through an encrypted tunnel.

The Cloudflare service starts on demand through `tv access` and stays off after a reboot. Check its status with:

```sh
systemctl status cloudflared-suvannabhumi
```

And see SSH's detailed connection establishment from your MacBook:

```sh
ssh -v home-dev
```

---

## What you've actually built

You now have a personal remote development architecture combining several fundamental networking and operating system concepts:

- **NAT traversal through outbound connections**
- **Reverse tunneling**
- **DNS-based service discovery**
- **Zero Trust identity-based access**
- **Public key authentication**
- **End-to-end encryption**
- **TCP port forwarding**
- **SSH channel multiplexing**
- **Persistent terminal sessions**
- **Declarative infrastructure with Nix**

And all of that complexity has been abstracted behind a single command:

```sh
ssh home-dev
```

That's the beauty of good infrastructure. You solve the complexity once, declare it in your configuration, and then forget about it during your everyday work.

Your ThinkPad is no longer just a laptop. **It's your personal development server, and your MacBook Neo is your portable workstation.**
