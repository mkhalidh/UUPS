// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

import {ERC1967Proxy} from "@openzeppelin/contracts@5.4.0/proxy/ERC1967/ERC1967Proxy.sol";

/// @title CounterProxy - The UUPS proxy users interact with
/// @notice Holds the counter's storage and forwards every call to the current implementation
///         (CounterV1, later CounterV2). Its address never changes.
/// @dev Plain OpenZeppelin ERC1967Proxy. It has no upgrade function of its own:
///      in UUPS, upgradeToAndCall() comes from the implementation.
contract CounterProxy is ERC1967Proxy {
    /// @param implementation Address of the deployed CounterV1.
    /// @param data           Encoded initialize() call: 0x8129fc1c
    constructor(address implementation, bytes memory data) payable ERC1967Proxy(implementation, data) {}
}
