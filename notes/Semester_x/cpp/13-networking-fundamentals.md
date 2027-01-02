# Networking Fundamentals

*C++ Learning Roadmap – 12-Month Checklist*

> **Intuition:** A network is a postal system for computers. A message is cut into packets, each packet is put into envelopes inside envelopes (each layer adds its own address label), the packets travel through many sorting offices, and the receiving computer unwraps the envelopes in reverse order and reassembles the message. Every part of network programming is about one of four questions: *where* is the other computer (addresses, ports, names), *how reliably* does the data arrive (TCP or UDP), *in what form* are the bytes on the wire (byte order and framing), and *what happens when something goes wrong* (errors and timeouts).

**Scope.** This is topic 13 of the roadmap in `topics/Semester_x/c++.md`, the second topic of Phase 3; it covers the eight bullets of "Networking Fundamentals": the OSI and TCP/IP models; IP addresses, ports and sockets; TCP and UDP; DNS; the TCP connection lifecycle; blocking and non-blocking I/O; network byte order; and network error handling. It builds directly on topic 12 (a socket is a file descriptor, so descriptors, `errno`, `EINTR`, partial transfers, RAII wrappers and pipes all apply), and it prepares topic 14 (socket programming in C++), topic 16 (asynchronous I/O) and topic 17 (HTTP). This topic is the *concepts and the mechanics*: the programs use the socket calls just enough to observe the behaviour, while complete clients and servers are the subject of topic 14. **All programs talk only over the loopback interface (127.0.0.1) inside one machine, or build byte strings by hand; none contacts the Internet**, so their outputs are deterministic. The programs use the Linux socket interface (POSIX sockets) and were compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` (GCC 13) and run; process ids, port numbers and times are never printed, only facts that are the same on every run. Material beyond the syllabus (IPv6 details, TLS, routing protocols, congestion control algorithms, `epoll`) is marked *(supplementary)*.

---

## 1. Introduction and Overview

**What the topic is about.** The model and the mechanics of computer networks as seen by a programmer: the layered structure of network software, how machines and programs are addressed, the two transport protocols (TCP and UDP) and their different guarantees, how names become addresses (DNS), how a TCP connection is opened, used and closed, how a program waits for the network without freezing (blocking, non-blocking and multiplexed I/O), how numbers are laid out in packets (byte order), and how to handle the many ways in which networks fail.

**Why it matters.** Almost every modern program talks to another one: web servers and browsers, databases, message brokers, microservices, trading gateways, game servers. The programmer who does not know that TCP is a stream without message boundaries writes code that fails one time in a thousand; the one who does not know about timeouts writes servers that hang forever; the one who ignores byte order writes a protocol that works on one machine only.

**The problem it addresses.** Networks are unreliable, slow compared with memory, shared, and connect machines of different designs. Layering hides the complexity: each layer offers a simple service (an address, a reliable stream) built on the one below. The programmer must still know what each layer promises, and what it does not.

**Relevance within the subject.** Topic 14 turns these concepts into working C++ clients and servers, topic 15 adds threads, topic 16 adds event-driven I/O and Asio, topic 17 builds HTTP on top of TCP, and the later topics on web frameworks, databases (PostgreSQL protocol) and load balancing rest on all of it.

**Prerequisites.** File descriptors, `errno`, partial reads and writes, signals such as `SIGPIPE`, and RAII wrappers (topic 12); bitwise operations and integer types (topic 1); classes and exceptions (topics 2 and 4).

**Major components.**

```mermaid
flowchart TD
    T["Networking Fundamentals"] --> M["Model"]
    T --> A["Addressing"]
    T --> P["Protocols"]
    T --> IO["Programming"]
    T --> R["Robustness"]
    M --> M1["OSI and TCP/IP models"]
    A --> A1["IP addresses, ports, sockets"]
    A --> A2["DNS"]
    P --> P1["TCP and UDP"]
    P --> P2["TCP connection lifecycle"]
    P --> P3["Network byte order"]
    IO --> I1["Blocking and non-blocking I/O"]
    R --> R1["Network error handling"]
```

*Figure 1. Topic hierarchy. The model explains the structure, addressing and protocols define what goes on the wire, programming is how a C++ program waits for and exchanges data, and robustness is how it survives failures.*

---

## 2. Fundamental Concepts and Definitions

### 2.1 OSI and TCP/IP models

**Definition.** A **network protocol** is a set of rules for exchanging messages. A **layered model** divides the communication software into layers, each using the services of the layer below and offering a service to the layer above. The **OSI reference model** has seven layers (physical, data link, network, transport, session, presentation, application); the **TCP/IP model**, which describes the Internet as it is built, has four (link, internet, transport, application). **Encapsulation** is the process by which each layer adds its own **header** (and sometimes a trailer) to the data received from above; the unit at each layer is called a **protocol data unit** (PDU).

**Intuition.** Sending a letter inside an envelope, inside a postal bag, inside a lorry: each carrier reads only its own label (the lorry the destination city, the postman the street address) and neither opens the inner envelope. The receiver removes the wrappers in reverse order.

**Purpose and significance.** Layering lets each problem be solved once, independently: the electrical signalling need not know about web pages, and a web browser does not care whether the link is Wi-Fi or fibre. Protocols can be replaced at one layer (Wi-Fi for Ethernet, IPv6 for IPv4) without changing the others. It also gives a common vocabulary ("a layer 4 load balancer").

**Detailed explanation.** *Layers of the TCP/IP model.* **Link** (OSI 1 and 2): moves frames between machines on the same local network (Ethernet, Wi-Fi), using **MAC addresses** (48 bits) and a **maximum transmission unit** (MTU, 1500 bytes of payload for Ethernet). **Internet** (OSI 3): the **Internet Protocol (IP)** delivers **packets** across many networks, using IP addresses, with routers forwarding packets hop by hop on a best-effort basis (packets may be lost, duplicated or reordered). **Transport** (OSI 4): delivers data between *programs* on the two machines, identified by **port numbers**: **TCP** gives a reliable ordered byte stream, **UDP** gives unreliable datagrams. **Application** (OSI 5 to 7): the protocols of the programs themselves (HTTP, DNS, SMTP, SSH, the PostgreSQL protocol). The OSI "session" and "presentation" layers (dialogue control, data representation and encryption) do not exist separately in practice; TLS, for example, sits between the transport and the application. *Encapsulation in Program 1.* The program builds, byte by byte, a complete Ethernet frame that carries an IPv4 packet that carries a UDP datagram that carries the five bytes `hello`: the frame has $14 + 20 + 8 + 5 = 47$ bytes. The Ethernet header holds the destination and source MAC addresses and the **EtherType** `0x0800` (the payload is IPv4). The IPv4 header holds, among others, the version and header length (`0x45`: version 4, 5 words of 4 bytes), the total length (`0x0021` = 33 = 20 + 8 + 5), a time-to-live (TTL, 64, decremented by each router so that a looping packet dies), the protocol number (17 = UDP; 6 = TCP), a header checksum, and the source and destination addresses (192.168.1.10 and 192.168.1.20). The UDP header holds the ports (40000 and 5000), a length (13) and a checksum (0, meaning "not computed", allowed for UDP over IPv4). The receiver reads the frame from the outside in: EtherType tells which protocol interprets the next bytes, the IP protocol field selects UDP, the destination port selects the receiving program. *The IPv4 header checksum* protects the header only: the 16-bit words are added with end-around carry and the result complemented; a receiver adds all words including the checksum and must obtain `0xFFFF` (the verification in Program 1 returns true); after the program changes the TTL byte, verification fails, which is why a router that decrements the TTL must recompute the checksum. *Where the operating system stops.* The kernel implements the link driver, IP, TCP and UDP; the application reaches the transport layer through the **socket** interface (Section 2.2). *Names of the PDUs*: frame (link), packet (IP), segment (TCP), datagram (UDP), message (application).

**Types and classifications.**

| OSI layer | TCP/IP layer | PDU | Addressing | Examples |
|---|---|---|---|---|
| 7 Application | Application | message | URL, host name | HTTP, DNS, SMTP, SSH |
| 6 Presentation | (Application) | | | encoding, TLS |
| 5 Session | (Application) | | | sessions, RPC |
| 4 Transport | Transport | segment, datagram | port | TCP, UDP |
| 3 Network | Internet | packet | IP address | IPv4, IPv6, ICMP |
| 2 Data link | Link | frame | MAC address | Ethernet, Wi-Fi |
| 1 Physical | | bits | | cables, radio |

| Protocol number (IP header) | Protocol |
|---|---|
| 1 | ICMP (ping, errors) |
| 6 | TCP |
| 17 | UDP |

**Formulation.** The overhead of encapsulation and the IPv4 header checksum are
$$\eta = \frac{\text{payload}}{\text{payload} + \sum \text{headers}}, \qquad C = \lnot \left( \sum_i w_i \right)_{\text{end-around carry}}$$
*Legend:* $\eta$ the efficiency (useful fraction of the bytes sent), $w_i$ the 16-bit words of the header with the checksum field set to 0, $\lnot$ bitwise complement, $C$ the value stored in the checksum field. *Meaning:* headers are pure overhead; the checksum lets the receiver detect corruption of the header. *Reasoning:* a sum with carries folded back is a one's complement sum, whose complement added to it gives all ones. *Assumptions:* the checksum covers the header only (not the data); it detects most but not all errors. *Use:* estimating protocol overhead and validating headers. *Example:* Program 1: $\eta = 5/47 = 10.6$ percent for the five-byte payload ($42$ of the $47$ bytes are headers). For a full TCP segment on Ethernet (1460 bytes of data, headers $14 + 20 + 20 = 54$): $\eta = 1460/1514 = 96.4$ percent.

**Short example.**

```text
application data "hello"
+ UDP header  (ports 40000 -> 5000)      -> datagram
+ IPv4 header (192.168.1.10 -> .20)      -> packet
+ Ethernet header (EtherType 0x0800)     -> frame, 47 bytes
```

**Visual representation.**

```mermaid
flowchart TD
    A["Application: 'hello'"] -->|"add UDP header"| U["Transport: UDP datagram, 13 bytes"]
    U -->|"add IPv4 header"| I["Internet: IP packet, 33 bytes"]
    I -->|"add Ethernet header"| F["Link: Ethernet frame, 47 bytes"]
    F -->|"wire"| R["receiver strips headers in reverse order"]
```

*Figure 2. Encapsulation of Program 1. Each layer prepends its header to what it receives from above; the receiver removes the headers in the opposite order, using the type fields (EtherType, protocol number, port) to choose the next interpreter.*

**Practical relevance.** Reading packet captures (Wireshark, `tcpdump`), understanding firewalls and load balancers (layer 3, 4 or 7), choosing message sizes that fit the MTU, and debugging "it works on my machine" problems by asking at which layer the failure occurs (cable, address, port, application).

### 2.2 IP addresses, ports and sockets

**Definition.** An **IPv4 address** is a 32-bit number that identifies a network interface, written as four decimal bytes (`192.168.10.77`); an **IPv6 address** has 128 bits *(supplementary)*. A **subnet** is a range of addresses sharing a **prefix**, written in **CIDR** notation `address/n` where $n$ is the prefix length in bits. A **port** is a 16-bit number that identifies a program (an endpoint) on a machine. A **socket** is the operating system's endpoint for communication, created by `socket()` and referred to by a file descriptor; a socket bound to an address is named by an **(IP address, port) pair**. A TCP **connection** is identified by the **5-tuple** (protocol, source address, source port, destination address, destination port).

**Intuition.** The IP address is the street address of a building, the port is the apartment number inside it, and a socket is the front door of one apartment through which conversations go in and out. A conversation (connection) is identified by both ends: my building and apartment, your building and apartment.

**Purpose and significance.** Addresses route packets to the right machine; ports let many programs share one machine (web server on 80, database on 5432, SSH on 22) and let one server talk to many clients at once. Subnets organise address space and determine which machines are reachable directly and which through a router.

**Detailed explanation.** *IPv4 structure.* An address splits into a **network part** (the first $n$ bits) and a **host part** (the remaining $32 - n$). The **subnet mask** has $n$ ones followed by zeros. The **network address** is the address ANDed with the mask (host bits all 0), the **broadcast address** the network address with host bits all 1; these two are not assigned to hosts, so a subnet has $2^{32-n} - 2$ usable addresses. Program 2 computes for `192.168.10.77/26`: mask `255.255.255.192`, network `192.168.10.64`, broadcast `192.168.10.127`, 62 usable hosts. *Special ranges.* `127.0.0.0/8` is **loopback** (the machine itself; `127.0.0.1` is `localhost`); `10.0.0.0/8`, `172.16.0.0/12` and `192.168.0.0/16` are **private** (not routed on the Internet; home and company networks use them behind NAT); `169.254.0.0/16` is link-local; `0.0.0.0` means "any interface" when binding; `255.255.255.255` is the limited broadcast. *Text and binary forms.* `inet_pton` converts text to the binary form (and reports 0 for an invalid string such as `300.1.1.1`), `inet_ntop` converts back; the binary form is stored in **network byte order** (Section 2.7) in `struct in_addr`. *Ports.* 0 to 1023 are **well-known** (HTTP 80, HTTPS 443, SSH 22; binding needs privilege on Linux), 1024 to 49151 **registered**, 49152 to 65535 dynamic (IANA); Linux actually picks **ephemeral** client ports from `/proc/sys/net/ipv4/ip_local_port_range` (default 32768 to 60999). *Sockets in code.* `socket(AF_INET, SOCK_STREAM, 0)` creates a TCP socket, `SOCK_DGRAM` a UDP socket; the address is passed as `struct sockaddr_in` (16 bytes: family, port, address, padding) cast to `struct sockaddr*`. A server calls `bind` (choose local address and port; port 0 asks the kernel for any free port, and `getsockname` reads which one was chosen, as in Program 2), `listen` (mark the socket as accepting connections) and `accept` (get a *new* socket for each client); a client calls `connect`, and the kernel chooses a free ephemeral source port (its local port in Program 2 lies inside the range read from `/proc`). *One server port, many connections.* Two clients connected to the same server port have different 5-tuples (different client ports), so the kernel can tell their packets apart: in Program 2 the two connections from one machine get different source ports. The **listening socket** and the **connected sockets** returned by `accept` are different sockets sharing the server port. *NAT* *(supplementary)*: a home router rewrites private source addresses and ports into its public address, so many private hosts share one public address.

**Types and classifications.**

| Range | Purpose |
|---|---|
| `127.0.0.0/8` | loopback: traffic stays inside the machine |
| `10/8`, `172.16/12`, `192.168/16` | private networks |
| `169.254/16` | link-local (self-assigned) |
| `224.0.0.0/4` | multicast |
| `0.0.0.0` | "any address" (bind), "this host" |
| all others | public Internet addresses |

| Port class | Range | Use |
|---|---|---|
| Well-known | 0 to 1023 | standard services, privileged to bind |
| Registered | 1024 to 49151 | applications (databases, proxies) |
| Dynamic / ephemeral | 49152 to 65535 (Linux: 32768 to 60999) | source ports of clients |

**Formulation.** For an address $a$ and prefix length $n$:
$$\text{mask} = \underbrace{1\cdots1}_{n}\underbrace{0\cdots0}_{32-n}, \quad \text{net} = a \,\&\, \text{mask}, \quad \text{bcast} = \text{net} \mid \lnot\text{mask}, \quad \text{hosts} = 2^{32-n} - 2$$
*Legend:* $\&$ bitwise and, $\mid$ bitwise or, $\lnot$ complement (32 bits). *Meaning:* the block of addresses that share the prefix and how many hosts fit. *Reasoning:* the host bits are free, $32 - n$ of them; the all-zero and all-one host parts are reserved. *Assumptions:* IPv4 subnet with $n \le 30$ (for $/31$ and $/32$ special rules apply). *Use:* planning networks and deciding whether two addresses are on the same subnet ($a \,\&\, \text{mask}$ equal). *Example:* $192.168.10.77/26$: mask $= 255.255.255.192$, net $= 192.168.10.64$, broadcast $= 192.168.10.127$, hosts $= 2^6 - 2 = 62$.

**Short example.**

```text
server: socket, bind(127.0.0.1:0) -> OS picks a port, listen
client: socket, connect(127.0.0.1:port)
5-tuple: (TCP, 127.0.0.1, 41236, 127.0.0.1, 43210)
second client: source port differs -> a different connection
```

**Visual representation.**

```mermaid
flowchart LR
    subgraph C["client machine 192.0.2.5"]
        C1["socket :41236"]
        C2["socket :41237"]
    end
    subgraph S["server machine 198.51.100.7"]
        L["listening socket :443"]
        A1["accepted socket: client :41236"]
        A2["accepted socket: client :41237"]
    end
    C1 --> L
    C2 --> L
    L -.->|"accept()"| A1
    L -.->|"accept()"| A2
```

*Figure 3. Two connections from one client to one server port. The server keeps one listening socket on port 443 and gets one new connected socket per client connection; the source ports make the 5-tuples different.*

**Practical relevance.** Configuring servers (bind to `127.0.0.1` for local-only, to `0.0.0.0` for all interfaces), firewall rules by address range and port, container networking (private ranges), diagnosing "address already in use" and port exhaustion, and reading `ss -tn` output.

### 2.3 TCP and UDP

**Definition.** **TCP** (Transmission Control Protocol) provides a **connection-oriented, reliable, ordered byte stream** between two programs: data arrives complete, in order and without duplicates, or the connection reports failure. **UDP** (User Datagram Protocol) provides **connectionless, unreliable datagram** delivery: each datagram is sent independently, may be lost, duplicated or reordered, and is delivered whole or not at all.

**Intuition.** TCP is a telephone call: you dial first (connection), speak continuously, the line guarantees that words come out in the order spoken, and there is no notion of "sentences", only a flow of sound. UDP is sending postcards: each is separate, has its own address, and there is no promise that all arrive or in which order.

**Purpose and significance.** Programs need different trade-offs. Most need reliability (web pages, files, databases), and TCP provides it so that applications need not. Some prefer timeliness to completeness (live video, games, voice, DNS queries, telemetry): a late packet is worthless, and UDP lets the application decide what to do about loss.

**Detailed explanation.** *TCP mechanisms.* Every byte has a **sequence number**; the receiver sends **acknowledgements** saying how much it has received in order; the sender **retransmits** after a timeout or several duplicate acknowledgements; a **checksum** covers header and data; **flow control** uses a **receive window**, the amount the receiver is willing to buffer, so a fast sender cannot overrun a slow receiver; **congestion control** reduces the sending rate when loss suggests an overloaded network. *Stream, not messages.* Program 3 sends `abc` and `def` with two `send` calls and then closes its sending side; the receiver, with a 4-byte buffer, reads `abcd` and `ef`: the **boundaries of the sends are not preserved**, only the order of the bytes. A `recv` may return any number of bytes between 1 and the buffer size, so an application protocol must define its own **framing**: a fixed length, a length prefix (for example a 4-byte big-endian length followed by the body), or a delimiter (as in HTTP headers, which end with an empty line). End of stream is signalled by `recv` returning 0 after the peer closed or shut down its writing side. *UDP.* The UDP header has just four fields (source port, destination port, length, checksum), 8 bytes in all. Program 3 sends two datagrams of 3 and 5 bytes to a socket; two calls of `recvfrom` return them separately, each with its own length. If the receive buffer is smaller than the datagram, the **excess is silently discarded**: reading the 5-byte datagram into a 2-byte buffer yields `de` and, with `MSG_TRUNC`, the real length 5. The maximum UDP payload is 65 507 bytes (65 535 minus IP and UDP headers), but datagrams larger than the path MTU are fragmented by IP, which increases the chance of loss, so applications keep them under about 1400 bytes. A UDP `sendto` to a port where nobody listens *succeeds* (in Program 3) because UDP has no connection; at most an ICMP error comes back later. *Choosing.* Use TCP unless there is a reason not to. QUIC, the basis of HTTP/3, implements reliability and multiplexing on top of UDP *(supplementary)*.

**Types and classifications.**

| Property | TCP | UDP |
|---|---|---|
| Connection | yes (handshake before data) | no |
| Reliability | yes: acknowledgements, retransmission | no |
| Ordering | in order | not guaranteed |
| Unit of data | byte stream (no boundaries) | datagram (boundaries kept) |
| Flow and congestion control | yes | no (application's job) |
| Header size | 20 bytes or more | 8 bytes |
| Startup cost | 1 round trip for the handshake | none |
| Typical uses | HTTP, SSH, databases, file transfer, e-mail | DNS, streaming, VoIP, games, telemetry |
| Socket type | `SOCK_STREAM` | `SOCK_DGRAM` |

| Framing method | How the receiver finds the end of a message | Example |
|---|---|---|
| Fixed size | always $n$ bytes | simple binary records |
| Length prefix | read the length field, then that many bytes | PostgreSQL, gRPC, many RPC protocols |
| Delimiter | read until a marker | HTTP headers, line protocols (`\r\n`) |
| Close | end of stream marks the end | simple file transfers |

**Formulation.** The throughput of one TCP connection is limited by the window and the round-trip time (RTT):
$$\text{throughput} \le \frac{W}{\text{RTT}}, \qquad \text{BDP} = \text{bandwidth} \times \text{RTT}$$
*Legend:* $W$ the window (bytes that may be in flight unacknowledged), RTT the round-trip time in seconds, BDP the **bandwidth-delay product**: the number of bytes needed in flight to keep a link full. *Meaning:* the sender can transmit at most one window per round trip. *Reasoning:* after sending $W$ bytes it must wait for the first acknowledgement, which arrives one RTT after sending. *Assumptions:* no loss, window constant. *Use:* explaining why a long-distance transfer is slow with small buffers and choosing buffer sizes. *Example:* $W = 65\,536$ bytes, RTT $= 50$ ms: at most $1.31$ MB/s, about $10.5$ Mbit/s, even on a gigabit link; a 100 Mbit/s link with 20 ms RTT has BDP $= 12.5 \cdot 10^6\,\text{B/s} \times 0.02\,\text{s} = 250\,000$ bytes.

**Short example.**

```text
TCP: send "abc", send "def"  -> recv(4) "abcd", recv(4) "ef"
UDP: sendto "abc", sendto "defgh"
     recvfrom -> "abc" (3 bytes), recvfrom -> "defgh" (5 bytes)
