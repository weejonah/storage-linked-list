// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title StorageLinkedList
/// @notice Maintains an ordered linked list of addresses directly in storage.
/// @dev The list is sorted by the numeric value of each address. Insertions are
/// O(n) because they walk from the head to the first larger address.
/// The contract is intentionally self-contained and uses no imports.
interface IStorageLinkedList {
    /// @notice Emitted when an address is inserted.
    event AddressInserted(address indexed account, address indexed previous, address indexed next);

    /// @notice Inserts an address while preserving ascending order.
    function insert(address account) external returns (bool);

    /// @notice Returns the address that follows account in the list.
    function next(address account) external view returns (address);

    /// @notice Returns true when account is currently stored.
    function contains(address account) external view returns (bool);

    /// @notice Returns the first address in the list.
    function head() external view returns (address);

    /// @notice Returns the last address in the list.
    function tail() external view returns (address);

    /// @notice Returns the number of stored addresses.
    function size() external view returns (uint256);
}

/// @title StorageLinkedList
/// @notice Ordered address list for small on-chain sets.
/// @dev The list stores one address per node and keeps next/previous pointers in
/// storage mappings. The zero address is reserved as the end sentinel.
contract StorageLinkedList is IStorageLinkedList {
    /// @notice Thrown when a zero address is supplied.
    error ZeroAddress();
    /// @notice Thrown when the address is already present.
    error AlreadyInserted(address account);
    /// @notice Thrown when the list has reached its configured capacity.
    error ListFull(uint256 maxSize);
    /// @notice Thrown when a caller is not the admin.
    error NotAdmin(address caller);
    /// @notice Thrown when the contract is paused.
    error Paused();
    /// @notice Thrown when an operation needs an active list.
    error NotPaused();
    /// @notice Thrown when a batch is empty.
    error EmptyBatch();
    /// @notice Thrown when a batch would exceed capacity.
    error BatchExceedsCapacity(uint256 size, uint256 batchLength, uint256 maxSize);
    /// @notice Thrown when a new maximum is below the current size.
    error MaxSizeBelowSize(uint256 newMaxSize, uint256 currentSize);
    /// @notice Thrown when a constructor receives zero capacity.
    error InvalidMaxSize();

    /// @notice Admin allowed to change capacity and pause state.
    address public immutable admin;
    /// @notice Maximum number of addresses the list can hold.
    uint256 public maxSize;
    /// @notice True while insert operations are paused.
    bool public paused;

    address private _head;
    address private _tail;
    uint256 private _size;
    mapping(address => address) private _next;
    mapping(address => address) private _prev;
    mapping(address => bool) private _contains;

    /// @notice Restricts a function to the admin account.
    modifier onlyAdmin() {
        if (msg.sender != admin) revert NotAdmin(msg.sender);
        _;
    }

    /// @notice Restricts a function to an unpaused contract.
    modifier onlyWhenActive() {
        if (paused) revert Paused();
        _;
    }

    /// @notice Deploys the list with an initial capacity.
    /// @param initialMaxSize Maximum number of addresses to store.
    constructor(uint256 initialMaxSize) {
        if (initialMaxSize == 0) revert InvalidMaxSize();
        admin = msg.sender;
        maxSize = initialMaxSize;
    }

    /// @inheritdoc IStorageLinkedList
    function insert(address account) public override onlyWhenActive returns (bool) {
        _insert(account);
        return true;
    }

    /// @notice Inserts several addresses in one transaction.
    /// @param accounts Addresses to insert. Each address must be unique.
    /// @return insertedCount Number of addresses inserted.
    function insertMany(address[] calldata accounts)
        external
        onlyWhenActive
        returns (uint256 insertedCount)
    {
        if (accounts.length == 0) revert EmptyBatch();
        if (_size + accounts.length > maxSize) {
            revert BatchExceedsCapacity(_size, accounts.length, maxSize);
        }
        for (uint256 index = 0; index < accounts.length; index++) {
            _insert(accounts[index]);
            unchecked {
                insertedCount++;
            }
        }
    }

    /// @inheritdoc IStorageLinkedList
    function next(address account) external view override returns (address) {
        return _next[account];
    }

    /// @notice Returns the address before account in the list.
    function previous(address account) external view returns (address) {
        return _prev[account];
    }

    /// @inheritdoc IStorageLinkedList
    function contains(address account) external view override returns (bool) {
        return _contains[account];
    }

    /// @inheritdoc IStorageLinkedList
    function head() external view override returns (address) {
        return _head;
    }

    /// @inheritdoc IStorageLinkedList
    function tail() external view override returns (address) {
        return _tail;
    }

    /// @inheritdoc IStorageLinkedList
    function size() external view override returns (uint256) {
        return _size;
    }

    /// @notice Returns the full list in ascending order.
    /// @dev Intended for off-chain callers and small lists.
    function snapshot() external view returns (address[] memory accounts) {
        accounts = new address[](_size);
        address current = _head;
        uint256 index = 0;
        while (current != address(0)) {
            accounts[index] = current;
            current = _next[current];
            unchecked {
                index++;
            }
        }
    }

    /// @notice Checks storage pointers and ordering.
    /// @return valid True when the list invariants hold.
    function isValid() external view returns (bool valid) {
        address current = _head;
        address previousNode = address(0);
        uint256 count = 0;
        while (current != address(0)) {
            if (!_contains[current]) return false;
            if (_prev[current] != previousNode) return false;
            if (previousNode != address(0) && uint160(previousNode) >= uint160(current)) {
                return false;
            }
            previousNode = current;
            current = _next[current];
            unchecked {
                count++;
            }
            if (count > _size) return false;
        }
        if (count != _size) return false;
        if (count == 0) return _tail == address(0);
        return _tail == previousNode;
    }

    /// @notice Changes the maximum capacity.
    /// @param newMaxSize New capacity, must be at least the current size.
    function setMaxSize(uint256 newMaxSize) external onlyAdmin {
        if (newMaxSize < _size) revert MaxSizeBelowSize(newMaxSize, _size);
        maxSize = newMaxSize;
    }

    /// @notice Pauses insert operations.
    function pause() external onlyAdmin {
        if (paused) revert Paused();
        paused = true;
    }

    /// @notice Resumes insert operations.
    function unpause() external onlyAdmin {
        if (!paused) revert NotPaused();
        paused = false;
    }

    /// @dev Inserts one address and emits the address event.
    function _insert(address account) private {
        if (account == address(0)) revert ZeroAddress();
        if (_contains[account]) revert AlreadyInserted(account);
        if (_size >= maxSize) revert ListFull(maxSize);

        address current = _head;
        address previousNode = address(0);
        while (current != address(0) && uint160(current) < uint160(account)) {
            previousNode = current;
            current = _next[current];
        }

        _next[account] = current;
        _prev[account] = previousNode;
        if (current != address(0)) {
            _prev[current] = account;
        } else {
            _tail = account;
        }

        if (previousNode == address(0)) {
            _head = account;
        } else {
            _next[previousNode] = account;
        }

        _contains[account] = true;
        _size += 1;
        emit AddressInserted(account, previousNode, current);
    }
}
