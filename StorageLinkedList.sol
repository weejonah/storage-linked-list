// SPDX-License-Identifier: MIT
pragma solidity ^0.8.20;

/// @title StorageLinkedList
/// @notice Ordered address list for small on-chain sets.
contract StorageLinkedList {
    error ZeroAddress();
    error AlreadyInserted(address account);
    error ListFull(uint256 maxSize);

    address private _head;
    address private _tail;
    uint256 private _size;
    uint256 public maxSize;
    mapping(address => address) private _next;
    mapping(address => bool) private _contains;

    event AddressInserted(address indexed account, address indexed previous, address indexed next);

    constructor(uint256 initialMaxSize) {
        require(initialMaxSize > 0, 'max size');
        maxSize = initialMaxSize;
    }

    function insert(address account) public returns (bool) {
        if (account == address(0)) revert ZeroAddress();
        if (_contains[account]) revert AlreadyInserted(account);
        if (_size >= maxSize) revert ListFull(maxSize);

        address current = _head;
        address previous = address(0);
        while (current != address(0) && uint160(current) < uint160(account)) {
            previous = current;
            current = _next[current];
        }

        _next[account] = current;
        if (previous == address(0)) {
            _head = account;
        } else {
            _next[previous] = account;
        }
        if (current == address(0)) {
            _tail = account;
        }

        _contains[account] = true;
        _size += 1;
        emit AddressInserted(account, previous, current);
        return true;
    }

    function next(address account) external view returns (address) {
        return _next[account];
    }

    function contains(address account) external view returns (bool) {
        return _contains[account];
    }

    function head() external view returns (address) {
        return _head;
    }

    function tail() external view returns (address) {
        return _tail;
    }

    function size() external view returns (uint256) {
        return _size;
    }
}
