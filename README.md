# UUPS Upgradeable Proxy — Counter Upgrade

## 1. Introduction

UUPS stands for Universal Upgradeable Proxy Standard.

It is a proxy pattern that allows a smart contract's implementation to be upgraded without changing the proxy contract's address or losing its stored data.

In a UUPS architecture:

- The **Proxy** stores the contract's data.
- The **Implementation** contains the contract's logic.
- The implementation can be upgraded to a newer version.
- Users keep interacting with the same proxy address.
- The upgrade function (`upgradeToAndCall`) lives in the **implementation**, not in the proxy. That is what makes it "UUPS".

In this project, a Counter contract has two implementation versions. CounterV1 provides the basic counter, and CounterV2 adds a new function.

## 2. Assignment

> Deploy a counter behind a UUPS proxy and set its value through the proxy. Upgrade to a second implementation that adds a function, then use the same proxy address to check the old value and try the new function.

We will:

1. Deploy CounterV1 (implementation).
2. Deploy CounterProxy pointing to CounterV1 and initialize it.
3. Set the counter value through the proxy.
4. Deploy CounterV2, which adds `incrementBy()`.
5. Upgrade the proxy to CounterV2.
6. Use the same proxy address to check the old counter value.
7. Call the new `incrementBy()` function through the same proxy address.

## 3. Project Structure

Each contract is in its own file:

| File | Contract | Role |
|---|---|---|
| [`CounterV1.sol`](CounterV1.sol) | `CounterV1` | First implementation: `counter`, `setCounter()`, upgrade authorization |
| [`CounterV2.sol`](CounterV2.sol) | `CounterV2` | Second implementation: inherits V1 and adds `incrementBy()` |
| [`CounterProxy.sol`](CounterProxy.sol) | `CounterProxy` | The ERC1967 proxy users interact with; holds the storage |

`CounterV2.sol` imports `CounterV1.sol` and inherits it, so the storage layout stays exactly the same.

## 4. Technologies Used

- Solidity `^0.8.20`
- Remix IDE
- MetaMask / Remix VM
- OpenZeppelin Contracts `5.4.0` and OpenZeppelin Contracts Upgradeable `5.4.0`
- UUPS Upgradeable Proxy
- ERC1967 Proxy

All OpenZeppelin imports are pinned to `@5.4.0`, so Remix always downloads the same version.

## 5. Smart Contract Explanation

### 5.1 CounterV1

```solidity
contract CounterV1 is Initializable, UUPSUpgradeable, OwnableUpgradeable {
    uint256 public counter;
    event CounterChanged(uint256 oldValue, uint256 newValue);
    ...
}
```

CounterV1 is the first implementation. It inherits from OpenZeppelin:

| Inherited | Gives us |
|---|---|
| `Initializable` | The `initializer` modifier and `_disableInitializers()` |
| `UUPSUpgradeable` | `upgradeToAndCall()` and the UUPS safety checks |
| `OwnableUpgradeable` | `owner()`, `onlyOwner`, `transferOwnership()` |

It contains:

- `counter` — the stored value. It lives in the **proxy's** storage, not in CounterV1's.
- `CounterChanged` event — emitted on every change.
- `initialize()` — sets the owner.
- `setCounter()` — sets the counter value.
- `version()` — returns `"V1"`, so we can see which implementation the proxy is using.
- `_authorizeUpgrade()` — controls who can upgrade.

### 5.2 Constructor and `_disableInitializers()`

```solidity
constructor() {
    _disableInitializers();
}
```

The constructor runs only on the implementation contract itself, never on the proxy. `_disableInitializers()` locks the implementation so nobody can call `initialize()` on it directly and become its owner. The proxy is not affected, because it has its own separate storage and is initialized during its own deployment.

### 5.3 initialize()

```solidity
function initialize() public initializer {
    __Ownable_init(msg.sender);
}
```

Upgradeable contracts use an initializer instead of a constructor, because a constructor cannot write to the proxy's storage.

`initialize()` is called once, through the proxy, when the proxy is deployed. It makes the deployer the owner. The `initializer` modifier ensures it can never run a second time.

### 5.4 setCounter()

```solidity
function setCounter(uint256 newValue) external onlyOwner {
    emit CounterChanged(counter, newValue);
    counter = newValue;
}
```

