# storage-linked-list

A self-contained Solidity contract that stores an ordered linked list of addresses in contract storage. Use it for small allowlists, ordered signer sets, or on-chain cursors.

## Quick start

```bash
git clone https://github.com/weejonah/storage-linked-list
cd storage-linked-list
bash scripts/compile.sh build
```

The compile script writes `StorageLinkedList.bin` and `StorageLinkedList.abi` into the output directory.

## Command reference

`bash scripts/compile.sh [output-dir]`

| Argument or variable | Default | Purpose |
| --- | --- | --- |
| first positional | `build` | Directory for compiler artifacts |
| `SOLC_BIN` | `solc` | Solidity compiler executable |
| `OPTIMIZE_RUNS` | `200` | Optimizer run count passed to solc |

## Exit codes

| Code | Meaning |
| --- | --- |
| 0 | Contract compiled |
| 1 | solc missing or compilation failed |
| 2 | Invalid argument |

## Sample run

```text
$ SOLC_BIN=solc bash scripts/compile.sh out
wrote artifacts to /work/storage-linked-list/out
```

## Contract calls

`insert(address)` keeps ascending order and reverts on duplicates. `next(address)` returns the following address or the zero address at the tail. `snapshot()` is a convenience view for small lists.

## Validation

```bash
bash scripts/compile.sh build
solc --bin --abi StorageLinkedList.sol >/dev/null
```

Run both commands before deploying. The first exercises the documented flags; the second checks that the contract compiles without the wrapper.

## Limits

Insertion walks the list, so gas grows with list length. Keep the configured `maxSize` small for production use.
