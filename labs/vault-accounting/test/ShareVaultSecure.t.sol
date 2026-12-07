
 // SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "../src/ShareVaultSecure.sol";

interface VmSecure {
    function deal(address account, uint256 newBalance) external;
    function expectRevert(bytes4 revertData) external;
}

contract SecureVaultActor {
    ShareVaultSecure public immutable vault;

    constructor(ShareVaultSecure _vault) {
        vault = _vault;
    }

    function deposit(uint256 assets) external {
        vault.deposit{value: assets}();
    }

    function depositWithMinShares(
        uint256 assets,
        uint256 minSharesOut
    ) external {
        vault.deposit{value: assets}(minSharesOut);
    }

    function donate(uint256 assets) external {
        (bool success, ) = address(vault).call{value: assets}("");
        require(success, "DONATION_FAILED");
    }

    function withdraw(uint256 sharesToBurn) external returns (uint256) {
        return vault.withdraw(sharesToBurn);
    }

    function withdrawWithMinAssets(
        uint256 sharesToBurn,
        uint256 minAssetsOut
    ) external returns (uint256) {
        return vault.withdraw(sharesToBurn, minAssetsOut);
    }

    receive() external payable {}
}

contract ShareVaultSecureTest {
    address constant HEVM_ADDRESS =
        address(uint160(uint256(keccak256("hevm cheat code"))));

    VmSecure constant vm = VmSecure(HEVM_ADDRESS);

    function testDonationDoesNotZeroVictimShares() external {
        ShareVaultSecure vault = new ShareVaultSecure();

        SecureVaultActor attacker = new SecureVaultActor(vault);
        SecureVaultActor victim = new SecureVaultActor(vault);

        vm.deal(address(attacker), 1 ether + 1 wei);
        vm.deal(address(victim), 1 ether);

        attacker.deposit(1 wei);
        attacker.donate(1 ether);
        victim.deposit(1 ether);

        uint256 victimShares = vault.shares(address(victim));

        require(victimShares > 0, "VICTIM_RECEIVED_ZERO_SHARES");

        require(
            vault.totalSupply() ==
                vault.shares(address(attacker)) + victimShares,
            "SUPPLY_ACCOUNTING_MISMATCH"
        );
    }

    function testDonationAttackIsLossMakingForAttacker() external {
        ShareVaultSecure vault = new ShareVaultSecure();

        SecureVaultActor attacker = new SecureVaultActor(vault);
        SecureVaultActor victim = new SecureVaultActor(vault);

        vm.deal(address(attacker), 1 ether + 1 wei);
        vm.deal(address(victim), 1 ether);

        uint256 initialBalance = address(attacker).balance;

        attacker.deposit(1 wei);
        attacker.donate(1 ether);
        victim.deposit(1 ether);

        uint256 attackerShares = vault.shares(address(attacker));

        attacker.withdraw(attackerShares);

        require(
            address(attacker).balance == 0.5 ether + 1 wei,
            "UNEXPECTED_ATTACKER_BALANCE"
        );

        require(
            initialBalance - address(attacker).balance == 0.5 ether,
            "UNEXPECTED_ATTACKER_LOSS"
        );

        require(
            vault.totalAssets() == 1.5 ether,
            "UNEXPECTED_REMAINING_ASSETS"
        );

        require(
            vault.shares(address(victim)) > 0,
            "VICTIM_SHARES_MISSING"
        );
    }

    function testVictimReceivesExpectedAssetsAndVirtualSharesRetainValue()
        external
    {
        ShareVaultSecure vault = new ShareVaultSecure();

        SecureVaultActor attacker = new SecureVaultActor(vault);
        SecureVaultActor victim = new SecureVaultActor(vault);

        vm.deal(address(attacker), 1 ether + 1 wei);
        vm.deal(address(victim), 1 ether);

        attacker.deposit(1 wei);
        attacker.donate(1 ether);
        victim.deposit(1 ether);

        attacker.withdraw(vault.shares(address(attacker)));

        uint256 victimAssetsReceived =
            victim.withdraw(vault.shares(address(victim)));

        require(
            victimAssetsReceived == 1 ether - 1 wei,
            "UNEXPECTED_VICTIM_WITHDRAWAL"
        );

        require(
            vault.totalSupply() == 0,
            "SUPPLY_NOT_ZERO"
        );

        require(
            vault.totalAssets() == 0.5 ether + 1 wei,
            "UNEXPECTED_VIRTUAL_ASSET_RESIDUAL"
        );
    }

    function testDepositSlippageProtection() external {
        ShareVaultSecure vault = new ShareVaultSecure();
        SecureVaultActor user = new SecureVaultActor(vault);

        vm.deal(address(user), 1 ether);

        vm.expectRevert(
            ShareVaultSecure.SlippageExceeded.selector
        );

        user.depositWithMinShares(1 ether, type(uint256).max);

        require(
            address(vault).balance == 0,
            "FAILED_DEPOSIT_CHANGED_VAULT_BALANCE"
        );
    }

    function testWithdrawalSlippageProtection() external {
        ShareVaultSecure vault = new ShareVaultSecure();
        SecureVaultActor user = new SecureVaultActor(vault);

        vm.deal(address(user), 1 ether);

        user.deposit(1 ether);

        uint256 userShares = vault.shares(address(user));

        vm.expectRevert(
            ShareVaultSecure.SlippageExceeded.selector
        );

        user.withdrawWithMinAssets(
            userShares,
            1 ether + 1 wei
        );

        require(
            vault.shares(address(user)) == userShares,
            "SHARES_CHANGED_AFTER_REVERT"
        );

        require(
            vault.totalAssets() == 1 ether,
            "ASSETS_CHANGED_AFTER_REVERT"
        );
    }
}
