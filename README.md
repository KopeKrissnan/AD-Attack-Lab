# Active Directory Attack Lab

A fully reproducible, local Active Directory penetration testing lab built to practice and document common AD attack chains — with detection/mitigation notes for each.

Built to demonstrate practical Red Team + AD security fundamentals: environment automation, attack execution, and defensive awareness.

## Lab Topology

| Host | Role | OS |
|---|---|---|
| DC01 | Domain Controller | Windows Server 2022 |
| WIN10-CLIENT | Domain-joined workstation | Windows 10/11 |
| KALI-ATTACKER | Attacker box | Kali Linux |

All hosts sit on an isolated **internal (host-only) network** — no internet bridging — to keep the lab safe and self-contained.

```
                 +------------------+
                 |   DC01 (AD DS)   |
                 |  corp.local      |
                 +--------+---------+
                          |
        Internal-only vSwitch / Host-only Network
                          |
        +-----------------+------------------+
        |                                     |
+-------+--------+                  +---------+--------+
| WIN10-CLIENT    |                  | KALI-ATTACKER    |
| domain-joined   |                  | attack tooling   |
+-----------------+                  +------------------+
```

## Tech Stack

- **Hypervisor:** VirtualBox
- **Provisioning:** Vagrant + PowerShell DSC / bash provisioning scripts
- **Attack tooling:** Impacket, BloodHound/SharpHound, Rubeus, Mimikatz, Responder, CrackMapExec/NetExec

## Repo Structure

```
AD-Attack-Lab/
├── README.md
├── PROJECT_PLAN.md
├── docs/
│   └── attacks/           # one write-up per attack technique
├── scripts/
│   ├── provision-dc.ps1
│   ├── provision-client.ps1
│   └── setup-users.ps1
├── configs/
│   └── Vagrantfile
└── screenshots/            # evidence for each attack (add your own)
```

## Attack Chains Covered

1. LLMNR/NBT-NS Poisoning (Responder)
2. Kerberoasting
3. AS-REP Roasting
4. Pass-the-Hash
5. BloodHound Enumeration & ACL Abuse
6. DCSync Attack
7. Golden Ticket / Silver Ticket

Each write-up in `docs/attacks/` follows the same structure: **Setup → Attack Steps → Screenshots → Detection & Mitigation**.

## Getting Started

See [PROJECT_PLAN.md](PROJECT_PLAN.md) for the full build-out plan and checklist.

## Disclaimer

This lab is strictly for education in an isolated, offline environment that you own. Do not run these techniques against systems you don't have explicit authorization to test.

## Author

_Add your name, LinkedIn, and a short blurb here once you start populating results — recruiters check this._