Only the owner can set a new counter value. When called through the proxy, the value is stored in the proxy's storage.

### 5.5 _authorizeUpgrade()

```solidity
function _authorizeUpgrade(address newImplementation) internal override onlyOwner {}
```

`UUPSUpgradeable` calls this before every upgrade. The `onlyOwner` modifier makes sure only the owner can upgrade the implementation.

### 5.6 CounterV2

```solidity
import {CounterV1} from "./CounterV1.sol";

contract CounterV2 is CounterV1 {
    function incrementBy(uint256 amount) external onlyOwner {
        uint256 oldValue = counter;
        counter = oldValue + amount;
        emit CounterChanged(oldValue, counter);
    }

    function version() external pure override returns (string memory) {
        return "V2";
    }
}
```

- CounterV2 **inherits** CounterV1, so it keeps `counter`, `setCounter()`, ownership and upgrade logic, with the same storage layout.
- `incrementBy()` is the **new function**: it adds `amount` to the existing counter. If the counter was `100`, `incrementBy(50)` makes it `150`.
- `version()` now returns `"V2"`, which confirms the upgrade worked.

### 5.7 CounterProxy

```solidity
contract CounterProxy is ERC1967Proxy {
    constructor(address implementation, bytes memory data) payable ERC1967Proxy(implementation, data) {}
}
```

- A thin wrapper around OpenZeppelin's `ERC1967Proxy`, in its own file so it appears clearly in Remix's contract list.
- It stores the implementation address in the standard ERC1967 slot and forwards every call to it with `delegatecall`.
- `data` is run on the new implementation right after deployment. We pass `0x8129fc1c`, the selector of `initialize()`.
- The proxy address never changes, even after upgrades.

### 5.8 Storage layout

| Slot | Variable | Set by |
|---|---|---|
| Normal slot 0 | `counter` | CounterV1 / CounterV2 |
| ERC1967 implementation slot | Current implementation address | Proxy / `upgradeToAndCall` |
| ERC-7201 namespaced slots | `owner`, initializer state | OpenZeppelin upgradeable contracts |

Because CounterV2 inherits CounterV1 and adds **no new state variables before** `counter`, the value written by V1 is read correctly by V2.

## 6. Deployment in Remix IDE

### Step 1: Create and Compile the Files

