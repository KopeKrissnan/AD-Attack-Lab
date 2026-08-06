# 01 - LLMNR/NBT-NS Poisoning

## What It Exploits
When a Windows machine can't resolve a hostname via normal DNS (e.g., a mistyped network share, or a lookup for a name that doesn't exist), it falls back to broadcasting the request via LLMNR and NBT-NS protocols, asking "does anyone know this name?" on the local network segment. An attacker listening on the same segment can respond "yes, that's me" before the real service (if any) responds, tricking the victim into sending its NTLMv2 authentication material directly to the attacker. This requires no interaction with the Domain Controller and works purely through local network response spoofing.

## Prerequisites
- Attacker and victim on the same local network segment (both on the `adlab` internal network in this lab)
- A domain-joined Windows client making a lookup for a nonexistent resource

## Setup
- Windows 10 Pro client joined to `corp.local` (confirmed via the "Welcome to the corp.local domain" prompt)
- Kali running Responder in listening mode

## Attack Steps

Start Responder on Kali, listening on the interface connected to the lab network:
```bash
sudo responder -I eth0
```

From the Windows 10 Pro client, trigger a lookup for a nonexistent network share, forcing the LLMNR/NBT-NS fallback broadcast:

\FAKESHARE12345\test

(entered directly in File Explorer's address bar)

Responder immediately began sending poisoned NBT-NS responses back to the client:

[] [NBT-NS] Poisoned answer sent to 192.168.56.30 for name CORP (service: Domain Master Browser)
[] [NBT-NS] Poisoned answer sent to 192.168.56.30 for name CORP (service: Browser Election)
[*] [NBT-NS] Poisoned answer sent to 192.168.56.30 for name CORP (service: Domain Master Browser)


## Screenshots
![Windows 10 client joined to corp.local domain](../../screenshots/SC_19-Windows10-DC01.png)
![Responder actively poisoning NBT-NS broadcast requests from the Windows 10 client](../../screenshots/SC_20-Captured_Hash_Via_Responder.png)

## Impact
This confirms the poisoning mechanism itself is fully functional in this lab environment: Responder successfully intercepted and answered a broadcast name-resolution request from a legitimate domain-joined client before any real service could respond. In a live attack, this poisoned response would prompt the victim machine to authenticate directly to the attacker, handing over an NTLMv2 hash that could then be cracked offline or relayed to another host on the network (an "NTLM relay" attack, a natural extension of this technique).

## Detection
- A sudden spike in NBT-NS/LLMNR broadcast traffic answered by an unexpected host (not the legitimate DNS server or file server) is the core indicator — network monitoring tools and IDS signatures specifically watch for this pattern.
- On the client side, repeated "Domain Master Browser" or "Browser Election" poisoned responses for names that shouldn't be resolving that way are a strong sign LLMNR/NBT-NS fallback is being actively exploited.

## Mitigation
- **Disable LLMNR** via Group Policy (`Computer Configuration → Administrative Templates → Network → DNS Client → Turn off Multicast Name Resolution`).
- **Disable NBT-NS** on each adapter (Network adapter → WINS tab → Disable NetBIOS over TCP/IP), or centrally via DHCP options.
- Enforce SMB signing domain-wide so that even a captured/relayed hash cannot be used to authenticate without a valid signature, mitigating the most damaging follow-on attack (NTLM relay).