```

**Visual representation.**

```mermaid
sequenceDiagram
    participant A as Sender
    participant B as Receiver
    Note over A,B: TCP stream, boundaries not kept
    A->>B: send abc
    A->>B: send def
    B-->>B: recv 4 bytes gives abcd
    B-->>B: recv 4 bytes gives ef
    Note over A,B: UDP datagrams, boundaries kept
    A->>B: datagram abc
    A->>B: datagram defgh
    B-->>B: recvfrom gives abc
    B-->>B: recvfrom gives defgh
```

*Figure 4. The central difference. TCP delivers the same bytes in the same order but in chunks that need not match the sends; UDP delivers exactly the datagrams that arrive, one per call.*

**Practical relevance.** Every protocol design starts with this choice and the framing decision; a frequent production bug is code that assumes one `recv` returns one message (it works on a fast local network and fails under load or with larger messages).

### 2.4 DNS

**Definition.** The **Domain Name System (DNS)** is a distributed, hierarchical database that maps human-readable **domain names** (`www.example.com`) to data, above all to IP addresses. A **resource record** has a name, a type (A for an IPv4 address, AAAA for IPv6, CNAME for an alias, MX for mail servers, NS for name servers, TXT for text, PTR for reverse lookup), a class, a **time to live** (TTL) and data. A **resolver** is the software that answers a program's name lookups.

**Intuition.** A telephone directory that nobody owns entirely: the directory for "example.com" is kept by its owner, the directory of all ".com" names points to those, and a root directory points to the ".com" keepers. Your resolver asks down the chain and remembers the answers for a while.

**Purpose and significance.** People and programs use names; the network needs addresses. Names can stay the same when addresses change (servers move), and one name can map to several addresses (load distribution). Nearly every connection starts with a DNS lookup, so its speed and failures affect everything.

**Detailed explanation.** *The hierarchy.* Names are read right to left: the root, then the top-level domain (`com`), then `example`, then `www`. Each level is served by **authoritative name servers** that know the records of their zone and the delegation to the zones below. *Resolution.* A program calls `getaddrinfo`; the C library's **stub resolver** consults `/etc/hosts` and the configured name servers (`/etc/resolv.conf`, order in `/etc/nsswitch.conf`) and sends a query to a **recursive resolver** (from the ISP, company or a public service), which does the work of asking the root, the TLD and the authoritative servers, and **caches** each answer for its TTL, so repeated lookups are fast. *Message format (Program 4).* A DNS message starts with a 12-byte header (transaction id, flags, and the counts of questions, answers, authority and additional records), then the question: the **QNAME**, encoded as a sequence of labels each preceded by its length and ended by a zero byte (`www.example.com` becomes `[3]www[7]example[3]com[0]`, 17 bytes for the 15 characters), followed by QTYPE (A = 1) and QCLASS (IN = 1); the query is $12 + 17 + 4 = 33$ bytes. An answer record repeats the name, usually as a **compression pointer** (two bytes, the top two bits `11` and a 14-bit offset: `0xC00C` points to offset 12, where the question's name begins), then type, class, TTL (300 seconds in the program), data length and data (four bytes for an A record). Program 4 builds the query, builds a response, and parses both, including following the compression pointer. *Transport.* DNS uses UDP port 53 for ordinary queries and falls back to TCP for large answers (and for zone transfers). *In a C++ program.* `getaddrinfo(node, service, &hints, &result)` returns a linked list of `addrinfo` structures (possibly several addresses, IPv4 and IPv6) ready to pass to `socket` and `connect`; `freeaddrinfo` releases the list; errors are `EAI_*` codes translated by `gai_strerror`. `AI_NUMERICHOST` forbids any lookup: a numeric string such as `203.0.113.5` converts directly (Program 4), and a real name fails at once with `EAI_NONAME`. `localhost` resolves through `/etc/hosts` to `127.0.0.1`. *Hazards.* `getaddrinfo` is **blocking** and can take seconds when a name server does not answer; a server must not call it on its event-loop thread; results may contain several addresses, so a client should try each in turn; a lookup failure (`EAI_AGAIN`, temporary) is different from a missing name (`EAI_NONAME`). The older `gethostbyname` is obsolete and not thread-safe.

**Types and classifications.**

| Record | Meaning | Example |
|---|---|---|
| A | IPv4 address | `www.example.com. 300 IN A 192.0.2.10` |
| AAAA | IPv6 address | `... AAAA 2001:db8::10` |
| CNAME | alias to another name | `www` is an alias of `web.example.com` |
| MX | mail exchanger with priority | `10 mail.example.com` |
| NS | authoritative server of a zone | `ns1.example.com` |
| TXT | free text (verification, SPF) | `"v=spf1 ..."` |
| PTR | address to name (reverse lookup) | `10.2.0.192.in-addr.arpa` |

| Server role | Job |
|---|---|
| Stub resolver (in the C library) | sends the program's question to a recursive resolver |
| Recursive resolver | performs the full lookup and caches |
| Root / TLD server | points to the servers of the next level |
| Authoritative server | holds the records of a zone |

**Formulation.** The size of a DNS query and the encoded size of a name are
$$|\text{query}| = 12 + (|\text{name}| + 2) + 4, \qquad |\text{encoded name}| = |\text{name}| + 2 \text{ (labels and final zero)}$$
*Legend:* $|\text{name}|$ the length of the domain name in characters including the dots. *Meaning:* each dot is replaced by a length byte, plus one leading length byte and one terminating zero byte, so the encoding is two bytes longer than the text. *Reasoning:* $k$ labels need $k$ length bytes, the text has $k - 1$ dots, and the terminator adds one. *Assumptions:* no trailing dot in the text, no compression, a single question. *Use:* computing message sizes and checking that a query fits in the 512-byte classic UDP limit. *Example:* `www.example.com`: $|\text{name}| = 15$, encoded $17$, query $12 + 17 + 4 = 33$ bytes; a compression pointer uses 2 bytes instead of 17, saving 15.

**Short example.**

```text
name  : www.example.com
QNAME : 03 'www' 07 'example' 03 'com' 00     (17 bytes)
query : 12 header + 17 + 4 = 33 bytes
answer: C0 0C  01 00 01  00 00 01 2C  00 04  C0 00 02 0A
        ptr    A  IN     TTL 300      len 4  192.0.2.10
```

**Visual representation.**

```mermaid
flowchart LR
    P["program: getaddrinfo('www.example.com')"] --> S["stub resolver: /etc/hosts, cache"]
    S --> R["recursive resolver"]
    R -->|"1. who serves .com?"| Root["root servers"]
    R -->|"2. who serves example.com?"| TLD[".com servers"]
    R -->|"3. address of www?"| Auth["authoritative server of example.com"]
    Auth -->|"A 192.0.2.10, TTL 300"| R
    R -->|"answer, cached for the TTL"| S
    S --> P
```

*Figure 5. Resolution of a name. The program asks its stub resolver, which asks a recursive resolver; the recursive resolver walks down the hierarchy (root, top-level domain, authoritative server) and returns and caches the answer for its TTL.*

**Practical relevance.** Every client that connects to a host name, service discovery in clusters, load distribution by several A records, diagnosing outages (`dig`, `nslookup`, `getent hosts`), and the security issues of the DNS (cache poisoning, DNSSEC) *(supplementary)*.

### 2.5 TCP connection lifecycle

**Definition.** A TCP connection passes through defined **states** from creation to deletion. It is **opened** by a three-way handshake (`SYN`, `SYN+ACK`, `ACK`), carries data in both directions, and is **closed** by an exchange of `FIN` segments, one per direction; each side keeps a **state** (for example `LISTEN`, `ESTABLISHED`, `TIME_WAIT`) that determines how it reacts to incoming segments and to calls of the local program.

**Intuition.** Starting a telephone call: "Hello?" (SYN), "Hello, I hear you" (SYN+ACK), "Good, I hear you too" (ACK). Ending it politely: "I have nothing more to say" (FIN), "Understood" (ACK), and later the other person says the same. The one who hangs up first stays on the line for a short while in case the last "goodbye" was lost (TIME_WAIT).

**Purpose and significance.** The handshake makes both sides agree on initial sequence numbers and confirms that both directions work before data is sent; the closing exchange makes sure that all data has been delivered and lets each direction be shut independently. Knowing the states explains many operational facts: sockets stuck in `CLOSE_WAIT` (the program forgot to close), thousands of `TIME_WAIT` sockets (normal, but a limit), "address already in use" after a restart.

**Detailed explanation.** *Opening.* The server calls `listen` (state `LISTEN`). The client's `connect` sends a **SYN** carrying its initial sequence number (state `SYN_SENT`). The server replies **SYN+ACK** (state `SYN_RCVD`), with its own initial number and an acknowledgement of the client's. The client replies **ACK** and is `ESTABLISHED`; when the server receives that ACK, it is too, and `accept` can return the connected socket. The kernel completes handshakes on its own, queueing established connections in the **listen backlog** until the program calls `accept`: in Program 3, `connect` returns before `accept` is called. *Data transfer.* Segments carry data with sequence numbers and acknowledgements in both directions. *Closing.* Each direction is closed separately. The side that calls `close` (or `shutdown(SHUT_WR)`) sends **FIN** and enters `FIN_WAIT_1`; the peer acknowledges (the first side moves to `FIN_WAIT_2`) and enters `CLOSE_WAIT`; the peer's program sees `recv` return 0 (end of stream) but may still **send** (this is a **half-close**); when the peer's program later closes, it sends its own FIN (state `LAST_ACK`), the first side acknowledges and enters **`TIME_WAIT`**, and the peer becomes `CLOSED` on receiving that ACK. In Program 5 the server shuts down its sending side; the client's `read` returns 0 and the kernel reports the client socket in state 8 (`CLOSE_WAIT`), yet the client can still write one byte and the server still receives it. *TIME_WAIT.* The side that closes first waits **2 MSL** (twice the maximum segment lifetime; 60 seconds in all on Linux) before the connection record is deleted, for two reasons: the last ACK may be lost, so the peer may resend its FIN and must get an answer; and old duplicate segments of this connection must die out before the same 5-tuple can be reused. A server that restarts and tries to bind its port while old connections are in `TIME_WAIT` gets `EADDRINUSE` unless it sets the socket option **`SO_REUSEADDR`** before `bind`. *Abortive close.* A segment with the **RST** flag tears the connection down at once; it is sent when a segment arrives for a non-existent connection, and a program can request it with `SO_LINGER` (linger on, timeout 0), after which the peer's `recv` fails with `ECONNRESET` (Section 2.8). *Simultaneous close* (both sides send FIN at once) goes through `CLOSING`. *The state machine as code.* Program 5 implements the transition table of the protocol as a map from (state, event) to the next state and traces three sequences: the client (`CLOSED` to `SYN_SENT` to `ESTABLISHED` to `FIN_WAIT_1` to `FIN_WAIT_2` to `TIME_WAIT` to `CLOSED`), the server (through `LISTEN`, `SYN_RCVD`, `CLOSE_WAIT` and `LAST_ACK`) and a simultaneous close (through `CLOSING`); an event that is not legal in the state (a FIN while in `LISTEN`) is reported as illegal. It also asks the real kernel for the state of loopback sockets with the socket option `TCP_INFO`: `LISTEN` (10), `ESTABLISHED` (1) and `CLOSE_WAIT` (8).

**Types and classifications.**

| State | Meaning | Reached by |
|---|---|---|
| `CLOSED` | no connection | start, end |
| `LISTEN` | server waiting for a SYN | `listen` |
| `SYN_SENT` | client sent SYN | `connect` |
| `SYN_RCVD` | server got SYN, sent SYN+ACK | SYN arrives |
| `ESTABLISHED` | data can flow | handshake complete |
| `FIN_WAIT_1` | sent FIN, waiting for ACK | `close` by this side |
| `FIN_WAIT_2` | FIN acknowledged, waiting for the peer's FIN | ACK of FIN |
| `CLOSE_WAIT` | peer closed, local program has not | FIN arrives |
| `LAST_ACK` | sent own FIN after CLOSE_WAIT | `close` after peer |
| `CLOSING` | both sent FIN simultaneously | FIN in FIN_WAIT_1 |
| `TIME_WAIT` | waiting 2 MSL | last ACK sent |

| Flag | Meaning |
|---|---|
| SYN | synchronise sequence numbers (open) |
| ACK | acknowledgement field is valid |
| FIN | sender has no more data (close) |
| RST | reset: abort the connection |
| PSH | deliver data to the application promptly |

**Formulation.** The cost of opening a connection and the limit on connection rate from one client are
$$t_{\text{first byte}} = \text{RTT}_{\text{handshake}} + \text{RTT}_{\text{request}} = 2\,\text{RTT}, \qquad r_{\max} = \frac{N_{\text{ports}}}{T_{\text{TIME\_WAIT}}}$$
*Legend:* RTT the round-trip time, $N_{\text{ports}}$ the number of usable source ports, $T_{\text{TIME\_WAIT}}$ the time a closed connection is held (60 s). *Meaning:* a new connection needs one round trip before the request can be sent and one more to get the first response byte; a client that closes first cannot sustain more new connections to the same server address and port than $N_{\text{ports}}/T$ per second. *Reasoning:* each closed connection occupies its 5-tuple for $T$ seconds, and only the source port varies. *Assumptions:* the client closes first, one destination address and port, no reuse of connections. *Use:* explaining why connection reuse (HTTP keep-alive, connection pools) matters. *Example:* RTT $= 40$ ms gives $80$ ms to the first response byte (excluding TLS); $N = 60999 - 32768 + 1 = 28\,232$ ports and $T = 60$ s give $r_{\max} \approx 470$ new connections per second.

**Short example.**

```text
client             server
SYN       ------>
          <------  SYN+ACK
ACK       ------>            ESTABLISHED on both sides
... data both ways ...
FIN       ------>            client: FIN_WAIT_1
          <------  ACK       client: FIN_WAIT_2
          <------  FIN       server: LAST_ACK
ACK       ------>            client: TIME_WAIT (60 s), server CLOSED
```

**Visual representation.**

```mermaid
sequenceDiagram
    participant C as Client
    participant S as Server
    C->>S: SYN (seq = x)
    S->>C: SYN+ACK (seq = y, ack = x+1)
    C->>S: ACK (ack = y+1)
    Note over C,S: ESTABLISHED, data flows in both directions
    C->>S: FIN
    S->>C: ACK
    Note over C: FIN_WAIT_2
    S->>C: FIN
    C->>S: ACK
    Note over C: TIME_WAIT for 2 MSL then CLOSED
    Note over S: CLOSED
