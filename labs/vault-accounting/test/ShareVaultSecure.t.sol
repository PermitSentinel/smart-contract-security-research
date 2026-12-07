
// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "../src/ShareVaultSecure.sol";

interface VmSecure {
    function deal(address account, uint256 newBalance) external;
}

/// @notice Test actor for the secure educational vault.
contract SecureVaultActor {
    ShareVaultSecure public immutable vault;

    constructor(ShareVaultSecure _vault) {
        vault = _vault;
    }

    function deposit(uint256 assets) external {
        vault.deposit{value: assets}();
    }

    function donate(uint256 assets) external {
        (bool success, ) = address(vault).call{value: assets}("");
        require(success, "DONATION_FAILED");
    }

    function withdraw(
        uint256 sharesToBurn
    ) external returns (uint256) {
        return vault.withdraw(sharesToBurn);
    }

    receive() external payable {}
}

contract ShareVaultSecureTest {
    address constant HEVM_ADDRESS =
        address(uint160(uint256(keccak256("hevm cheat code"))));

    VmSecure constant vm = VmSecure(HEVM_ADDRESS);

    /// @notice A direct donation must not reduce the victim's shares to zero.
    function testDonationDoesNotZeroVictimShares() external {
        ShareVaultSecure vault = new ShareVaultSecure();

        SecureVaultActor attacker = new SecureVaultActor(vault);
        SecureVaultActor victim = new SecureVaultActor(vault);

        vm.deal(address(attacker), 1 ether + 1 wei);
        vm.deal(address(victim), 1 ether);

        // Attacker establishes the initial exchange rate.
        attacker.deposit(1 wei);

        // Attacker donates ETH directly to manipulate share pricing.
        attacker.donate(1 ether);

        // Victim deposits 1 ETH.
        victim.deposit(1 ether);

        uint256 victimShares = vault.shares(address(victim));

        require(
            victimShares > 0,
            "VICTIM_RECEIVED_ZERO_SHARES"
        );

        require(
            vault.totalSupply() ==
                vault.shares(address(attacker)) + victimShares,
            "SUPPLY_ACCOUNTING_MISMATCH"
        );
    }

    /// @notice The donation attack must be loss-making for the attacker.
    function testDonationAttackIsLossMakingForAttacker() external {
        ShareVaultSecure vault = new ShareVaultSecure();

        SecureVaultActor attacker = new SecureVaultActor(vault);
        SecureVaultActor victim = new SecureVaultActor(vault);

        vm.deal(address(attacker), 1 ether + 1 wei);
        vm.deal(address(victim), 1 ether);

        uint256 attackerInitialBalance = address(attacker).balance;

        attacker.deposit(1 wei);
        attacker.donate(1 ether);
        victim.deposit(1 ether);

        uint256 attackerShares = vault.shares(address(attacker));

        require(
            attackerShares > 0,
            "ATTACKER_HAS_NO_SHARES"
        );

        attacker.withdraw(attackerShares);

        require(
            address(attacker).balance < attackerInitialBalance,
            "ATTACKER_DID_NOT_LOSE_VALUE"
        );

        require(
            vault.totalAssets() > 0,
            "VICTIM_ASSETS_WERE_DRAINED"
        );

        require(
            vault.shares(address(victim)) > 0,
            "VICTIM_SHARES_MISSING"
        );
    }

    /// @notice The victim can redeem shares after the attacker's exit.
    function testVictimCanRedeemAfterAttackerExit() external {
        ShareVaultSecure vault = new ShareVaultSecure();

        SecureVaultActor attacker = new SecureVaultActor(vault);
        SecureVaultActor victim = new SecureVaultActor(vault);

        vm.deal(address(attacker), 1 ether + 1 wei);
        vm.deal(address(victim), 1 ether);

        attacker.deposit(1 wei);
        attacker.donate(1 ether);
        victim.deposit(1 ether);

        uint256 attackerShares = vault.shares(address(attacker));
        uint256 victimShares = vault.shares(address(victim));

        attacker.withdraw(attackerShares);

        uint256 victimAssetsReceived =
            victim.withdraw(victimShares);

        require(
            victimAssetsReceived > 0,
            "VICTIM_RECEIVED_NO_ASSETS"
        );

        require(
            vault.totalSupply() == 0,
            "SUPPLY_NOT_ZERO"
        );
    }
}