1. Open [Remix IDE](https://remix.ethereum.org).
2. Create three files: `CounterV1.sol`, `CounterV2.sol`, `CounterProxy.sol`. Paste the code from this repo into each one.
3. Open **Solidity Compiler** and select version `0.8.20` or newer.
4. Compile `CounterV1.sol`, then `CounterV2.sol`, then `CounterProxy.sol`. Remix downloads the OpenZeppelin `5.4.0` files automatically.

### Step 2: Deploy CounterV1

1. Open **Deploy & Run Transactions** and select **Remix VM** (or MetaMask on a testnet).
2. Select `CounterV1 - CounterV1.sol` and click **Deploy**.
3. Copy the deployed CounterV1 address.

### Step 3: Deploy CounterProxy

1. Select `CounterProxy - CounterProxy.sol`.
2. Fill in the constructor:

| Parameter | Value |
|---|---|
| implementation | CounterV1 address |
| data | `0x8129fc1c` |

`0x8129fc1c` is the encoded selector for `initialize()`, so the proxy is initialized in the same transaction and you become the owner.

3. Click **Deploy** and copy the **proxy address**. This is the only address users need.

### Step 4: Interact Through the Proxy

1. Select `CounterV1 - CounterV1.sol` in the contract dropdown.
2. Paste the **proxy address** into **At Address** and click it.

Remix now shows CounterV1's functions, but every call goes to the proxy.

## 7. Testing Before Upgrade

All calls below are made on the **CounterV1 at the proxy address**.

| Step | Call | Expected Result |
|---|---|---|
| 1 | `owner()` | Your account address |
| 2 | `version()` | `V1` |
| 3 | `counter()` | `0` |
| 4 | `setCounter(100)` | Transaction succeeds, `CounterChanged(0, 100)` in logs |
| 5 | `counter()` | `100` |

The value is stored in the proxy's storage. Calling `counter()` on the CounterV1 implementation address directly still returns `0`.

## 8. Upgrading to CounterV2

### Step 1: Deploy CounterV2

1. Select `CounterV2 - CounterV2.sol` and click **Deploy**.
2. Copy the CounterV2 address.

### Step 2: Upgrade the Proxy

1. Go back to the **CounterV1 at the proxy address**.
2. Call `upgradeToAndCall()` with:

| Parameter | Value |
|---|---|
| newImplementation | CounterV2 address |
| data | `0x` |

3. Confirm the transaction. The `Upgraded` event appears in the logs.

The proxy now points to CounterV2. Only the implementation changed; the proxy address is the same.

## 9. Testing After Upgrade

1. Select `CounterV2 - CounterV2.sol`, paste the **same proxy address** into **At Address**, and click it.
2. Run:

| Step | Call | Expected Result |
|---|---|---|
| 1 | `version()` | `V2` (the upgrade worked) |
| 2 | `counter()` | `100` (old value preserved) |
| 3 | `incrementBy(50)` | Transaction succeeds, `CounterChanged(100, 150)` in logs |
| 4 | `counter()` | `150` (new function works) |
| 5 | `owner()` | Same owner as before |

The proxy address is exactly the same as before the upgrade.

## 10. Security Checks

| Try this | Expected Result |
|---|---|
| Call `initialize()` again on the proxy | Reverts with `InvalidInitialization` |
| Call `initialize()` on the CounterV1 implementation address | Reverts with `InvalidInitialization` (locked by `_disableInitializers()`) |
| From another account, call `setCounter()` or `incrementBy()` | Reverts with `OwnableUnauthorizedAccount` |
| From another account, call `upgradeToAndCall()` | Reverts with `OwnableUnauthorizedAccount` |
| Upgrade to an address that is not a UUPS contract | Reverts with `ERC1967InvalidImplementation` |

## 11. Expected Results Summary

| Test | Expected Result |
|---|---|
| Deploy CounterV1 | Success |
| Deploy CounterProxy with `0x8129fc1c` | Success, deployer is owner |
| Initial counter value | `0` |
| Set counter to 100 through proxy | `100` |
| Deploy CounterV2 | Success |
| `upgradeToAndCall(CounterV2, 0x)` | Success |
| `version()` after upgrade | `V2` |
| `counter()` after upgrade | `100` |
| `incrementBy(50)` | Success |
| Final counter value | `150` |
| Proxy address after upgrade | Same address |

## 12. Tested Scenarios

The contracts were compiled and tested with Foundry against OpenZeppelin `5.4.0`. All of these pass:

- Proxy deploys and initializes with `0x8129fc1c`, and the deployer becomes the owner.
- `setCounter(100)` through the proxy stores `100` in the proxy; the implementation's own storage stays `0`.
- After `upgradeToAndCall`, the ERC1967 slot holds the CounterV2 address.
- Through the same proxy address: `counter()` is still `100`, `version()` is `V2`, and `incrementBy(50)` gives `150`.
- The implementation cannot be initialized directly, and the proxy cannot be initialized twice.
- Non-owners cannot set the counter or upgrade.
- Upgrading to a non-UUPS address is rejected.

## 13. Important Concepts

| Concept | Explanation |
|---|---|
| UUPS | Proxy pattern where the upgrade logic is in the implementation contract. |
| Proxy | The contract users interact with; it keeps the persistent storage. |
| Implementation | Contains the business logic (CounterV1, CounterV2). |
| ERC1967 | Standard storage slot for the implementation address. |
| Initializer | Sets up proxy storage instead of a constructor. |
| `_disableInitializers()` | Locks the implementation contract itself. |
| Upgrade | Changes the implementation used by the proxy. |
| Storage Preservation | Proxy data stays after a compatible upgrade. |
| `onlyOwner` | Restricts setting values and upgrades to the owner. |

## 14. Conclusion

We deployed CounterV1 behind a UUPS proxy and set the counter to `100` through the proxy. After deploying CounterV2 and upgrading the proxy to it, the same proxy address still returned `100`, and the new `incrementBy()` function raised it to `150`.

**Assignment Result:** UUPS proxy deployment, setting state through the proxy, upgrading to a second implementation, storage preservation, and calling a newly added function through the same proxy address.

**Note:** This is an educational demonstration. Production upgrades need storage-layout compatibility checks, access-control review, testing, and security audits.