```

*Figure 6. Opening and closing a TCP connection. Three segments open it; closing takes four (a FIN and an ACK for each direction, the middle two may be combined); the side that closes first ends in TIME_WAIT.*

**Practical relevance.** Reading `ss -tan` output to diagnose a server (many `CLOSE_WAIT` means the application does not close sockets; many `SYN_RECV` suggests a SYN flood or a full backlog), sizing listen backlogs, enabling `SO_REUSEADDR` in servers, using persistent connections, and understanding firewalls and load balancers that track connection states.

### 2.6 Blocking and non-blocking I/O

**Definition.** A socket operation is **blocking** if the calling thread is suspended by the kernel until the operation can make progress or completes (the default). It is **non-blocking** if the call returns immediately: either with the result, or with the error `EAGAIN` (also named `EWOULDBLOCK`) meaning "not possible now, try later". **Multiplexed I/O** (`select`, `poll`, `epoll`) lets one thread wait until *any* of many descriptors is ready. A descriptor is made non-blocking with `fcntl(fd, F_SETFL, flags | O_NONBLOCK)` (or the `SOCK_NONBLOCK` flag at creation).

**Intuition.** A restaurant waiter. A *blocking* waiter stands at one table until the guests have ordered and cannot serve anybody else. A *non-blocking* waiter asks "ready?", hears "not yet", and moves on; to avoid running around uselessly he watches all tables at once (`poll`) and goes to whichever table waves.

**Purpose and significance.** Network operations are slow and unpredictable (a peer may not send for minutes). With blocking calls, one thread can serve only one connection at a time; serving ten thousand clients then needs ten thousand threads. Non-blocking I/O with readiness notification lets a few threads serve very many connections: the basis of event-driven servers (nginx, Node.js, Asio).

**Detailed explanation.** *What can block.* `accept` (no pending connection), `connect` (handshake takes a round trip), `recv` (no data), `send` (send buffer full), `close` with `SO_LINGER`. *Program 6 in detail.* (1) A non-blocking `connect` returns at once, normally with `-1` and `errno == EINPROGRESS` (the handshake is in progress; on loopback it may even complete immediately). The program waits with `poll` for the socket to become **writable** (`POLLOUT`), then reads the result from `getsockopt(SO_ERROR)`: 0 means connected, otherwise an error code such as `ECONNREFUSED`. (2) A non-blocking `recv` on a socket with no data returns `-1` with `EAGAIN`; `poll` with timeout 0 reports 0 descriptors ready; after the peer sends 2 bytes, `poll` reports the socket readable (`POLLIN`) and `recv` returns 2. (3) A blocking socket with a **receive timeout** (`SO_RCVTIMEO`, here 100 ms) makes `recv` return `-1` with `EAGAIN` after the timeout: a simple way to avoid waiting forever. (4) A non-blocking `send` in a loop fills the kernel's send buffer (the peer does not read) and then fails with `EAGAIN`: a **short or refused write is normal**, and the program must keep the unsent data and wait for `POLLOUT`; after the receiver drained every queued byte the socket is writable again. *Readiness, not completion.* `poll` says "a `recv` will not block now"; it says nothing about how many bytes; the program must still loop on `recv` and handle partial results. *`select`, `poll`, `epoll`.* `select` uses bit sets and is limited to 1024 descriptors; `poll` takes an array of `pollfd` structures (descriptor, wanted events, returned events) and scans it on every call, which costs $O(n)$; `epoll` *(supplementary)* keeps the interest set in the kernel and returns only the ready descriptors, $O(\text{ready})$ per call, which is why it is used for very many connections; it also offers **edge-triggered** mode (notify only on a change, so the program must read until `EAGAIN`) besides the default **level-triggered** mode (notify while data remains). *The event loop.* A typical server: create the listening socket (non-blocking), add it and all client sockets to the interest set, loop `poll`; for each ready descriptor call `accept`, `recv` or `send` as appropriate, keep per-connection buffers and state, never call anything that blocks for long. *Alternatives.* A thread (or process) per connection is simple and fine for hundreds of connections; thread pools and event loops scale further; **asynchronous I/O** (`io_uring`, Asio completion handlers) lets the kernel perform the operation and notify on completion (topic 16).

**Types and classifications.**

| Model | Waiting | Threads for $N$ connections | Complexity | Typical use |
|---|---|---|---|---|
| Blocking, one thread per connection | inside the call | $N$ | simplest | small servers, tools |
| Blocking with timeouts | inside the call, limited | $N$ | simple, robust | clients |
| Non-blocking with `poll`/`select` | in one `poll` call | 1 | medium; state machines per connection | moderate numbers of connections |
| Non-blocking with `epoll` *(supplementary)* | in one `epoll_wait` call | 1 (or one per core) | medium | tens of thousands of connections |
| Asynchronous completion (`io_uring`, Asio) | kernel does the I/O | few | highest abstraction | high-performance servers |

| Call | Non-blocking result when it cannot proceed |
|---|---|
| `recv` | $-1$, `EAGAIN` |
| `send` | $-1$, `EAGAIN` (or a short count) |
| `accept` | $-1$, `EAGAIN` |
| `connect` | $-1$, `EINPROGRESS`; completion via `POLLOUT` and `SO_ERROR` |

**Formulation.** The number of connections in the system follows Little's law, which sizes thread pools and limits:
$$L = \lambda W$$
*Legend:* $L$ the average number of requests (connections) in the system, $\lambda$ the arrival rate (per second), $W$ the average time each spends in the system (seconds). *Meaning:* concurrency equals arrival rate times residence time. *Reasoning:* in steady state, what arrives per second and stays $W$ seconds must be present in that quantity on average. *Assumptions:* a stable system (arrivals equal departures on average). *Use:* deciding how many threads a blocking design needs, or how many connections an event loop must hold. *Example:* $\lambda = 2000$ requests/s with $W = 0.05$ s gives $L = 100$ concurrent requests; with one blocking thread per connection that is 100 threads (each reserving, for example, 8 MiB of address space for its stack), whereas with $W = 5$ s (slow clients) $L = 10\,000$ threads would be needed, but only one event loop.

**Short example.**

```text
set O_NONBLOCK on every socket
loop:
    poll(all sockets, wanted events)
    for each ready socket: accept / recv / send once
    on EAGAIN: stop and return to poll
```

**Visual representation.**

```mermaid
flowchart TD
    Start["create non-blocking sockets"] --> Poll["poll(): wait until some socket is ready"]
    Poll --> R{"which event?"}
    R -->|"listener readable"| Acc["accept() new client, add to set"]
    R -->|"client readable"| Rd["recv(): handle bytes, EOF, or EAGAIN"]
    R -->|"client writable"| Wr["send() queued output"]
    Acc --> Poll
    Rd --> Poll
    Wr --> Poll
```

*Figure 7. An event loop. A single thread waits in `poll`; each ready socket is serviced with one non-blocking call, and the loop returns to waiting, so no single connection can hold up the others.*

**Practical relevance.** Every high-connection-count server, GUI and game network code that must not freeze, clients with deadlines, and Asio and similar libraries, which are built on exactly these primitives (topic 16).

### 2.7 Network byte order

**Definition.** **Byte order** (endianness) is the order in which the bytes of a multi-byte integer are stored or transmitted. **Big endian** puts the most significant byte first; **little endian** puts the least significant byte first. **Network byte order** is, by convention of the Internet protocols, **big endian**; the byte order of the local machine is its **host byte order** (little endian on x86-64 and ARM in common configurations). The functions `htons`, `htonl` (host to network, 16 and 32 bits) and `ntohs`, `ntohl` (network to host) convert.

**Intuition.** Writing the number one hundred and twenty-three: some people write the hundreds digit first (1-2-3), some the units first (3-2-1). Two people exchanging digits must agree, or one reads 321. Network order is the agreement "hundreds first".

**Purpose and significance.** Machines with different native orders must interpret the same bytes identically. Headers in packets, files and protocols therefore fix one order. Forgetting a conversion works on one machine and produces wrong ports, lengths and numbers on another, a classic source of bugs that appear only in the field.

**Detailed explanation.** *Where the order is visible.* Program 7 stores `0x12345678` in a variable: the bytes in memory are `78 56 34 12` (little endian host); after `htonl` the bytes are `12 34 56 78`, the order in which they go on the wire. The port 8080 is `0x1F90`; `htons(8080)` gives a variable whose stored bytes are `1f 90`, which a little-endian host would print as the number `0x901F`. The address `127.0.0.1` in network order is the four bytes `7f 00 00 01` (the first dotted number first). *Rules.* (1) Every field defined in a protocol as a multi-byte integer is converted when written to or read from the wire. (2) `sockaddr_in` keeps the port (`sin_port`) and address (`sin_addr`) in network order; functions such as `inet_pton` already produce network order, whereas a number computed in the program (a port) goes through `htons`. (3) Single bytes need no conversion; text in UTF-8 has no byte order problem. (4) There is no standard `htonll` for 64-bit values in older C, but `htobe64` (`<endian.h>`), C++23 `std::byteswap` or a hand-written function does it; Program 7 writes bytes explicitly with shifts (`put_u64`), which is correct on every host. (5) **Do not send a `struct` by copying its memory**: its byte order, **padding** and member sizes depend on the compiler and machine. Program 7's `Message` takes 16 bytes in memory (3 bytes of padding after the first field) but exactly 13 bytes on the wire when encoded field by field (1 + 4 + 8). (6) **Signed integers** travel in two's complement, as an unsigned value of the same size: the price $-12\,345$ is sent as `ff ff ff ff ff ff cf c7` and converted back with a cast. (7) Floating-point numbers should be sent as text or as their IEEE 754 bit pattern through an integer, with the byte order fixed. *Implementation style.* Shifts and masks (`b[0] = v >> 24`) are portable and independent of the host order; `std::endian::native` (C++20) reports the host order at compile time for code that wants to choose. *Other orders.* Some formats (for example many file formats and USB) are little endian; the specification always says which.

**Types and classifications.**

| Order | First byte in memory | Used by |
|---|---|---|
| Big endian ("network order") | most significant | IP, TCP, UDP headers, DNS, many protocols, Java's default |
| Little endian | least significant | x86-64, ARM (usually), many file formats |

| Function | Converts | Width |
|---|---|---|
| `htons` / `ntohs` | host to network / network to host | 16 bits (ports) |
| `htonl` / `ntohl` | host to network / network to host | 32 bits (IPv4 addresses) |
| `htobe64`, `be64toh` | host to big endian / back | 64 bits (Linux `<endian.h>`) |
| `std::endian` (C++20) | tells the host's order | compile time |

**Formulation.** The value of $n$ bytes $b_0, b_1, \dots, b_{n-1}$ read in big-endian order (first byte most significant) is
$$v = \sum_{i=0}^{n-1} b_i \cdot 256^{\,n-1-i}, \qquad \text{htons}(x) = \text{swap}(x) \text{ on a little-endian host}$$
*Legend:* $b_i$ the $i$-th byte received (0 to 255), $n$ the width in bytes; swap exchanges the bytes. *Meaning:* each byte is weighted by a power of 256 according to its position; a byte swap converts between the two orders and is its own inverse. *Reasoning:* positional notation in base 256. *Assumptions:* unsigned interpretation (for signed values reinterpret as two's complement afterwards). *Use:* decoding wire formats by hand and checking conversions. *Example:* bytes `1f 90`: $v = 0x1f \cdot 256 + 0x90 = 31 \cdot 256 + 144 = 8080$; read as a little-endian host number the same two bytes give $0x90 \cdot 256 + 0x1f = 36\,895 = 0x901F$.

**Short example.**

```text
value 0x12345678
little endian memory : 78 56 34 12
big endian (network) : 12 34 56 78
put_u32: b[0] = v >> 24, b[1] = v >> 16, b[2] = v >> 8, b[3] = v
```

**Visual representation.**

```mermaid
flowchart LR
    V["value 0x12345678"] --> L["little endian memory: 78 56 34 12"]
    V --> B["big endian, network order: 12 34 56 78"]
    L -->|"htonl: swap bytes"| B
    B -->|"ntohl: swap bytes"| L
```

*Figure 8. The same 32-bit number in the two byte orders. On a little-endian host `htonl` and `ntohl` swap the bytes; on a big-endian host they do nothing, so the same source code is correct on both.*

**Practical relevance.** Writing any binary protocol (length prefixes, headers), parsing packet captures and file formats, database wire protocols (PostgreSQL uses big endian), and interoperation between x86 servers and other architectures.

### 2.8 Network error handling

**Definition.** **Network error handling** is the set of techniques for detecting, classifying and reacting to the failures that are normal in networked programs: unreachable or refused connections, connections reset or silently lost, timeouts, name lookup failures, partial transfers and resource exhaustion. It includes **timeouts**, **retries with back-off**, **cleanup** and **reporting**.

**Intuition.** Phoning someone: the number may not exist (resolution error), nobody may pick up (timeout), the line may be busy (refused), the person may hang up mid-sentence (reset, end of stream), the line may go silent without a click (half-open). Each case needs a different reaction: dial again later, give up, or report.

**Purpose and significance.** On a single machine an `open` rarely fails at random; on a network, failure is routine, partial, and often invisible: a cable cut produces no error, just silence. A server without timeouts accumulates dead connections; a client without retries fails on the first hiccup; a program that retries endlessly and immediately makes an outage worse.

**Detailed explanation.** *Where errors appear.* **Name resolution:** `getaddrinfo` returns `EAI_*` codes (`EAI_NONAME` name unknown, `EAI_AGAIN` temporary failure) that are *not* `errno` values (Program 8 shows `EAI_NONAME` and its text). **Start-up of a server:** `bind` fails with `EADDRINUSE` (port taken, or old connections in `TIME_WAIT`; fix with `SO_REUSEADDR` or choose another port) or `EACCES` (ports below 1024 need privilege). **Connecting:** `ECONNREFUSED` (the machine answered: nothing listens on that port; Program 8 connects to a port whose listener it has just closed), `ETIMEDOUT` (no answer), `ENETUNREACH` or `EHOSTUNREACH` (no route). **On an established connection:** `recv` returning 0 (orderly close by the peer), `ECONNRESET` (the peer sent RST: it crashed, aborted, or closed with unread data; Program 8 provokes it with `SO_LINGER` and timeout 0), `EPIPE` on `send` (writing after the peer closed; the kernel also raises **`SIGPIPE`**, which terminates the process by default, so servers ignore it with `signal(SIGPIPE, SIG_IGN)` or pass `MSG_NOSIGNAL` to `send`; in Program 8 the first `send` after the peer has gone usually succeeds, because the segment must travel before the RST comes back, and a later `send` fails with `EPIPE`), `EAGAIN` with a timeout (`SO_RCVTIMEO`, Program 8 uses 50 ms), `ETIMEDOUT` (TCP gave up after retransmissions). **Resources:** `EMFILE` and `ENFILE` (out of descriptors), `ENOMEM`, `ENOBUFS`. *Silent failure.* If the peer's machine loses power or the network path breaks, no FIN or RST arrives: the connection is **half-open**, and a program waiting in `recv` waits forever. Defences: **application timeouts** (no request within $T$ seconds means close), **heartbeat** messages, and TCP **keep-alive** (`SO_KEEPALIVE`), which probes an idle connection after a configurable time (by default two hours on Linux, so it is tuned for real use). *Partial transfers.* `send` and `recv` may transfer less than requested; loops are required (topic 12). *Retry policy.* Retry only what is safe: **idempotent** requests (reading a page) or operations with a unique request id; never blindly retry a payment. Use **exponential back-off** (the delay doubles after each failure up to a cap) with **jitter** (a random amount added, so that thousands of clients do not retry in step), and a maximum number of attempts or total time. Program 8 prints the delays $100, 200, 400, 800, 1000, 1000$ ms. *Classification.* Program 8 maps each error to advice: retry at once (`EINTR`), wait for readiness (`EAGAIN`), retry later with back-off (`ECONNREFUSED`, `ETIMEDOUT`), reconnect (`ECONNRESET`, `EPIPE`), fatal (`EADDRINUSE` at start-up), or report and give up (anything else). *Good practice.* Put a timeout on every network operation (connect, read, write, whole request); treat end of stream and errors separately; close the socket on every error path (RAII); log the error code with the peer address; never print or trust data from the peer without validating lengths and formats (a length prefix of 4 GB must not lead to a 4 GB allocation).

**Types and classifications.**

| Situation | Symptom | Typical error | Reaction |
|---|---|---|---|
| Name unknown | lookup fails | `EAI_NONAME` | report; do not retry |
| Temporary DNS problem | lookup fails | `EAI_AGAIN` | retry with back-off |
| Nobody listening | connect fails fast | `ECONNREFUSED` | retry later, then give up |
| Host or network down | connect hangs | `ETIMEDOUT` | timeout, try another address |
| Peer closed normally | `recv` returns 0 | none | finish, close |
| Peer aborted | `recv` fails | `ECONNRESET` | close, reconnect if appropriate |
| Write to closed peer | `send` fails | `EPIPE` (and `SIGPIPE`) | close, reconnect |
| Peer silent | nothing happens | none (until a timeout) | application timeout, keep-alive |
| Port taken | `bind` fails | `EADDRINUSE` | fix configuration or `SO_REUSEADDR` |
| Out of descriptors | `accept` fails | `EMFILE` | close idle connections, raise limit |

**Formulation.** With base delay $d_0$, factor 2 and cap $d_{\max}$, the delay before retry $k$ ($k = 0, 1, \dots$) and the chance of success within $n$ attempts are
$$d_k = \min\left(d_{\max},\; d_0 \cdot 2^{k}\right), \qquad P(\text{success within } n) = 1 - q^{\,n}$$
*Legend:* $q$ the probability that one attempt fails (attempts assumed independent). *Meaning:* waits grow quickly and then stay constant; more attempts make success likely. *Reasoning:* all $n$ attempts must fail for the operation to fail, with probability $q^n$. *Assumptions:* independent failures; this does not hold during a real outage, which is why the delays and the limit matter. *Use:* choosing retry parameters. *Example:* $d_0 = 100$ ms, $d_{\max} = 1000$ ms: $100, 200, 400, 800, 1000, 1000$, a total wait of $3500$ ms for six retries; with $q = 0.3$ and $n = 3$: $1 - 0.027 = 0.973$.

**Short example.**

```text
for attempt in 1..5:
    r = connect(... with a 2 s timeout)
    if ok: break
    if error is fatal: stop
    sleep(backoff(attempt) + random jitter)
report the last error
```

**Visual representation.**

```mermaid
flowchart TD
    E["a network call fails"] --> K{"kind of error?"}
    K -->|"EINTR"| R1["retry at once"]
    K -->|"EAGAIN"| R2["wait for readiness, retry"]
    K -->|"refused, timeout, unreachable"| R3["retry with back-off, limited"]
    K -->|"reset, EPIPE, EOF"| R4["close, reconnect if safe"]
    K -->|"bind in use, bad address"| R5["fatal: report and exit"]
    R3 --> Q{"attempts left?"}
    Q -->|yes| W["wait d(k) plus jitter"] --> E2["try again"]
    Q -->|no| G["give up and report"]
```

*Figure 9. A decision tree for network errors. Interruptions and readiness are retried immediately, transient failures are retried with a growing delay and a limit, lost connections are rebuilt, and configuration errors are fatal.*

**Practical relevance.** Reliable clients (database drivers, HTTP clients, message-queue consumers), servers that survive misbehaving clients, the design of timeouts in microservice systems (a chain of services must have decreasing timeouts), and incident analysis.

---

## 3. Detailed Theory and Working Mechanisms

### 3.1 The path of a request through the layers

```mermaid
sequenceDiagram
    participant App as Client program
    participant K1 as Client kernel (TCP, IP)
    participant N as Network (routers)
    participant K2 as Server kernel (IP, TCP)
    participant Srv as Server program
    App->>K1: connect(server address, port 80)
    K1->>N: SYN packet
    N->>K2: SYN packet
    K2-->>K1: SYN+ACK (via the network)
    K1-->>App: connect returns, socket ESTABLISHED
    App->>K1: send(request bytes)
    K1->>N: TCP segment in an IP packet in a frame
    N->>K2: segment
    K2-->>Srv: recv returns the request bytes
    Srv->>K2: send(response bytes)
    K2->>N: segments
    N->>K1: segments
    K1-->>App: recv returns the response bytes
```

*Figure 10. One request and one response. The programs see only system calls on sockets; TCP handshakes, segmenting, acknowledgements and routing happen in the kernels and the network in between.*

The programmer's view is the socket interface; the work of the lower layers is invisible but has consequences: **latency** (each round trip costs the propagation time of the whole path, about 1 ms per 100 km in fibre, so a request to another continent costs 100 ms or more), **bandwidth** (the bottleneck link limits the rate), **loss** (recovered by TCP at the cost of delay), and **buffers** (the kernel queues data in send and receive buffers, which is why a `send` can succeed before the peer has received anything, and why a full buffer produces back-pressure).

### 3.2 The socket API: the order of calls

```mermaid
flowchart LR
    subgraph Server
        S1["socket()"] --> S2["bind(address, port)"]
        S2 --> S3["listen(backlog)"]
        S3 --> S4["accept() -> new socket"]
        S4 --> S5["recv() / send()"]
        S5 --> S6["close()"]
    end
    subgraph Client
        C1["socket()"] --> C2["connect(server address, port)"]
        C2 --> C3["send() / recv()"]
        C3 --> C4["close()"]
    end
    C2 -.->|"handshake"| S4
    C3 <-.->|"data"| S5
