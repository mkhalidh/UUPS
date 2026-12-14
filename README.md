# UUPS Upgradeable Proxy — Counter Upgrade

## 1. Introduction

UUPS stands for Universal Upgradeable Proxy Standard.

It is a proxy pattern that allows a smart contract's implementation to be upgraded without changing the proxy contract's address or losing its stored data.

In a UUPS architecture:

- The Proxy stores the contract's data.
- The Implementation contains the contract's logic.
- The implementation can be upgraded to a newer version.
- Users continue interacting with the same proxy address.

In this project, we create a Counter contract with two implementation versions.

CounterV1 provides the basic counter functionality, while CounterV2 adds a new function.

## 2. Project Objective

The objective of this assignment is to implement a UUPS Upgradeable Proxy using Solidity and Remix IDE.

We will:

1. Deploy CounterV1.
2. Deploy an ERC1967 proxy pointing to CounterV1.
3. Set the counter value through the proxy.
4. Deploy CounterV2 with an additional function.
5. Upgrade the proxy to CounterV2.
6. Check whether the old counter value is preserved.
7. Execute the new function through the same proxy address.

## 3. Technologies Used

- Solidity
- Remix IDE
- MetaMask / Remix VM
- OpenZeppelin Contracts
- UUPS Upgradeable Proxy
- ERC1967 Proxy

## 4. Smart Contract Explanation

### 4.1 CounterV1

CounterV1 is the first implementation contract.

It contains:

- `counter`: Stores the counter value.
- `initialize()`: Initializes the contract owner.
- `setCounter()`: Sets the counter value.
- `_authorizeUpgrade()`: Controls who can upgrade the implementation.

It also inherits `UUPSUpgradeable` and `OwnableUpgradeable` from OpenZeppelin.

### 4.2 initialize()

Upgradeable contracts use an initializer instead of a normal constructor for initializing proxy storage.

The `initialize()` function sets the owner of the proxy.

The `initializer` modifier ensures that initialization can only happen once.

### 4.3 setCounter()

This function allows the owner to set a new counter value.

For example:

`setCounter(100)`

The value is stored in the proxy's storage when called through the proxy.

### 4.4 _authorizeUpgrade()

This function controls who is allowed to upgrade the implementation.

In our project, the `onlyOwner` modifier ensures that only the contract owner can authorize an upgrade.

### 4.5 CounterV2

CounterV2 inherits CounterV1.

It keeps the existing counter functionality and adds a new function.

### 4.6 incrementBy()

This is the new function introduced in CounterV2.

It increases the existing counter value by the supplied amount.

For example:

`incrementBy(50)`

If the previous counter value was 100, the new value becomes 150.

### 4.7 ERC1967Proxy

The ERC1967Proxy contract forwards calls to the current implementation.

It maintains the implementation address in a dedicated storage slot.

The proxy address remains the same even when the implementation is upgraded.

## 5. Deployment in Remix IDE

### Step 1: Compile the Contract

1. Open Remix IDE.
2. Create a file named `UUPSProxyDemo.sol`.
3. Paste the Solidity code.
4. Make sure the OpenZeppelin imports resolve correctly.
5. Open Solidity Compiler.
6. Select Solidity version `0.8.20` or compatible.
7. Compile the contract.

### Step 2: Deploy CounterV1

1. Select `CounterV1` from the contract dropdown.
2. Click Deploy.
3. Confirm the transaction.
4. Copy the deployed CounterV1 address.

### Step 3: Deploy ERC1967Proxy

1. Select `ERC1967Proxy` from the contract dropdown.
2. Enter the CounterV1 address as the implementation.
3. Enter the following initialization data:

   `0x8129fc1c`

This is the encoded function selector for `initialize()`.

4. Deploy the proxy.
5. Copy the deployed proxy address.

The proxy is now connected to CounterV1.

### Step 4: Interact Through the Proxy

1. Select `CounterV1` in the contract dropdown.
2. Find the At Address option.
3. Paste the deployed proxy address.
4. Click At Address.

Now we can use CounterV1's functions through the proxy.

## 6. Testing Before Upgrade

### Test 1: Check Initial Counter

Call:

`counter()`

**Expected Result:**

`0`

### Test 2: Set Counter Value

Call:

`setCounter(100)`

Confirm the transaction.

Now call:

`counter()`

**Expected Result:**

`100`

The value is stored in the proxy's storage.

## 7. Upgrading to CounterV2

### Step 1: Deploy CounterV2

1. Select CounterV2 from the contract dropdown.
2. Click Deploy.
3. Confirm the transaction.
4. Copy the deployed CounterV2 address.

### Step 2: Upgrade the Proxy

1. Select the CounterV1 instance attached to the proxy address.
2. Find the `upgradeToAndCall()` function.
3. Enter the following arguments:

| Parameter | Value |
|---|---|
| newImplementation | Deployed CounterV2 address |
| data | `0x` |

4. Click the transaction button.
5. Confirm the transaction.

The proxy now points to CounterV2.

Only the implementation address changes. The proxy address remains unchanged.

## 8. Testing After Upgrade

### Test 1: Check the Previous Counter Value

1. Select CounterV2.
2. Use At Address.
3. Enter the original proxy address.
4. Click At Address.
5. Call:

   `counter()`

**Expected Result:**

`100`

This confirms that the previous counter value was preserved after the upgrade.

### Test 2: Execute the New Function

Call:

`incrementBy(50)`

Now call:

`counter()`

**Expected Result:**

`150`

This confirms that the new function from CounterV2 is working through the original proxy.

### Test 3: Verify the Proxy Address

Compare the proxy address before and after the upgrade.

**Expected Result:**

The proxy address remains exactly the same.

The implementation behind the proxy has changed from CounterV1 to CounterV2.

## 9. Expected Results Summary

| Test | Expected Result |
|---|---|
| Deploy CounterV1 | Success |
| Deploy ERC1967Proxy | Success |
| Initial counter value | 0 |
| Set counter to 100 | 100 |
| Deploy CounterV2 | Success |
| Upgrade implementation | Success |
| Check counter after upgrade | 100 |
| Execute incrementBy(50) | Success |
| Final counter value | 150 |
| Proxy address after upgrade | Same address |

## 10. Important Concepts

| Concept | Explanation |
|---|---|
| UUPS | An upgradeable proxy pattern where upgrade logic is implemented in the implementation contract. |
| Proxy | The contract users interact with; it keeps the persistent application storage. |
| Implementation | Contains the actual business logic. |
| ERC1967 | Defines standard storage slots used by proxy implementations. |
| Initializer | Initializes proxy storage instead of using a constructor. |
| Upgrade | Changes the implementation used by the proxy. |
| Storage Preservation | Existing proxy data remains available after a compatible upgrade. |
| onlyOwner | Restricts upgrades to the authorized owner. |

## 11. Conclusion

In this assignment, we successfully implemented a UUPS Upgradeable Proxy using OpenZeppelin and Solidity.

We deployed CounterV1 behind an ERC1967 proxy and set the counter value to 100.

After deploying CounterV2, we upgraded the existing proxy to the new implementation.

We confirmed that the old counter value was preserved and successfully executed the new `incrementBy()` function through the same proxy address.

**Assignment Result:** Successfully demonstrated UUPS proxy deployment, implementation upgrading, storage preservation, and execution of a newly added function through the same proxy address.

**Note:** This is an educational demonstration. Production upgrades require careful storage-layout compatibility checks, access-control review, testing, and security audits.