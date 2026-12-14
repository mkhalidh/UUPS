// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import "@openzeppelin/contracts-upgradeable@5.0.2/proxy/utils/Initializable.sol";
import "@openzeppelin/contracts-upgradeable@5.0.2/proxy/utils/UUPSUpgradeable.sol";
import "@openzeppelin/contracts-upgradeable@5.0.2/access/OwnableUpgradeable.sol";
import "@openzeppelin/contracts/proxy/ERC1967/ERC1967Proxy.sol";

// Implementation V1
contract CounterV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    uint256 public counter;

    function initialize() public initializer {
        __Ownable_init(msg.sender);
    }

    function setCounter(uint256 newValue) external onlyOwner {
        counter = newValue;
    }

    function _authorizeUpgrade(
        address newImplementation
    ) internal override onlyOwner {}
}

// Implementation V2
contract CounterV2 is CounterV1 {

    // New function added in V2
    function incrementBy(uint256 amount) external onlyOwner {
        counter += amount;
    }
}