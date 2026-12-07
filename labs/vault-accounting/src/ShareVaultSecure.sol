
// SPDX-License-Identifier: MIT
pragma solidity 0.8.24;

/// @title ShareVaultSecure
/// @notice Hardened educational vault for share-accounting research.
/// @dev Demonstrates virtual accounting offsets and slippage protection.
/// @dev Not audited. Not intended for production deployment.
contract ShareVaultSecure {
    mapping(address => uint256) public shares;

    uint256 public totalSupply;

    // One virtual asset unit (1 wei).
    uint256 private constant VIRTUAL_ASSETS = 1;

    // 18 decimal virtual share offset.
    uint256 private constant VIRTUAL_SHARES = 1e18;

    error ZeroAssets();
    error ZeroShares();
    error InsufficientShares();
    error TransferFailed();
    error SlippageExceeded();
    error MathOverflowedMulDiv();

    event Deposit(
        address indexed account,
        uint256 assets,
        uint256 sharesMinted
    );

    event Withdraw(
        address indexed account,
        uint256 sharesBurned,
        uint256 assetsReceived
    );

    event Donation(
        address indexed donor,
        uint256 assets
    );

    function totalAssets() public view returns (uint256) {
        return address(this).balance;
    }

    /// @notice Deposit with a default minimum of one share unit.
    function deposit() external payable returns (uint256) {
        return _deposit(1);
    }

    /// @notice Deposit with explicit slippage protection.
    function deposit(
        uint256 minSharesOut
    ) external payable returns (uint256) {
        return _deposit(minSharesOut);
    }

    function _deposit(
        uint256 minSharesOut
    ) internal returns (uint256 sharesMinted) {
        if (msg.value == 0) revert ZeroAssets();

        uint256 assetsBefore = totalAssets() - msg.value;

        sharesMinted = _mulDiv(
            msg.value,
            totalSupply + VIRTUAL_SHARES,
            assetsBefore + VIRTUAL_ASSETS
        );

        if (sharesMinted == 0) revert ZeroShares();

        if (sharesMinted < minSharesOut) {
            revert SlippageExceeded();
        }

        shares[msg.sender] += sharesMinted;
        totalSupply += sharesMinted;

        emit Deposit(msg.sender, msg.value, sharesMinted);
    }

    /// @notice Withdraw with a minimum output of one wei.
    function withdraw(
        uint256 sharesToBurn
    ) external returns (uint256) {
        return _withdraw(sharesToBurn, 1);
    }

    /// @notice Withdraw with explicit minimum asset output.
    function withdraw(
        uint256 sharesToBurn,
        uint256 minAssetsOut
    ) external returns (uint256) {
        return _withdraw(sharesToBurn, minAssetsOut);
    }

    function _withdraw(
        uint256 sharesToBurn,
        uint256 minAssetsOut
    ) internal returns (uint256 assetsOut) {
        if (
            sharesToBurn == 0 ||
            sharesToBurn > shares[msg.sender]
        ) {
            revert InsufficientShares();
        }

        assetsOut = _mulDiv(
            sharesToBurn,
            totalAssets() + VIRTUAL_ASSETS,
            totalSupply + VIRTUAL_SHARES
        );

        if (assetsOut == 0) revert ZeroAssets();

        if (assetsOut < minAssetsOut) {
            revert SlippageExceeded();
        }

        // Effects before interaction.
        shares[msg.sender] -= sharesToBurn;
        totalSupply -= sharesToBurn;

        // Emit before external interaction.
        emit Withdraw(msg.sender, sharesToBurn, assetsOut);

        (bool success, ) = payable(msg.sender).call{
            value: assetsOut
        }("");

        if (!success) revert TransferFailed();
    }

    /// @dev Full-precision multiplication followed by division.
    function _mulDiv(
        uint256 x,
        uint256 y,
        uint256 denominator
    ) internal pure returns (uint256 result) {
        unchecked {
            uint256 prod0;
            uint256 prod1;

            assembly {
                let mm := mulmod(x, y, not(0))
                prod0 := mul(x, y)
                prod1 := sub(sub(mm, prod0), lt(mm, prod0))
            }

            if (prod1 == 0) {
                return prod0 / denominator;
            }

            if (denominator <= prod1) {
                revert MathOverflowedMulDiv();
            }

            uint256 remainder;

            assembly {
                remainder := mulmod(x, y, denominator)
                prod1 := sub(prod1, gt(remainder, prod0))
                prod0 := sub(prod0, remainder)
            }

            uint256 twos = denominator & (0 - denominator);

            assembly {
                denominator := div(denominator, twos)
                prod0 := div(prod0, twos)
                twos := add(div(sub(0, twos), twos), 1)
            }

            prod0 |= prod1 * twos;

            uint256 inverse = (3 * denominator) ^ 2;

            inverse *= 2 - denominator * inverse;
            inverse *= 2 - denominator * inverse;
            inverse *= 2 - denominator * inverse;
            inverse *= 2 - denominator * inverse;
            inverse *= 2 - denominator * inverse;
            inverse *= 2 - denominator * inverse;

            result = prod0 * inverse;
        }
    }

    /// @notice Accept direct ETH donations.
    receive() external payable {
        emit Donation(msg.sender, msg.value);
    }
}