```

*Figure 11. The call sequence of a TCP server and client. The server's `accept` returns a fresh connected socket for every client; the listening socket stays open. A UDP program skips `listen`, `accept` and `connect` and uses `sendto` and `recvfrom` on a bound socket.*

Responsibilities: `socket` creates the endpoint; `bind` gives it a local address (servers; clients get one automatically at `connect`); `listen` converts it into a passive socket with a queue of completed handshakes; `accept` removes one connection from that queue; `connect` starts the handshake; `send` and `recv` move bytes through the kernel buffers; `shutdown` closes one direction; `close` releases the descriptor (and, when it is the last one, closes the connection).

### 3.3 Server designs

| Design | How | Strength | Weakness |
|---|---|---|---|
| Iterative | one connection at a time | trivial | one slow client blocks all |
| Process per connection | `fork` after `accept` | isolation | expensive, hard to share state |
| Thread per connection | a thread for each client | simple code (blocking calls) | memory and context switches grow with clients |
| Thread pool | fixed workers take connections or requests | bounded resources | queueing, blocking calls still tie a worker |
| Event loop (`poll`/`epoll`) | one thread, non-blocking sockets, state machines | very many connections | more complex code; long computations block everyone |
| Event loop per core | one loop per thread, connections distributed | scales with cores | complexity, balancing |

### 3.4 Patterns of robust network code

1. Treat **`recv` as a source of bytes, not messages**; implement framing (length prefix or delimiter) and a buffer that accumulates until a whole message is present.
2. **Loop on partial `send`** and on `EINTR`; in non-blocking code keep an output queue and wait for `POLLOUT`.
3. **Convert every multi-byte field** explicitly; encode and decode field by field (shifts and masks), never copy structs.
4. **Put a timeout on everything**: connect, each read, each write, the whole request, idle connections.
5. **Distinguish end of stream** (0) from errors ($-1$) and from "try again" (`EAGAIN`).
6. **Ignore `SIGPIPE`** (or use `MSG_NOSIGNAL`) in servers so that a closed peer is an error code, not a death.
7. **Own sockets with RAII** (the `Fd` class of topic 12); set close-on-exec; close on every error path.
8. **Validate everything the peer sends**: lengths, ranges, counts. The peer may be buggy or hostile.
9. **Bound resources**: limit message sizes, connections, buffer growth, and queue lengths.
10. **Retry with back-off and jitter**, only idempotent operations, within a limit.
11. Use **`SO_REUSEADDR`** on listening sockets; bind to `127.0.0.1` unless remote access is intended.
12. **Resolve names off the critical path** (blocking `getaddrinfo` must not run on an event-loop thread); try every address returned.

### 3.5 Assumptions and limits of the model

- Programs use IPv4 over the loopback interface; IPv6 follows the same model with 128-bit addresses (`AF_INET6`, `sockaddr_in6`).
- There is **no encryption** here: TLS (which sits between TCP and the application protocol) is outside the scope and required for any real deployment *(supplementary)*.
- The programs call `poll` but do not build complete servers; that is topic 14.
- Loopback is fast and almost lossless, so behaviour that depends on loss, latency or reordering (retransmission, congestion control, UDP loss) is described but not observed.
- Linux details (port range, `TCP_INFO`, 60 s `TIME_WAIT`, `MSG_NOSIGNAL`) are system-specific.

---

## 4. Mathematical Foundations and Derivations

### 4.1 The Internet checksum

**Statement.** Let $w_1, \dots, w_m$ be the 16-bit words of a header with the checksum field set to 0. Let $S$ be their sum with the carries out of bit 16 added back ("end-around carry") and $C = \lnot S$ (16-bit complement). Then the sum of all words *including* $C$, folded in the same way, is `0xFFFF`, and its complement is 0: the receiver's test.

**Assumptions.** 16-bit one's complement arithmetic; the checksum field is included in the receiver's sum.

**Derivation.**

1. Add the words in ordinary arithmetic to a number $T$ that may exceed 16 bits.
2. Fold: while $T \ge 2^{16}$, replace $T$ by $(T \bmod 2^{16}) + \lfloor T / 2^{16} \rfloor$. This is addition modulo $2^{16} - 1$ with the representative `0xFFFF` kept for a nonzero multiple; the result $S$ satisfies $0 \le S \le$ `0xFFFF`.
3. Set $C = \lnot S = $ `0xFFFF` $- S$ (for 16-bit values the complement equals this difference).
4. The receiver's sum is $S + C = S + (\text{0xFFFF} - S) = \text{0xFFFF}$, so after folding it is `0xFFFF`.
5. The complement of `0xFFFF` is 0; a nonzero result means that some word changed (most changes; not all, because two compensating changes can cancel).

**Interpretation.** The check is cheap (additions only) and independent of byte order in the sense that the sum can be computed on host-order words and the result stored unchanged.

**Worked check.** The ten words of the header of Program 1 (`4500 0021 1234 4000 4011 0000 c0a8 010a c0a8 0114`) add to `0x25AD4`; folding gives $0x5AD6$ ($0x5AD4$ plus the carry $2$); the complement is $0xA529$, the bytes `a5 29` in the program's output. Adding $0xA529$ to the original sum gives $196\,605 = 0x2FFFD$, folded $0xFFFD + 2 = 0xFFFF$. Changing the TTL from 64 to 1 changes one word, so the receiver's sum is no longer `0xFFFF`: verification prints 0.

### 4.2 Subnet arithmetic

**Statement.** For an IPv4 address $a$ and prefix length $n$ ($1 \le n \le 30$): mask $m = (2^{32} - 1) - (2^{32-n} - 1) = 2^{32} - 2^{32-n}$; network $a \,\&\, m$; broadcast $= (a \,\&\, m) + 2^{32-n} - 1$; usable hosts $2^{32-n} - 2$. Two addresses are in one subnet iff $a \,\&\, m = b \,\&\, m$.

**Derivation.**

1. The top $n$ bits of the mask are 1: that is $2^{32} - 2^{32-n}$ (all ones minus the low $32 - n$ ones).
2. ANDing clears the host bits, giving the lowest address of the block.
3. The block contains all $2^{32-n}$ combinations of the host bits; the highest has all host bits 1: network $+ 2^{32-n} - 1$.
4. The lowest (network) and highest (broadcast) are reserved, leaving $2^{32-n} - 2$.
5. Two addresses share a subnet iff their network parts (the top $n$ bits) are equal, i.e. their ANDs with $m$ are equal.

**Interpretation.** Each extra prefix bit halves the block; the number of hosts roughly doubles as the prefix shortens by one.

**Worked check.** $a = 192.168.10.77$, $n = 26$: $2^{6} = 64$ addresses per block; $77 = 64 + 13$, so the block starts at $64$: network $192.168.10.64$, broadcast $64 + 63 = 127$, hosts $64 - 2 = 62$, mask last byte $256 - 64 = 192$. Program 2 prints exactly these. For $10.1.2.3/8$: hosts $2^{24} - 2 = 16\,777\,214$.

### 4.3 Protocol overhead and the maximum segment size

**Statement.** If a payload of $p$ bytes is carried with total header size $h$, the efficiency is $\eta = p/(p + h)$; the largest TCP payload per Ethernet frame is the MSS $= \text{MTU} - 20 - 20$.

**Derivation.**

1. The bytes on the link are $p + h$; the useful ones are $p$.
2. So $\eta = p/(p+h)$, which increases with $p$ and approaches 1 for large payloads.
3. The MTU (1500 bytes) limits the IP packet (IP header plus TCP header plus data): $20 + 20 + p \le 1500$, so $p \le 1460 = $ MSS.
4. Headers outside the MTU (Ethernet 14 bytes) are counted in $h$ for efficiency but not in the MTU bound.

**Interpretation.** Small messages are dominated by headers; batching several application messages into one segment (or one write) raises efficiency and reduces the number of packets.

**Worked check.** Program 1: $p = 5$, $h = 42$: $\eta = 5/47 = 0.106$. A full TCP segment: $p = 1460$, $h = 14 + 20 + 20 = 54$: $\eta = 1460/1514 = 0.964$. A 1-byte telnet keystroke: $1/55 = 0.018$.

### 4.4 Window, round-trip time and the bandwidth-delay product

**Statement.** The throughput of a connection with a fixed window $W$ is at most $W/\text{RTT}$; to fill a link of bandwidth $B$ the window must be at least the bandwidth-delay product $B \cdot \text{RTT}$.

**Derivation.**

1. The sender may have at most $W$ bytes unacknowledged.
2. After sending $W$ bytes it waits for an acknowledgement; the first acknowledgement for a byte arrives one RTT after that byte was sent.
3. So at most $W$ bytes can be sent per RTT: throughput $\le W/\text{RTT}$.
4. To keep the link busy it must carry $B$ bytes per second; so $W/\text{RTT} \ge B$, i.e. $W \ge B \cdot \text{RTT}$, the amount of data "in the pipe".

**Interpretation.** On long, fast paths ("long fat networks") large windows and buffers are needed; a small default buffer limits the speed however fast the link.

**Worked check.** $W = 65\,536$ B, RTT $= 50$ ms: $65\,536 / 0.05 = 1\,310\,720$ B/s $= 10.5$ Mbit/s. A $100$ Mbit/s ($12.5 \cdot 10^6$ B/s) link at RTT $= 20$ ms: BDP $= 250\,000$ B, about four times the 64 KiB window.

### 4.5 Segments of a connection and the TIME_WAIT limit

**Statement.** Opening takes 3 segments, an orderly close in both directions 4 (or 3 if the second FIN and the ACK are combined), so a connection that sends one request and gets one response exchanges at least $3 + 2 + 4 = 9$ segments; the client that closes first can open at most $N/T$ new connections per second to one server address and port.

**Derivation.**

1. Handshake: SYN, SYN+ACK, ACK.
2. Request and response: one segment each way (more if larger than the MSS, and acknowledgements may be piggybacked).
3. Closing: FIN and ACK for each of the two directions: 4.
4. A closed connection's 5-tuple is blocked for $T$ seconds in `TIME_WAIT` on the side that closed first. The destination address and port are fixed, so only the source port distinguishes connections; with $N$ ports available, at most $N$ connections can be in `TIME_WAIT` at once, so the sustainable rate is $N / T$.

**Interpretation.** Creating a connection per request is expensive in round trips and in ports; persistent connections reuse one handshake for many requests.

**Worked check.** $N = 60999 - 32768 + 1 = 28\,232$, $T = 60$: $r_{\max} = 470.5$ per second. With RTT $= 40$ ms a new connection costs $40$ ms (handshake) $+ 40$ ms (request and first response byte) $= 80$ ms before the first byte; a reused connection costs 40 ms.

### 4.6 Little's law and thread-per-connection

**Statement.** In a stable system, the average number of items in the system $L$ equals the arrival rate $\lambda$ times the average time in the system $W$: $L = \lambda W$.

**Derivation.**

1. Observe the system for a long time $T_0$. The number of arrivals is $\lambda T_0$.
2. Each arrival stays on average $W$, contributing $W$ to the total "item-seconds" of presence: total $= \lambda T_0 W$.
3. The average number present is the total item-seconds divided by the observation time: $L = \lambda T_0 W / T_0 = \lambda W$.

**Interpretation.** The number of simultaneous connections is set by rate and duration, not by the server's design; a design must be able to hold $L$ of them. Slow clients (large $W$) raise $L$ without raising the rate.

**Worked check.** $\lambda = 2000/\text{s}$, $W = 50$ ms: $L = 100$. With $W = 5$ s: $L = 10\,000$; a thread per connection with an 8 MiB stack reservation each would reserve about 80 GiB of address space (physical memory use is lower, but the scheduling cost remains), which is why such servers use an event loop.

### 4.7 Byte order and conversion

**Statement.** The big-endian value of bytes $b_0 \dots b_{n-1}$ is $\sum_i b_i 256^{n-1-i}$; byte swapping is an involution: $\text{swap}(\text{swap}(x)) = x$; encoding with shifts, $b_i = (v \gg 8(n-1-i)) \,\&\, 255$, is independent of the host order.

**Derivation.**

1. Positional notation in base 256: the first byte has weight $256^{n-1}$, the last weight $256^0$.
2. Decoding multiplies and adds; encoding extracts digits: $b_i = \lfloor v / 256^{n-1-i} \rfloor \bmod 256$, which is the shift and mask above.
3. A shift of an integer *value* is defined by the language independently of how the value is stored in memory, so the code does not depend on the host order.
4. Swapping reverses the byte sequence; reversing twice restores it, so `ntohs(htons(x)) == x` on every host.

**Interpretation.** Write wire formats with shifts, or `htons`/`ntohs` at the boundaries; never with pointer casts of multi-byte values.

**Worked check.** $v = 0x12345678$: $b_0 = v \gg 24 = 0x12$, $b_1 = (v \gg 16) \,\&\, 255 = 0x34$, $b_2 = 0x56$, $b_3 = 0x78$. Decoding `1f 90`: $31 \cdot 256 + 144 = 8080$. Program 7: the signed price $-12\,345 = 2^{64} - 12\,345$ is the unsigned value `0xFFFFFFFFFFFFCFC7`, the bytes `ff ... cf c7`.

### 4.8 Retry delays and success probability

**Statement.** With delays $d_k = \min(d_{\max}, d_0 2^k)$ the total wait before attempt $n + 1$ is $\sum_{k=0}^{n-1} d_k$; if attempts fail independently with probability $q$, the probability that at least one of $n$ attempts succeeds is $1 - q^n$, and $n \ge \ln(1-c)/\ln q$ attempts reach confidence $c$.

**Derivation.**

1. The sum of delays follows from the definition: the doubling phase is a geometric series $d_0 (2^j - 1)$ for $j$ doublings below the cap, followed by terms equal to $d_{\max}$.
2. All $n$ attempts must fail for the operation to fail: probability $q^n$ by independence.
3. Success: $1 - q^n$. Requiring $1 - q^n \ge c$ gives $q^n \le 1 - c$; take logarithms (with $\ln q < 0$ the inequality reverses): $n \ge \ln(1-c)/\ln q$.

**Interpretation.** A few retries recover from transient failures; independence fails during an outage, so unlimited immediate retries only add load.

**Worked check.** $d_0 = 100$, $d_{\max} = 1000$: delays $100, 200, 400, 800, 1000, 1000$; total for six retries $3500$ ms, for five $2500$ ms. $q = 0.3$: $n = 3$ gives $0.973$; for $c = 0.999$: $n \ge \ln 0.001 / \ln 0.3 = (-6.908)/(-1.204) = 5.74$, so 6 attempts.


---

## 5. Executable Models (C++)

Each program is self-contained (one file; the standard library and the POSIX and Linux socket headers only), was compiled with `g++ -std=c++20 -Wall -Wextra -pedantic` and run on Linux. They communicate only through the **loopback** interface or build byte strings in memory, so no external network is needed; their outputs contain no port numbers, addresses of the machine, times or process ids, and are identical on every run. Error checks are abbreviated in several programs to keep them short; production code checks every call (topic 12) and is the subject of topic 14.

### 5.1 Encapsulation: building and parsing a frame by hand

**Pseudocode.**

```text
frame = Ethernet header (dst MAC, src MAC, EtherType 0x0800)
      + IPv4 header (version/IHL, length, ttl, proto 17, addrs)
      + UDP header (ports, length, checksum 0) + "hello"
checksum = ~ (sum of the ten 16-bit words, carries folded back)
store it in the header; verify: sum over all words must give 0
parse from the outside in: EtherType -> protocol -> ports -> data
change the TTL byte; verify again (must fail)
```

```cpp
#include <cstdint>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

using Bytes = std::vector<std::uint8_t>;

void put16(Bytes& b, std::uint16_t v) {  // big endian
    b.push_back(v >> 8);
    b.push_back(v & 0xff);
}
void put32(Bytes& b, std::uint32_t v) {
    put16(b, v >> 16);
    put16(b, v & 0xffff);
}
std::uint16_t get16(const Bytes& b, size_t i) {
    return (b[i] << 8) | b[i + 1];
}

// Internet checksum: one's complement sum of 16-bit words
std::uint16_t checksum(const Bytes& b, size_t from, size_t len) {
    std::uint32_t sum = 0;
    for (size_t i = 0; i < len; i += 2) sum += get16(b, from + i);
    while (sum >> 16) sum = (sum & 0xffff) + (sum >> 16);
    return static_cast<std::uint16_t>(~sum);
}

std::string hex(const Bytes& b, size_t from, size_t len) {
    std::string s;
    char t[4];
    for (size_t i = from; i < from + len; ++i) {
        std::snprintf(t, sizeof t, "%02x", b[i]);
        s += t;
        if (i + 1 < from + len) s += ' ';
    }
    return s;
}

std::string ip(const Bytes& b, size_t i) {
    return std::to_string(b[i]) + "." + std::to_string(b[i + 1]) +
           "." + std::to_string(b[i + 2]) + "." +
           std::to_string(b[i + 3]);
}

int main() {
    const std::string payload = "hello";
    Bytes f;
    // layer 2: Ethernet II (14 bytes)
    for (int i : {2, 0, 0, 0, 0, 2})
        f.push_back(i);  // destination
    for (int i : {2, 0, 0, 0, 0, 1}) f.push_back(i);  // source
    put16(f, 0x0800);                                 // IPv4
    // layer 3: IPv4 header (20 bytes)
    size_t ip0 = f.size();
    f.push_back(0x45);  // version 4, header length 5 words
    f.push_back(0);     // type of service
    put16(f, 20 + 8 + payload.size());
    put16(f, 0x1234);      // identification
    put16(f, 0x4000);      // flags: don't fragment
    f.push_back(64);       // time to live
    f.push_back(17);       // protocol 17 = UDP
    put16(f, 0);           // checksum placeholder
    put32(f, 0xC0A8010A);  // 192.168.1.10
    put32(f, 0xC0A80114);  // 192.168.1.20
    std::uint16_t ck = checksum(f, ip0, 20);
    f[ip0 + 10] = ck >> 8;
    f[ip0 + 11] = ck & 0xff;
    // layer 4: UDP header (8 bytes) and the payload
    put16(f, 40000);
    put16(f, 5000);
    put16(f, 8 + payload.size());
    put16(f, 0);  // checksum 0 = not used (IPv4)
    for (char c : payload) f.push_back(c);

    std::cout << "frame size: " << f.size()
              << " bytes (14 + 20 + 8 + " << payload.size()
              << ")\n";
    std::cout << "ethernet : " << hex(f, 0, 14) << '\n';
    std::cout << "ipv4     : " << hex(f, ip0, 10) << '\n';
    std::cout << "           " << hex(f, ip0 + 10, 10) << '\n';
    std::cout << "udp      : " << hex(f, ip0 + 20, 8) << '\n';
    std::cout << "checksum verifies: "
              << (checksum(f, ip0, 20) == 0) << '\n';

    // parse the frame from the bottom layer upwards
    std::cout << "ethertype 0x" << std::hex << get16(f, 12)
              << std::dec << " -> IPv4\n";
    std::cout << "IPv4 " << ip(f, ip0 + 12) << " -> "
              << ip(f, ip0 + 16) << ", ttl " << int(f[ip0 + 8])
              << ", protocol " << int(f[ip0 + 9]) << " -> UDP\n";
    size_t u = ip0 + 20;
    std::cout << "UDP port " << get16(f, u) << " -> "
              << get16(f, u + 2) << ", length " << get16(f, u + 4)
              << '\n';
    std::cout << "application data: "
              << std::string(f.begin() + u + 8, f.end()) << '\n';

    f[ip0 + 8] = 1;  // corrupt one byte: the checksum must fail
    std::cout << "after changing ttl, checksum verifies: "
              << (checksum(f, ip0, 20) == 0) << '\n';
}
```

*Output:*

```text
frame size: 47 bytes (14 + 20 + 8 + 5)
ethernet : 02 00 00 00 00 02 02 00 00 00 00 01 08 00
ipv4     : 45 00 00 21 12 34 40 00 40 11
           a5 29 c0 a8 01 0a c0 a8 01 14
udp      : 9c 40 13 88 00 0d 00 00
checksum verifies: 1
ethertype 0x800 -> IPv4
IPv4 192.168.1.10 -> 192.168.1.20, ttl 64, protocol 17 -> UDP
UDP port 40000 -> 5000, length 13
application data: hello
after changing ttl, checksum verifies: 0
```

**Reading the output.** The frame is 47 bytes: 14 (Ethernet) + 20 (IPv4) + 8 (UDP) + 5 (data). The IPv4 header begins `45` (version 4, five words), total length `0x0021` = 33, TTL `0x40` = 64, protocol `0x11` = 17 (UDP), checksum `a5 29`, then the two addresses `c0 a8 01 0a` and `c0 a8 01 14` (192.168.1.10 and 192.168.1.20). The UDP header shows ports `9c 40` = 40000 and `13 88` = 5000 and length 13. Parsing recovers the same values and the text `hello`. The checksum verifies; after the TTL is changed it does not.

**Complexity and edge cases.** Building and checking the header is $O(\text{header length})$. Edge cases: the checksum field must be zero while the sum is computed; an odd number of bytes needs padding with a zero byte (not needed for the 20-byte header); multi-byte fields are written most significant byte first by the helper functions, independent of the host; UDP checksum 0 is allowed only for IPv4.

### 5.2 Addresses, subnets, ports and sockets

**Pseudocode.**

```text
subnet(text "a.b.c.d/n"):
    mask = n ones then zeros; net = a & mask
    bcast = net | ~mask; hosts = bcast - net - 1
    classify the address (loopback, private, link-local, other)
