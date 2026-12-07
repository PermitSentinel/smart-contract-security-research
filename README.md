
# Smart Contract Security Research Portfolio

**EVM | Solidity | DeFi Security | Foundry | Vulnerability Research**

Independent security research focused on EVM-based systems, Solidity smart contracts, and DeFi protocol architectures.

## Featured Research

### 1. Vault Accounting Security Lab

A reproducible Foundry laboratory investigating donation-based share inflation and mitigation techniques.

**Research coverage:**
- Donation-based share price manipulation
- Virtual assets and virtual shares
- Slippage protection
- Full-precision arithmetic
- Fuzz testing
- Stateful invariant testing
- Adversarial reentrancy testing

**Recorded verification results:**

| Metric | Result |
|---|---:|
| Foundry test entries passed | 12 |
| Failed | 0 |
| Fuzz executions | 2,000 |
| Invariant runs | 128 |
| Sequence depth | 32 |
| Handler calls | 4,096 |

[Explore the complete research laboratory](labs/vault-accounting/README.md)

[View vulnerable implementation](labs/vault-accounting/src/ShareVault.sol)

[View hardened implementation](labs/vault-accounting/src/ShareVaultSecure.sol)

## Research Reports

**Vault Accounting Security Methodology**

[Read report](research/vault-accounting-security-methodology.md)

**Reentrancy Security Analysis**

[Read report](research/vault-reentrancy-analysis.md)

## Technical Skills

| Category | Technologies |
|---|---|
| Smart Contracts | Solidity, EVM |
| Security Testing | Foundry, Forge, Hardhat |
| Research | DeFi, Accounting, Reentrancy |
| Testing | Fuzzing, Stateful Invariants, PoC |
| Environment | Linux, Kali Linux, Git |

## Security Research Methodology

1. Protocol architecture and trust-boundary review.
2. Documentation and known-issue analysis.
3. Asset-flow and state-transition analysis.
4. Vulnerability hypothesis development.
5. Reproducible PoC development.
6. Financial impact validation.
7. Mitigation and regression testing.
8. Fuzz and invariant testing.

## Scope and Limitations

The featured Vault project is an educational research laboratory, not a production protocol audit.

Current evidence is based on local EVM execution. Production fork validation, external strategy integrations, and broader cross-contract security scenarios require additional research.

The hardened implementation has not received an independent production security audit.

## Collaboration

Interested in contributing to:

- Smart Contract Security Research
- DeFi Protocol Security Reviews
- Solidity Vulnerability Analysis
- Foundry-Based Security Testing
- Independent Security Research Engagements

**GitHub:** [PermitSentinel](https://github.com/PermitSentinel)

---

*Evidence-driven research. Reproducible testing. Responsible disclosure.*
