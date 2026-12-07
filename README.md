
# Smart Contract Security Research

**EVM | Solidity | DeFi Security | Foundry | Vulnerability Research**

Independent security research focused on EVM-based systems, Solidity smart contracts, and DeFi protocol architectures.

This repository documents practical security research, reproducible vulnerability scenarios, mitigation analysis, and automated testing.

## About My Research

My primary research interests include:

- Smart Contract Security
- DeFi Protocol Accounting
- Vault and Lending Mechanisms
- EVM Execution and State Transitions
- Economic Attack Surface Analysis
- Cross-Contract Interactions
- Fuzz Testing and Stateful Invariants
- Adversarial Security Testing

## Featured Security Research

### 1. Vault Accounting Security Lab

**Donation-Based Share Inflation and Mitigation Analysis**

A reproducible Foundry laboratory demonstrating how donation-based share price manipulation can cause zero-share deposits.

The project includes:

- Intentionally vulnerable reference implementation
- Hardened educational implementation
- Reproducible attack scenario
- Exact attacker and victim accounting
- Virtual assets and virtual shares
- Slippage protection
- Full-precision arithmetic
- Fuzz testing
- Stateful invariant testing
- Adversarial reentrancy testing

**Technical results from the recorded test run:**

| Metric | Result |
|---|---:|
| Foundry test entries passed | 12 |
| Failed tests | 0 |
| Fuzz executions | 2,000 |
| Stateful invariant runs | 128 |
| Sequence depth | 32 |
| Invariant handler calls | 4,096 |
| Unexpected invariant reverts | 0 |

**Environment:**
- Solidity 0.8.24
- Foundry 1.10.1
- Optimizer enabled
- Optimizer runs: 200

[Explore Vault Accounting Security Lab](labs/vault-accounting/README.md)

[View Vulnerable Implementation](labs/vault-accounting/src/ShareVault.sol)

[View Hardened Implementation](labs/vault-accounting/src/ShareVaultSecure.sol)

## Research Notes

### Vault Accounting Security Methodology

A technical methodology covering accounting invariants, asset flows, state transitions, threat modeling, and reproducible vulnerability validation.

[Read Research Methodology](research/vault-accounting-security-methodology.md)

### Reentrancy Security Analysis

An adversarial callback analysis examining recursive withdrawal attempts and checks-effects-interactions ordering in two educational vault implementations.

[Read Reentrancy Analysis](research/vault-reentrancy-analysis.md)

## Security Testing Methodology

My research workflow emphasizes reproducibility and technical evidence:

1. Review architecture, documentation, and known issues.
2. Identify critical state transitions and asset flows.
3. Analyze trust boundaries and external interactions.
4. Develop specific vulnerability hypotheses.
5. Reproduce relevant scenarios using executable tests.
6. Measure financial impact and accounting changes.
7. Evaluate mitigations against the original scenario.
8. Add fuzz and stateful invariant tests.
9. Document findings, assumptions, and limitations.

## Technical Toolkit

| Category | Technologies |
|---|---|
| Smart Contracts | Solidity, EVM |
| Security Testing | Foundry, Forge, Hardhat |
| Analysis | Vulnerability Research, Invariant Testing |
| Development | Git, GitHub, Bash |
| Environment | Linux, Kali Linux |

## Important Scope and Disclosure

The featured vault laboratory is a self-contained educational research project.

It is not a formal audit of a production protocol and does not represent a confirmed vulnerability disclosure against an external project.

The current tests use local EVM execution and a simplified native ETH vault model. Production fork validation, external strategy integrations, and broader cross-contract security scenarios require additional research.

The hardened implementation is not independently audited or intended for production deployment.

## Collaboration

Interested in contributing to:

- Smart Contract Security Research
- DeFi Protocol Security Reviews
- Solidity Vulnerability Analysis
- Foundry-Based Security Testing
- Independent Security Research Engagements

**GitHub:** [PermitSentinel](https://github.com/PermitSentinel)

---

*Evidence-driven research. Reproducible tests. Responsible disclosure.*
