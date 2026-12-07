
# Smart Contract Security Research Portfolio

**EVM | Solidity | DeFi Security | Foundry | Vulnerability Research**

Independent security research focused on EVM-based systems, Solidity smart contracts, and DeFi protocol architectures.

This repository contains reproducible security experiments, vulnerability analysis, mitigation research, and automated testing.

## Featured Project

### Vault Accounting Security Lab

Research into donation-based share inflation in ETH vaults.

**Technical coverage:**
- Donation-based share price manipulation
- Virtual assets and virtual shares
- Slippage protection
- Full-precision arithmetic
- Fuzz testing
- Stateful invariant testing
- Adversarial reentrancy testing

**Recorded verification results:**
- 12 Foundry test entries passed
- 2,000 fuzz executions
- 128 invariant runs
- 4,096 invariant handler calls
- 0 test failures

[View the complete Vault Accounting Lab](labs/vault-accounting/README.md)

## Research Reports

### Vault Accounting Security Methodology

[Read the report](research/vault-accounting-security-methodology.md)

### Reentrancy Security Analysis

[Read the report](research/vault-reentrancy-analysis.md)

## Technical Skills

| Domain | Technologies |
|---|---|
| Smart Contracts | Solidity, EVM |
| Security Testing | Foundry, Forge, Hardhat |
| Security Research | DeFi, Accounting, Reentrancy |
| Testing | Fuzzing, Stateful Invariants, PoC |
| Environment | Linux, Kali Linux, Git |

## Research Methodology

1. Architecture and trust-boundary review.
2. Documentation and known-issue analysis.
3. Asset-flow and state-transition analysis.
4. Vulnerability hypothesis development.
5. Reproducible PoC development.
6. Financial impact validation.
7. Mitigation analysis and regression testing.

## Scope and Limitations

The featured Vault project is an educational research laboratory, not a production protocol audit.

Its current evidence is based on local EVM execution. Production fork validation, external strategy integrations, and broader cross-contract security testing remain additional research areas.

The hardened implementation has not received an independent production security audit.

## Collaboration

Interested in:
- Smart Contract Security Research
- DeFi Protocol Security Reviews
- Solidity Vulnerability Analysis
- Foundry-Based Security Testing
- Independent Security Research Engagements

**GitHub:** [PermitSentinel](https://github.com/PermitSentinel)

---

*Evidence-driven research. Reproducible testing. Responsible disclosure.*