inet_pton("300.1.1.1") -> 0 (invalid)
listener: bind(127.0.0.1, port 0); getsockname -> chosen port
two connects: read each local port; compare with the range in /proc
```

```cpp
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>

#include <cstdint>
#include <cstdio>
#include <fstream>
#include <iostream>
#include <string>

std::string dotted(std::uint32_t a) {  // host-order address
    char buf[INET_ADDRSTRLEN];
    in_addr x{htonl(a)};
    inet_ntop(AF_INET, &x, buf, sizeof buf);
    return buf;
}

std::string kind(std::uint32_t a) {
    if ((a >> 24) == 127) return "loopback";
    if ((a >> 24) == 10) return "private (10/8)";
    if ((a >> 20) == 0xAC1) return "private (172.16/12)";
    if ((a >> 16) == 0xC0A8) return "private (192.168/16)";
    if ((a >> 16) == 0xA9FE) return "link-local";
    return "public or other";
}

void subnet(const std::string& text) {
    size_t slash = text.find('/');
    in_addr addr;
    inet_pton(AF_INET, text.substr(0, slash).c_str(), &addr);
    int bits = std::stoi(text.substr(slash + 1));
    std::uint32_t a = ntohl(addr.s_addr);
    std::uint32_t mask = bits == 0 ? 0 : ~0u << (32 - bits);
    std::uint32_t net = a & mask, bc = net | ~mask;
    std::cout << text << " (" << kind(a) << ")\n";
    std::cout << "  mask " << dotted(mask) << ", network "
              << dotted(net) << '\n';
    std::cout << "  broadcast " << dotted(bc) << ", usable hosts "
              << (bc - net - 1) << '\n';
}

std::uint16_t port_of(int fd) {
    sockaddr_in a{};
    socklen_t n = sizeof a;
    getsockname(fd, reinterpret_cast<sockaddr*>(&a), &n);
    return ntohs(a.sin_port);
}

int main() {
    subnet("192.168.10.77/26");
    subnet("10.1.2.3/8");
    subnet("172.20.5.9/12");
    subnet("127.0.0.1/8");
    subnet("8.8.8.8/24");

    in_addr bad;
    std::cout << "parse '300.1.1.1': "
              << inet_pton(AF_INET, "300.1.1.1", &bad)
              << " (0 = invalid)\n";
    std::cout << "sizeof(sockaddr_in) = " << sizeof(sockaddr_in)
              << ", port 80 in network order: 0x" << std::hex
              << htons(80) << std::dec << '\n';

    // a listening socket on an operating-system chosen port
    int l = socket(AF_INET, SOCK_STREAM, 0);
    sockaddr_in a{};
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    a.sin_port = 0;  // 0 = "choose a free port"
    bind(l, reinterpret_cast<sockaddr*>(&a), sizeof a);
    listen(l, 8);
    std::uint16_t sp = port_of(l);
    std::cout << "server port is nonzero: " << (sp != 0) << '\n';

    int lo = 0, hi = 0;
    std::ifstream("/proc/sys/net/ipv4/ip_local_port_range") >>
        lo >> hi;
    a.sin_port = htons(sp);
    int c1 = socket(AF_INET, SOCK_STREAM, 0);
    int c2 = socket(AF_INET, SOCK_STREAM, 0);
    connect(c1, reinterpret_cast<sockaddr*>(&a), sizeof a);
    connect(c2, reinterpret_cast<sockaddr*>(&a), sizeof a);
    std::uint16_t p1 = port_of(c1), p2 = port_of(c2);
    std::cout << "client ports in the ephemeral range: "
              << (p1 >= lo && p1 <= hi && p2 >= lo && p2 <= hi)
              << '\n';
    std::cout << "two connections, two different client ports: "
              << (p1 != p2) << '\n';
    std::cout << "connection = (proto, src ip, src port, dst ip, "
                 "dst port)\n";
    for (int fd : {c1, c2, l}) close(fd);
}
```

*Output:*

```text
192.168.10.77/26 (private (192.168/16))
  mask 255.255.255.192, network 192.168.10.64
  broadcast 192.168.10.127, usable hosts 62
10.1.2.3/8 (private (10/8))
  mask 255.0.0.0, network 10.0.0.0
  broadcast 10.255.255.255, usable hosts 16777214
172.20.5.9/12 (private (172.16/12))
  mask 255.240.0.0, network 172.16.0.0
  broadcast 172.31.255.255, usable hosts 1048574
127.0.0.1/8 (loopback)
  mask 255.0.0.0, network 127.0.0.0
  broadcast 127.255.255.255, usable hosts 16777214
8.8.8.8/24 (public or other)
  mask 255.255.255.0, network 8.8.8.0
  broadcast 8.8.8.255, usable hosts 254
parse '300.1.1.1': 0 (0 = invalid)
sizeof(sockaddr_in) = 16, port 80 in network order: 0x5000
server port is nonzero: 1
client ports in the ephemeral range: 1
two connections, two different client ports: 1
connection = (proto, src ip, src port, dst ip, dst port)
```

**Reading the output.** The five subnets show the formulas of Section 4.2: `192.168.10.77/26` has 62 usable hosts in the block from `.64` to `.127`; `10.1.2.3/8` has $2^{24} - 2 = 16\,777\,214$; `172.20.5.9/12` lies in `172.16.0.0` to `172.31.255.255` (private); `127.0.0.1/8` is loopback; `8.8.8.8/24` is a public address. `inet_pton` rejects `300.1.1.1`. The structure `sockaddr_in` is 16 bytes, and port 80 stored in network order reads `0x5000` when printed as a host number on this little-endian machine. The two client sockets got different ports inside the ephemeral range, so their 5-tuples differ.

**Complexity and edge cases.** All operations are $O(1)$ except the system calls. Edge cases: a prefix of 0 needs a special case (shifting a 32-bit value by 32 is undefined); prefixes 31 and 32 have no "usable hosts" in this formula; `bind` with port 0 delegates the choice to the kernel; the port printed is never shown because it differs from run to run.

### 5.3 TCP stream versus UDP datagrams

**Pseudocode.**

```text
TCP: listen; connect (handshake done by the kernel); accept
     send "abc"; send "def"; shutdown(write)
     loop recv(4-byte buffer) until 0 -> chunks, concatenate
UDP: two bound sockets a, b
     sendto "abc", sendto "defgh"
     recvfrom (64-byte buffer) -> "abc"
     recvfrom (2-byte buffer, MSG_TRUNC) -> "de", real length 5
     sendto a port with no listener -> still succeeds
```

```cpp
#include <arpa/inet.h>
#include <netinet/in.h>
#include <sys/socket.h>
#include <unistd.h>

#include <iostream>
#include <string>

sockaddr_in loopback(int port = 0) {
    sockaddr_in a{};
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    a.sin_port = htons(port);
    return a;
}
sockaddr* sa(sockaddr_in& a) {
    return reinterpret_cast<sockaddr*>(&a);
}

// bind to a free port and return the socket and its address
int bound(int type, sockaddr_in& a) {
    int s = socket(AF_INET, type, 0);
    a = loopback();
    bind(s, sa(a), sizeof a);
    socklen_t n = sizeof a;
    getsockname(s, sa(a), &n);
    return s;
}

int main() {
    // ---- TCP: a byte stream, no message boundaries ----
    sockaddr_in addr;
    int lst = bound(SOCK_STREAM, addr);
    listen(lst, 4);
    int cli = socket(AF_INET, SOCK_STREAM, 0);
    connect(cli, sa(addr), sizeof addr);  // handshake completes
    int srv = accept(lst, nullptr, nullptr);
    send(cli, "abc", 3, 0);  // two separate sends ...
    send(cli, "def", 3, 0);
    shutdown(cli, SHUT_WR);  // ... then "end of stream"
    std::string got;
    std::cout << "TCP reads with a 4-byte buffer:";
    char buf[4];
    ssize_t n;
    while ((n = recv(srv, buf, sizeof buf, 0)) > 0) {
        std::cout << " '" << std::string(buf, n) << "'";
        got.append(buf, n);
    }
    std::cout << "\nTCP total " << got.size() << " bytes: " << got
              << '\n';
    std::cout << "recv after the peer's FIN returns " << n
              << " (end of stream)\n";

    // ---- UDP: datagrams keep their boundaries ----
    sockaddr_in ua, ub;
    int a = bound(SOCK_DGRAM, ua);
    int b = bound(SOCK_DGRAM, ub);
    sendto(a, "abc", 3, 0, sa(ub), sizeof ub);
    sendto(a, "defgh", 5, 0, sa(ub), sizeof ub);
    char big[64];
    n = recvfrom(b, big, sizeof big, 0, nullptr, nullptr);
    std::cout << "UDP datagram 1: " << std::string(big, n) << " ("
              << n << " bytes)\n";
    char tiny[2];
    n = recvfrom(b, tiny, sizeof tiny, MSG_TRUNC, nullptr,
                 nullptr);
    std::cout << "UDP datagram 2, 2-byte buffer: '"
              << std::string(tiny, 2) << "', real length " << n
              << '\n';

    // ---- UDP has no connection: sending needs no listener ----
    sockaddr_in none = loopback(9);  // nobody listens here
    ssize_t s = sendto(a, "x", 1, 0, sa(none), sizeof none);
    std::cout << "sendto with no receiver succeeds: " << (s == 1)
              << '\n';
    std::cout << "socket types: SOCK_STREAM=" << SOCK_STREAM
              << " SOCK_DGRAM=" << SOCK_DGRAM << '\n';
    for (int fd : {lst, cli, srv, a, b}) close(fd);
}
```

*Output:*

```text
TCP reads with a 4-byte buffer: 'abcd' 'ef'
TCP total 6 bytes: abcdef
recv after the peer's FIN returns 0 (end of stream)
UDP datagram 1: abc (3 bytes)
UDP datagram 2, 2-byte buffer: 'de', real length 5
sendto with no receiver succeeds: 1
socket types: SOCK_STREAM=1 SOCK_DGRAM=2
```

**Reading the output.** TCP returned `abcd` and `ef`: the two sends were merged and re-cut by the receiver's buffer size, and the total is `abcdef`; the final `recv` returned 0 because the sender shut down its side. UDP returned `abc` and then the second datagram as a unit; the 2-byte buffer kept `de` and `MSG_TRUNC` reported the true length 5, the rest being discarded. A UDP datagram to a port without listener is accepted by `sendto`.

**Complexity and edge cases.** $O(\text{bytes})$ with copies through the kernel. Edge cases: all data is queued before the first `recv` so that the chunking is reproducible (in general `recv` may return fewer bytes at any time); `accept` works after `connect` returned because the kernel completed the handshake; `shutdown(SHUT_WR)` sends the FIN while keeping the socket open for reading.

### 5.4 DNS messages and the resolver

**Pseudocode.**

```text
query: 12-byte header (id, flags 0x0100, qdcount 1)
       + QNAME labels: len + bytes ... 0  + QTYPE 1 + QCLASS 1
response: copy the question, set flags 0x8180, ancount 1
          + answer: name = pointer 0xC00C, type A, class IN,
            ttl 300, rdlength 4, rdata 192.0.2.10
parse: follow the pointer (0xC0 prefix) to read the name
getaddrinfo: numeric host (AI_NUMERICHOST), bad name, "localhost"
```

```cpp
#include <arpa/inet.h>
#include <netdb.h>
#include <netinet/in.h>
#include <sys/socket.h>

#include <cstdint>
#include <cstdio>
#include <iostream>
#include <string>
#include <vector>

using Bytes = std::vector<std::uint8_t>;

void put16(Bytes& b, unsigned v) {
    b.push_back(v >> 8);
    b.push_back(v & 0xff);
}
unsigned get16(const Bytes& b, size_t i) {
    return (b[i] << 8) | b[i + 1];
}

// QNAME: each label as length + bytes, ending with a zero byte
void put_name(Bytes& b, const std::string& name) {
    size_t start = 0;
    while (start < name.size()) {
        size_t dot = name.find('.', start);
        if (dot == std::string::npos) dot = name.size();
        b.push_back(dot - start);
        for (size_t i = start; i < dot; ++i) b.push_back(name[i]);
        start = dot + 1;
    }
    b.push_back(0);
}

// read a name, following compression pointers (0xC0 xx)
std::string get_name(const Bytes& b, size_t& pos) {
    std::string out;
    size_t p = pos;
    bool jumped = false;
    for (;;) {
        unsigned len = b[p];
        if (len == 0) {
            ++p;
            break;
        }
        if ((len & 0xC0) == 0xC0) {  // pointer to an earlier name
            size_t target = ((len & 0x3F) << 8) | b[p + 1];
            if (!jumped) pos = p + 2;
            jumped = true;
            p = target;
            continue;
        }
        if (!out.empty()) out += '.';
        out.append(b.begin() + p + 1, b.begin() + p + 1 + len);
        p += len + 1;
    }
    if (!jumped) pos = p;
    return out;
}

int main() {
    // build a query for the A record of www.example.com
    Bytes q;
    put16(q, 0xBEEF);  // transaction id
    put16(q, 0x0100);  // flags: standard query, recursion desired
    put16(q, 1);       // one question
    put16(q, 0);
    put16(q, 0);
    put16(q, 0);  // no answer, authority, additional records
    put_name(q, "www.example.com");
    put16(q, 1);  // QTYPE A
    put16(q, 1);  // QCLASS IN
    std::cout << "query size: " << q.size()
              << " bytes (12 header + 17 name + 4)\n";
    std::cout << "name bytes:";
    for (size_t i = 12; i < 12 + 17; ++i) {
        unsigned c = q[i];
        if (c >= 32 && c < 127)
            std::printf(" %c", c);
        else
            std::printf(" [%u]", c);
    }
    std::cout << '\n';

    // a response: copy of the question plus one answer record
    Bytes r(q.begin(), q.end());
    r[2] = 0x81;
    r[3] = 0x80;       // flags: response, recursion available
    r[7] = 1;          // one answer
    put16(r, 0xC00C);  // name: pointer to offset 12 (compression)
    put16(r, 1);       // type A
    put16(r, 1);       // class IN
    put16(r, 0);
    put16(r, 300);  // TTL 300 seconds
    put16(r, 4);    // data length
    for (int x : {192, 0, 2, 10}) r.push_back(x);  // 192.0.2.10

    std::cout << "response id 0x" << std::hex << get16(r, 0)
              << std::dec << ", answers " << get16(r, 6) << '\n';
    size_t pos = 12;
    std::cout << "question: " << get_name(r, pos) << '\n';
    pos += 4;  // skip QTYPE and QCLASS
    std::string owner = get_name(r, pos);
    unsigned type = get16(r, pos), ttl = get16(r, pos + 6);
    unsigned len = get16(r, pos + 8);
    std::cout << "answer: " << owner << " type " << type
              << " ttl " << ttl << " data " << int(r[pos + 10])
              << '.' << int(r[pos + 11]) << '.'
              << int(r[pos + 12]) << '.' << int(r[pos + 13])
              << " (" << len << " bytes)\n";
    std::cout << "answer name used 2 bytes (pointer), not 17\n";

    // the system resolver: numeric names need no DNS at all
    addrinfo h{}, *res = nullptr;
    h.ai_family = AF_INET;
    h.ai_socktype = SOCK_STREAM;
    h.ai_flags = AI_NUMERICHOST;
    int rc = getaddrinfo("203.0.113.5", "80", &h, &res);
    char ip[INET_ADDRSTRLEN];
    auto* a = reinterpret_cast<sockaddr_in*>(res->ai_addr);
    inet_ntop(AF_INET, &a->sin_addr, ip, sizeof ip);
    std::cout << "numeric host: rc " << rc << ", " << ip << ':'
              << ntohs(a->sin_port) << '\n';
    freeaddrinfo(res);
    rc = getaddrinfo("example.invalid", "80", &h, &res);
    std::cout << "name with AI_NUMERICHOST: "
              << (rc == EAI_NONAME ? "EAI_NONAME" : "other")
              << ": " << gai_strerror(rc) << '\n';
    h.ai_flags = 0;
    rc = getaddrinfo("localhost", "80", &h, &res);
    a = reinterpret_cast<sockaddr_in*>(res->ai_addr);
    inet_ntop(AF_INET, &a->sin_addr, ip, sizeof ip);
    std::cout << "localhost -> " << ip << '\n';
    freeaddrinfo(res);
}
```

*Output:*

```text
query size: 33 bytes (12 header + 17 name + 4)
name bytes: [3] w w w [7] e x a m p l e [3] c o m [0]
response id 0xbeef, answers 1
question: www.example.com
answer: www.example.com type 1 ttl 300 data 192.0.2.10 (4 bytes)
answer name used 2 bytes (pointer), not 17
numeric host: rc 0, 203.0.113.5:80
name with AI_NUMERICHOST: EAI_NONAME: Name or service not known
localhost -> 127.0.0.1
```

**Reading the output.** The query is 33 bytes; the encoded name shows the length bytes `[3]`, `[7]`, `[3]` and the final `[0]`. The parsed response gives the identifier `0xbeef`, one answer, the name `www.example.com` (read through the compression pointer), type 1 (A), TTL 300 and the data `192.0.2.10` in 4 bytes. `getaddrinfo` with `AI_NUMERICHOST` converts `203.0.113.5` without asking any server; a real name with the same flag fails immediately with `EAI_NONAME`; `localhost` resolves through the local hosts database to `127.0.0.1`. (The addresses `192.0.2.0/24` and `203.0.113.0/24` are reserved for documentation.)

**Complexity and edge cases.** Encoding and parsing are $O(\text{message length})$. Edge cases: a name label may be at most 63 bytes and the whole name 255; pointers must point backwards and a malicious message can contain a **pointer loop**, which a production parser must detect by counting jumps (this simplified parser trusts its input); the program needs no network because `AI_NUMERICHOST` and `localhost` do not use a name server.

### 5.5 The TCP state machine and real socket states

**Pseudocode.**

```text
delta[(state, event)] = next state         (15 transitions)
trace(start, events): apply delta; report an illegal event
client : CLOSED, active open, SYN+ACK, close, ACK, FIN, 2MSL
server : CLOSED, passive open, SYN, ACK, FIN, close, ACK
simultaneous close: ESTABLISHED, close, FIN, ACK, 2MSL
real sockets: TCP_INFO state of listener, client, client after FIN
half-close: server shutdown(write); client reads 0, still writes
```

```cpp
#include <arpa/inet.h>
#include <netinet/in.h>
#include <netinet/tcp.h>
#include <sys/socket.h>
#include <unistd.h>

#include <iostream>
#include <map>
#include <string>
#include <utility>
#include <vector>

// ---- part 1: a model of the TCP state machine (RFC 793) ----
enum St {
    CLOSED,
    LISTEN,
    SYN_SENT,
    SYN_RCVD,
    ESTAB,
    FIN_WAIT_1,
    FIN_WAIT_2,
    CLOSING,
    TIME_WAIT,
    CLOSE_WAIT,
    LAST_ACK
};
const char* st_name[] = {
    "CLOSED",      "LISTEN",     "SYN_SENT",   "SYN_RCVD",
    "ESTABLISHED", "FIN_WAIT_1", "FIN_WAIT_2", "CLOSING",
    "TIME_WAIT",   "CLOSE_WAIT", "LAST_ACK"};
enum Ev {
    PASSIVE_OPEN,
    ACTIVE_OPEN,
    CLOSE,
    RCV_SYN,
    RCV_SYNACK,
    RCV_ACK,
    RCV_FIN,
    TIMEOUT_2MSL
};
const char* ev_name[] = {"passive open", "active open", "close",
                         "rcv SYN",      "rcv SYN+ACK", "rcv ACK",
                         "rcv FIN",      "2MSL timeout"};

