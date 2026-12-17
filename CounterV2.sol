// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {CounterV1} from "./CounterV1.sol";

/// @title CounterV2 - Second implementation, adds incrementBy()
/// @notice Inherits everything from CounterV1 and adds one new function.
/// @dev Inheriting CounterV1 keeps the storage layout identical, so the value stored
///      by V1 (counter) is still read correctly after the upgrade. Do not add state
///      variables before `counter` or change its type.
/// @custom:oz-upgrades-from CounterV1
contract CounterV2 is CounterV1 {
    /// @notice New in V2: increase the counter by `amount`. Only the owner.
    function incrementBy(uint256 amount) external onlyOwner {
        uint256 oldValue = counter;
        counter = oldValue + amount;
        emit CounterChanged(oldValue, counter);
    }

    /// @notice Implementation version, to confirm the upgrade worked.
    function version() external pure override returns (string memory) {
        return "V2";
    }
}
