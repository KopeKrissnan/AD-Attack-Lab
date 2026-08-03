# Project Plan & Checklist

## Phase 1 — Environment Build
- [ ] Install VirtualBox + Vagrant on host machine
- [ ] Create internal-only network (no bridged/NAT to real network)
- [ ] Spin up DC01 (Windows Server 2022 eval ISO)
  - [ ] Promote to Domain Controller (`corp.local`)
  - [ ] Create OUs: `Employees`, `Servers`, `Admins`
  - [ ] Create ~10 fake user accounts (mix of privilege levels)
  - [ ] Deliberately misconfigure a few things (weak SPNs, ACLs) — this is the point of the lab
- [ ] Spin up WIN10-CLIENT, join to domain
- [ ] Spin up KALI-ATTACKER on the same internal network
- [ ] Snapshot all VMs at "clean" state before attacking (so you can reset for retries/demos)

## Phase 2 — Attack Execution (do these in order — they build on each other)
- [ ] Recon: `nmap`, `enum4linux`, initial low-priv foothold
- [ ] LLMNR/NBT-NS poisoning with Responder → capture NTLMv2 hash → crack with Hashcat
- [ ] Kerberoasting with Impacket/Rubeus → crack service account hash
- [ ] AS-REP Roasting (accounts with "Do not require Kerberos preauth")
- [ ] Pass-the-Hash using captured/cracked hashes (CrackMapExec/NetExec)
- [ ] BloodHound: run SharpHound collector, analyze attack paths in the GUI
- [ ] Exploit an ACL misconfiguration BloodHound reveals (e.g., GenericAll on a user)
- [ ] DCSync attack (Mimikatz `lsadump::dcsync`) — requires replicate-directory-changes rights
- [ ] Golden Ticket (using krbtgt hash) and/or Silver Ticket

## Phase 3 — Documentation (do this alongside Phase 2, not after)
For each attack, write a doc in `docs/attacks/` with:
1. **What it exploits** (1-2 sentences, plain English)
2. **Steps taken** (commands run, screenshots)
3. **Impact** (what an attacker gains)
4. **Detection** — what Event IDs / logs would show this (e.g., 4769 for Kerberoasting spikes)
5. **Mitigation** — the actual fix (e.g., gMSA for service accounts, disabling unconstrained delegation)

## Phase 4 — Polish for Resume/Portfolio
- [ ] Record a 3-5 min walkthrough video (Kerberoasting → DCSync chain) — link it in README
- [ ] Write a top-level "Executive Summary" in README: what you built, what you learned, tools used
- [ ] Push to GitHub with clean commit history (don't dump everything in one commit)
- [ ] Add a resume bullet, e.g.:
  > "Built and automated a multi-VM Active Directory attack lab (Vagrant/VirtualBox); executed and documented 7 real-world AD attack chains (Kerberoasting, DCSync, Golden Ticket) with detection/mitigation analysis for each — [GitHub link]"

## Time Estimate
- Environment build: 1-2 weekends
- Attack execution + docs: 2-3 weekends
- Polish: 1 weekend

Total: ~4-6 weekends for a genuinely strong portfolio piece.