const std::map<std::pair<St, Ev>, St> delta = {
    {{CLOSED, PASSIVE_OPEN}, LISTEN},
    {{CLOSED, ACTIVE_OPEN}, SYN_SENT},
    {{LISTEN, RCV_SYN}, SYN_RCVD},
    {{SYN_SENT, RCV_SYNACK}, ESTAB},
    {{SYN_SENT, RCV_SYN}, SYN_RCVD},
    {{SYN_RCVD, RCV_ACK}, ESTAB},
    {{ESTAB, CLOSE}, FIN_WAIT_1},
    {{ESTAB, RCV_FIN}, CLOSE_WAIT},
    {{FIN_WAIT_1, RCV_ACK}, FIN_WAIT_2},
    {{FIN_WAIT_1, RCV_FIN}, CLOSING},
    {{FIN_WAIT_2, RCV_FIN}, TIME_WAIT},
    {{CLOSING, RCV_ACK}, TIME_WAIT},
    {{CLOSE_WAIT, CLOSE}, LAST_ACK},
    {{LAST_ACK, RCV_ACK}, CLOSED},
    {{TIME_WAIT, TIMEOUT_2MSL}, CLOSED},
};

void trace(const std::string& who, St s, std::vector<Ev> evs) {
    std::cout << who << ": start in " << st_name[s] << '\n';
    for (Ev e : evs) {
        auto it = delta.find({s, e});
        if (it == delta.end()) {
            std::cout << "  " << ev_name[e] << ": illegal in "
                      << st_name[s] << '\n';
            return;
        }
        s = it->second;
        std::cout << "  " << ev_name[e] << " -> " << st_name[s]
                  << '\n';
    }
}

// ---- part 2: the real kernel, on the loopback interface ----
int state_of(int fd) {
    tcp_info ti{};
    socklen_t n = sizeof ti;
    getsockopt(fd, IPPROTO_TCP, TCP_INFO, &ti, &n);
    return ti.tcpi_state;  // 1 = ESTABLISHED, 8 = CLOSE_WAIT ...
}

int main() {
    trace("client", CLOSED,
          {ACTIVE_OPEN, RCV_SYNACK, CLOSE, RCV_ACK, RCV_FIN,
           TIMEOUT_2MSL});
    trace("server", CLOSED,
          {PASSIVE_OPEN, RCV_SYN, RCV_ACK, RCV_FIN, CLOSE,
           RCV_ACK});
    trace("both closing at once", ESTAB,
          {CLOSE, RCV_FIN, RCV_ACK, TIMEOUT_2MSL});
    trace("bad input", LISTEN, {RCV_FIN});

    sockaddr_in a{};
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    int l = socket(AF_INET, SOCK_STREAM, 0);
    bind(l, reinterpret_cast<sockaddr*>(&a), sizeof a);
    socklen_t len = sizeof a;
    getsockname(l, reinterpret_cast<sockaddr*>(&a), &len);
    listen(l, 4);
    std::cout << "kernel: listener state = " << state_of(l)
              << " (LISTEN)\n";
    int c = socket(AF_INET, SOCK_STREAM, 0);
    connect(c, reinterpret_cast<sockaddr*>(&a), sizeof a);
    int s = accept(l, nullptr, nullptr);
    std::cout << "kernel: client after connect = " << state_of(c)
              << " (ESTABLISHED)\n";
    shutdown(s, SHUT_WR);  // the server sends FIN
    char ch;
    ssize_t n = read(c, &ch, 1);  // client sees end of stream
    std::cout << "kernel: client read " << n << ", state "
              << state_of(c) << " (CLOSE_WAIT)\n";
    write(c, "x", 1);  // half-close: the client may still send
    n = read(s, &ch, 1);
    std::cout << "kernel: server still receives " << n
              << " byte after sending FIN\n";
    for (int fd : {c, s, l}) close(fd);
}
```

*Output:*

```text
client: start in CLOSED
  active open -> SYN_SENT
  rcv SYN+ACK -> ESTABLISHED
  close -> FIN_WAIT_1
  rcv ACK -> FIN_WAIT_2
  rcv FIN -> TIME_WAIT
  2MSL timeout -> CLOSED
server: start in CLOSED
  passive open -> LISTEN
  rcv SYN -> SYN_RCVD
  rcv ACK -> ESTABLISHED
  rcv FIN -> CLOSE_WAIT
  close -> LAST_ACK
  rcv ACK -> CLOSED
both closing at once: start in ESTABLISHED
  close -> FIN_WAIT_1
  rcv FIN -> CLOSING
  rcv ACK -> TIME_WAIT
  2MSL timeout -> CLOSED
bad input: start in LISTEN
  rcv FIN: illegal in LISTEN
kernel: listener state = 10 (LISTEN)
kernel: client after connect = 1 (ESTABLISHED)
kernel: client read 0, state 8 (CLOSE_WAIT)
kernel: server still receives 1 byte after sending FIN
```

**Reading the output.** The client trace follows the path of an active open and active close, ending in `TIME_WAIT` before `CLOSED`; the server trace goes through `LISTEN`, `SYN_RCVD`, `CLOSE_WAIT` and `LAST_ACK`; the simultaneous close visits `CLOSING`. A FIN arriving in `LISTEN` is not in the table and is reported as illegal. The kernel confirms the same model: the listener is in state 10 (`LISTEN`), the client after `connect` in state 1 (`ESTABLISHED`), and after the server's FIN the client's `read` returns 0 and its state is 8 (`CLOSE_WAIT`); yet the client can still send a byte, which the server receives: a half-close.

**Complexity and edge cases.** Each transition is an $O(\log 15)$ map lookup. Edge cases: the model omits `RST` handling, timeouts in the handshake and the `SYN_RCVD` to `FIN_WAIT_1` arc; the numeric state values in `TCP_INFO` are Linux-specific; only the client's state is read after the close because the server side may be reported differently by the kernel during the transition (and the state of a connection in `TIME_WAIT` is not held in an ordinary socket).

### 5.6 Blocking, non-blocking I/O and `poll`

**Pseudocode.**

```text
listener; client = non-blocking socket
connect -> EINPROGRESS (or 0); poll(POLLOUT); SO_ERROR == 0
accept; make the accepted socket non-blocking
recv on empty socket -> -1 / EAGAIN; poll(timeout 0) -> 0 ready
peer sends 2 bytes; poll -> POLLIN; recv -> 2
blocking socket with SO_RCVTIMEO 100 ms: recv -> EAGAIN
non-blocking send loop until EAGAIN; receiver drains; send works
```

```cpp
#include <arpa/inet.h>
#include <fcntl.h>
#include <netinet/in.h>
#include <poll.h>
#include <sys/socket.h>
#include <unistd.h>

#include <cerrno>
#include <cstring>
#include <iostream>

sockaddr* sa(sockaddr_in& a) {
    return reinterpret_cast<sockaddr*>(&a);
}

void set_nonblocking(int fd) {
    fcntl(fd, F_SETFL, fcntl(fd, F_GETFL) | O_NONBLOCK);
}

int main() {
    sockaddr_in addr{};
    addr.sin_family = AF_INET;
    addr.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    int l = socket(AF_INET, SOCK_STREAM, 0);
    bind(l, sa(addr), sizeof addr);
    socklen_t len = sizeof addr;
    getsockname(l, sa(addr), &len);
    listen(l, 4);

    // non-blocking connect: returns at once, completion by poll
    int c = socket(AF_INET, SOCK_STREAM, 0);
    set_nonblocking(c);
    int r = connect(c, sa(addr), sizeof addr);
    bool pending = r < 0 && errno == EINPROGRESS;
    std::cout << "connect returned at once: "
              << (r == 0 || pending) << '\n';
    pollfd pc{c, POLLOUT, 0};
    poll(&pc, 1, 1000);
    int err = -1;
    socklen_t el = sizeof err;
    getsockopt(c, SOL_SOCKET, SO_ERROR, &err, &el);
    std::cout << "writable after connect, SO_ERROR = " << err
              << '\n';
    int s = accept(l, nullptr, nullptr);
    set_nonblocking(s);

    // non-blocking read on an empty socket
    char buf[64];
    ssize_t n = recv(s, buf, sizeof buf, 0);
    std::cout << "empty recv: " << n << ", "
              << (errno == EAGAIN ? "EAGAIN" : "other") << '\n';
    pollfd ps{s, POLLIN, 0};
    std::cout << "poll with timeout 0: " << poll(&ps, 1, 0)
              << " ready\n";
    send(c, "hi", 2, 0);
    std::cout << "poll after send: " << poll(&ps, 1, 1000)
              << " ready, POLLIN " << bool(ps.revents & POLLIN)
              << '\n';
    n = recv(s, buf, sizeof buf, 0);
    std::cout << "recv: " << n << " bytes\n";

    // a blocking socket with a receive timeout
    timeval tv{0, 100000};  // 100 ms
    int blocking = socket(AF_INET, SOCK_STREAM, 0);
    connect(blocking, sa(addr), sizeof addr);
    int peer = accept(l, nullptr, nullptr);
    setsockopt(blocking, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof tv);
    n = recv(blocking, buf, sizeof buf, 0);
    std::cout << "timed-out recv: " << n << ", "
              << (errno == EAGAIN ? "EAGAIN" : "other") << '\n';

    // non-blocking write: fill the send buffer until EAGAIN
    char chunk[4096] = {};
    long total = 0;
    for (;;) {
        n = send(c, chunk, sizeof chunk, 0);
        if (n < 0) break;
        total += n;
    }
    std::cout << "send buffer filled, then "
              << (errno == EAGAIN ? "EAGAIN" : "other") << ": "
              << (total > 0) << '\n';
    long drained = 0;
    while (drained < total) {  // the receiver reads everything
        n = recv(s, buf, sizeof buf, 0);
        if (n > 0)
            drained += n;
        else if (n < 0 && errno == EAGAIN) {
            pollfd w{s, POLLIN, 0};
            poll(&w, 1, 1000);
        } else
            break;
    }
    std::cout << "all queued bytes received: "
              << (drained == total) << '\n';
    n = send(c, chunk, 1, 0);
    std::cout << "writable again: " << (n == 1) << '\n';
    for (int fd : {c, s, l, blocking, peer}) close(fd);
}
```

*Output:*

```text
connect returned at once: 1
writable after connect, SO_ERROR = 0
empty recv: -1, EAGAIN
poll with timeout 0: 0 ready
poll after send: 1 ready, POLLIN 1
recv: 2 bytes
timed-out recv: -1, EAGAIN
send buffer filled, then EAGAIN: 1
all queued bytes received: 1
writable again: 1
```

**Reading the output.** The non-blocking `connect` returns at once and the socket becomes writable with no error. An empty non-blocking `recv` fails with `EAGAIN` and `poll` with timeout 0 reports nothing ready; after the peer writes, `poll` reports `POLLIN` and `recv` returns the 2 bytes. The receive timeout turns a blocking `recv` into `EAGAIN` after 100 ms. The send loop proves that a non-blocking sender is stopped by a full buffer (`EAGAIN`), and that after the receiver reads everything that was queued, sending works again.

**Complexity and edge cases.** `poll` is $O(n)$ for $n$ descriptors; the send loop runs until the kernel buffers are full (the number of bytes varies between systems, which is why it is not printed). Edge cases: a non-blocking `connect` on a remote host can stay pending for many seconds; `EAGAIN` and `EWOULDBLOCK` are the same value on Linux but portable code tests both; the drain loop keeps waiting with `poll` when the data has not all arrived yet.

### 5.7 Byte order and portable encoding

**Pseudocode.**

```text
print host bytes of 0x12345678, then htonl(...) bytes
htons(8080): value printed as a host number vs its stored bytes
encode(Message): version (1), id (4, big endian), price (8)
put_u32: b[i] = v >> (24 - 8*i)     put_u64: two put_u32
decode: rebuild with shifts; signed price by cast
compare sizeof(Message) in memory and on the wire
read bytes 1f 90 as a host uint16 and as network order
```

```cpp
#include <arpa/inet.h>
#include <netinet/in.h>

#include <bit>
#include <cstdint>
#include <cstdio>
#include <cstring>
#include <iostream>
#include <string>
#include <vector>

using Bytes = std::vector<std::uint8_t>;

std::string bytes_of(const void* p, size_t n) {
    std::string s;
    char t[4];
    auto* b = static_cast<const std::uint8_t*>(p);
    for (size_t i = 0; i < n; ++i) {
        std::snprintf(t, sizeof t, "%02x", b[i]);
        s += t;
        if (i + 1 < n) s += ' ';
    }
    return s;
}

// portable big-endian encoding, independent of the host
void put_u16(Bytes& b, std::uint16_t v) {
    b.push_back(v >> 8);
    b.push_back(v);
}
void put_u32(Bytes& b, std::uint32_t v) {
    for (int s = 24; s >= 0; s -= 8) b.push_back(v >> s);
}
void put_u64(Bytes& b, std::uint64_t v) {
    put_u32(b, v >> 32);
    put_u32(b, static_cast<std::uint32_t>(v));
}
std::uint16_t get_u16(const std::uint8_t* p) {
    return (std::uint16_t(p[0]) << 8) | p[1];
}
std::uint32_t get_u32(const std::uint8_t* p) {
    return (std::uint32_t(get_u16(p)) << 16) | get_u16(p + 2);
}
std::uint64_t get_u64(const std::uint8_t* p) {
    return (std::uint64_t(get_u32(p)) << 32) | get_u32(p + 4);
}

struct Message {  // a made-up protocol message
    std::uint8_t version;
    std::uint32_t id;
    std::int64_t price;  // signed
};

Bytes encode(const Message& m) {
    Bytes b;
    b.push_back(m.version);
    put_u32(b, m.id);
    put_u64(b, static_cast<std::uint64_t>(m.price));
    return b;
}
Message decode(const Bytes& b) {
    const std::uint8_t* p = b.data();
    return {p[0], get_u32(p + 1),
            static_cast<std::int64_t>(get_u64(p + 5))};
}

int main() {
    std::cout << "host is little endian: "
              << (std::endian::native == std::endian::little)
              << '\n';
    std::uint32_t v = 0x12345678;
    std::uint32_t n = htonl(v);
    std::cout << "host bytes of 0x12345678:    "
              << bytes_of(&v, 4) << '\n';
    std::cout << "network bytes (htonl):       "
              << bytes_of(&n, 4) << '\n';
    std::uint16_t port = 8080;
    std::uint16_t np = htons(port);
    std::cout << "port 8080 = 0x" << std::hex << port
              << ", network order value 0x" << np << std::dec
              << '\n';
    std::cout << "ntohl(htonl(v)) == v: " << (ntohl(n) == v)
              << '\n';
    std::uint32_t lo = htonl(INADDR_LOOPBACK);
    std::cout << "127.0.0.1 on the wire: " << bytes_of(&lo, 4)
              << '\n';

    Message m{1, 0xCAFEBABE, -12345};
    Bytes wire = encode(m);
    std::cout << "encoded " << wire.size()
              << " bytes: " << bytes_of(wire.data(), wire.size())
              << '\n';
    Message d = decode(wire);
    std::cout << "decoded: version " << int(d.version) << " id 0x"
              << std::hex << d.id << std::dec << " price "
              << d.price << '\n';
    std::cout << "sizeof(Message) in memory: " << sizeof(Message)
              << ", on the wire: " << wire.size() << '\n';
    std::cout << "raw dump of the id field: "
              << bytes_of(&m.id, 4)
              << " (host order, not portable)\n";

    // the same 16 bits read with the wrong order
    std::uint8_t two[2] = {0x1F, 0x90};
    std::uint16_t wrong;
    std::memcpy(&wrong, two, 2);
    std::cout << "bytes 1f 90 as a host uint16: 0x" << std::hex
              << wrong << '\n';
    std::cout << "bytes 1f 90 as network order: 0x"
              << get_u16(two) << std::dec << " = " << get_u16(two)
              << '\n';
}
```

*Output:*

```text
host is little endian: 1
host bytes of 0x12345678:    78 56 34 12
network bytes (htonl):       12 34 56 78
port 8080 = 0x1f90, network order value 0x901f
ntohl(htonl(v)) == v: 1
127.0.0.1 on the wire: 7f 00 00 01
encoded 13 bytes: 01 ca fe ba be ff ff ff ff ff ff cf c7
decoded: version 1 id 0xcafebabe price -12345
sizeof(Message) in memory: 16, on the wire: 13
raw dump of the id field: be ba fe ca (host order, not portable)
bytes 1f 90 as a host uint16: 0x901f
bytes 1f 90 as network order: 0x1f90 = 8080
```

**Reading the output.** The host is little endian: `0x12345678` is stored `78 56 34 12` and `htonl` gives `12 34 56 78`. The port 8080 is `0x1f90`; after `htons` the stored bytes are `1f 90`, which print as `0x901f` when read as a host number. `127.0.0.1` on the wire is `7f 00 00 01`. The 13-byte message (1 + 4 + 8) round-trips, including the negative price (`ff ff ff ff ff ff cf c7`). In memory the same structure occupies 16 bytes (padding), so a raw `write` of the structure would send a different layout. Reading `1f 90` with the wrong order gives 36 895 instead of 8080.

**Complexity and edge cases.** $O(1)$ per field. Edge cases: `static_cast` between signed and unsigned of the same width preserves the bit pattern in two's complement (guaranteed since C++20); `std::endian` needs `<bit>`; `put_u32` truncates implicitly when storing into a byte, which is intended here; a decoder must check that enough bytes are present before reading (omitted for brevity).

### 5.8 Network errors, timeouts and retry policy

**Pseudocode.**

```text
ignore SIGPIPE
bind the same port twice -> EADDRINUSE
close the listener; connect to its port -> ECONNREFUSED
client close with SO_LINGER {1, 0} -> server recv -> ECONNRESET
peer closes; send(MSG_NOSIGNAL) repeatedly until EPIPE
SO_RCVTIMEO 50 ms; recv -> EAGAIN
getaddrinfo(AI_NUMERICHOST, "not-an-address") -> EAI_NONAME
advice(errno): retry / wait / back-off / reconnect / fatal
delay(k) = min(1000, 100 * 2^k)
```

```cpp
#include <arpa/inet.h>
#include <netdb.h>
#include <netinet/in.h>
#include <signal.h>
#include <sys/socket.h>
#include <unistd.h>

#include <cerrno>
#include <cstring>
#include <iostream>
#include <string>

sockaddr* sa(sockaddr_in& a) {
    return reinterpret_cast<sockaddr*>(&a);
}

const char* name(int e) {
    switch (e) {
        case ECONNREFUSED:
            return "ECONNREFUSED";
        case ECONNRESET:
            return "ECONNRESET";
        case EADDRINUSE:
            return "EADDRINUSE";
        case EPIPE:
            return "EPIPE";
        case EAGAIN:
            return "EAGAIN";
        case ETIMEDOUT:
            return "ETIMEDOUT";
        case EINTR:
            return "EINTR";
        default:
            return "other";
    }
}

// which failures are worth retrying?
const char* advice(int e) {
    switch (e) {
        case EINTR:
            return "retry at once";
        case EAGAIN:
            return "wait for readiness, then retry";
        case ECONNREFUSED:
        case ETIMEDOUT:
            return "retry later with back-off";
        case ECONNRESET:
        case EPIPE:
            return "connection lost: reconnect";
        case EADDRINUSE:
            return "fatal at start-up: fix the port";
        default:
            return "report and give up";
    }
}

int listener(sockaddr_in& a) {
    int s = socket(AF_INET, SOCK_STREAM, 0);
    a.sin_family = AF_INET;
    a.sin_addr.s_addr = htonl(INADDR_LOOPBACK);
    bind(s, sa(a), sizeof a);
    socklen_t n = sizeof a;
    getsockname(s, sa(a), &n);
    listen(s, 4);
    return s;
}

