# Deployment checklist

1. Install solc 0.8.20 or newer.
2. Compile with `bash scripts/compile.sh build`.
3. Choose an RPC endpoint and fund the deployer account.
4. Deploy `StorageLinkedList` with a small initial capacity, for example 32.
5. Read back `admin`, `maxSize`, and `size`.
6. Call `insert` with two addresses and check `next`.
7. Confirm `isValid()` returns true.
8. Pause and unpause before handing the contract to users.

## Environment

| Variable | Purpose |
| --- | --- |
| `RPC_URL` | JSON-RPC endpoint used by the deployment tool |
| `DEPLOYER_KEY` | Local signing key, never commit it |
| `INITIAL_MAX_SIZE` | Constructor capacity |

## Post-deploy smoke test

- `size()` is zero.
- `head()` and `tail()` are the zero address.
- `isValid()` is true.
- `insert(0x...01)` returns true.
- `next(0x...01)` is the zero address until a larger address is inserted.
