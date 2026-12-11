# Storage layout

`StorageLinkedList` stores a sorted linked list of addresses. Each node is an address, and links live in mappings instead of structs.

## Slots

| Name | Type | Purpose |
| --- | --- | --- |
| `admin` | address immutable | capacity and pause admin |
| `maxSize` | uint256 | hard capacity |
| `paused` | bool | insert switch |
| `_head` | address | first node |
| `_tail` | address | last node |
| `_size` | uint256 | node count |
| `_next` | mapping(address => address) | forward pointer |
| `_prev` | mapping(address => address) | backward pointer |
| `_contains` | mapping(address => bool) | membership |

## Invariants

- The zero address is the end sentinel and cannot be inserted.
- Addresses are ordered by `uint160` value.
- `_head` has no previous node.
- `_tail` has no next node.
- `_size` equals the number of reachable nodes.
- `isValid()` checks pointers, ordering, and count.

## Insert path

1. Reject the zero address, duplicates, and a full list.
2. Walk from `_head` until the current address is larger than the new address.
3. Link the new address between the previous node and the current node.
4. Update `_head` or `_tail` when the insertion lands at an edge.
5. Emit `AddressInserted`.

## Cost notes

- Best case is O(1) when inserting at the head.
- Worst case is O(n) when inserting at the tail.
- `snapshot()` allocates an array of `_size` entries, so use it off-chain.

## Off-chain walk

Start at `head()` and call `next(current)` until the zero address appears. Stop after `size()` steps to guard against malformed data.