int main() {
    signal(SIGPIPE, SIG_IGN);  // a server must not die of SIGPIPE
    sockaddr_in a{};
    int l = listener(a);

    // 1. address already in use
    int l2 = socket(AF_INET, SOCK_STREAM, 0);
    int r = bind(l2, sa(a), sizeof a);
    std::cout << "second bind: " << r << ", " << name(errno)
              << '\n';

    // 2. connection refused: nobody listens on this port any more
    sockaddr_in dead = a;
    close(l);
    int c = socket(AF_INET, SOCK_STREAM, 0);
    r = connect(c, sa(dead), sizeof dead);
    std::cout << "connect to closed port: " << r << ", "
              << name(errno) << '\n';
    close(c);

    // 3. reset by peer: close with linger 0 sends RST, not FIN
    sockaddr_in b{};
    l = listener(b);
    c = socket(AF_INET, SOCK_STREAM, 0);
    connect(c, sa(b), sizeof b);
    int s = accept(l, nullptr, nullptr);
    linger lg{1, 0};
    setsockopt(c, SOL_SOCKET, SO_LINGER, &lg, sizeof lg);
    close(c);
    char buf[16];
    ssize_t n = recv(s, buf, sizeof buf, 0);
    std::cout << "recv after peer reset: " << n << ", "
              << name(errno) << '\n';
    close(s);

    // 4. writing to a closed peer: EPIPE (no signal, SIGPIPE
    // ignored)
    c = socket(AF_INET, SOCK_STREAM, 0);
    connect(c, sa(b), sizeof b);
    s = accept(l, nullptr, nullptr);
    close(s);  // the peer goes away
    int tries = 0;
    do {
        n = send(c, "x", 1, MSG_NOSIGNAL);
        ++tries;
        if (n > 0) usleep(20000);  // let the reset arrive
    } while (n > 0 && tries < 20);
    std::cout << "send to closed peer eventually fails: "
              << (n < 0) << ", " << name(errno) << '\n';
    close(c);

    // 5. receive timeout
    c = socket(AF_INET, SOCK_STREAM, 0);
    connect(c, sa(b), sizeof b);
    s = accept(l, nullptr, nullptr);
    timeval tv{0, 50000};
    setsockopt(c, SOL_SOCKET, SO_RCVTIMEO, &tv, sizeof tv);
    n = recv(c, buf, sizeof buf, 0);
    std::cout << "recv timeout: " << n << ", " << name(errno)
              << '\n';

    // 6. name resolution errors have their own code space
    addrinfo h{}, *res = nullptr;
    h.ai_flags = AI_NUMERICHOST;
    int g = getaddrinfo("not-an-address", "80", &h, &res);
    std::cout << "getaddrinfo: "
              << (g == EAI_NONAME ? "EAI_NONAME" : "?") << ": "
              << gai_strerror(g) << '\n';

    // 7. what to do about each error
    for (int e : {EINTR, EAGAIN, ECONNREFUSED, ECONNRESET,
                  EADDRINUSE, EACCES})
        std::cout << "  " << name(e) << " -> " << advice(e)
                  << '\n';

    // 8. exponential back-off with a cap
    std::cout << "back-off (ms):";
    long d = 100;
    for (int k = 0; k < 6; ++k) {
        std::cout << ' ' << d;
        d = d * 2 > 1000 ? 1000 : d * 2;
    }
    std::cout << '\n';
    for (int fd : {l, l2, c, s}) close(fd);
}
```

*Output:*

```text
second bind: -1, EADDRINUSE
connect to closed port: -1, ECONNREFUSED
recv after peer reset: -1, ECONNRESET
send to closed peer eventually fails: 1, EPIPE
recv timeout: -1, EAGAIN
getaddrinfo: EAI_NONAME: Name or service not known
  EINTR -> retry at once
  EAGAIN -> wait for readiness, then retry
  ECONNREFUSED -> retry later with back-off
  ECONNRESET -> connection lost: reconnect
  EADDRINUSE -> fatal at start-up: fix the port
  other -> report and give up
back-off (ms): 100 200 400 800 1000 1000
```

**Reading the output.** Every failure class of Section 2.8 is produced on purpose and reported by its symbolic name: the second `bind` gives `EADDRINUSE`; connecting to a port that no longer has a listener gives `ECONNREFUSED`; an abortive close by the peer (RST) gives `ECONNRESET` on the next `recv`; writing to a closed peer eventually gives `EPIPE` without killing the process (the signal is ignored and `MSG_NOSIGNAL` is passed); a receive timeout gives `EAGAIN`; the resolver error comes from a different code space (`EAI_NONAME`). The advice table and the back-off schedule 100, 200, 400, 800, 1000, 1000 ms follow.

**Complexity and edge cases.** Constant work except the loop that waits for the reset to arrive (at most 20 attempts of 20 ms). Edge cases: the first `send` after the peer has closed may succeed, because the RST has not yet come back, so the program tries repeatedly; the `EAGAIN` of a timeout cannot be told apart from the `EAGAIN` of a non-blocking socket except by knowing how the socket was configured; the back-off shown has no jitter (a real client adds a random amount).

---

## 6. Worked Examples and Problem Solving

### Worked Example 1: Decoding and verifying an IPv4 header

**Problem.** The following 20 bytes are an IPv4 header captured from a network: `45 00 00 3c 1c 46 40 00 40 06 9c bc c0 a8 00 68 c0 a8 00 01`. Decode its fields and check the checksum.

**Given.** The bytes above, in network order; header layout of Section 2.1.

**Required.** Version, header length, total length, TTL, protocol, source and destination addresses, and whether the checksum is correct.

**Concept.** Fields by position; checksum: sum of the 16-bit words with end-around carry must be `0xFFFF` (Section 4.1).

**Approach.** Split into words and read each field; add the ten words.

**Solution.** Byte 0 is `0x45`: version 4, header length 5 words = 20 bytes. Bytes 2 to 3: `0x003c` = 60 bytes total, so 40 bytes follow the header. Byte 8: `0x40` = TTL 64. Byte 9: `0x06` = protocol 6, TCP. Bytes 10 to 11: checksum `0x9cbc`. Bytes 12 to 15: `c0 a8 00 68` = 192.168.0.104. Bytes 16 to 19: `c0 a8 00 01` = 192.168.0.1. Checksum: the ten words are `4500`, `003c`, `1c46`, `4000`, `4006`, `9cbc`, `c0a8`, `0068`, `c0a8`, `0001`. Their sum is $0x2FFFD$ (the sum of the nine words without the checksum is $0x26341$, plus $0x9cbc$). Fold: $0xFFFD + 0x2 = 0xFFFF$. The sum is `0xFFFF`, so the checksum is correct.

**Answer.** IPv4, 20-byte header, 60-byte packet, TTL 64, TCP, from 192.168.0.104 to 192.168.0.1; the checksum verifies.

**Interpretation.** The 40 bytes after the header are the TCP segment (a 20-byte TCP header plus 20 bytes, for example of options or data). Both addresses are in the private range `192.168/16`. If one byte were corrupted the sum would differ from `0xFFFF`.

### Worked Example 2: A subnet question

**Problem.** A host has the address `10.20.33.200/20`. Find the mask, network address, broadcast address and number of usable hosts, and decide whether `10.20.50.1` is on the same subnet.

**Given.** $a = 10.20.33.200$, $n = 20$.

**Required.** Mask, network, broadcast, hosts, same-subnet test.

**Concept.** Section 4.2.

**Approach.** Work in the third byte, where the prefix ends (20 = 16 + 4 bits into the third byte).

**Solution.** Mask: 20 ones = `255.255.240.0` ($240 = 11110000_2$). Third byte of $a$ is $33 = 00100001_2$; ANDed with $240$: $00100000_2 = 32$. Network: `10.20.32.0`. The block has $2^{12} = 4096$ addresses, spanning third-byte values $32$ to $32 + 15 = 47$; broadcast `10.20.47.255`. Usable hosts $4096 - 2 = 4094$. The other address has third byte $50 = 00110010_2$; $50 \,\&\, 240 = 48 \ne 32$, so its network is `10.20.48.0`.

**Answer.** Mask `255.255.240.0`, network `10.20.32.0`, broadcast `10.20.47.255`, 4094 usable hosts; `10.20.50.1` is **not** on the same subnet.

**Interpretation.** Traffic to `10.20.50.1` must be sent to the default gateway (router) instead of directly on the local network.

### Worked Example 3: Framing a stream with a length prefix

**Problem.** A protocol sends each message as a 4-byte big-endian length followed by the body. A sender transmits the messages `ping` and `status ok` one after the other. The receiver's `recv` calls return the bytes in chunks of 7, 7, 7 and the rest. Show the bytes on the wire and how the receiver recovers the two messages.

**Given.** Messages of 4 and 9 bytes; chunk sizes 7, 7, 7, remainder.

**Required.** The byte stream, and the receiver's accumulation trace.

**Concept.** TCP has no message boundaries (Section 2.3); a receive buffer accumulates bytes and extracts complete messages.

**Approach.** Encode, then feed the chunks into a buffer and repeat: if at least 4 bytes are present read the length $L$; if at least $4 + L$ bytes are present, remove one message.

**Solution.** Wire: `00 00 00 04` `70 69 6e 67` (`ping`) then `00 00 00 09` `73 74 61 74 75 73 20 6f 6b` (`status ok`); total $8 + 13 = 21$ bytes. Chunk 1 (7 bytes): `00 00 00 04 70 69 6e`: length 4 needs 8 bytes in all; 7 present, wait. Chunk 2 (7 bytes): buffer has 14 bytes; the first message (8 bytes) is complete: deliver `ping`, leaving 6 bytes `00 00 00 09 73 74`; length 9 needs 13, wait. Chunk 3 (7 bytes): buffer 13 bytes, complete: deliver `status ok`, buffer empty. The remainder chunk has $21 - 21 = 0$ bytes: no more data.

**Answer.** Two messages, `ping` and `status ok`, are recovered from three chunks; no chunk boundary coincided with a message boundary.

**Interpretation.** The receiver must be written to handle a chunk that ends inside the length field, inside a body, or contains several messages. Here chunk 1 ended inside a body and chunk 2 contained the end of the first and the start of the second message.

### Worked Example 4: Time to first byte and port exhaustion

**Problem.** A client at RTT $= 30$ ms calls a server many times. (a) How long until the first response byte for a new connection and for an already open one? (b) The client uses source ports 40000 to 60000 and closes first; how many new connections per second to one server address and port can it sustain, if `TIME_WAIT` lasts 60 s? (c) Which states does the client visit?

**Given.** RTT $= 30$ ms; ports $40000 \dots 60000$ (20 001 ports); $T = 60$ s.

**Required.** The times, the rate and the state sequence.

**Concept.** Section 4.5.

**Approach.** Count round trips; divide ports by the holding time.

**Solution.** (a) New connection: one RTT for the handshake (the client can send its request together with the final ACK), then one RTT for request and response: $2 \times 30 = 60$ ms. Open connection: $30$ ms. (b) $N = 60000 - 40000 + 1 = 20\,001$; $r_{\max} = 20\,001 / 60 \approx 333$ connections per second. (c) `CLOSED`, `SYN_SENT`, `ESTABLISHED`, `FIN_WAIT_1`, `FIN_WAIT_2`, `TIME_WAIT`, `CLOSED`.

**Answer.** 60 ms versus 30 ms; about 333 new connections per second; the seven states above.

**Interpretation.** At 1000 requests per second a client that opens a new connection for each would exhaust its ports in about 20 seconds; with persistent connections it would need only a few sockets and would be twice as fast per request.

### Worked Example 5: Byte order by hand

**Problem.** (a) Read the bytes `00 00 1f 90` as a big-endian 32-bit number and as a little-endian one. (b) Write 0x0A0B0C0D and the 16-bit signed number $-2$ in network order. (c) An `int` with value 1 is stored on a little-endian host; what are its four bytes, and what would a big-endian receiver read if the four bytes were sent unchanged?

**Given.** The values above.

**Required.** The numbers and bytes.

**Concept.** Section 4.7.

**Approach.** Positional weights $256^{3}, 256^{2}, 256, 1$ from the first byte for big endian; reversed for little endian. Negative numbers are in two's complement.

**Solution.** (a) Big endian (first byte most significant): $0 \cdot 256^3 + 0 \cdot 256^2 + 0x1f \cdot 256 + 0x90 = 31 \cdot 256 + 144 = 8080$. Little endian (first byte least significant): $0 + 0 \cdot 256 + 0x1f \cdot 256^2 + 0x90 \cdot 256^3 = 31 \cdot 65\,536 + 144 \cdot 16\,777\,216 = 2\,031\,616 + 2\,415\,919\,104 = 2\,417\,950\,720$, which is `0x901F0000`. (b) $0x0A0B0C0D$ is sent as `0a 0b 0c 0d`. The 16-bit value $-2$ is $65\,536 - 2 = 65\,534 = 0xFFFE$ in two's complement: `ff fe`. (c) A little-endian `int` 1 is stored `01 00 00 00`; a big-endian receiver reads the first byte as the most significant: $1 \cdot 256^3 = 16\,777\,216$.

**Answer.** (a) 8080 (big endian) and $2\,417\,950\,720$ (little endian); (b) `0a 0b 0c 0d` and `ff fe`; (c) `01 00 00 00`, read as 16 777 216.

**Interpretation.** A mismatch makes small numbers enormous and is often visible as absurd sizes or ports; always state the order in the protocol and convert at the boundary.

---

## 7. Comparative Analysis

### 7.1 OSI model and TCP/IP model

| Aspect | OSI | TCP/IP |
|---|---|---|
| Layers | 7 | 4 (or 5 with a separate physical layer) |
| Origin | ISO reference model (design first) | the protocols came first, the model describes them |
| Session and presentation | separate layers | part of the application (TLS, libraries) |
| Use today | teaching, vocabulary ("layer 2, 3, 4, 7") | what is actually implemented |
| Strictness | strict separation | pragmatic, layers may peek at each other (NAT, firewalls) |

### 7.2 TCP versus UDP: choosing

| Requirement | Choose | Reason |
|---|---|---|
| Complete, ordered data (files, web, database) | TCP | reliability built in |
| Lowest latency, tolerate loss (voice, games, live video) | UDP | no retransmission delay, no head-of-line blocking |
| Small request/response (DNS) | UDP (TCP fallback) | no handshake |
| Many small messages with boundaries | UDP, or TCP with framing | boundaries come free with UDP |
| Broadcast or multicast | UDP | TCP is point-to-point only |
| Own reliability strategy (QUIC, market-data recovery) | UDP | implement only what is needed |
| Fairness to other traffic on the network | TCP (congestion control) | UDP programs must implement it themselves |

### 7.3 I/O models compared

| Aspect | Blocking | Non-blocking with `poll` | Asynchronous (completion) |
|---|---|---|---|
| Call returns | when done | immediately, maybe `EAGAIN` | immediately; completion is signalled |
| Threads per connection | one | none (shared loop) | none |
| Program structure | straight-line code | state machines per connection | callbacks, coroutines or futures |
| Partial results | handled by loops | handled by buffers and readiness | handled by the library |
| Best for | simple tools, few connections | many connections, moderate load | highest performance, complex systems |
| Risk | thread explosion, hangs without timeouts | a blocking call stalls the whole loop | lifetime of buffers and handlers |

### 7.4 Commonly confused pairs

| Pair | Difference |
|---|---|
| `bind` / `connect` | set the local address / start a connection to a remote address |
| `listen` / `accept` | mark the socket passive / take one connection from the queue, yielding a new socket |
| `shutdown` / `close` | close one or both directions of the connection / release the descriptor (the connection ends only with the last descriptor) |
| `recv` returns 0 / returns $-1$ | orderly end of stream / error or `EAGAIN` |
| `EAGAIN` / `EINTR` | not ready (non-blocking or timeout) / interrupted by a signal |
| `ECONNREFUSED` / `ETIMEDOUT` | the host answered "no" / the host did not answer |
| `ECONNRESET` / end of stream | peer aborted with RST / peer closed normally with FIN |
| `htons` / `ntohs` | host to network / network to host (same operation, opposite meaning) |
| Port number / socket | a 16-bit number on a machine / a kernel object (a descriptor) |
| Listening socket / connected socket | waits for connections / carries one connection |
| `errno` / `EAI_*` | error codes of system calls / error codes of `getaddrinfo` |
| Bandwidth / latency | bytes per second / time for one trip |

---

## 8. Real-World Applications and Case Studies

### 8.1 Case study: what happens when a browser loads `http://www.example.com/`

The browser calls `getaddrinfo` for `www.example.com`; the stub resolver asks the recursive resolver, which returns the records (possibly several addresses) from its cache or by walking the DNS hierarchy; the answer lives for its TTL. The browser creates a TCP socket and connects to the address on port 80 (or 443 with TLS): three segments, one round trip. It sends the HTTP request text (`GET / HTTP/1.1` and headers ending with an empty line) as a byte stream; the server finds the end of the request by the delimiter, not by the size of a `recv`. The server's reply has a header with `Content-Length`, so the browser knows where the body ends and can **reuse the connection** (keep-alive) for the next request instead of paying another handshake. Finally one side closes: FIN, ACK, FIN, ACK, and the closer holds the connection in `TIME_WAIT`. Each item of this topic appears in that sequence: name, address, port, TCP, framing, connection lifecycle, and the handling of failures at each step (no answer from DNS, connection refused, reset, timeout) with retries and fallbacks to other addresses.

### 8.2 Case study: DNS caching and load distribution

A company publishes several A records for `api.example.com`, each with a TTL of 60 seconds; resolvers hand out the addresses in rotating order, so clients spread over the servers (DNS round-robin). Caches at every level keep answers for up to the TTL, so a server that fails keeps receiving traffic from clients that cached its address until the TTL expires, and a change of address is visible only after the old TTL has run out. Operators therefore lower TTLs before planned changes. Clients should try the next address when a connection fails, which is why `getaddrinfo` returns a list. The same mechanism also carries the cost of DNS: a lookup that misses all caches may add tens or hundreds of milliseconds to the first request, so long-lived programs cache lookups themselves or use connection pools.

### 8.3 Case study: a multiplayer game and a telemetry collector over UDP

A game server sends the positions of players 30 times a second. A lost update is not worth retransmitting, since the next arrives in 33 ms and supersedes it, so the game uses UDP and adds a small header with a **sequence number**: the client drops datagrams older than the latest it has seen and interpolates over gaps. Important events (purchases, chat) use a reliable channel: a TCP connection, or a reliability layer on UDP that retransmits only those messages. A monitoring agent sending metrics once a second likewise uses UDP: a lost sample is tolerable, the sender never blocks, and the collector is not burdened by thousands of connections. Datagrams are kept under the MTU (about 1400 bytes of payload) to avoid IP fragmentation, and every field is written in network byte order.

### 8.4 Case study: a trading gateway with a market-data feed and order entry

An exchange distributes prices to many subscribers at once by **UDP multicast**: one datagram stream, each packet carrying a sequence number; receivers detect a gap by the numbers and ask a separate recovery service (by TCP or a retransmission channel) for the missing packets, so the fast path stays fast and the reliability is added only where needed. Orders go to the exchange over **TCP**, with a binary protocol: fixed-size messages or a length prefix, big-endian or little-endian fields as the specification says, a heartbeat message every second in each direction so that a silent connection is detected within a few seconds (half-open connections are unacceptable), and a session layer that numbers messages so that after a reconnect both sides can resynchronise and no order is applied twice (idempotence). The gateway process uses non-blocking sockets and one event loop per core, sets `TCP_NODELAY` so that small orders are not delayed by the Nagle algorithm *(supplementary)*, and treats every error class of Section 2.8 deliberately: a reset or a missed heartbeat triggers a reconnect with back-off and a state check, never a blind resend of an order.

---

## 9. Common Mistakes and Conceptual Traps

