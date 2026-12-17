// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {Initializable} from "@openzeppelin/contracts-upgradeable@5.4.0/proxy/utils/Initializable.sol";
import {UUPSUpgradeable} from "@openzeppelin/contracts-upgradeable@5.4.0/proxy/utils/UUPSUpgradeable.sol";
import {OwnableUpgradeable} from "@openzeppelin/contracts-upgradeable@5.4.0/access/OwnableUpgradeable.sol";

/// @title CounterV1 - First implementation behind the UUPS proxy
/// @notice Stores a counter that the owner can set. Always used through the proxy address.
/// @dev Upgradeable contracts use initialize() instead of a constructor, because the
///      constructor runs only on the implementation, never on the proxy's storage.
contract CounterV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    /// @notice The counter value (lives in the PROXY's storage).
    uint256 public counter;

    /// @notice Emitted whenever the counter changes.
    event CounterChanged(uint256 oldValue, uint256 newValue);

    /// @dev Locks the implementation contract itself so nobody can initialize or take it over.
    ///      The proxy is not affected: it has its own storage and is initialized separately.
    /// @custom:oz-upgrades-unsafe-allow constructor
    constructor() {
        _disableInitializers();
    }

    /// @notice One-time setup, called through the proxy at deployment. Makes the caller the owner.
    function initialize() public initializer {
        __Ownable_init(msg.sender);
    }

    /// @notice Set the counter to a new value. Only the owner.
    function setCounter(uint256 newValue) external onlyOwner {
        emit CounterChanged(counter, newValue);
        counter = newValue;
    }

    /// @notice Implementation version, to check which logic the proxy is using.
    function version() external pure virtual returns (string memory) {
        return "V1";
    }

    /// @dev UUPS: the upgrade logic lives in the implementation. Only the owner may upgrade.
    function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
}
