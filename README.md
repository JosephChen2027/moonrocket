# MoonRocket

Launch-gated ERC-20 memecoin with **anti-whale limits** and a **2% transfer tax** routed to treasury.

Built by [Joseph Chen](https://josephchendev.com) as a reference Solidity project (Foundry + OpenZeppelin v5).

## Features

- Trading disabled until owner calls `enableTrading()` (fair launch pattern)
- Max wallet cap (2M tokens)
- 2% tax on transfers to treasury
- Exempt addresses for LP / treasury / owner

## Quick start

```bash
forge install
forge test
forge build
```

## Deploy (example)

```bash
forge create src/MoonRocket.sol:MoonRocket \
  --constructor-args <treasury_address> \
  --rpc-url $RPC --private-key $PK
```

## License

MIT