> **Watch Out:** Assuming that TCP preserves message boundaries. One `send` does not correspond to one `recv`: the bytes may arrive merged or split at any place, and a test on a fast local network may hide it. Define the framing (length prefix, delimiter or fixed size), accumulate bytes in a buffer, extract complete messages in a loop, and test with a receiver that reads one byte at a time. By contrast UDP keeps boundaries, but a datagram larger than the receive buffer is silently truncated.

> **Watch Out:** Ignoring byte order and struct layout. Sending a `struct` with `write` or `send`, or putting a host-order number into a port or length field, works between two machines of one kind and fails otherwise. Encode and decode every field explicitly (shifts or `htons`/`htonl`), use fixed-width integer types, state the byte order in the protocol, and never trust `sizeof` of a struct to equal the wire size.

> **Watch Out:** Waiting without a timeout. A `recv` or `connect` on a dead or silent peer blocks forever, because a lost network cable or a crashed host sends no FIN and no RST (a half-open connection). Set timeouts on connect, on reads and writes and on idle connections, use application heartbeats or `SO_KEEPALIVE`, and close connections that do not respond.

> **Watch Out:** Mishandling partial transfers and `EAGAIN`. Treating a short `send` as complete, treating `EAGAIN` as a fatal error, or spinning in a loop that retries a non-blocking call without waiting (burning a whole CPU core) are common. Loop until all bytes are sent, keep unsent data in an output queue, wait with `poll` for readiness, and handle each of 0 (end of stream), a positive count, `EINTR`, `EAGAIN` and other errors explicitly.

> **Watch Out:** Confusing end of stream, reset and error, and forgetting `SIGPIPE`. A `recv` that returns 0 is a normal close, not an error; `ECONNRESET` and `EPIPE` mean the connection is gone; writing to a closed connection raises `SIGPIPE` which kills a program that has not ignored it. Ignore `SIGPIPE` (or use `MSG_NOSIGNAL`), close the socket on any of these conditions, and release the per-connection state.

> **Watch Out:** Naive name resolution. Hard-coding one IP address (it changes), using only the first address returned by `getaddrinfo` (IPv4 and IPv6 or several servers may be listed), calling the blocking resolver on an event-loop thread (the whole server stalls during a slow lookup), mixing up `EAI_*` codes with `errno`, and assuming that `localhost` is `127.0.0.1` only (it may also be `::1`). Try each address in turn, resolve away from latency-critical paths, and use `gai_strerror` for messages.

> **Watch Out:** Server start-up and connection-handling traps. "Address already in use" after a restart (old connections in `TIME_WAIT`; set `SO_REUSEADDR` before `bind`), binding to `0.0.0.0` when only local access is intended, opening a new connection for every request (handshake cost and port exhaustion), using the accepted socket's number as if it were the listener's, leaking sockets on error paths, and forgetting that a retry of a non-idempotent request may execute it twice. Bind deliberately, reuse connections, own every socket with RAII, and retry only safe operations with back-off and a limit.

---

## 10. Exam-Oriented Questions and Solved Problems

**Question 1 (Layers and encapsulation).** Name the four layers of the TCP/IP model with one protocol and the address type used at each (where there is one), and explain encapsulation using a UDP datagram as an example. Why is the IPv4 header checksum recomputed by every router?

**Solution.** Application (HTTP, DNS; no address, a name or URL), transport (TCP, UDP; port number), internet (IP; IP address), link (Ethernet, Wi-Fi; MAC address). *Encapsulation:* the application gives its data to UDP, which prepends an 8-byte header (source port, destination port, length, checksum) and so forms a datagram; IP prepends its 20-byte header (addresses, TTL, protocol number 17) and forms a packet; the link layer prepends its header (MAC addresses, EtherType 0x0800) and forms a frame. The receiver strips the headers in reverse order, each header's type field selecting the next protocol. Every router decrements the **TTL** field (so that packets in a loop are eventually dropped); that changes the header, and the checksum covers the header, so it must be recomputed at each hop.

**Question 2 (TCP or UDP, and framing).** Choose TCP or UDP for (a) a file download, (b) a live voice call, (c) a DNS query, and justify each. Then explain why a TCP receiver must not assume that one `recv` returns one message, and describe two ways to frame messages.

**Solution.** (a) TCP: every byte must arrive, in order; retransmission and flow control are needed and built in. (b) UDP: a late packet of voice is useless, so retransmission only adds delay; the application conceals losses. (c) UDP: a single small request and response, with no handshake cost; the resolver retries or falls back to TCP if the answer is too large. TCP delivers a stream of bytes with no message boundaries: the sender's data is segmented and coalesced by the kernel according to the window, the MTU and timing, so one `recv` may return a part of a message or several messages; the only guarantees are that the bytes are complete and in order. Framing: (1) a **length prefix**, for example a 4-byte big-endian length followed by that many bytes: the receiver accumulates bytes until it has the length field and then the whole body; (2) a **delimiter**, for example an empty line after HTTP headers or a newline in a line protocol: the receiver scans the buffer for the marker (the body must not contain it, or must be escaped). (Fixed-size messages and closing the connection are other methods.)

**Question 3 (Subnets).** A host has address `200.10.5.77/27`. Find the mask, network and broadcast addresses and the number of usable hosts. Are `200.10.5.90` and `200.10.5.100` on the same subnet?

**Solution.** /27 means 27 ones: the last byte of the mask has 3 ones: $11100000_2 = 224$, so the mask is `255.255.255.224`. The block size is $2^{5} = 32$ addresses. $77 = 2 \cdot 32 + 13$, so the block starts at $64$: network `200.10.5.64`, broadcast $64 + 31 =$ `200.10.5.95`, usable hosts $32 - 2 = 30$ (`.65` to `.94`). The address `.90` lies between 64 and 95: same subnet. The address `.100` lies in the next block (96 to 127): different subnet, reachable only through a router.

**Question 4 (TCP close and TIME_WAIT).** The client closes first. List the states of both sides from `ESTABLISHED` to the end, explain why the closing side waits in `TIME_WAIT`, and say what it means if many sockets on a server stay in `CLOSE_WAIT`.

**Solution.** Client: `ESTABLISHED`, `FIN_WAIT_1` (sent FIN), `FIN_WAIT_2` (FIN acknowledged), `TIME_WAIT` (received the server's FIN and sent the last ACK), `CLOSED` after 2 MSL. Server: `ESTABLISHED`, `CLOSE_WAIT` (received FIN, has acknowledged it, its program has not closed yet), `LAST_ACK` (sent its own FIN), `CLOSED` (received the last ACK). `TIME_WAIT` serves two purposes: if the final ACK is lost, the server will resend its FIN and the client must still be able to answer it; and it keeps the 5-tuple unusable until old segments of the connection have disappeared from the network (at most one maximum segment lifetime in each direction, 2 MSL in all). Many sockets in `CLOSE_WAIT` on a server mean that the clients have closed but the server program never called `close` on its side: a **socket leak** in the application (the kernel is waiting for the program), which will end in `EMFILE`.

**Question 5 (Non-blocking connect).** Describe the steps of a non-blocking `connect` to a server, and the three possible results of a later `recv` on a non-blocking socket.

**Solution.** Create the socket and set `O_NONBLOCK`. Call `connect`: it returns $-1$ with `EINPROGRESS` (or 0 if the connection completed at once). Wait with `poll` (or `select`) for the socket to become **writable** (`POLLOUT`), with a timeout. When `poll` reports it, read `getsockopt(fd, SOL_SOCKET, SO_ERROR, ...)`: 0 means the connection is established, any other value is the error (for example `ECONNREFUSED`). Only then use the socket. If `poll` times out, close the socket and try another address or report a timeout. A `recv` on a non-blocking socket gives one of: a positive count (data, possibly less than the buffer size), 0 (the peer closed its sending side: end of stream), or $-1$ with `EAGAIN` (no data now: wait for `POLLIN`; any other `errno` is a real error).

**Question 6 (Byte order).** (a) The bytes `00 50` are received as a port in network order: what is the port, and what number would a little-endian program obtain by copying the two bytes into a `uint16_t`? (b) Write 192.168.1.1 as four bytes and as a 32-bit number. (c) Give the bytes of `htons(443)`'s argument on the wire, and decode `0a 00 00 05` as an address.

**Solution.** (a) Big endian: $0x00 \cdot 256 + 0x50 = 80$ (HTTP). Copying the bytes into a little-endian `uint16_t` makes the first byte the low byte: $0x50 \cdot 256 + 0x00 = 20\,480$ (`0x5000`), the wrong number; `ntohs` corrects it. (b) Bytes `c0 a8 01 01` ($192 = 0xC0$, $168 = 0xA8$); the number is $0xC0A80101 = 3\,232\,235\,777$. (c) $443 = 0x01BB$, so the port is sent as the two bytes `01 bb`, most significant first (on a little-endian host, `htons(443)` returns the number `0xBB01`, whose in-memory bytes are `01 bb`, exactly the wire order). Decoding `0a 00 00 05` gives $10.0.0.5$, a private address.

**Question 7 (DNS message size).** Compute the size of a query for `mail.example.org` (type A), write its encoded name, and the size of a response with one A record in which the answer name is a compression pointer.

**Solution.** The name has $4 + 1 + 7 + 1 + 3 = 16$ characters; encoded it is `[4]mail[7]example[3]org[0]`, $16 + 2 = 18$ bytes. Query: $12 + 18 + 4 = 34$ bytes. The answer record: name pointer 2 bytes, type 2, class 2, TTL 4, data length 2, address 4: $16$ bytes. The response repeats the question and adds the answer: $34 + 16 = 50$ bytes, well below the classic 512-byte UDP limit.

**Question 8 (Error handling and retries).** A client calls a service. (a) Classify: `ECONNREFUSED`, `ETIMEDOUT`, `ECONNRESET`, `EAI_NONAME`, `EADDRINUSE` (when starting its own server). (b) It retries with an initial delay of 200 ms, doubling each time, capped at 2 s, for five retries: give the delays and the total. (c) May it retry a request that transfers money? Why is jitter added?

**Solution.** (a) `ECONNREFUSED`: the host answered but nothing listens; transient if the service is restarting: retry with back-off, a limited number of times. `ETIMEDOUT`: no answer; retry with back-off and possibly try another address. `ECONNRESET`: the connection was aborted; close, reconnect, and retry only if the operation is safe. `EAI_NONAME`: the name does not exist; configuration error, do not retry. `EADDRINUSE` at start-up: another program holds the port (or old connections are in `TIME_WAIT`); a configuration problem, fix it or use `SO_REUSEADDR`, do not loop. (b) $d_k = \min(2000, 200 \cdot 2^k)$: $200, 400, 800, 1600, 2000$ ms; total $5000$ ms. (c) Only if the operation is **idempotent**, or carries a unique request identifier that lets the server recognise and ignore a duplicate: after a timeout the client cannot know whether the first request was executed, and repeating a non-idempotent payment could charge twice. Jitter (a random extra delay) prevents many clients that failed at the same moment from all retrying at the same instant and overloading the recovering service again (a "thundering herd").

---

## 11. Independent Practice Questions

1. A client sends three messages over TCP, `GET`, `HELLO WORLD` and `BYE`, each framed with a 2-byte big-endian length prefix. (a) Write the bytes on the wire in hexadecimal. (b) The receiver obtains the data in chunks of 5 bytes. Trace the receive buffer and the messages extracted after each chunk. (c) Which field limits the message size, and what should the receiver do if a length field announces 65 535 bytes while the application accepts at most 1000?

2. A host has the address `172.31.200.130/21`. (a) Give the mask, the network address, the broadcast address, the range of usable addresses and their number. (b) Which of `172.31.198.7` and `172.31.208.9` are on the same subnet as the host? (c) Divide `192.168.4.0/24` into four subnets of equal size and list the network address, broadcast address and usable range of each.

3. A client has a round-trip time of 80 ms to a server. (a) How long does it take to receive the first byte of the response over a new TCP connection and over an existing one? (b) The client uses source ports 10000 to 59999, closes connections first, and `TIME_WAIT` lasts 30 s: how many new connections per second to one server address and port can it sustain? (c) The server closes first instead; give the sequence of states of the client and the server, and say which side is left in `TIME_WAIT`.

4. Design a single-threaded echo server with `poll`. Describe the data kept for each connection, the events registered for the listening socket and for a client socket, what the server does when `recv` returns a positive count, 0, `EAGAIN` or `ECONNRESET`, how it handles a `send` that accepts only part of the data, and how it limits the number of connections and the size of buffered data.

5. A client must call a service that is sometimes unavailable, with an initial retry delay of 250 ms, a factor of 3, a cap of 5 s and at most six attempts in all. (a) Compute the delays between the attempts and the total waiting time. (b) If each attempt fails independently with probability 0.4, what is the probability that the whole operation fails, and how many attempts are needed for a 99 percent chance of success? (c) Which error codes would you retry, which would you treat as fatal, and what extra protection does a non-idempotent request need?

---

## 12. Quick Revision Sheet

### 12.1 Definitions

| Term | Meaning |
|---|---|
| Protocol / layer | rules for exchanging messages / a level of the protocol stack offering a service to the one above |
| Encapsulation | each layer adds its header to the data from above |
| PDU names | frame (link), packet (IP), segment (TCP), datagram (UDP) |
| IP address / port | identifies an interface (32 bits for IPv4) / identifies a program (16 bits) |
| Socket | OS endpoint (a descriptor); named by (address, port) |
| 5-tuple | protocol, source address, source port, destination address, destination port: identifies a connection |
| CIDR `a/n` | address with an $n$-bit network prefix |
| TCP / UDP | reliable ordered byte stream / unreliable datagrams |
| Framing | how a receiver finds message boundaries in a stream |
| DNS | hierarchical name database; A = IPv4 address, AAAA = IPv6, CNAME, MX, NS, PTR; cached for the TTL |
| Handshake | SYN, SYN+ACK, ACK |
| TIME_WAIT | state of the side that closes first, 2 MSL (60 s on Linux) |
| Non-blocking | call returns at once, `EAGAIN` if it cannot proceed |
| `poll` | wait until any of many descriptors is ready |
| Network byte order | big endian |
| Idempotent | repeating gives the same effect as doing it once |
| Half-open connection | one side is gone without the other noticing |

### 12.2 Formulas and rules

| Item | Formula or rule |
|---|---|
| Efficiency | $\eta = p/(p + h)$; TCP MSS $= \text{MTU} - 40 = 1460$ |
| IPv4 checksum | $C = \lnot(\text{sum of 16-bit words, carries folded})$; receiver's sum $= \text{0xFFFF}$ |
| Subnet | mask $= 2^{32} - 2^{32-n}$; net $= a \,\&\, m$; bcast $= \text{net} + 2^{32-n} - 1$; hosts $= 2^{32-n} - 2$ |
| Window limit | throughput $\le W/\text{RTT}$; BDP $= B \cdot \text{RTT}$ |
| Time to first byte | new TCP connection: 2 RTT (plus TLS); reused: 1 RTT |
| Connection rate from one client | $N_{\text{ports}}/T_{\text{TIME\_WAIT}}$ |
| Little's law | $L = \lambda W$ |
| Big endian value | $\sum b_i 256^{n-1-i}$ |
| DNS | name encodes to $|\text{name}| + 2$ bytes; query $= 12 + |\text{name}| + 2 + 4$ |
| Back-off | $d_k = \min(d_{\max}, d_0 2^k)$; success within $n$: $1 - q^n$ |

### 12.3 Procedures

- TCP server: `socket`, `SO_REUSEADDR`, `bind`, `listen`, loop `accept`, `recv`/`send`, `close`.
- TCP client: `getaddrinfo`, try each address: `socket`, `connect` (with timeout), `send`/`recv`, `close`.
- Receive loop: read into a buffer, extract complete messages by the framing rule, keep the remainder, stop on 0 or an error.
- Non-blocking I/O: set `O_NONBLOCK`, `poll` for events, one call per ready descriptor, stop at `EAGAIN`, queue unsent output.
- Error handling: timeout on everything; classify the error; retry only transient and idempotent cases with back-off and jitter; close on fatal.
- Binary protocol: fixed-width types, explicit byte order, encode and decode field by field, validate lengths.

### 12.4 TCP and error codes at a glance

| Item | Summary |
|---|---|
| Client states | `CLOSED`, `SYN_SENT`, `ESTABLISHED`, `FIN_WAIT_1`, `FIN_WAIT_2`, `TIME_WAIT`, `CLOSED` (client closes first) |
| Server states | `LISTEN`, `SYN_RCVD`, `ESTABLISHED`, `CLOSE_WAIT`, `LAST_ACK`, `CLOSED` |
| Simultaneous close | `FIN_WAIT_1`, `CLOSING`, `TIME_WAIT` |
| Connecting | `ECONNREFUSED` (nothing listens), `ETIMEDOUT` (no answer), `EINPROGRESS` (non-blocking, pending) |
| Connected | `recv` 0 = orderly close; `ECONNRESET` = RST; `EPIPE` = write after close (plus `SIGPIPE`) |
| Not ready | `EAGAIN`/`EWOULDBLOCK`; `EINTR` = retry |
| Start-up | `EADDRINUSE`, `EACCES` (port below 1024) |
| Names | `EAI_NONAME`, `EAI_AGAIN` (separate code space) |
| Special ports | 22 SSH, 53 DNS, 80 HTTP, 443 HTTPS, 5432 PostgreSQL |

### 12.5 Traps

- One `recv` is not one message; TCP has no boundaries.
- No byte-order conversion; copying structs to the wire.
- No timeouts; half-open connections hang forever.
- Short `send`; `EAGAIN` as an error; busy loops instead of `poll`.
- `recv` 0 is not an error; `SIGPIPE` kills unprepared programs.
- Blocking DNS on the event loop; only the first address tried.
- `EADDRINUSE` without `SO_REUSEADDR`; new connection per request; retrying non-idempotent requests.

---

## 13. Further Reading and Knowledge Connections

**Prerequisites and connections.** This topic rests on file descriptors, `errno`, partial transfers, signals and RAII from topic 12 (a socket is a descriptor, so everything there applies) and on bit manipulation and fixed-width integers from topic 1. It leads to topic 14 (writing complete TCP and UDP clients and servers in C++), topic 15 (threads for servers), topic 16 (event-driven and asynchronous I/O with Asio, the event loop of Section 2.6 in library form), topic 17 (HTTP over TCP, with its delimiter and length framing), and the later topics on web frameworks, PostgreSQL (a binary protocol with length prefixes in network byte order) and load balancing. The journals and replayable message streams of topic 11 are usually carried between machines over TCP with the framing and sequence numbers of this topic.

**Established references.** Stevens, Fenner and Rudoff, *UNIX Network Programming, Volume 1: The Sockets Networking API*; Kurose and Ross, *Computer Networking: A Top-Down Approach*; Tanenbaum and Wetherall, *Computer Networks*; Stevens, *TCP/IP Illustrated, Volume 1*; Kerrisk, *The Linux Programming Interface* (chapters on sockets); "Beej's Guide to Network Programming"; the Linux manual pages `socket(7)`, `ip(7)`, `tcp(7)`, `udp(7)`, `getaddrinfo(3)`, `poll(2)`; the RFCs: 791 (IP), 768 (UDP), 9293 (TCP), 1035 (DNS), 1071 (Internet checksum), 1918 (private addresses), and 6890 (special-purpose addresses). *(Established knowledge.)*

**Optional advanced material *(supplementary)*.** IPv6 and `AF_INET6`; TLS and certificates; HTTP/2 and HTTP/3 over QUIC; `epoll`, `io_uring` and edge-triggered I/O; congestion control algorithms (Reno, CUBIC, BBR); Nagle's algorithm and `TCP_NODELAY`; `SO_KEEPALIVE` tuning; multicast and raw sockets; NAT and firewalls; packet capture with `tcpdump` and Wireshark; the Asio and Boost.Beast libraries.

*Disclaimer: the programs are simplified for teaching and use only the local loopback interface; production networked software needs complete error handling, input validation, encryption and security review.*
