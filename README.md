# ragnarok

Local-only Ragnarok Online environment for personal play. Not hosted publicly, not sold.

- **Server:** [rAthena](https://github.com/rathena/rathena) (submodule in `upstream/rathena`) + MariaDB, run with Docker Compose.
- **Client:** the official client is proprietary and is **not** in this repo. Only our own config templates live in `client/`. Put your own legally obtained client in `client/game/` (gitignored).

## Quick start

```bash
git clone --recurse-submodules https://github.com/ralvescosta/ragnarok.git
cd ragnarok
cp .env.example .env
make up
make logs
```

Ports (localhost only): login `6900`, char `6121`, map `5121`.

## Client and PACKETVER

The server is compiled for one client date (`PACKETVER` in `.env`, default `20220406`).
The client you run must be the same date, otherwise login fails. After changing `PACKETVER` or `RENEWAL`, run `make up` again to rebuild.

1. Install your client into `client/game/`.
2. Copy `client/clientinfo.xml.template` to `client/game/data/clientinfo.xml` (adjust to your client).
3. Create an account by logging in with a new username ending in `_M` or `_F` (for example `me_M`) and any password.

## Commands

`make up | down | restart | logs | status | dbshell | backup | reset`
