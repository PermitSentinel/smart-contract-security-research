
// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

import "../src/ShareVaultSecure.sol";

interface VmInvariant {
    function deal(address account, uint256 newBalance) external;
    function targetContract(address target) external;
}

/// @notice Independent user actor for stateful vault testing.
contract InvariantVaultActor {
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

    function withdraw(uint256 sharesToBurn) external {
        vault.withdraw(sharesToBurn);
    }

    receive() external payable {}
}

/// @notice Stateful operation handler for ShareVaultSecure.
contract VaultInvariantHandler {
    uint256 private constant ACTOR_COUNT = 3;
    uint256 private constant MAX_ACTION_AMOUNT = 10 ether;

    address private constant HEVM_ADDRESS =
        address(uint160(uint256(keccak256("hevm cheat code"))));

    VmInvariant private constant vm = VmInvariant(HEVM_ADDRESS);

    ShareVaultSecure public immutable vault;

    InvariantVaultActor[3] private actors;

    uint256 public successfulDeposits;
    uint256 public successfulDonations;
    uint256 public successfulWithdrawals;

    constructor(ShareVaultSecure _vault) {
        vault = _vault;

        for (uint256 i; i < ACTOR_COUNT; i++) {
            actors[i] = new InvariantVaultActor(_vault);
        }
    }

    /// @notice Deposit a bounded amount for a selected actor.
    function deposit(
        uint256 actorSeed,
        uint96 amountSeed
    ) external {
        InvariantVaultActor actor = actors[actorSeed % ACTOR_COUNT];

        uint256 amount =
            (uint256(amountSeed) % MAX_ACTION_AMOUNT) + 1;

        uint256 sharesBefore = vault.shares(address(actor));
        uint256 supplyBefore = vault.totalSupply();
        uint256 assetsBefore = vault.totalAssets();

        // Fund the actor in the test environment.
        vm.deal(
            address(actor),
            address(actor).balance + amount
        );

        (bool success, ) = address(actor).call(
            abi.encodeCall(InvariantVaultActor.deposit, (amount))
        );

        if (success) {
            uint256 sharesAfter = vault.shares(address(actor));

            require(
                sharesAfter > sharesBefore,
                "SUCCESSFUL_DEPOSIT_MINTED_NO_SHARES"
            );

            require(
                vault.totalSupply() ==
                    supplyBefore + sharesAfter - sharesBefore,
                "DEPOSIT_SUPPLY_MISMATCH"
            );

            successfulDeposits++;
        } else {
            // A reverted deposit must not change vault accounting.
            require(
                vault.shares(address(actor)) == sharesBefore,
                "FAILED_DEPOSIT_CHANGED_USER_SHARES"
            );

            require(
                vault.totalSupply() == supplyBefore,
                "FAILED_DEPOSIT_CHANGED_SUPPLY"
            );

            require(
                vault.totalAssets() == assetsBefore,
                "FAILED_DEPOSIT_CHANGED_ASSETS"
            );
        }
    }

    /// @notice Donate ETH directly to the vault.
    function donate(
        uint256 actorSeed,
        uint96 amountSeed
    ) external {
        InvariantVaultActor actor = actors[actorSeed % ACTOR_COUNT];

        uint256 amount =
            (uint256(amountSeed) % MAX_ACTION_AMOUNT) + 1;

        uint256 assetsBefore = vault.totalAssets();

        vm.deal(
            address(actor),
            address(actor).balance + amount
        );

        (bool success, ) = address(actor).call(
            abi.encodeCall(InvariantVaultActor.donate, (amount))
        );

        require(success, "HANDLER_DONATION_FAILED");

        require(
            vault.totalAssets() == assetsBefore + amount,
            "DONATION_ACCOUNTING_MISMATCH"
        );

        successfulDonations++;
    }

    /// @notice Attempt to withdraw a bounded portion of an actor's shares.
    function withdraw(
        uint256 actorSeed,
        uint256 sharesSeed
    ) external {
        InvariantVaultActor actor = actors[actorSeed % ACTOR_COUNT];

        uint256 sharesBefore = vault.shares(address(actor));

        if (sharesBefore == 0) {
            return;
        }

        uint256 sharesToBurn = (sharesSeed % sharesBefore) + 1;

        uint256 supplyBefore = vault.totalSupply();
        uint256 assetsBefore = vault.totalAssets();

        (bool success, ) = address(actor).call(
            abi.encodeCall(
                InvariantVaultActor.withdraw,
                (sharesToBurn)
            )
        );

        if (success) {
            require(
                vault.shares(address(actor)) ==
                    sharesBefore - sharesToBurn,
                "WITHDRAW_USER_SHARE_MISMATCH"
            );

            require(
                vault.totalSupply() ==
                    supplyBefore - sharesToBurn,
                "WITHDRAW_SUPPLY_MISMATCH"
            );

            successfulWithdrawals++;
        } else {
            // A failed withdrawal must preserve accounting state.
            require(
                vault.shares(address(actor)) == sharesBefore,
                "FAILED_WITHDRAW_CHANGED_USER_SHARES"
            );

            require(
                vault.totalSupply() == supplyBefore,
                "FAILED_WITHDRAW_CHANGED_SUPPLY"
            );

            require(
                vault.totalAssets() == assetsBefore,
                "FAILED_WITHDRAW_CHANGED_ASSETS"
            );
        }
    }

    /// @notice Sum all shares owned by the three tracked actors.
    function sumActorShares() external view returns (uint256 total) {
        for (uint256 i; i < ACTOR_COUNT; i++) {
            total += vault.shares(address(actors[i]));
        }
    }

    function actorAt(uint256 index) external view returns (address) {
        require(index < ACTOR_COUNT, "INVALID_ACTOR_INDEX");
        return address(actors[index]);
    }
}

/// @notice Stateful invariants for the hardened educational vault.
contract ShareVaultInvariantTest {
    address private constant HEVM_ADDRESS =
        address(uint160(uint256(keccak256("hevm cheat code"))));

    VmInvariant private constant vm = VmInvariant(HEVM_ADDRESS);

    ShareVaultSecure private vault;
    VaultInvariantHandler private handler;

    function setUp() public {
        vault = new ShareVaultSecure();
        handler = new VaultInvariantHandler(vault);

        // Only the handler's public actions are fuzzed.
        vm.targetContract(address(handler));
    }

    /// @notice Every outstanding share must belong to a tracked actor.
    function invariant_TotalSupplyMatchesTrackedUserShares() external view {
        require(
            vault.totalSupply() == handler.sumActorShares(),
            "TOTAL_SUPPLY_DOES_NOT_MATCH_USER_SHARES"
        );
    }

    /// @notice Outstanding shares must be backed by nonzero vault assets.
    function invariant_NonzeroSupplyRequiresAssets() external view {
        if (vault.totalSupply() > 0) {
            require(
                vault.totalAssets() > 0,
                "SHARES_EXIST_WITHOUT_ASSETS"
            );
        }
    }

}
